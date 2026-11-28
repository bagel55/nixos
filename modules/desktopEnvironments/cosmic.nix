{ config, pkgs, ... }:{
# enable cosmic
  services.desktopManager.cosmic.enable = true;
  services.displayManager.cosmic-greeter.enable = true;

# no default apps: everything wanted is listed below (like core-apps = false on GNOME)
# cosmic-files is a core package and can't be excluded
  environment.cosmic.excludePackages = with pkgs; [
    cosmic-edit
    cosmic-monitor
    cosmic-player
    cosmic-reader
    cosmic-screenshot
    cosmic-store
    cosmic-term
    cosmic-viewer
    orca
  ];

# packages
  environment.systemPackages = with pkgs; [
  # Cosmic Suite
    cosmic-edit # text editor
    cosmic-viewer # images
    cosmic-player # videos
    cosmic-screenshot
    cosmic-ext-calculator
    cosmic-ext-tweaks

  # Utilities
    qdirstat # disk analyser
  ];
}
