{
  description = "justin-xps NixOS config";

  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-26.05";
    };

    nixpkgs-unstable = {
      url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin = {
      # Pinned: later revisions need a newer rustc than nixos-26.05 provides
      url = "github:catppuccin/nix/feac189528d08ca7c46bf1605d84b78ea5fe8263";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # The music library tool. nixos-thinkcentre takes it too; update the two
    # together (`basin-update` here).
    basin = {
      url = "github:justinroche/basin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    nixpkgs-unstable,
    nixos-hardware,
    catppuccin,
    home-manager,
    plasma-manager,
    nixvim,
    sops-nix,
    basin,
    ...
  }: let
    environment = import ./environment.nix;
  in {
    nixosConfigurations.${environment.host.name} = nixpkgs.lib.nixosSystem {
      system = environment.host.system;
      specialArgs = {inherit environment;};
      modules = [
        ./configuration.nix
        nixos-hardware.nixosModules.dell-xps-15-9500-nvidia
        catppuccin.nixosModules.catppuccin
        sops-nix.nixosModules.sops

        home-manager.nixosModules.home-manager
        {
          home-manager.extraSpecialArgs = {
            inherit environment;
            pkgsUnstable = import nixpkgs-unstable {
              system = environment.host.system;
            };
          };
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.${environment.user.name} = {
            imports = [
              nixvim.homeModules.nixvim
              plasma-manager.homeModules.plasma-manager
              ./home.nix
              basin.homeModules.default
            ];
          };
        }
      ];
    };
  };
}
