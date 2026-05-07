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

  # SECTION 2: DESKTOP (KDE Plasma 6 - default)
  # services.desktopManager.plasma6.enable = true;
  # services.displayManager.sddm.enable = true;
  # services.displayManager.sddm.wayland.enable = true;

  # cosmic
  # services.desktopManager.cosmic.enable = true;
  # services.displayManager.cosmic-greeter.enable = true;

  # GNOME:
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # XFCE:
  # services.xserver.enable = true;
  # services.xserver.displayManager.lightdm.enable = true;
  # services.xserver.desktopManager.xfce.enable = true;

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

  # SECTION 3: NETWORK
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  networking.firewall = { allowedTCPPorts = [ 57621 ]; allowedUDPPorts = [ 5353 ]; };

  # SECTION 4: LOCALE
  time.timeZone = "Asia/Jakarta";
  i18n.defaultLocale = "en_US.UTF-8";

  # SECTION 5: AUDIO
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true; alsa.enable = true; alsa.support32Bit = true; pulse.enable = true; jack.enable = true;
    extraConfig.pipewire."92-low-latency" = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.quantum" = 512;
        "default.clock.min-quantum" = 32;
        "default.clock.max-quantum" = 1024;
      };
    };
    wireplumber.extraConfig = {
      "10-bluez" = {
        "monitor.bluez.properties" = {
          "bluez5.enable-sbc-xq" = true;
          "bluez5.enable-msbc" = true;
          "bluez5.enable-hw-volume" = true;
        };
      };
    };
  };
  services.pulseaudio.enable = false;

  # SECTION 6: PRINTING & APPIMAGE
  services.printing.enable = true;
  programs.appimage.enable = true;

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc
    zlib
    fuse
    glib
    openssl
    curl
    nspr
    # dbus
 
    webkitgtk_4_1
    webkitgtk_6_0
    gtk3  
    gtk4
    # gtk4-icon-browser
    # gtk4-widget-factory-wrapped

    # GUI / Graphics
    xorg.libX11
    xorg.libXcursor
    xorg.libXrender
    xorg.libXrandr                                                                                                                                                    
    xorg.libXfixes
    xorg.libXi
    libGL
    libxkbcommon
    fontconfig
    freetype
    # glfw   

 
    # Multimedia / Frameworks
    atk
    cairo
    pango
    gdk-pixbuf
    alsa-lib
    nss
    libdrm
    mesa

    wayland
    libxkbcommon                                                                                                                                                           xwayland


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
  in with pkgs; [
    glib appimage-run gtk3 cairo gdk-pixbuf dbus openssl_3 librsvg

    dotnet-sdk_9
    # dotnetPackages.Nuget

    upx # compression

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
  xorg.libX11
  xorg.libXcomposite
  xorg.libXdamage
  xorg.libXext
  xorg.libXfixes
  xorg.libXi
  xorg.libXrandr
  xorg.libXrender
  xorg.libXtst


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
    complete-rebuild = "sudo nixos-rebuild boot --log-format bar-with-logs --upgrade --verbose";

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

  environment.variables = {
    EDITOR = "nano";
    BROWSER = "firefox";
    NPM_CONFIG_PREFIX = "$HOME/.npm-packages";
    MOZ_ENABLE_WAYLAND = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    # XDG_SESSION_TYPE="wayland";
    # WAYLAND_DISPLAY="wayland-0";
    # GLFW_PLATFORM="wayland";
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

    NIXOS_OZONE_WL = "1";
    NIXPKGS_ALLOW_UNFREE = "1";
    GIT_ASKPASS = ""; 
    PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig:${pkgs.zlib.dev}/lib/pkgconfig";
    C_INCLUDE_PATH = "$HOME/.local/include";
    LIBRARY_PATH = "$HOME/.local/lib";
    DOTNET_ROOT = "${pkgs.dotnet-sdk_9}";
    JAVA_HOME = "${pkgs.jdk17}/lib/openjdk";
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

      # pkgs.mkShell = {
      #  buildInputs = with pkgs; [
      #   wayland
      #   libxkbcommon
      #   # Add glfw-wayland if using GLFW
      #  ];
      #
      #  shellHook = ''
      #   export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath [ pkgs.wayland pkgs.libxkbcommon ]}:$LD_LIBRARY_PATH
      #   '';
      # };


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

      # home.shellHook = ''
      #   export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath libraries}:$LD_LIBRARY_PATH
      # '';

      programs.neovim = { enable = true; defaultEditor = true; viAlias = true; vimAlias = true; };
      programs.firefox.enable = true;

      home.packages = with pkgs; [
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

        nodejs_24
        rustup

        # ollama
        # vscode
      ];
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

