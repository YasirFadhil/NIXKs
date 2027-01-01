{
  pkgs ? {},
  ...
}:
#let
# extraGames = if inputs ? freesmlauncher then [ inputs.freesmlauncher.packages."${pkgs.stdenv.hostPlatform.system}".default ] else [];
#in
with pkgs; [
  (import ./scripts/battery.nix {inherit pkgs;})
  (import ./scripts/nowplay.nix {inherit pkgs;})
  # (import ./scripts/audio-sink.nix { inherit pkgs; })

  # Terminal Emulators
  # kitty
  # ghostty
  # alacritty
  # foot
  # claude-code

  # Shell Tools
  carapace
  zoxide
  cmatrix
  cbonsai
  cava
  scrcpy
  v4l-utils
  libnotify
  psmisc
  unzip
  socat
  # cisco-packet-tracer_9

  # Development
  zig
  go
  nixd
  nixf
  nodejs
  zed-editor
  vim
  neovim
  antigravity-cli
  antigravity-ide
  git-credential-manager
  # git
  # github-copilot-cli
  # pywal

  # Browsers and Communication
  # microsoft-edge
  # discord
  # element-desktop
  # google-chrome
  kdePackages.kdeconnect-kde
  # kdePackages.krdp
  # kdePackages.krdc

  # System Tools
  # winbox4
  snapshot
  fd
  swaybg
  hyphen
  mpvpaper
  nwg-look
  awww
  zenity

  # Media and Entertainment
  vlc
  pavucontrol
  sound-theme-freedesktop
  obs-studio
  # krita
  # inkscape
  # spotify

  # File Management and Viewers
  kdePackages.gwenview
  kdePackages.kimageformats
  # libreoffice
  # gimp3
  swappy
  yazi

  # Wayland tools
  # eww
  # hyprlock
  # hypridle
  hyprshot
  # wlogout
  # waybar
  wlr-randr
  wlopm
  wl-clipboard
  # swaylock-effects
  matugen

  # Rofi and Related
  # rofi
  # rofimoji
  # rofi-emoji

  # System Tray and Notifications
  # swaynotificationcenter
  # nwg-dock
  blueman
  networkmanager
  caffeine-ng

  # GTK Themes and Tools
  # gnome-tweaks
  # gnome-extension-manager

  # Qt5 and Qt6 theme tools
  libsForQt5.qtstyleplugins
  libsForQt5.qtquickcontrols2
  libsForQt5.qtgraphicaleffects

  # Qt Wayland Support
  qt5.qtwayland
  qt6.qtwayland
  qt6.qtwebsockets
  kdePackages.qtdeclarative

  # Additional Qt Libraries
  libsForQt5.qtbase

  # Theme utilities
  dconf-editor

  # System Monitoring
  btop
  fastfetch

  # Text Editor Alt
  onlyoffice-desktopeditors

  # Games
  # steam-run
  # pcsx2
  #] ++ extraGames ++ [
]
