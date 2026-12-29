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
    # bongobar (github.com/adishourya/bongobar, worked on in ~/code/bongobar): Hyprland's bar,
    # notifications, bongo cats and the roaming cat (Rust, drawn on the CPU); home/bongobar.nix.
    # Replaced the Caelestia shell 2026-12-09. Push bongobar first, then `nix flake update bongobar`.
    bongobar = {
      url = "github:adishourya/bongobar";
      flake = false;
    };
    # claude-launch (github.com/adishourya/claude-launch, private, worked on in
    # ~/code/claude-launch): the home screen `claude` opens (accounts, usage, conversations;
    # Rust + ratatui); home/claude-launch.nix. git+https, not github:, because the repo is private:
    # git fetches it with the gh login (`rebuild` evaluates as adi, not root).
    claude-launch = {
      url = "git+https://github.com/adishourya/claude-launch?ref=master";
      flake = false;
    };
    # trex, my terminal (private; GPUI, libghostty-vt and Rex); home/trex.nix
    trex = {
      url = "git+file:///home/adi/code/trex";
      flake = false;
    };
    # Only for its Rust, which builds trex: GPUI needs 1.100, and 26.11 has 1.99. Drop it once
    # nixpkgs has a newer one.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Rex, the terminal server trex's sessions live in (prebuilt releases); home/rex.nix
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # loaf, a terminal file manager; home/loaf.nix
    loaf = {
      url = "github:m-uvex/loaf-fm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # pdfterm, a PDF viewer for Kitty-protocol terminals (Rust, no flake); home/pdfterm.nix
    pdfterm = {
      url = "github:jrf/pdfterm";
      flake = false;
    };
  };

  # Every module (NixOS and home-manager) gets the inputs as `inputs`.
  outputs = inputs@{ nixpkgs, home-manager, ... }: {
    nixosConfigurations.lenovoLaptop = nixpkgs.lib.nixosSystem {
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
