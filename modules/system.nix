{ config, pkgs, ... }:{
# boot
	boot.loader = {
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
    };
  };
  boot.loader.efi.canTouchEfiVariables = true;

# Garbage
  nix.gc = { automatic = true; dates = "weekly"; options = "--delete-older-than 14d"; };
  boot.loader.grub.configurationLimit = 10;

# Kernel
  boot.kernelPackages = pkgs.linuxPackages;
  boot.kernelModules = [ "ntsync" ]; # NT sync for Proton/Wine (MangoHud WSYNC shows NTsync)

# Compressed swap in RAM: under memory pressure, compress instead of freezing/killing apps
  zramSwap.enable = true;

# Run prebuilt Linux binaries (VS Code extensions, Unity/.NET tooling, downloads)
  programs.nix-ld.enable = true;
  # Added to nix-ld's base set: what native games (Unity player builds) load by name at startup.
  # libGL and vulkan-loader find the GPU drivers in /run/opengl-driver themselves.
  programs.nix-ld.libraries = with pkgs; [
    libGL vulkan-loader                               # OpenGL, Vulkan
    libx11 libxext libxcursor libxi libxinerama       # X11 window, cursor, input
    libxrandr libxscrnsaver libxxf86vm libxrender libxfixes
    libxkbcommon wayland libdecor                     # Wayland window, keyboard
    alsa-lib libpulseaudio                            # audio
    dbus fontconfig freetype harfbuzz icu libxcb
  ];

# SSD trim
	services.fstrim.enable = true;

# nixos configuration
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true; # hard-link identical files in /nix/store
  nix.daemonCPUSchedPolicy = "idle"; # builds yield to the desktop, big compiles can't freeze it
  nix.daemonIOSchedClass = "idle";
  nix.settings.use-xdg-base-directories = true; # no ~/.nix-profile, ~/.nix-defexpr
  programs.bash.interactiveShellInit = ''
    HISTFILE="''${XDG_STATE_HOME:-$HOME/.local/state}/bash/history"
  '';
  hardware.enableAllFirmware = true;

# Appimages
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

# SSH
services.openssh.enable = true;

# dconf
  programs.dconf.enable = true;

# fonts
  fonts.packages = with pkgs; [
    gyre-fonts                # "TeX Gyre Heros" = free Helvetica clone (UI / documents)
    nerd-fonts.roboto-mono    # "RobotoMono Nerd Font Mono" = Helvetica-style mono (terminal / code, prompt icons)
  ];

  # Default fonts for every app that asks fontconfig (browsers, Electron apps, ...)
  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "TeX Gyre Heros" ];
    serif = [ "TeX Gyre Heros" ];
    monospace = [ "RobotoMono Nerd Font Mono" ];
  };

# internationalisation properties
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

# networking
  networking.networkmanager.enable = true;
  networking.hosts = {
  "0.0.0.0" = [
      "paradise-s1.battleye.com"
      "test-s1.battleye.com"
      "paradiseenhanced-s1.battleye.com"
    ];
  };

# time zone
  time.timeZone = "America/Los_Angeles";

# Bluetooth
  hardware.bluetooth.enable = true;

# Logiperifs
  services.ratbagd.enable = true;

# sound
  services.pulseaudio.enable = false;
 	security.rtkit.enable = true;
 	services.pipewire = {
    enable = true;
	  alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true; 
	};

# Podman
  virtualisation.podman.enable = true;

# auto login
  services.displayManager.autoLogin = {
    enable = true;
    user = "bagel";
  };
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;
}