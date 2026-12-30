{lib, ...}: {
  networking.networkmanager = {
    enable = true;
    settings.connection."ipv6.ip6-privacy" = 2;
  };
  networking.hostName = "MSI";

  # Keep Docker bridges away from the SEU DNS servers in 172.19.2.0/24.
  virtualisation.docker.daemon.settings = {
    bip = "172.30.255.1/24";
    default-address-pools = [
      {
        base = "172.30.0.0/17";
        size = 24;
      }
    ];
  };
}
