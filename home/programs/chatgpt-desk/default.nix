{
  pkgs,
  inputs,
  ...
}: {
  home.packages = with pkgs; [
    inputs.chatgpt-desktop.packages."${stdenv.hostPlatform.system}".default
  ];
}
