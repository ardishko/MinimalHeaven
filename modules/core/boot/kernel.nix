{ pkgs, hostname, ... }:
{
  boot = {
    consoleLogLevel = 1;
    kernelParams = [ "split_lock_detect=off" ];
    kernelPackages =
      if (hostname == "Tanker") then pkgs.jovianPackages.linuxPackages else pkgs.linuxPackages_7_2;
  };
}
