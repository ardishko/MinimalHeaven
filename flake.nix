{
  description = "me when the flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    jovian-nixos = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:ardishko/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      disko,
      ...
    }:
    {
      nixosConfigurations.ShadowMoses = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs =
          let
            username = "vaporsnake";
            hostname = "ShadowMoses";
          in
          {
            inherit inputs username hostname;
          };
        modules = [
          ./machines/ShadowMoses
          ./modules
          home-manager.nixosModules.home-manager
          disko.nixosModules.disko
          (import ./disko.nix {
            device = "/dev/disk/by-id/nvme-WDS100T1X0E-00AFY0_20503D446001";
            hostname = "ShadowMoses";
          })
        ];
      };
      nixosConfigurations.Tanker = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs =
          let
            username = "raiden";
            hostname = "Tanker";
          in
          {
            inherit inputs username hostname;
          };
        modules = [
          ./machines/Tanker
          ./modules
          home-manager.nixosModules.home-manager
          disko.nixosModules.disko
          (import ./disko.nix {
            device = "/dev/nvme0n1";
            hostname = "Tanker";
          })
        ];
      };
      nixosConfigurations.BigShell = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs =
          let
            username = "liquid";
            hostname = "BigShell";
          in
          {
            inherit inputs username hostname;
          };
        modules = [
          ./machines/BigShell
          ./modules
          home-manager.nixosModules.home-manager
          disko.nixosModules.disko
          (import ./disko.nix {
            device = "/dev/disk/by-id/nvme-WD_BLACK_SN770_2TB_24403H804772";
            hostname = "BigShell";
          })
        ];
      };
    };
}
