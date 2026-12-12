# ─────────────────────────────────────────────────────────────────────
# flake.nix — the entry point of the whole config.
#
#   inputs  = where things come from (nixpkgs, home-manager, extra apps)
#   outputs = what can be built (one "nixosConfiguration" per machine)
#
# Build a machine with:   sudo nixos-rebuild switch --flake /etc/nixos#<name>
# ─────────────────────────────────────────────────────────────────────
{
  description = "NixOS config flake";

  inputs = {
    # The main package collection. "unstable" = newest packages.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable?shallow=1";

    # Manages files and programs inside your home folder (~).
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs"; # use OUR nixpkgs, not a second copy
    };

    # Extra apps that are not in nixpkgs.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    qylock = {
      url = "github:Darkkal44/qylock";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, ... } @ inputs:
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};

    # Small helper so every machine is built the same way.
    # `inputs` is passed to every module, so they can use e.g. inputs.zen-browser.
    mkHost = hostDir: nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        hostDir
        inputs.qylock.nixosModules.default
      ];
    };
  in {
    nixosConfigurations = {
      # Desktop PC (NVIDIA GTX 1070 Ti).
      workmachine = mkHost ./hosts/workmachine;

      # Slim variant of workmachine for the FIRST install (see README).
      # After the first boot, switch to the full one:
      #   sudo nixos-rebuild switch --flake /etc/nixos#workmachine
      workmachine-lite = self.nixosConfigurations.workmachine.extendModules {
        modules = [{
          custom.fastInstall.enable = true;                         # skip building docs
          custom.login.manager = "ly";                              # simplest login screen
          home-manager.users.copa.custom.heavyApps.enable = false;  # skip big apps
        }];
      };

      # Laptop. Needs hosts/laptop/hardware-configuration.nix (see README).
      laptop = mkHost ./hosts/laptop;
    };

    # `nix fmt` formats all .nix files with this tool.
    formatter.${system} = pkgs.alejandra;
  };
}
