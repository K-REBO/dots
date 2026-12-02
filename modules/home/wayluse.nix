{ pkgs, inputs, ... }:
let
  wayluse = inputs.wayluse.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  # セキュリティ注意: daemon が動いている間、同一ユーザーの任意プロセスが
  # wayluse CLI経由で画面キャプチャ・入力注入・AT-SPI操作を行える。
  # そのため常駐させず、必要なときだけ手動で `wayluse daemon` を起動すること。
  home.packages = [ wayluse ];
}
