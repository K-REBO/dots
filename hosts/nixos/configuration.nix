{ config, pkgs, inputs, lib, ... }:

let
  # UWSM template unit drop-ins to prevent nixos-rebuild switch from
  # restarting the running Wayland session. Provided as a package via
  # systemd.packages so that (a) the NixOS etc builder does not inject
  # a restricted PATH=... into the drop-in, and (b) the builder does not
  # fail when creating multiple @-named subdirs under the same parent.
  uwsmNoRestartDropins = pkgs.runCommand "uwsm-no-restart-dropins" {} ''
    mkdir -p $out/share/systemd/user/wayland-wm@.service.d
    printf '[Service]\nX-RestartIfChanged=false\n' \
      > $out/share/systemd/user/wayland-wm@.service.d/no-restart.conf
    mkdir -p $out/share/systemd/user/wayland-session-bindpid@.service.d
    printf '[Service]\nX-RestartIfChanged=false\n' \
      > $out/share/systemd/user/wayland-session-bindpid@.service.d/no-restart.conf
  '';
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/thinkpad-p16s.nix
    ../../modules/nixos/winapps.nix
    ../../modules/nixos/wifi-audio-mute.nix
    ../../modules/nixos/captive-portal-dns.nix
    ../../modules/nixos/hazkey.nix
    ../../modules/nixos/chuo.nix
  ];

  # ====================
  # Secrets (agenix)
  # ====================
  age.identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  age.secrets.wifi-jcom = {
    file = ../../secrets/wifi-password.age;
    path = "/etc/NetworkManager/system-connections/JCOM_RDGN.nmconnection";
    mode = "0600";
  };

  # Discord Bridge CLI 用環境変数 (~/.env として復号、zshの起動時にsourceされる)
  age.secrets.discord-bridge-env = {
    file = ../../secrets/discord-bridge.env.age;
    path = "/home/bido/.env";
    owner = "bido";
    mode = "0400";
  };


  # ====================
  # Boot
  # ====================
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # 起動・シャットダウン時に systemd ジョブの進行をツリー表示する
  # (NixOS 26.05 以降は systemd initrd がデフォルトなので initrd 段階から表示される)
  services.bootvine.enable = true;

  # linuxPackages_latest = 6.13 以降で rtw88_8821au がカーネル標準搭載
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # NixOS の kmod ラッパー経由でロードすることで
  # systemd modprobe@.service の PATH 問題を回避
  boot.kernelModules = [ "configfs" "fuse" "efi_pstore" ];

  # 内蔵 Wi-Fi (ath11k_pci) は wmi_pci エラーで接続不可のため無効化
  # TP-LINK T2U nano (RTL8821AU) は rtw88_8821au (mainline) が自動ロード
  boot.blacklistedKernelModules = [ "ath11k_pci" ];

  # aarch64クロスビルド用（Raspberry Pi等）
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  # ====================
  # Networking
  # ====================
  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
    # captive portal 検出（GNOMEがログイン画面を自動で開く）
    networkmanager.settings.connectivity = {
      uri = "http://nmcheck.gnome.org/check_network_status.txt";
      interval = 60;
    };

    firewall = {
      enable = true;
      # Tailscale用設定
      checkReversePath = "loose";
      trustedInterfaces = [ "tailscale0" ];
      # SSH用ポート（Moshの初期接続に必須）
      allowedTCPPorts = [ 22 ];
      # Mosh用ポート（UDP 60000-61000）
      allowedUDPPortRanges = [
        { from = 60000; to = 61000; }
      ];
    };
  };


  # ====================
  # Locale / Time
  # ====================
  time.timeZone = "Asia/Tokyo";

  i18n.defaultLocale = "ja_JP.UTF-8";

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      fcitx5-mozc
      fcitx5-gtk
    ];
  };
  environment.sessionVariables = {
    # GTK_IM_MODULE はWayland環境では設定しない（zwp_text_input_v3を使用するため）
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    SDL_IM_MODULE = "fcitx";
    # Wayland用設定
    NIXOS_OZONE_WL = "1";  # Electron/Chromiumアプリ用
  };


  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ja_JP.UTF-8";
    LC_IDENTIFICATION = "ja_JP.UTF-8";
    LC_MEASUREMENT = "ja_JP.UTF-8";
    LC_MONETARY = "ja_JP.UTF-8";
    LC_NAME = "ja_JP.UTF-8";
    LC_NUMERIC = "ja_JP.UTF-8";
    LC_PAPER = "ja_JP.UTF-8";
    LC_TELEPHONE = "ja_JP.UTF-8";
    LC_TIME = "ja_JP.UTF-8";
  };

  # ====================
  # X / Display Manager
  # ====================
  services.xserver = {
    enable = true;
    xkb.layout = "us";
  };

  # ログインマネージャ（ly）
  # 配色は config/quickshell/Theme.qml（デザインシステム）と統一し、
  # hyprlock（ロック画面, config/hypr/hyprlock.conf）とも揃えている。
  # 注: full_color未指定だとlyは旧8色モードで動作し、fg=7はCYANになる
  # （WHITEは8）ため、full_color=trueにしてTheme.qmlのbg/fgをtruecolorで指定する。
  services.displayManager.ly = {
    enable = true;
    settings = {
      clock = "%H:%M  %Y-%m-%d";
      full_color = true;
      fg = "0x00DDE3FF"; # Theme.fg
      bg = "0x0007070E"; # Theme.bg
      border_fg = "0x006870A0"; # Theme.fgSub
      error_fg = "0x01FF5577"; # Theme.red (bold)
      session_log = "/dev/null";
    };
  };

  # ly が hyprland-uwsm.desktop（index 2）を選択するように固定する。
  # セッション順: 0=shell, 1=hyprland.desktop, 2=hyprland-uwsm.desktop
  # graphical-session.target を正しく activate するために必要。
  # hyprlock の PAM 設定。無いと hyprlock は /etc/pam.d/su で代用して認証する
  security.pam.services.hyprlock = {};

  system.activationScripts.lyDefaultSession = ''
    if [ -f /etc/ly/save.txt ]; then
      ${pkgs.gnused}/bin/sed -i 's/^bido:.*/bido:2/' /etc/ly/save.txt
    fi
  '';

  # ====================
  # Audio (PipeWire)
  # ====================
  services.pulseaudio.enable = false;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # ====================
  # User
  # ====================
  users.users.bido = {
    isNormalUser = true;
    description = "bido nakamura";
    extraGroups = [ "networkmanager" "wheel" "input" "kvm" "audio"];
    shell = pkgs.zsh;
  };

  # ====================
  # Programs
  # ====================
  programs.zsh.enable = true;

  # キー入力表示 (入力デバイスを読むため setuid のラッパーで起動する)
  programs.wshowkeys.enable = true;
  programs.firefox.enable = true;

  # root (nixos-rebuild switch実行時) でもbidoのGitHub鍵でgit+ssh flake inputを
  # フェッチできるようにする。sudo実行時はrootのSSHエージェント/鍵が無いため、
  # bidoの鍵を絶対パスで直接参照させる。
  programs.ssh.extraConfig = ''
    # TP-LINK T2U nano (RTL8821AU) のWiFiドライバ/ルーターがTOS/DSCPマーク付き
    # パケットをドロップし、SSH接続がタイムアウトする問題への対処
    Host *
      IPQoS none

    Host github.com
      HostName github.com
      User git
      IdentityFile /home/bido/.ssh/github
  '';
  programs.ssh.knownHosts."github.com" = {
    hostNames = [ "github.com" ];
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
  };

  # Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
  };

  # AppImage サポート
  programs.appimage = {
    enable = true;
    binfmt = true;  # ./app.AppImage で直接実行可能にする
  };

  # nix-ld (動的リンクバイナリサポート)
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    openssl
    curl
    # VST3プラグイン用（MT-Power Drum Kit等）
    libx11
    libxcb
    libxcb-util
    libxcb-wm
    libxcb-image
    libxcb-cursor
    libxkbcommon
    glib
    cairo
    pango
    fontconfig
  ];


  # Hyprland - Wayland compositor
  programs.hyprland = {
    enable = true;
    withUWSM = true;  # 推奨: UWSMでSystemdと統合
    xwayland.enable = true;  # X11アプリ互換性
  };

  # UWSM セッションサービスの nixos-rebuild switch 時の誤再起動を防ぐ。
  # UWSMパッケージが更新されると /etc/systemd/user/wayland-wm@.service の
  # ExecStart（Nixストアパス）が変わり、switch-to-configuration が
  # 実行中のインスタンス wayland-wm@hyprland.desktop.service を
  # 再起動しようとしてHyprlandが強制終了しログアウトされる。
  # systemd.packages で提供することで PATH 注入を避け、etc builder の
  # @名サブディレクトリ作成バグも回避する（uwsmNoRestartDropins は let で定義）。
  systemd.packages = [ uwsmNoRestartDropins ];


  # XDG Desktop Portal (スクリーンシェア、ファイルピッカー等)
  # xdg-desktop-portal-hyprland は programs.hyprland が自動で加える。
  # 設定はここだけで行う (ユーザー側にも portals.conf があると、そちらだけが読まれる)
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-gnome  # Nautilusファイルチューザー
    ];
    config.common = {
      default = [ "hyprland" "gtk" ];
      "org.freedesktop.impl.portal.FileChooser" = [ "gnome" ];
      "org.freedesktop.impl.portal.Settings" = [ "gtk" ];
    };
  };


  # ====================
  # Packages
  # ====================
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    git
    htop
    psmisc  # killall, fuser, pstree等
    nautilus  # ファイルマネージャー（xdg-desktop-portal-gnomeのファイルチューザー用）

    # iOS デバイス (iPhone/iPad)
    libimobiledevice  # ideviceinfo / idevicepair / idevice_id 等
    ifuse             # iOS を FUSE でマウント (ifuse --documents <app-id>)
    # Hyprland関連パッケージはHome Managerで管理

    # QEMU/KVM
    qemu_kvm          # qemu-system-x86_64 -enable-kvm
    OVMFFull          # UEFI ファームウェア（Windows 11 必須）
    swtpm             # ソフトウェア TPM 2.0（Windows 11 必須）
    virtio-win        # VirtIO ドライバー ISO

    # WinApps 依存
    freerdp           # xfreerdp バイナリ（RDP クライアント）
    dialog            # WinApps セットアップ TUI
    libnotify         # notify-send（WinApps 通知）

    # Network tools
    mosh              # モバイルシェル（SSHの代替）
    usbutils          # lsusb



    # deploy-rs: NixOS デプロイツール
    inputs.deploy-rs.packages.x86_64-linux.default
  ];

  # ====================
  # Services
  # ====================
  # Tailscale VPN
  services.tailscale.enable = true;

  # SSH Server（Mosh用に必須）
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;  # パスワード認証を禁止
      PermitRootLogin = "no";         # rootログインは禁止
    };
  };

  # 自動サスペンド設定
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";              # 蓋を閉じたらサスペンド
    HandleLidSwitchExternalPower = "ignore";  # AC接続時は蓋を閉じてもサスペンドしない
    HandlePowerKey = "poweroff";              # 電源ボタンでシャットダウン
  };

  services.printing.enable = true;

  services.blueman.enable = true;

  # TLP設定は modules/nixos/thinkpad-p16s.nix で管理

  services.upower.enable = true;

  # GVFS (Nautilus等のファイルマネージャ用)
  services.gvfs.enable = true;

  # iPhone/iPad を USB デバイスとしてマウントする
  # udev ルール + usbmuxd デーモンを常駐させ、gvfs の AFC バックエンド経由で
  # Nautilus に自動マウントさせる（初回は端末側で「このコンピュータを信頼」が必要）
  services.usbmuxd.enable = true;

  # ====================
  # Hardware
  # ====================
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };

    # 新形式: hardware.graphics
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    cpu.amd.updateMicrocode = true;
    enableRedistributableFirmware = true;
  };

  # ====================
  # Fonts
  # ====================
  fonts = {
    enableDefaultPackages = true;

    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji  # Apple Color Emoji未収録の絵文字のフォールバック用
      apple-color-emoji
    ];
  };

  # ====================
  # Nix
  # ====================
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
      trusted-users = [ "root" "bido" ];
      cores = 6;
      max-jobs = 2;
      download-buffer-size = 524288000; # 500MB
      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
        "https://hyprland.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      ];
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  # ====================
  # Boot performance
  # ====================
  # NetworkManager-wait-online はネットワーク完全確立まで待機するため起動を遅延させる
  # tailscaled等は独自の再接続ロジックを持つため不要
  systemd.services.NetworkManager-wait-online.enable = false;

  # ====================
  # System
  # ====================

  # 時刻同期（サスペンド復帰後の時刻ずれを修正）
  # timesyncd はステップ補正が弱いため chrony に変更
  services.timesyncd.enable = false;
  services.chrony = {
    enable = true;
    servers = [ "ntp.nict.jp" "0.jp.pool.ntp.org" "1.jp.pool.ntp.org" ];
    extraConfig = ''
      # 初回3回まで 1 秒超のズレはスラブではなくステップ補正（逆行防止）
      makestep 1.0 3
    '';
    # rtcsync は nixos-unstable の chrony モジュールが自動設定するため不要
  };

  # ====================
  # xremap用 udev設定
  # ====================                                                        
  services.udev.extraRules = ''                                                 
    KERNEL=="uinput", GROUP="input", MODE="0660", OPTIONS+="static_node=uinput" 
    KERNEL=="event*", SUBSYSTEM=="input", GROUP="input", MODE="0660"            
  ''; 


  system.stateVersion = "25.11";
}
