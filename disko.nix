{
  device ? throw "Set this to your disk device, e.g. /dev/nvme0n1",
  memcard ? throw "Set this to your disk device, e.g. /dev/mmcblk0",
  hdd1 ? throw "Set this to your disk device, e.g. /dev/sda",
  hostname,
  ...
}:
{
  disko = {
    devices = {
      disk =
        if (hostname == "ShadowMoses" || hostname == "BigShell" || hostname == "Tanker") then
          {
            main = {
              inherit device;
              type = "disk";
              content = {
                type = "gpt";
                partitions = {
                  boot = {
                    name = "boot";
                    size = "1M";
                    type = "EF02";
                  };
                  esp = {
                    name = "ESP";
                    size = "2G";
                    type = "EF00";
                    content = {
                      type = "filesystem";
                      format = "vfat";
                      mountpoint = "/boot";
                    };
                  };
                  root = {
                    size = "100%";
                    content = {
                      type = "luks";
                      name = "cryptroot";
                      extraFormatArgs = [
                        "--type"
                        "luks2"
                      ];
                      settings.crypttabExtraOpts = [
                        "tpm2-device=auto"
                        "tpm2-measure-pcr=yes"
                      ];
                      content = {
                        type = "btrfs";
                        extraArgs = [ "-f" ];
                        subvolumes = {
                          "/nix" = {
                            mountpoint = "/nix";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                          "/persist" = {
                            mountpoint = "/persist";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                          "/persist-cache" = {
                            mountpoint = "/persist/cache";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                          "/tmp" = {
                            mountpoint = "/tmp";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                          "/disks" = {
                            mountpoint = "/disks";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                        };
                      };
                    };
                  };
                  swap = {
                    size = "64G";
                    content = {
                      type = "luks";
                      name = "cryptswap";
                      extraFormatArgs = [
                        "--type"
                        "luks2"
                      ];
                      settings.crypttabExtraOpts = [ "tpm2-device=auto" ];
                      content = {
                        type = "swap";
                        resumeDevice = true;
                      };
                    };
                  };
                };
              };
            };
          }
        else if (hostname == "theseus") then
          {
            eMMC = {
              device = memcard;
              type = "disk";
              content = {
                type = "gpt";
                partitions = {
                  boot = {
                    name = "boot";
                    size = "5M";
                    type = "EF02";
                  };
                  esp = {
                    name = "ESP";
                    size = "29G";
                    type = "EF00";
                    content = {
                      type = "filesystem";
                      format = "vfat";
                      mountpoint = "/boot";
                    };
                  };
                };
              };
            };
            main = {
              device = hdd1;
              type = "disk";
              content = {
                type = "gpt";
                partitions = {
                  root = {
                    size = "100%";
                    content = {
                      type = "zfs";
                      pool = "zroot";
                    };
                  };
                  # swap = {
                  #   size = "56G";
                  #   content = {
                  #     type = "swap";
                  #     resumeDevice = true;
                  #   };
                  # };
                };
              };
            };
          }
        else
          {
            main = {
              inherit device;
              type = "disk";
              content = {
                type = "gpt";
                partitions = {
                  boot = {
                    name = "boot";
                    size = "1M";
                    type = "EF02";
                  };
                  esp = {
                    name = "ESP";
                    size = "2G";
                    type = "EF00";
                    content = {
                      type = "filesystem";
                      format = "vfat";
                      mountpoint = "/boot";
                    };
                  };
                  root = {
                    size = "100%";
                    content = {
                      type = "luks";
                      name = "cryptroot";
                      extraFormatArgs = [
                        "--type"
                        "luks2"
                      ];
                      settings.crypttabExtraOpts = [
                        "tpm2-device=auto"
                        "tpm2-measure-pcr=yes"
                      ];
                      content = {
                        type = "btrfs";
                        extraArgs = [ "-f" ];
                        subvolumes = {
                          "/nix" = {
                            mountpoint = "/nix";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                          "/persist" = {
                            mountpoint = "/persist";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                          "/persist-cache" = {
                            mountpoint = "/persist/cache";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                          "/tmp" = {
                            mountpoint = "/tmp";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                          "/disks" = {
                            mountpoint = "/disks";
                            mountOptions = [
                              "compress=zstd:3"
                              "noatime"
                            ];
                          };
                        };
                      };
                    };
                  };
                  swap = {
                    size = "10G";
                    content = {
                      type = "luks";
                      name = "cryptswap";
                      extraFormatArgs = [
                        "--type"
                        "luks2"
                      ];
                      settings.crypttabExtraOpts = [ "tpm2-device=auto" ];
                      content = {
                        type = "swap";
                        resumeDevice = true;
                      };
                    };
                  };
                };
              };
            };
          };

      zpool =
        if hostname != "theseus" then
          { }
        else
          {
            zroot = {
              type = "zpool";
              rootFsOptions = {
                canmount = "off";
                compression = "zstd";
                atime = "off";
              };
              datasets = {
                nix = {
                  type = "zfs_fs";
                  mountpoint = "/nix";
                  options.mountpoint = "legacy";
                };
                persist = {
                  type = "zfs_fs";
                  mountpoint = "/persist";
                  options.mountpoint = "legacy";
                };
                persist-cache = {
                  type = "zfs_fs";
                  mountpoint = "/persist/cache";
                  options.mountpoint = "legacy";
                };
                tmp = {
                  type = "zfs_fs";
                  mountpoint = "/tmp";
                  options.mountpoint = "legacy";
                };
                disks = {
                  type = "zfs_fs";
                  mountpoint = "/disks";
                  options.mountpoint = "legacy";
                };
              };
            };
          };
    };
  };
}
