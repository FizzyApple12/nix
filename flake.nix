{
  # sudo nixos-rebuild switch --flake .#
  description = "";

  inputs = {
    lix.url = "git+https://git.lix.systems/lix-project/lix";
    lix.inputs.nixpkgs.follows = "nixpkgs";

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    flake-utils.url = "github:numtide/flake-utils";

    agenix.url = "github:ryantm/agenix";
    agenix-rekey.url = "github:oddlama/agenix-rekey";
    agenix-rekey.inputs.nixpkgs.follows = "nixpkgs";

    hydra.url = "git+https://git.lix.systems/lix-project/hydra";
    hydra.inputs.lix.follows = "lix";
    hydra.inputs.nixpkgs.follows = "nixpkgs";

    quickshell.url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
    quickshell.inputs.nixpkgs.follows = "nixpkgs";

    helium.url = "github:AlvaroParker/helium-nix";
    helium.inputs.nixpkgs.follows = "nixpkgs";

    authentik-nix.url = "github:nix-community/authentik-nix";
    authentik-nix.inputs.nixpkgs.follows = "nixpkgs";

    copyparty.url = "github:9001/copyparty";
    copyparty.inputs.nixpkgs.follows = "nixpkgs";

    nix-vrft.url = "github:Naraenda/nix-vrft/";

    nix-flatpak.url = "github:gmodena/nix-flatpak/";
  };

  outputs = {
    self,
    lix,
    nixpkgs,
    nixpkgs-unstable,
    nixos-hardware,
    home-manager,
    flake-utils,
    agenix,
    agenix-rekey,
    hydra,
    quickshell,
    authentik-nix,
    copyparty,
    nix-vrft,
    nix-flatpak,
    ...
  } @ inputs: let
    lib = nixpkgs.lib;
    mkNixosSystem = {
      hostname,
      hostPubkey,
      configDir,
      system,
      specialArgs ? {},
      modules ? [],
      overlays ? [],
      is-desktop ? false,
      is-tiny ? false,
      is-builder ? false,
    }: let
      mainConfigPath = "${toString configDir}/configuration.nix";
    in
      lib.nixosSystem {
        inherit system;

        specialArgs =
          {
            inherit inputs hostname hostPubkey configDir is-desktop is-tiny is-builder;
          }
          // specialArgs;

        modules =
          [
            mainConfigPath
            lix.nixosModules.default
            home-manager.nixosModules.home-manager
            agenix.nixosModules.default
            agenix-rekey.nixosModules.default
            ({ ... }:
            {
              nixpkgs = {
                overlays = overlays;
              };
            })
          ]
          ++ modules;
      };
  in
    {
      nixosConfigurations = {
        "fizzy-desktop" = mkNixosSystem {
          hostname = "fizzy-desktop";
          hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMQD/shgJkC0oNWxPzuNtcHRVEEBogZ9btVyoElEJMJm";
          configDir = ./machines/fizzy-desktop;
          system = "x86_64-linux";
          modules = [
            nix-flatpak.nixosModules.nix-flatpak
          ];
          overlays = [
            quickshell.overlays.default
            nix-vrft.overlays.pinned
          ];
          is-desktop = true;
        };

        "fizzy-laptop" = mkNixosSystem {
          hostname = "fizzy-laptop";
          hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBJCSwxmRvJpmHG0JZjWaFJDKxXZTGGvAs/NrVZfUwwM";
          configDir = ./machines/fizzy-laptop;
          system = "x86_64-linux";
          modules = [
            nix-flatpak.nixosModules.nix-flatpak
          ];
          overlays = [
            quickshell.overlays.default
          ];
          is-desktop = true;
        };

        "fizzy-nas" = mkNixosSystem {
          hostname = "fizzy-nas";
          hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHn6Ee1OVJB1iEn61epRSCJPO9Rxsd90ydu1kVLw7wzL";
          configDir = ./machines/fizzy-nas;
          system = "x86_64-linux";
          modules = [
            authentik-nix.nixosModules.default

            hydra.nixosModules.hydra

            copyparty.nixosModules.default
          ];
          overlays = [
            hydra.overlays.default
          ];
        };

        # ip-172-31-18-248.ec2.internal
        "nginx-reverse-proxy" = mkNixosSystem {
          hostname = "nginx-reverse-proxy";
          hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPpjuThvW1KyRVYbJ9FlgxTMh6jfwhA/oYHRd38kk7dJ";
          configDir = ./machines/nginx-reverse-proxy;
          system = "x86_64-linux";
          is-tiny = true;
        };

        "hydra" = mkNixosSystem {
          hostname = "hydra";
          hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB0T1oIz1NSRFObv1dcLzI2S15ZGcO3uspYn7g8NWbBe";
          configDir = ./machines/hydra;
          system = "x86_64-linux";
        };

        "nix-builder-1" = mkNixosSystem {
          hostname = "nix-builder-1";
          hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEtAN6YOHIK2ODfBLN8NVUKV8Boq2aw4xi0jt35EVvqs";
          configDir = ./machines/nix-builder;
          system = "x86_64-linux";
          is-builder = true;
        };

        "nix-builder-2" = mkNixosSystem {
          hostname = "nix-builder-2";
          hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINI4FnwXCGejKjX8hMRDHTPgQFKkzm2UlkMy50gGBnf0";
          configDir = ./machines/nix-builder;
          system = "x86_64-linux";
          is-builder = true;
        };
      };

      agenix-rekey = agenix-rekey.configure {
        userFlake = self;
        nixosConfigurations = self.nixosConfigurations;
      };

      hydraJobs = {
        nixosConfigurations = {
          x86_64-linux =
            lib.flip lib.genAttrs
            (name: {toplevel = self.nixosConfigurations.${name}.config.system.build.toplevel;})
            [
              "fizzy-desktop"
              "fizzy-laptop"

              "nginx-reverse-proxy"

              "hydra"

              "nix-builder-1"
              "nix-builder-2"
            ];
          # aarch64-linux =
          #   lib.flip lib.genAttrs
          #   (name: {toplevel = self.nixosConfigurations.${name}.config.system.build.toplevel;})
          #   [
          #     "nginx-reverse-proxy"
          #   ];
        };
      };
    }
    // flake-utils.lib.eachDefaultSystem (system: rec {
      pkgs = import nixpkgs {
        inherit system;
        overlays =
          [
            agenix-rekey.overlays.default
          ]
          ++ system.overlays;
      };
      devShells.default = pkgs.mkShell {
        packages = [
          pkgs.agenix-rekey
        ];
      };
    });
}
