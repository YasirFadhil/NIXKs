{
  description = "A very basic flake";

  inputs = {
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };

    nixpkgs-python = {
      url = "github:nixos/nixpkgs/c555305170f8bdcc9d420912c04cdf3d6d61d08c";
    };

    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
    };

    apple-fonts = {
      url = "github:Lyndeno/apple-fonts.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-cosmic = {
      url = "github:lilyinstarlight/nixos-cosmic";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sf-mono-liga-src = {
      url = "github:shaunsingh/SFMono-Nerd-Font-Ligaturized";
      flake = false;
    };

    hyprland = {
      # url = "github:hyprwm/Hyprland";
      url = "github:hyprwm/Hyprland/v0.56.0";
    };

    # hyprliquid = {
    #   url = "github:zaregototsukai/hyprliquid";
    #   inputs.hyprland.follows = "hyprland";
    # };

    # niri = {
    #  url = "github:sodiboo/niri-flake/very-refactor";
    #  inputs.nixpkgs.follows = "nixpkgs";
    # };

    qml-niri = {
      url = "github:imiric/qml-niri/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nix4nvchad = {
    #   url = "github:nix-community/nix4nvchad";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # dms = {
    #  url = "github:AvengeMedia/DankMaterialShell/stable";
    #  inputs.nixpkgs.follows = "nixpkgs";
    # };

    # dgop = {
    #  url = "github:AvengeMedia/dgop";
    #  inputs.nixpkgs.follows = "nixpkgs";
    # };

    # danksearch = {
    #  url = "github:AvengeMedia/danksearch";
    #  inputs.nixpkgs.follows = "nixpkgs";
    # };

    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-desktop = {
      url = "github:nmcbride/claude-desktop-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # chatgpt-desktop = {
    # url = "github:B-Shinchan/chatgpt-desktop-nixos";
    # inputs.nixpkgs.follows = "nixpkgs";
    # };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    hyprland,
    # hyprliquid,
    nixos-cosmic,
    nix-cachyos-kernel,
    ...
  } @ inputs: let
    system = "x86_64-linux";

    # Overlay & cache settings yang dipakai bareng di semua host
    sharedNixSettings = {
      nix.settings = {
        substituters = [
          "https://cache.xinux.uz"
          "https://hyprland.cachix.org"
          "https://niri.cachix.org"
          "https://cosmic.cachix.org/"
        ];
        trusted-public-keys = [
          "cache.xinux.uz:BXCrtqejFjWzWEB9YuGB7X2MV4ttBur1N8BkwQRdH+0="
          "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
          "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z7oezYhGhR+3W2964="
          "cosmic.cachix.org-1:Dya9IyXD4xdBehWjrkPv6rtxpmMdRe102smYzA85dPE="
        ];
        trusted-substituters = [
          "https://hyprland.cachix.org"
          "https://niri.cachix.org"
        ];
      };

      nixpkgs.overlays = [
        nix-cachyos-kernel.overlays.pinned

        (final: prev: {
          python3_legacy =
            (import inputs.nixpkgs-python {
              system = prev.stdenv.hostPlatform.system;
            }).python3;
        })

        # niri.overlays.niri
        #
        # (final: prev: {
        #   niri = prev.niri.overrideAttrs (old: {
        #     buildInputs = (prev.lib.filter
        #     (p: !(prev.lib.hasPrefix "libdisplay-info" (p.pname or "")))
        #     (old.buildInputs or [])
        #       ) ++ [
        #         (prev.libdisplay-info.overrideAttrs (o: rec {
        #           version = "0.2.0";
        #           src = prev.fetchFromGitLab {
        #             domain = "gitlab.freedesktop.org";
        #             owner = "emersion";
        #             repo = "libdisplay-info";
        #             rev = version;
        #             hash = "sha256-6xmWBrPHghjok43eIDGeshpUEQTuwWLXNHg7CnBUt3Q=";
        #           };
        #         }))
        #       ];
        #   });
        # })

        (final: prev: {
          sf-mono-liga-bin = prev.stdenvNoCC.mkDerivation rec {
            pname = "sf-mono-liga-bin";
            version = "dev";
            src = inputs.sf-mono-liga-src;
            dontConfigure = true;
            installPhase = ''
              mkdir -p $out/share/fonts/opentype
              cp -R $src/*.otf $out/share/fonts/opentype/
            '';
          };
        })

        (final: prev: {
          bun = prev.bun.overrideAttrs (oldAttrs: {
            # Use baseline build for Celeron N4020 (x86-64 without AVX)
            # Baseline build is compatible with older CPUs that don't support AVX
            src = prev.fetchurl {
              url = "https://github.com/oven-sh/bun/releases/download/bun-v1.3.13/bun-linux-x64-baseline.zip";
              sha256 = "0l67xlql0fwdz1xy71sjdxrnjprz49d0mb6s0l10js3h58lj92lx";
            };

            dontConfigure = true;
            dontBuild = true;
            doCheck = false;

            unpackPhase = ''
              ${prev.unzip}/bin/unzip $src
            '';

            installPhase = ''
              mkdir -p $out/bin
              cp bun-linux-x64-baseline/bun $out/bin/bun
              chmod +x $out/bin/bun
            '';
          });
        })
      ];
    };

    # Module home-manager + wm yang dipakai bareng di semua host
    sharedModules = homeFile: [
      home-manager.nixosModules.home-manager
      {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.yasirfadhil = import homeFile;
        home-manager.extraSpecialArgs = {inherit inputs;};
      }
      ({pkgs, ...}: {
        programs.hyprland = {
          enable = true;
          withUWSM = true;

          package = pkgs.hyprland;
          portalPackage = pkgs.xdg-desktop-portal-hyprland;
        };
        # programs.niri = {
        #   enable = true;
        #   package = pkgs.niri;
        # };
      })
    ];
  in {
    nixosConfigurations.nixosss = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {inherit inputs;};
      modules =
        [
          ./host/chromebook/configuration.nix
          sharedNixSettings
        ]
        ++ sharedModules ./host/chromebook/home.nix;
    };
  };
}
