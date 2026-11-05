{
  config,
  pkgs,
  ...
}: {
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
      efi.canTouchEfiVariables = true;
    };

    # kernel.sysctl = {
    #   "kernel.sysrq" = 1;
    #   "vm.dirty_writeback_centisecs" = 200;
    #   "vm.dirty_expire_centisecs" = 200;
    # };

    # Removed v4l2loopback from here to prevent early-boot crash
    initrd.kernelModules = ["i915"];

    # Added here for safe loading after the root file system mounts
    kernelModules = [];

    kernelPackages = pkgs.linuxPackages_6_18;
    # kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-lts;
    extraModulePackages = [config.boot.kernelPackages.v4l2loopback];
    extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=9 card_label="Android Webcam" exclusive_caps=1
    '';

    kernelParams = [
      "snd_intel_dspcfg.dsp_driver=3"
      # "usbcore.autosuspend=-1"
      # "intel_idle.max_cstate=1"
      # "i915.enable_psr=0"
      # "i915.enable_dc=0"
      # "mem_sleep_default=s2idle"
      # "usbcore.autosuspend=-1"
      # "usb-storage.quirks=05e3:0747:u"
      # "pcie_aspm=off"
    ];
  };

  # services.udev.extraRules = ''
  #   # Genesys Logic USB SD card reader — disable autosuspend explicitly
  #   ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="05e3", ATTR{idProduct}=="0747", ATTR{power/control}="on", ATTR{power/autosuspend}="-1"
  # '';
}
