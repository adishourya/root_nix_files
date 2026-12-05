{
  description = "adi's NixOS (lenovoLaptop: Legion Slim 5 16ARP9)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # My own repos, pinned in flake.lock: commit there, then `nix flake update <name>` here,
    # then rebuild.
    # ~/code/spotlight: the launcher (Rust + GTK4); home/spotlight.nix
    spotlight = {
      url = "git+file:///home/adi/code/spotlight";
      flake = false;
    };
    # ~/code/cosmic-applets-rune: COSMIC panel applets (workspace dots); modules/desktop.nix
    cosmic-applets-rune = {
      url = "git+file:///home/adi/code/cosmic-applets-rune";
      flake = false;
    };
    # Umbriel compositor: modules/umbriel.nix. No nixpkgs.follows, so its cachix binaries match.
    umbriel.url = "github:noctalia-dev/umbriel";
    # our SVG title-bar button patch for it (~/code/umbriel-svg-buttons, on GitHub): its NixOS
    # module is Umbriel's with the patched package; it applies to the umbriel pinned here.
    umbriel-svg-buttons = {
      url = "github:adishourya/umbriel-svg-buttons";
      inputs.umbriel.follows = "umbriel";
    };
    # Hyprland's shell: cykler-caelestia (Caelestia fork, quickshell); modules/hyprland.nix.
    # Its own nixpkgs and quickshell, as its flake pins them.
    caelestia.url = "github:cykler01/cykler-caelestia";
  };

  # Every module (NixOS and home-manager) gets the inputs as `inputs`.
  outputs = inputs@{ nixpkgs, home-manager, ... }: {
    nixosConfigurations.lenovoLaptop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/lenovoLaptop/configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # files that already exist get renamed to *.hm-bak instead of failing the switch
          home-manager.backupFileExtension = "hm-bak";
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.adi = import ./home;
        }
      ];
    };
  };
}
