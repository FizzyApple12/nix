{pkgs, is-desktop, ...}: {
  users.users.fizzyapple12 = {
    isNormalUser = true;
    description = "FizzyApple12";
    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
      "dialout"
      "kvm"
      "video"
      "plugdev"
      "input"
      "wireshark"
      "docker"
      "render"
      "remotebuild"
      "incus-admin"
    ];
    packages = [];
    shell = pkgs.zsh;
    openssh = {
      authorizedKeys = {
        keys = let
          authorizedKeys = pkgs.fetchurl {
            url = "https://github.com/fizzyapple12.keys";
            sha256 = "sha256-y3CB46NTAK3m7xxYkXYHHIqry4cXIFfkdpmHGMLoLsA=";
          };
        in
          pkgs.lib.splitString "\n" (builtins.readFile authorizedKeys);
      };
    };
  };

  home-manager.users.fizzyapple12 = {
    home = {
      username = "fizzyapple12";

      homeDirectory = "/home/fizzyapple12";

      packages = [
        pkgs.zsh
        pkgs.oh-my-zsh
        # pkgs.rdesktop
        pkgs.nix-output-monitor
      ];

      stateVersion = "23.11";
    };

    programs = {
      home-manager = {
        enable = true;
      };

      zsh = {
        enable = true;
        initContent = ''
	        nixos-rebuild() {
	            command nixos-rebuild "$@" --log-format internal-json -v |& nom --json
	        }

	        # nix-shell() {
	        #     command nix-shell "$@" --log-format internal-json -v |& nom --json
	        # }

	        nix-build() {
	            command nix-build "$@" --log-format internal-json -v |& nom --json
	        }

	        # nix-env() {
	        #     command nix-env "$@" --log-format internal-json -v |& nom --json
	        # }

	        nix-collect-garbage() {
	            command nix-collect-garbage "$@" --log-format internal-json -v |& nom --json
	        }

	        sudo() {
	            case "$1" in
	                nixos-rebuild)
	                    shift
	                    command sudo -v || return 1
	                    command sudo nixos-rebuild "$@" --log-format internal-json -v |& nom --json
	                    ;;
	                # nix-shell)
	                #     shift
	                #     command sudo -v || return 1
	                #     command sudo nix-shell "$@" --log-format internal-json -v |& nom --json
	                #     ;;
	                nix-build)
	                    shift
	                    command sudo -v || return 1
	                    command sudo nix-build "$@" --log-format internal-json -v |& nom --json
	                    ;;
	                # nix-env)
	                #     shift
	                #     command sudo -v || return 1
	                #     command sudo nix-env "$@" --log-format internal-json -v |& nom --json
	                #     ;;
	                nix)
	                    shift
	                    command sudo -v || return 1
	                    command sudo nix "$@" --log-format internal-json -v |& nom --json
	                    ;;
	                nix-collect-garbage)
	                    shift
	                    command sudo -v || return 1
	                    command sudo nix-collect-garbage "$@" --log-format internal-json -v |& nom --json
	                    ;;
	                *)
	                    command sudo "$@"
	                    ;;
	            esac
	        }
        '';

        shellAliases = {
          ll = "ls -l";

          # TODO: check for file and do this optionally
          update = "nix-prefetch-url --type sha256 file:///etc/nixos/cider-linux-x64.AppImage && sudo nixos-rebuild switch --flake .#";
          update-server = "sudo nixos-rebuild switch --flake .#";
          cleanup-configuration = "sudo nix-collect-garbage -d && nix-collect-garbage -d";
          configure = "zeditor /etc/nixos";

          # windows = "rdesktop -A \"C:\\\\SeamlessRDP\\\\seamlessrdpshell.exe\" -K -s \"explorer.exe\" -u AD\\\\Administrator 100.81.140.43 -v -0";

          configuration-git = "git -C /etc/nixos/ ";
        };

        oh-my-zsh = {
          enable = true;
          plugins = ["git"];
          theme = "agnoster";
        };
      };

      vicinae = {
        enable = is-desktop;

        systemd = {
          enable = is-desktop;
        };
      };

      git = {
        enable = true;

        lfs = {
          enable = true;
        };

        settings = {
          user = {
            name = "FizzyApple12";
            email = "github@fizzyapple12.com";
          };
        };
      };
    };

    dconf.settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
      };

      "org/gnome/shell" = {
        disable-user-extensions = false;

        enabled-extensions = with pkgs.gnomeExtensions; [
          appindicator.extensionUuid
          blur-my-shell.extensionUuid
          gsconnect.extensionUuid
          #paperwm.extensionUuid
          unblank.extensionUuid
        ];
      };
    };

    xdg.systemDirs.data = [
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
    ];
  };
}
