{pkgs, ...}: let
  pname = "freesmlauncher";
  version = "3.1.0";

  src = pkgs.fetchurl {
    url = "https://github.com/FreesmTeam/FreesmLauncher/releases/download/${version}/FreesmLauncher-Linux-x86_64.AppImage";
    hash = "sha256-f/V2LhOMUQMwSOfqYVmIYc6y5ppJvp2ou6Iqkx8iZcQ=";
  };

  appimageContents = pkgs.appimageTools.extractType2 {
    inherit pname version src;
  };
in
  pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    # Library umum untuk Minecraft Java (LWJGL, audio, GPU/OpenGL)
    extraPkgs = pkgs:
      with pkgs; [
        libGL
        libpulseaudio
        openal
        alsa-lib
        glfw
        xorg.libX11
        xorg.libXcursor
        xorg.libXext
        xorg.libXrandr
        xorg.libXxf86vm
        udev
      ];

    extraInstallCommands = ''
      install -m 444 -D ${appimageContents}/*.desktop $out/share/applications/${pname}.desktop || true
      substituteInPlace $out/share/applications/${pname}.desktop \
        --replace-warn 'Exec=AppRun' "Exec=${pname}" || true
      cp -r ${appimageContents}/usr/share/icons $out/share/icons 2>/dev/null || true
    '';
  }
