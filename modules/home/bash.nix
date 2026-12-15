{ config, pkgs, ... }:

{
  # nix-shell 等で使う bash。スクリプト実行専用のため対話設定は持たない
  # (PATH は language-tools.nix の home.sessionPath で設定している)
  programs.bash.enable = true;
}
