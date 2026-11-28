{ config, pkgs, ... }:{
# Nitronic (github:bagel55/nitronic): the GNOME desktop components built from
# the Nitronic repo instead of nixpkgs' copies.
  services.desktopManager.nitronic.enable = true;

# Nitronic is still GNOME underneath, so it keeps GNOME's app selection and
# settings for now. Drop this once Nitronic has its own.
  imports = [ ./gnome.nix ];
}
