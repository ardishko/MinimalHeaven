{
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        editor = false;
        configurationLimit = 10;
      };
      efi = {
        canTouchEfiVariables = true;
      };
    };
    initrd.systemd = {
      enable = true;
      # swap unlocks first, while PCR 15 is still zero
      services."systemd-cryptsetup@cryptroot" = {
        overrideStrategy = "asDropin";
        after = [ "systemd-cryptsetup@cryptswap.service" ];
      };
    };
  };
}
