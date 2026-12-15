{ pkgs, ... }:

{
  # 通知デーモンは Quickshell (NotificationServer) に置き換えたため無効化。
  # org.freedesktop.Notifications の DBus 名は単一プロセスしか保持できない。
  services.swaync.enable = false;
  # notify-send (libnotify) はシステム側 (configuration.nix) で入れている
}
