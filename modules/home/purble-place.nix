{ pkgs, config, ... }:

let
  # ゲーム本体(Windows 7版 6.1.7600.16385 / archive.org 由来)は著作物のため
  # Nixストアには入れず ~/games/purble-place/game に手動配置している。
  # wineprefix も同ディレクトリ配下に専用のものを置く。
  baseDir = "${config.home.homeDirectory}/games/purble-place";

  # wineWow64Packages.full を使う。音声(WMA)の winegstreamer 周りは
  # prefix 作成時のwineと異なる版だと unimplemented function で落ちるため、
  # 落ちたら prefix ディレクトリを消して作り直すこと。
  wine = pkgs.wineWow64Packages.full;

  purble-place = pkgs.writeShellScriptBin "purble-place" ''
    export WINEPREFIX="${baseDir}/prefix"
    export WINEDEBUG=-all
    export WINEARCH=win64
    export PATH="${wine}/bin:$PATH"
    cd "${baseDir}/game" || { echo "ゲーム本体が ${baseDir}/game にありません" >&2; exit 1; }
    exec wine PurblePlace.exe "$@"
  '';
in
{
  home.packages = [ purble-place ];

  xdg.desktopEntries.purble-place = {
    name = "Purble Place";
    exec = "${purble-place}/bin/purble-place";
    icon = "${baseDir}/game/PurblePlaceMCE.png";
    categories = [ "Game" ];
  };
}
