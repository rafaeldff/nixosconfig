{ config, pkgs, ... }:

{
  # Enable CUPS to print documents.
  services.printing.enable = true;
  services.printing.drivers = [ pkgs.brlaser ];

  # Disable cups-browsed to avoid auto-created queues
  # that point to file:///dev/null.
  services.printing.browsed.enable = false;

  # Expose the CUPS web interface at http://localhost:631
  services.printing.webInterface = true;

  # Declarative IPP queue for Brother MFC-L2710DW
  # Using IP to avoid breakage when mDNS hostname changes.
  # Set a static DHCP lease on the router for 192.168.1.54.
  hardware.printers.ensurePrinters = [{
    name = "BrotherManual";
    # brlaser (in services.printing.drivers) rather than driverless "everywhere":
    # since NixOS 26.11 the queue is set up in cups.service's postStart, and
    # "everywhere" queries the printer there, so CUPS failed to start whenever
    # the printer was unreachable.
    model = "drv:///brlaser.drv/brl2710w.ppd";
    deviceUri = "ipp://192.168.1.54/ipp/print";
    description = "Brother MFC-L2710DW";
  }];
  hardware.printers.ensureDefaultPrinter = "BrotherManual";

  # Avahi for mDNS name resolution (needed for .local hostnames)
  services.avahi.enable       = true;
  services.avahi.nssmdns4     = true;
  services.avahi.openFirewall = true;

  # Scanner support
  hardware.sane.enable = true;
  hardware.sane.extraBackends = [ pkgs.sane-airscan ];
  users.users.rafael.extraGroups = [ "scanner" "lp" ];

  environment.systemPackages = [ pkgs.simple-scan pkgs.cups ];

  hardware.sane.brscan5 = {
    enable = true;
    netDevices = {
      home = {
        model = "MFC-L2710DW";
        ip = "192.168.1.54";
      };
    };
  };
}
