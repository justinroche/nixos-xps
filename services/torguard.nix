{
  config,
  pkgs,
  environment,
  ...
}: let
  vpn = environment.vpn.torguard;
  ip = "${pkgs.iproute2}/bin/ip";
  ipv6Block = "to 2000::/3 unreachable priority 200";
  # Send tailnet IPv4 to Tailscale's routing table (52) before the full-tunnel VPN can capture it.
  tailscaleRule = "to 100.64.0.0/10 lookup 52 priority 100";
in {
  sops.secrets.torguard-wireguard-private-key = {};

  networking.firewall.checkReversePath = "loose";

  networking.wg-quick.interfaces.torguard = {
    autostart = false;
    address = [vpn.address];
    dns = [vpn.dns];
    inherit (vpn) mtu;
    privateKeyFile = config.sops.secrets.torguard-wireguard-private-key.path;
    peers = [
      {
        inherit (vpn) publicKey endpoint;
        allowedIPs = ["0.0.0.0/0"];
        persistentKeepalive = 25;
      }
    ];
    postUp = ''
      ${ip} rule del ${tailscaleRule} 2>/dev/null || true
      ${ip} rule add ${tailscaleRule}
      ${ip} -6 rule del ${ipv6Block} 2>/dev/null || true
      ${ip} -6 rule add ${ipv6Block}
    '';
    postDown = ''
      ${ip} rule del ${tailscaleRule} || true
      ${ip} -6 rule del ${ipv6Block} || true
    '';
  };
}
