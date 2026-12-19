# Taruh di samping hotspot-root.sh, lalu import dari config host lu:
#   imports = [ ./hotspot.nix ];
{ pkgs, ... }:
let
  hotspotRoot = pkgs.writeShellApplication {
    name = "quickshell-hotspot-root";
    runtimeInputs = with pkgs; [ iw linux-wifi-hotspot coreutils gnugrep procps ];
    text = builtins.readFile ./hotspot-root.sh;
  };
in
{
  # iw ikut dipasang system-wide supaya "status" (tanpa root) langsung ketemu
  environment.systemPackages = [ hotspotRoot pkgs.iw pkgs.linux-wifi-hotspot ];

  # NOPASSWD cuma untuk satu script ini, bukan sudo bebas
  security.sudo.extraRules = [{
    groups = [ "wheel" ];
    commands = [{
      command = "/run/current-system/sw/bin/quickshell-hotspot-root";
      options = [ "NOPASSWD" ];
    }];
  }];
}
