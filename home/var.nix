{config, ...}: {
  imports = [../nixos/var-conf.nix];

  config.var = {
    hostname = "nixosss";
    username = "yasirfadhil";
    configDirectory = "/home/${config.var.username}/.config/nixos";
    # configDirectory =
    #   "/home/"
    #   + config.var.username
    #   + "."; # The path of the nixos configuration directory

    # keyboardLayout = "us";
    # weather = "d62572757403946f6fa5d9702a932d2e";
    # location = "Klaten";
    # timeZone = "Asia/Jakarta";
    # defaultLocale = "en_US.UTF-8";
    # extraLocale = "en_US.UTF-8";

    git = {
      username = "YasirFadhil";
      email = "yasirfadhil46@gmail.com";
    };

    # powerKeyAction = "suspend";
    powerKeyAction = "ignore";

    # Choose your theme variables here
    # theme = import ./themes/var/nixy.nix;
  };
}
