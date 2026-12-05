{
  description = "adi's NixOS (lenovoLaptop: Legion Slim 5 16ARP9)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # ~/code/spotlight, my launcher (Rust + GTK4); pinned in flake.lock:
    # after committing there, `nix flake update spotlight` here, then rebuild
    spotlight = {
      url = "git+file:///home/adi/code/spotlight";
      flake = false;
    };
    # Pond's interface repo (Butterfly, BSD-3), for its artwork only: the boot splash and the
    # boot-menu style in modules/boot.nix. The full Pond desktop (pond-nix) is on the `pond`
    # branch; it was taken out on 2026-12-04 after it broke the network.
    pond-interface = {
      url = "github:bflycomputer/pond-interface";
      flake = false;
    };
    # ~/code/cosmic-applets-rune, my COSMIC panel applets (workspace dots); like spotlight:
    # commit there, then `nix flake update cosmic-applets-rune` here, then rebuild
    cosmic-applets-rune = {
      url = "git+file:///home/adi/code/cosmic-applets-rune";
      flake = false;
    };
  };

  outputs = { nixpkgs, home-manager, spotlight, pond-interface, cosmic-applets-rune, ... }: {
    nixosConfigurations.lenovoLaptop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { pond-src = pond-interface; rune-applets-src = cosmic-applets-rune; };
      modules = [
        ./hosts/lenovoLaptop/configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # files that already exist get renamed to *.hm-bak instead of failing the switch
          home-manager.backupFileExtension = "hm-bak";
          home-manager.extraSpecialArgs.spotlight-src = spotlight;
          home-manager.users.adi = import ./home/adi.nix;
        }
      ];
    };
  };
}
