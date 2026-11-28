{ config, pkgs, ... }:{
# enable nitronic (github:bagel55/nitronic)
  services.xserver.enable = true;
  services.desktopManager.nitronic.enable = true;
  services.xserver.excludePackages = [ pkgs.xterm ];

# packages (same as gnome.nix until Nitronic has its own apps)
  environment.systemPackages = with pkgs; [
  # Gnome apps
    gnome-shell-extensions
    gnome-tweaks
    gnome-themes-extra
    gnome-disk-utility
    snapshot
    alacarte

  # Gnome Suite
    baobab # disk analyser
    gnome-calculator
    nautilus # file explorer
    gnome-text-editor
    eog # images
    totem # videos
  ];
}
