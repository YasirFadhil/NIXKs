{
  pkgs,
  inputs,
  config,
  ...
}: {
  imports = [
    #sys
    # ../../home/systems/dankshell
    ../../home/systems/hypr
    # ../../home/systems/niri
    # ./systems/noctalia
    ../../home/systems/onlyoffice
    ../../home/systems/quickshell
    # ./systems/swaync
    # ../../home/systems/swaylock
    # ../../home/systems/waybar

    # programs
    # ../../home/programs/chatgpt-desk
    # ../../home/programs/claude-desk
    ../../home/programs/fastfetch
    # ../../home/programs/foot
    ../../home/programs/kitty
    ../../home/programs/ghostty
    # ../../home/programs/gnom
    ../../home/programs/helium
    ../../home/programs/nushell
    # ../../home/programs/nvchad
    ../../home/programs/nvim
    # ../../home/programs/rofi
    ../../home/programs/spicetify
    ../../home/programs/starship
    ../../home/programs/swappy
    ../../home/programs/zed
    ../../home/programs/zen
    ../../home/programs/zsh

    # other
    ../../home/face.nix
    ../../home/nh.nix
    ../../home/themes
    ../../home/var.nix
  ];

  home = {
    username = config.var.username;
    homeDirectory = "/home/${config.var.username}";
    stateVersion = "26.05";
    packages = import ../../home/packages.nix {inherit pkgs inputs;};
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      PAGER = "less";
      BROWSER = "helium";
      MOZ_ENABLE_WAYLAND = "1";
      GDK_BACKEND = "wayland,x11";
    };
  };

  programs = {
    firefox = {
      enable = false;
    };

    starship = {
      enable = true;
    };

    swaylock = {
      enable = false;
      package = pkgs.swaylock-effects;
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    git = {
      enable = true;
      package = pkgs.git;

      settings = {
        user.name = config.var.git.username;
        user.email = config.var.git.email;

        credential = {
          helper = "manager";
          credentialStore = "secretservice";
          gitHubAuthModes = "browser";
        };
      };
    };

    home-manager = {
      enable = true;
    };
  };
}
