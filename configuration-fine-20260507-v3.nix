
# ═══════════════════════════════════════════════════════════════
# NixOS Configuration — Plug-n-Play
# Comment/uncomment SECTIONS below to enable/disable
# ═══════════════════════════════════════════════════════════════
#
# Run once: sudo nix-channel --add ... home-manager tar.gz
# Apply:   sudo nixos-rebuild switch

{ config, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix <home-manager/nixos> ];


  hardware.graphics = {
    enable = true;
    # Enable 32-bit support (useful for Steam or older apps)
    enable32Bit = true;
  };

  # SECTION 0: NIX
  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
    settings.auto-optimise-store = true;
    gc = { automatic = true; dates = "weekly"; options = "--delete-older-than 7d"; };
  };

  # SECTION 1: BOOT
  boot.loader = { systemd-boot.enable = true; efi.canTouchEfiVariables = true; };

services.xserver.displayManager.gdm.enable = true;
services.xserver.desktopManager.gnome.enable = true; # Needed for GDM

  # SECTION 2: DESKTOP (KDE Plasma 6 - default)
  # services.desktopManager.plasma6.enable = true;
  # services.displayManager.sddm.enable = true;
  # services.displayManager.sddm.wayland.enable = true;

  # cosmic
  # services.displayManager.cosmic-greeter.enable = true;
  # services.desktopManager.cosmic.enable = true;

  # GNOME:
  # services.xserver.enable = true;
  # services.xserver.displayManager.gdm.enable = true;
  # services.xserver.desktopManager.gnome.enable = true;

  # XFCE:
  # services.xserver.enable = true;
  # services.xserver.displayManager.lightdm.enable = true;
  # services.xserver.desktopManager.xfce.enable = true;


# services.xserver.enable = true;
# services.xserver.displayManager.lightdm.enable = true;
# services.xserver.windowManager.fluxbox.enable = true;

  # services.xserver = {
  #   enable = true;
  #   windowManager.openbox.enable = true;
  #   displayManager.defaultSession = "none+openbox";
  #   displayManager.lightdm.enable = true;
  # };

# services.xserver.displayManager.sessionCommands = ''
#   ${pkgs.quickshell}/bin/quickshell &
# '';

  # services.xserver = {
  #   enable = true;
  #   desktopManager.cinnamon.enable = true;
  #   displayManager.lightdm.enable = true;
  # };

  # services.xserver.enable = true;
  # services.xserver.desktopManager.mate.enable = true;
  # services.xserver.displayManager.lightdm.enable = true;


  # ICE-WM
  # services.xserver = {
  #   enable = true;
  #   windowManager.icewm.enable = true;
  # };


   services.xserver.displayManager.sessionCommands = ''
    ${pkgs.networkmanagerapplet}/bin/nm-applet &
    ${pkgs.waybar}/bin/waybar &
  '';


  xdg.portal = { enable = true; extraPortals = [ pkgs.xdg-desktop-portal-gtk ]; };
  programs.dconf.enable = true;
  programs.dconf.profiles.user.databases = [{
    settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        cursor-theme = "Adwaita";
        locate-pointer = true;
      };
    };
  }];
  services.gnome.gnome-keyring.enable = true;

  programs.niri.enable = true;


  # SECTION 3: NETWORK
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  networking.firewall = { allowedTCPPorts = [ 57621 ]; allowedUDPPorts = [ 5353 ]; };

  # SECTION 4: LOCALE
  time.timeZone = "Asia/Jakarta";
  i18n.defaultLocale = "en_US.UTF-8";

  # SECTION 5: AUDIO
  security.rtkit.enable = true;
  services.pipewire.enable = true;
  
  # services.pipewire = {
  #   enable = true; alsa.enable = true; alsa.support32Bit = true; pulse.enable = true; jack.enable = true;
  #   extraConfig.pipewire."92-low-latency" = {
  #     "context.properties" = {
  #       "default.clock.rate" = 48000;
  #       "default.clock.quantum" = 512;
  #       "default.clock.min-quantum" = 32;
  #       "default.clock.max-quantum" = 1024;
  #     };
  #   };
  #   wireplumber.extraConfig = {
  #     "10-bluez" = {
  #       "monitor.bluez.properties" = {
  #         "bluez5.enable-sbc-xq" = true;
  #         "bluez5.enable-msbc" = true;
  #         "bluez5.enable-hw-volume" = true;
  #       };
  #     };
  #   };
  # };

  services.pulseaudio.enable = false;

  # SECTION 6: PRINTING & APPIMAGE
  services.printing.enable = true;
  programs.appimage.enable = true;

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [

   xorg.libICE
   xorg.libSM
   stdenv.cc.cc.lib
   webkitgtk_4_1

    glfw
    libGL
    xorg.libX11
    dbus
    cups

    stdenv.cc.cc
    zlib
    fuse
    glib
    openssl
    curl

    nspr
    nss
    atk

    webkitgtk_4_1
    webkitgtk_6_0
    gtk3

    glfw
    libGL

    # GUI / Graphics
    xorg.libX11
    xorg.libXcursor
    xorg.libXinerama
    xorg.libXrandr
    xorg.libXrender
    xorg.libXfixes
    xorg.libXi
    libxkbcommon
    fontconfig
    freetype

    # Multimedia / Frameworks
    cairo
    pango
    gdk-pixbuf
    alsa-lib
    libdrm
    mesa

    wayland
    libxkbcommon

  ];

  # SECTION 7: USER
  users.users.naranyala = { isNormalUser = true; description = "naranyala"; extraGroups = [ "networkmanager" "wheel" "docker" ]; };

  # SECTION 8: SYSTEM PACKAGES
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = let
    jan-ai = pkgs.appimageTools.wrapType2 {
      pname = "jan"; version = "0.7.9";
      src = pkgs.fetchurl {
        url = "https://github.com/janhq/jan/releases/download/v0.7.9/Jan_0.7.9_amd64.AppImage";
        sha256 = "48c7238a0e89fc70a92ed853f1d1c2eb2103eaeb87c9a4c6ff12e75089591cff";
      };
      extraPkgs = pkgs: with pkgs; [ libsecret libglvnd vulkan-loader ];
    };
    helium = pkgs.appimageTools.wrapType2 {
      pname = "helium"; version = "0.11.6.1";
      src = pkgs.fetchurl {
        url = "https://github.com/imputnet/helium-linux/releases/download/0.11.6.1/helium-0.11.6.1-x86_64.AppImage";
        sha256 = "36fb1255e2abf36304f283eea54f0eca1f486d87abc40589e6f463be3e16c8ba";
      };
      extraPkgs = pkgs: with pkgs; [ nss nspr dbus libdrm xorg.libXdamage xorg.libX11 alsa-lib ];
    };
    zen = import (builtins.fetchTarball {
      url = "https://github.com/youwen5/zen-browser-flake/archive/master.tar.gz";
    }) { inherit pkgs; };


    # quickshell = {
    #   url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

  in with pkgs; [

  ironbar
  waybar

  foot         # Terminal untuk Wayland
  fuzzel       # App launcher (mirip dmenu/rofi)
  grim         # Screenshot untuk Wayland
  mako         # Notifikasi
  # quickshell

 openbox
  obconf      # Konfigurasi grafis Openbox
  lxappearance # Mengatur tema GTK dan ikon
  tint2       # Panel/Taskbar
  nitrogen    # Pengatur wallpaper
  rofi        # Application launcher
  picom       # Compositor untuk efek transparansi/shadow
    
  # quickshell
  qt6.qtwayland

    glfw
    libGL
    xorg.libX11
    dbus
    cups

    glib appimage-run gtk3 cairo gdk-pixbuf dbus openssl_3 librsvg

    dotnet-sdk_9
    upx # compression

    nspr
    nss
    gtk3
    gtk4

    # Browsers
    zen.default
    floorp
    chromium

    # AI Apps
    jan-ai
    helium

    # Audio
    spotify
    easyeffects
    # lsp-plugins
    rnnoise-plugin
    pavucontrol

    # Creative
    onlyoffice-desktopeditors
    inkscape
    drawio
    blender
    freecad
    qgis

    flameshot

    # Virtualization
    docker
    gcc
    # clang
    # webkit2gtk
    # webkitgtk

    # webkitgtk_4_1
    # webkitgtk_6_0
    # gtk3

    libsoup
    openssl
  atk
  at-spi2-atk
  cups
  libdrm
  libxkbcommon
  mesa
  nspr
  nss
  pango



    # System Utils
    pkg-config
    ntfs3g
    steam-run-free
    adwaita-icon-theme
    copyDesktopItems
    wrapGAppsHook4

    # DE Apps
    kdePackages.kdenlive
    evince

    # Extra (uncomment to add)
    # vscode
    # postman
    # slack
    # discord
    # virt-manager
  ];

  # SECTION 9: ALIASES & VARS (your custom)
  environment.shellAliases = {
    # NixOS helpers
    nix-switch = "sudo nixos-rebuild switch";
    nix-clean = "sudo nix-collect-garbage -d";
    nix-config = "nano /etc/nixos/configuration.nix";

    # Windows-like
    dir = "ls -lh";
    cls = "clear";
    explorer = "nautilus .";

    # NixOS config editing
    edit-nixos-ssd = "sudo nvim /etc/nixos/configuration.nix";
    edit-nixos-ext = "sudo nvim /media/naranyala/ext_root/etc/nixos/configuration.nix";

    reload-plasma = "plasmashell --replace &";

    # Project navigation (requires external drives)
    goto-project-remote = "cd /media/naranyala/Data/projects-remote";
    goto-project-agentic = "cd /media/naranyala/Data/projects-agentic";
    goto-project-pi = "cd /media/naranyala/Data/projects-pi-ext";
    mergepdf-cwd = "bun /media/naranyala/Data/diskd-scripts/javascript/merge-all-pdf-in-current-dir.js";
    goto-diskd-bin = "cd /media/naranyala/Data/diskd-binaries";
    battery-health = "upower -i /org/freedesktop/UPower/devices/battery_BAT0";
    show-pi = "bat ~/.pi/agent/settings.json";
    goto-config-opencode = "cd ~/.config/opencode";
    goto-config-pi = "cd ~/.pi/agent";
    goto-ai-runner = "cd /media/naranyala/Data/diskd-binaries/llm-stack";
    goto-ai-models = "cd /home/naranyala/.lmstudio/models/lmstudio-community";
    goto-blendervid-01 = "/media/naranyala/Data/BIGDATA-vid-collection-all/";
    goto-blendervid-02 = "/media/naranyala/Data/BIGDATA-blender-pending2watch/";

    # Development
    gitlog = "git log --oneline --graph --decorate";
  };

  environment.sessionVariables = {
    PATH = [
      "$HOME/.npm-packages/bin"
      "$HOME/.local/bin"
      "$HOME/bin"
      "$HOME/.bun/bin"
      "/media/naranyala/Data/diskd-binaries"
      "/media/naranyala/Data/diskd-binaries/v_linux"
      "/media/naranyala/Data/diskd-binaries/zig-linux"
      "/media/naranyala/Data/diskd-binaries/odin-linux"
      "/media/naranyala/Data/diskd-binaries/c3-linux"
      "$HOME/.dotnet/tools"
      "$HOME/.cargo/bin"
      "$HOME/go/bin"
    ];

 # shellHook = ''
 #    # This allows the app to find the native libraries at runtime
 #    export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath (with pkgs; [ 
 #      glfw 
 #      libGL 
 #      xorg.libX11 
 #      xorg.libXcursor 
 #      xorg.libXrandr 
 #      xorg.libXinerama 
 #      xorg.libXi 
 #    ])}:$LD_LIBRARY_PATH"
 #  '';

  };


  environment.variables = {
    NIXOS_OZONE_WL = "1";
    NIXPKGS_ALLOW_UNFREE = "1";
    GIT_ASKPASS = "";
    PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig:${pkgs.zlib.dev}/lib/pkgconfig";
    C_INCLUDE_PATH = "$HOME/.local/include";
    LIBRARY_PATH = "$HOME/.local/lib";
    DOTNET_ROOT = "${pkgs.dotnet-sdk_9}";
    JAVA_HOME = "${pkgs.jdk17}/lib/openjdk";
    EDITOR = "nano";
    BROWSER = "firefox";
    NPM_CONFIG_PREFIX = "$HOME/.npm-packages";
    MOZ_ENABLE_WAYLAND = 1;

    DISPLAY=":0";

    XDG_SESSION_TYPE="wayland";
    GLFW_PLATFORM="wayland";
    GLFW_USE_WAYLAND="ON";

    # XDG_SESSION_TYPE="x11";
    # GLFW_PLATFORM="x11";
    # XDG_SESSION_TYPE="x11";

    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    LIBGL_ALWAYS_SOFTWARE=1;
    GDK_BACKEND="wayland";
    SDL_VIDEODRIVER="wayland";
    # LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath [ pkgs.libGL ]}:$LD_LIBRARY_PATH";
    # LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath (with pkgs; [ dbus glib nss nspr atk at-spi2-atk libdrm mesa gtk3 gtk4 ])}";
    LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath (with pkgs; [ 
        fontconfig freetype
	glfw wayland
        cups dbus glib libGL 
	xorg.libX11 xorg.libXcursor 
	xorg.libXrandr xorg.libXinerama xorg.libXi 
	xorg.libXcomposite xorg.libXdamage
	xorg.libXext xorg.libXfixes xorg.libXi
	xorg.libXrandr xorg.libXrender xorg.libXtst
	xorg.libICE xorg.libSM
	gtk3 gtk4
	stdenv.cc.cc.lib
	webkitgtk_4_1
     ])}:$LD_LIBRARY_PATH";

    # end constant list
  };



  environment.localBinInPath = true;
  environment.homeBinInPath = true;

  # SECTION 10: DATABASE — UNCOMMENT TO ENABLE
  # services.postgresql = { enable = true; package = pkgs.postgresql_17; ensureDatabases = [ "mydatabase" ]; };

  # SECTION 11: PROGRAMS — UNCOMMENT To ENABLE
  programs.firefox.enable = true;
  programs.starship.enable = true;
  # programs.zsh.enable = true;
  # services.flatpak.enable = true;

  # SECTION 12: HOME MANAGER
  home-manager = {
    useGlobalPkgs = true; useUserPackages = true;
    users.naranyala = { pkgs, config, ... }: {

      # Shell Hook & Environment
      programs.bash = {
        enable = true;
        initExtra = ''
          # Put your shellHook commands here
          # Example: echo "Welcome back, naranyala!"
        '';
      };

      home.sessionVariables = {
        LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath [ pkgs.wayland pkgs.libxkbcommon ]}:$LD_LIBRARY_PATH";
      };

      home.stateVersion = "25.05";
      home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" "${config.home.homeDirectory}/.bun/bin" ];
      home.shellAliases = {
        nx-switch = "sudo nixos-rebuild switch";
        nx-edit = "sudo nvim /etc/nixos/configuration.nix";
        nx-gc = "sudo nix-collect-garbage -d";
        nx-clean = "sudo nix-collect-garbage -d && sudo nix-store --optimize";
        update = "sudo nixos-rebuild switch --upgrade";
        gs = "git status -sb";
        gp = "git push";
        ll = "ls -la";
      };

      programs.neovim = { enable = true; defaultEditor = true; viAlias = true; vimAlias = true; };
      programs.firefox.enable = true;

      home.packages = with pkgs; [
        # quickshell

        glfw
        libGL
	xorg.libX11
        dbus
        cups

        zenity
        kdePackages.kdialog
        kdePackages.kdenlive

        ffmpeg-full
        mediainfo

        bun
        python314
        uv
        ruff
	ghostty

        man-db
        valgrind
        cppcheck
        llvm
        # zig
        cmake

        sqlite
        duckdb
        postgresql_17

        delta
        bat
        fd
        fzf
        ripgrep
        btop
        fastfetch
        starship
        xclip
        md2pdf
        vlc
        wget
        git
        unzip
        tree
        ncdu
        jq
        tldr
	baobab

       pcmanfm       # File Manager
       nitrogen      # Wallpaper
       lxappearance  # Theme selector
       pavucontrol   # Audio control
       networkmanagerapplet # Wi-Fi tray icon

        kdePackages.konsole
        kdePackages.kate

        nodejs_24
        rustup

        # ollama
        # vscode
      ];

 # xdg.configFile."quickshell/shell.qml".text = ''
 #    import Quickshell
 #    import QtQuick
 #
 #    PanelWindow {
 #        anchors.top: true
 #        anchors.left: true
 #        anchors.right: true
 #        height: 32
 #        color: "#282c34"
 #
 #        Text {
 #            anchors.centerIn: parent
 #            text: "Quickshell NixOS Panel"
 #            color: "white"
 #        }
 #    }
 #  '';

    };
  };


  # SECTION 13: HARDWARE & AI
  hardware.opengl.enable = true;
  services.ollama.enable = true;

  # SECTION 14: STATE
  system.stateVersion = "25.05";
}

# let
#   # Import the unstable channel
#   unstable = import <nixos-unstable> { config = { allowUnfree = true; }; };
# in
# {
#   environment.systemPackages = with pkgs; [
#     unstable.zig
#     unstable.neovim
#   ];
# }

