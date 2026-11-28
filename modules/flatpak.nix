{ config, pkgs, ... }:{
# Flatpak, only for apps nixpkgs doesn't have. Declarative via nix-flatpak:
# listed apps get installed, unlisted ones get removed, everything updates daily.
  services.flatpak = {
    enable = true;
    uninstallUnmanaged = true;
    update.auto = { enable = true; onCalendar = "daily"; };

    packages = [
      "com.brave.Browser"        # dropped from nixpkgs 2026-11
      "com.overwolf.curseforge"
    ];
  };
}
