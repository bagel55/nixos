# GNOME/Nitronic: font dconf settings (the fonts themselves are installed in system.nix)
# Blur, tiling, the tray and "top bar only in the overview" are built into Nitronic (no extensions);
# Nitronic's own settings are set in desktopEnvironments/nitronic.nix.
{ pkgs, ... }:
{
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      font-name = "TeX Gyre Heros 12";
      document-font-name = "TeX Gyre Heros 12";
      monospace-font-name = "RobotoMono Nerd Font Mono 12";
    };

    "org/gnome/desktop/wm/preferences" = {
      titlebar-font = "TeX Gyre Heros Bold 12";
    };
  };
}
