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
    # Pond's desktop (Butterfly's Quickshell shell on niri) packaged for NixOS; set up in
    # modules/pond.nix. Its shell builds with our nixpkgs; its vicinae fork brings its own.
    pond = {
      url = "github:yanpla/pond-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, spotlight, pond, ... }: {
    nixosConfigurations.lenovoLaptop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./hosts/lenovoLaptop/configuration.nix
        pond.nixosModules.default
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
