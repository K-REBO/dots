"""mirror-cam: Webカメラを鏡のように表示し、ボタンで録画する。"""

import argparse
import datetime
import queue
import signal
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

from PySide6.QtCore import QRect, Qt, QTimer
from PySide6.QtGui import QColor, QImage, QKeySequence, QPainter, QShortcut
from PySide6.QtWidgets import QApplication, QLabel, QPushButton, QVBoxLayout, QWidget

FFMPEG = ["ffmpeg", "-hide_banner", "-loglevel", "error"]


def last_line(log):
    log.seek(0)
    lines = log.read().decode(errors="replace").strip().splitlines()
    return lines[-1] if lines else "原因不明"


class Camera:
    """カメラを読み続け、最新の1フレームを保持する。"""

    def __init__(self, args):
        self.width, self.height = args.width, args.height
        self.frame = None
        self.recorder = None
        if args.test:
            source = ["-re", "-f", "lavfi", "-i",
                      f"testsrc2=size={self.width}x{self.height}:rate={args.fps}"]
        else:
            source = ["-f", "v4l2", "-input_format", "mjpeg",
                      "-video_size", f"{self.width}x{self.height}",
                      "-framerate", str(args.fps), "-i", args.device]
        self.log = tempfile.TemporaryFile()
        self.process = subprocess.Popen(
            FFMPEG + ["-nostdin"] + source +
            ["-vf", f"scale={self.width}:{self.height}",
             "-f", "rawvideo", "-pix_fmt", "rgb24", "pipe:1"],
            stdout=subprocess.PIPE, stderr=self.log)
        threading.Thread(target=self._read, daemon=True).start()

    def _read(self):
        size = self.width * self.height * 3
        while True:
            data = self.process.stdout.read(size)
            if len(data) < size:
                return
            self.frame = data
            recorder = self.recorder
            if recorder:
                recorder.write(data)

    def close(self):
        self.process.terminate()
        try:
            self.process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            self.process.kill()


class Recorder:
    """受け取ったフレームとマイク音声を MP4 に保存する。"""

    def __init__(self, args, path):
        self.path = path
        self.started = time.monotonic()
        self.frames = queue.Queue(maxsize=60)
        self.stopping = threading.Event()
        # 映像も音声も実時刻のタイムスタンプを使い、ずれと PTS 欠落を防ぐ
        command = FFMPEG + [
            "-thread_queue_size", "512", "-use_wallclock_as_timestamps", "1",
            "-f", "rawvideo", "-pix_fmt", "rgb24",
            "-video_size", f"{args.width}x{args.height}",
            "-framerate", str(args.fps), "-i", "pipe:0"]
        if not args.no_audio:
            if args.test:
                command += ["-re", "-f", "lavfi", "-i", "sine=frequency=440"]
            else:
                command += ["-thread_queue_size", "512",
                            "-f", "pulse", "-i", "default"]
        if args.mirror_file:
            command += ["-vf", "hflip"]
        command += ["-c:v", "libx264", "-preset", "veryfast", "-crf", "20",
                    "-pix_fmt", "yuv420p", "-r", str(args.fps)]
        if not args.no_audio:
            command += ["-c:a", "aac", "-b:a", "160k"]
        self.log = tempfile.TemporaryFile()
        # 端末の Ctrl+C が直接届くと保存処理が崩れるため、別セッションにする
        self.process = subprocess.Popen(
            command + [str(path)], stdin=subprocess.PIPE, stderr=self.log,
            start_new_session=True)
        self.thread = threading.Thread(target=self._write, daemon=True)
        self.thread.start()

    def write(self, data):
        try:
            self.frames.put_nowait(data)
        except queue.Full:
            pass  # エンコードが追いつかないときはフレームを捨てる

    def _write(self):
        try:
            while not self.stopping.is_set():
                try:
                    self.process.stdin.write(self.frames.get(timeout=0.1))
                except queue.Empty:
                    pass
            self.process.stdin.close()
        except OSError:
            pass  # ffmpeg が先に終了した。エラーは stop() で報告する

    def failed(self):
        return self.process.poll() is not None

    def stop(self):
        """録画を終えてファイルを確定する。失敗したらエラー文を返す。"""
        self.stopping.set()
        self.thread.join(timeout=5)
        if self.process.poll() is None:
            self.process.send_signal(signal.SIGINT)  # マイク入力を終わらせる
        try:
            code = self.process.wait(timeout=15)
        except subprocess.TimeoutExpired:
            self.process.kill()
            return "保存処理が終わらないため中断しました"
        # 255 は SIGINT で正常に終了した場合
        if code not in (0, 255) or not self.path.exists():
            return last_line(self.log)
        return None


class Window(QWidget):
    def __init__(self, args):
        super().__init__()
        self.args = args
        self.camera = Camera(args)
        self.message = ""
        self.setWindowTitle("mirror-cam")
        self.resize(960, 600)

        self.status = QLabel("Space: 録画開始/停止　F: 全画面　Q: 終了")
        self.status.setStyleSheet(
            "color: white; background: rgba(0,0,0,150); padding: 6px;")
        self.status.setWordWrap(True)
        self.button = QPushButton("● 録画")
        self.button.setFocusPolicy(Qt.NoFocus)
        self.button.setFixedSize(200, 60)
        self.button.clicked.connect(self.toggle)
        self._style_button(recording=False)

        layout = QVBoxLayout(self)
        layout.addWidget(self.status, alignment=Qt.AlignTop | Qt.AlignHCenter)
        layout.addStretch()
        layout.addWidget(self.button, alignment=Qt.AlignHCenter)

        for key, action in (("Space", self.toggle), ("F", self.fullscreen),
                            ("Q", self.close), ("Escape", self.close)):
            QShortcut(QKeySequence(key), self, action)

        self.timer = QTimer(self)
        self.timer.timeout.connect(self.tick)
        self.timer.start(1000 // args.fps)

    def _style_button(self, recording):
        color = "#444" if recording else "#c62828"
        self.button.setStyleSheet(
            f"QPushButton {{ background: {color}; color: white; border: none;"
            " border-radius: 30px; font-size: 20px; }")

    def fullscreen(self):
        self.setWindowState(self.windowState() ^ Qt.WindowFullScreen)

    def toggle(self):
        if self.camera.recorder:
            self.stop_recording()
            return
        if self.camera.frame is None or self.camera.process.poll() is not None:
            return
        self.args.output.mkdir(parents=True, exist_ok=True)
        name = datetime.datetime.now().strftime("%Y-%m-%d_%H-%M-%S-%f")[:-3]
        self.camera.recorder = Recorder(
            self.args, self.args.output / f"{name}.mp4")
        self.button.setText("■ 停止")
        self._style_button(recording=True)

    def stop_recording(self):
        recorder, self.camera.recorder = self.camera.recorder, None
        error = recorder.stop()
        self.message = (f"録画に失敗しました: {error}" if error
                        else f"保存しました: {recorder.path}")
        print(self.message, flush=True)
        self.status.setText(self.message)
        self.button.setText("● 録画")
        self._style_button(recording=False)

    def tick(self):
        recorder = self.camera.recorder
        if recorder and (recorder.failed() or self.camera.process.poll() is not None):
            self.stop_recording()
        elif recorder:
            seconds = int(time.monotonic() - recorder.started)
            self.status.setText(f"● 録画中 {seconds // 60:02}:{seconds % 60:02}")
        if self.camera.process.poll() is not None:
            self.status.setText(
                f"カメラを開けません: {last_line(self.camera.log)}")
        self.update()

    def paintEvent(self, _event):
        painter = QPainter(self)
        painter.fillRect(self.rect(), QColor("black"))
        data = self.camera.frame
        if data is None:
            return
        width, height = self.camera.width, self.camera.height
        image = QImage(data, width, height, width * 3, QImage.Format_RGB888)
        scale = min(self.width() / width, self.height() / height)
        w, h = int(width * scale), int(height * scale)
        target = QRect((self.width() - w) // 2, (self.height() - h) // 2, w, h)
        painter.setRenderHint(QPainter.SmoothPixmapTransform)
        # 画面上は常に左右反転して鏡にする
        painter.translate(self.width(), 0)
        painter.scale(-1, 1)
        painter.drawImage(target, image)

    def closeEvent(self, event):
        if self.camera.recorder:
            self.stop_recording()
        self.timer.stop()
        self.camera.close()
        event.accept()


def parse_args(argv=None):
    parser = argparse.ArgumentParser(prog="mirror-cam", description=__doc__)
    parser.add_argument("-d", "--device", default="/dev/video0")
    parser.add_argument("-o", "--output", type=Path,
                        default=Path.home(), help="保存先(既定: ホーム直下)")
    parser.add_argument("--width", type=int, default=1280)
    parser.add_argument("--height", type=int, default=720)
    parser.add_argument("--fps", type=int, default=30)
    parser.add_argument("--mirror-file", action="store_true",
                        help="保存する動画も左右反転する")
    parser.add_argument("--no-audio", action="store_true", help="音声を録らない")
    parser.add_argument("-f", "--fullscreen", action="store_true")
    parser.add_argument("--test", action="store_true",
                        help="カメラとマイクの代わりにテスト信号を使う")
    return parser.parse_args(argv)


def main():
    app = QApplication(sys.argv)
    app.setDesktopFileName("mirror-cam")
    window = Window(parse_args(app.arguments()[1:]))
    # Ctrl+C でも録画を確定してから終了する
    signal.signal(signal.SIGINT, lambda *_: window.close())
    signal.signal(signal.SIGTERM, lambda *_: window.close())
    window.show()
    if window.args.fullscreen:
        window.fullscreen()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
