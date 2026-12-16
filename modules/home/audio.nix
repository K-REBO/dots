{ config, lib, pkgs, ... }:

let
  mt-power-drum-kit = pkgs.callPackage ../../pkgs/mt-power-drum-kit {};

  # themes.nix の qt.platformTheme=gtk3 は GSettings を参照するが、mixxx 単体では
  # スキーマが見つからず "No GSettings schemas are installed" で abort する。
  mixxx = pkgs.symlinkJoin {
    name = "mixxx-wrapped";
    paths = [ pkgs.mixxx ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/mixxx \
        --prefix XDG_DATA_DIRS : "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}" \
        --prefix XDG_DATA_DIRS : "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
    '';
  };
in {
  home.packages = [ mt-power-drum-kit pkgs.a2jmidid mixxx ];

  # BitwigのVST3スキャンパス (~/.vst3) にシムリンクを張る
  home.file.".vst3/MT-PowerDrumKit.vst3".source =
    "${mt-power-drum-kit}/lib/vst3/MT-PowerDrumKit.vst3";

  # Mixxx: Roland DJ-202 のユーザーマッピング（~/mixxx で作成したもの）
  # lodash.mixxx.js / midi-components は Mixxx 本体に同梱
  home.file.".mixxx/controllers/Roland DJ-202 Lykos153 Sync.midi.xml".source =
    "${../../assets/mixxx-controllers}/Roland DJ-202 Lykos153 Sync.midi.xml";
  home.file.".mixxx/controllers/Roland_DJ-202-scripts.js".source =
    ../../assets/mixxx-controllers/Roland_DJ-202-scripts.js;

  # ALSA MIDIデバイスをPipeWireにブリッジ（nanoPAD等をBitwigで認識させる）
  systemd.user.services.a2jmidid = {
    Unit = {
      Description = "ALSA to JACK MIDI bridge";
      After = [ "pipewire.service" ];
    };
    Service = {
      ExecStart = "${pkgs.a2jmidid}/bin/a2jmidid -e";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
