{pkgs, ...}: let
  pname = "ytm-rs";
  version = "0.5.1"; # sesuaikan jika ada rilis terbaru

  src = pkgs.fetchurl {
    url = "https://github.com/grapedjuice/ytm-rs/releases/download/v${version}/ytm-rs-${version}-linux-x86_64.AppImage";
    hash = "sha256-aQpOB9VWYHrOSOUaQzJACKNMro95xeELVGodGOcmcfs=";
  };

  appimageContents = pkgs.appimageTools.extract {
    inherit pname version src;
  };
in
  pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    extraPkgs = pkgs:
      with pkgs; [
        webkitgtk_4_1
        libsoup_3
        glib-networking
        glib
        gtk3
        cairo
        gdk-pixbuf
        pango
        atk
        openssl
      ];

    # Fix "TLS support is not available" di dalam sandbox FHS
    profile = ''
      export GIO_MODULE_DIR="${pkgs.glib-networking}/lib/gio/modules"
      export WEBKIT_DISABLE_DMABUF_RENDERER=1
    '';

    extraInstallCommands = ''
      install -m 444 -D ${appimageContents}/*.desktop $out/share/applications/${pname}.desktop || true
      substituteInPlace $out/share/applications/${pname}.desktop \
        --replace-warn 'Exec=AppRun' "Exec=${pname}" || true
      cp -r ${appimageContents}/usr/share/icons $out/share/icons 2>/dev/null || true
    '';
  }
