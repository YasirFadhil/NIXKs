{config, ...}: {
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  networking.hostName = config.var.hostname;
  networking.networkmanager.enable = true;
  programs.kdeconnect.enable = true;
  programs.localsend.enable = true;
  # programs.winbox = {
  # enable = true;
  # openFirewall = true;
  # package = pkgs.winbox;
  # };
  services.blueman.enable = true;
  services.cloudflare-warp.enable = true;
  services.cloudflare-warp.openFirewall = true;
  services.dbus.enable = true;
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "yes";
    };
  };
  security.polkit.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # Proxy credentials are stored securely in /etc/proxy-credentials
  # Run: sudo /etc/nixos/nixos/proxy/setup-proxy.sh to configure
  # See /etc/nixos/nixos/proxy/SETUP.md for detailed instructions

  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Firewall
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [80 443 1935 3000 8080 8081 8292 9000 4321];
    allowedUDPPorts = [3478 3479 5678 20561 53 67 68];
    allowedTCPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];
    allowedUDPPortRanges = [
      {
        from = 40000;
        to = 50000;
      }
    ];
    trustedInterfaces = ["virbr0"];
  };

  # networking = {
  #   nameservers = [ "1.1.1.1" "8.8.8.8" ];
  #   hosts = {
  #     "127.0.0.1" = ["localhost"];
  #   };
  # };
}
