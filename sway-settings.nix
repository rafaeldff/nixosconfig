{ config, pkgs, lib, ... }:

# Adapted from https://nixos.wiki/wiki/Sway

let
  # bash script to let dbus know about important env variables and
  # propagate them to relevent services run at the end of sway config
  # see
  # https://github.com/emersion/xdg-desktop-portal-wlr/wiki/"It-doesn't-work"-Troubleshooting-Checklist
  # note: this is pretty much the same as  /etc/sway/config.d/nixos.conf but also restarts  
  # some user services to make sure they have the correct environment variables
  dbus-sway-environment = pkgs.writeTextFile {
    name = "dbus-sway-environment";
    destination = "/bin/dbus-sway-environment";
    executable = true;

    text = ''
      dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=sway
      systemctl --user stop pipewire pipewire-media-session xdg-desktop-portal xdg-desktop-portal-wlr
      systemctl --user start pipewire pipewire-media-session xdg-desktop-portal xdg-desktop-portal-wlr
    '';
  };

  # currently, there is some friction between sway and gtk:
  # https://github.com/swaywm/sway/wiki/GTK-3-settings-on-Wayland
  # the suggested way to set gtk settings is with gsettings
  # for gsettings to work, we need to tell it where the schemas are
  # using the XDG_DATA_DIR environment variable
  # run at the end of sway config
  configure-gtk = pkgs.writeTextFile {
    name = "configure-gtk";
    destination = "/bin/configure-gtk";
    executable = true;
    text = let
      schema = pkgs.gsettings-desktop-schemas;
      datadir = "${schema}/share/gsettings-schemas/${schema.name}";
    in ''
      export XDG_DATA_DIRS=${datadir}:$XDG_DATA_DIRS
      gnome_schema=org.gnome.desktop.interface
      gsettings set $gnome_schema gtk-theme 'Dracula'
    '';
  };

in
{
  environment.systemPackages = with pkgs; [
    dbus-sway-environment
    configure-gtk
  ];

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # xdg-desktop-portal works by exposing a series of D-Bus interfaces
  # known as portals under a well-known name
  # (org.freedesktop.portal.Desktop) and object path
  # (/org/freedesktop/portal/desktop).
  # The portal interfaces include APIs for file access, opening URIs,
  # printing and others.
  services.dbus.enable = true;
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    # gtk portal needed to make gtk apps happy
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  security.polkit.enable = true;
  # enable sway window manager
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraSessionCommands = ''
      source /etc/profile
      test -f $HOME/.profile && source $HOME/.profile
      export MOZ_ENABLE_WAYLAND=1
      systemctl --user import-environment
    '';
  };

  #services.kanshi.enable = true;
  systemd.user.services.kanshi = {
    description = "kanshi daemon";
    serviceConfig = {
      Type = "simple"; ExecStart = ''${pkgs.kanshi}/bin/kanshi'';
    };
  };

  # Enable mako notification daemon for sway
  systemd.user.services.mako = {
    description = "Mako notification daemon";
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.mako}/bin/mako";
      Restart = "always";
    };
    wantedBy = [ "sway-session.target" ];
  };

  # Rotate wallpapers hourly from the local cache (~/bin/wallpaper, from homedir).
  # Fill the cache with `wallpaper fetch`; this only picks from what's on disk.
  systemd.user.services.wallpaper = {
    description = "Rotate sway wallpaper from local cache";
    path = [ config.programs.sway.package ] ++ (with pkgs; [ bash jq gawk libnotify ]);
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "%h/bin/wallpaper next";
    };
  };
  systemd.user.timers.wallpaper = {
    description = "Rotate sway wallpaper hourly";
    partOf = [ "sway-session.target" ];
    wantedBy = [ "sway-session.target" ];
    timerConfig.OnCalendar = "hourly";
  };

  # Enable blueman for Bluetooth management
  services.blueman.enable = true;
}
