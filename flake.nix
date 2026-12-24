{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable-small";

    # master is 26.11 until home-manager cuts release-26.11; switch to that once it exists
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # declarative Flatpak apps (modules/flatpak.nix)
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # the Nitronic desktop (modules/desktopEnvironments/nitronic.nix)
    nitronic.url = "github:bagel55/nitronic";
    nitronic.inputs.nixpkgs.follows = "nixpkgs";

    # Claude Desktop, from Anthropic's official .deb (enabled in modules/env.nix)
    claude-desktop.url = "github:danielbodart/claude-desktop";
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, nix-flatpak, nitronic, claude-desktop, ... }:
    let
      system = "x86_64-linux";
      unstable = import nixpkgs-unstable { inherit system; config.allowUnfree = true; };

      # One machine = one folder under ./modules/hosts/<name>
      mkHost = host: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit unstable; };

        modules = [
          ./configuration.nix
          ./modules/hosts/${host}/hardware-configuration.nix
          ./modules/hosts/${host}/driver-configuration.nix

          nix-flatpak.nixosModules.nix-flatpak
          nitronic.nixosModules.default
          claude-desktop.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.bagel = import ./modules/home.nix;
          }
        ];
      };
    in {
      nixosConfigurations = {
        bagel-desktop-nixos = mkHost "desktop";
        bagel-laptop-nixos = mkHost "laptop";
      };
    };
}
