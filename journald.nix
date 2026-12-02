{ config, pkgs, iproute, bridge-utils, devicemapper
, btrfsProgs, iptables, e2fsprogs, xz, utillinux
, enableLxc ? false, lxc, ... }:


{
  services.journald.settings.Journal.SystemKeepFree = "10G";




}
