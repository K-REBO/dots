{ lib
, stdenv
, python3
, qt6
, ffmpeg
, makeDesktopItem
, copyDesktopItems
}:

let
  python = python3.withPackages (ps: [ ps.pyside6 ]);
in
stdenv.mkDerivation {
  pname = "mirror-cam";
  version = "0.1.0";

  src = ./mirror-cam.py;
  dontUnpack = true;

  nativeBuildInputs = [ qt6.wrapQtAppsHook copyDesktopItems ];
  buildInputs = [ qt6.qtbase qt6.qtwayland ];

  desktopItems = [
    (makeDesktopItem {
      name = "mirror-cam";
      desktopName = "Mirror Cam";
      comment = "鏡のように表示して録画するカメラ";
      exec = "mirror-cam";
      icon = "camera-web";
      categories = [ "AudioVideo" "Video" ];
    })
  ];

  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 $src $out/share/mirror-cam/mirror-cam.py
    makeWrapper ${python}/bin/python3 $out/bin/mirror-cam \
      --add-flags $out/share/mirror-cam/mirror-cam.py \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg ]} \
      "''${qtWrapperArgs[@]}"
    runHook postInstall
  '';

  meta.mainProgram = "mirror-cam";
}
