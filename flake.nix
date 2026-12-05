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
    # pleamar: Rust shell toolkit, the Umbriel bar (home/dotfiles/pleamar). Built from source,
    # no cache, so it can follow our nixpkgs.
    pleamar = {
      url = "github:k4ditano/pleamar";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
