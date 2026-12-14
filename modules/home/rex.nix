{ inputs, ... }:

{
  # Rex (Superlogical のターミナルマルチプレクサ)
  # Linux版は CLI とサーバーのみ (GUIクライアントは未リリース)
  # 更新: nix flake update rex のあと systemctl --user restart rex
  imports = [ inputs.rex.homeManagerModules.default ];

  # rex コマンド + systemd user service (programs.rex も有効になる)
  services.rex.enable = true;
}
