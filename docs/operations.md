## New TorGuard VPN config

1. Download the WireGuard config.
2. Run `sops secrets/users.yaml` and set `torguard-wireguard-private-key` to the config's `PrivateKey`.
3. Update `vpn.torguard` in `environment.nix` with `Address`, `DNS`, `MTU`, `PublicKey`, and `Endpoint`.
4. Run `rebuild`, then start the VPN.
5. Delete the downloaded config.

## DNS while the VPN is up

All DNS goes to Tailscale's resolver (`100.100.100.100`), which forwards names outside the tailnet to the global nameservers set in the Tailscale admin console: Cloudflare's `1.1.1.1` and `1.0.0.1` (and their IPv6 forms) with "Override DNS servers" on.

That setting is state in the Tailscale admin console, not in this repo, and it is what keeps lookups off the router and the ISP. Without it Tailscale forwards to the system default, which is the router's DNS on the local subnet, and that path bypasses the tunnel (found 2026-12-19: dnsleaktest listed the ISP's resolvers while the VPN was up). If the setting is ever cleared, the leak returns. It is tailnet-wide, so the other devices forward there too.

Check with the VPN up: `sudo tcpdump -ni wlp0s20f3 'port 53 or port 853'` (from `nix shell nixpkgs#tcpdump`) should show nothing while you run `dig example.com`, and dnsleaktest should list only Cloudflare.

If DNS ever leaves the Wi-Fi interface again with that setting in place, the fallback is a firewall rule in `services/torguard.nix` that rejects ports 53 and 853 on every interface except the tunnel, loopback and Tailscale, added in `postUp` and removed in `postDown`.

Do not use `tailscale set --accept-dns=false` to fix this: it also drops MagicDNS, and the host names in `environment.nix` need it. Captive-portal logins can fail with the override on; connect to the portal with the VPN stopped.

## Rebuild the repo from scratch

Requires a backup of the age private key.

1. Install NixOS with user `justin`. Keep the split boot layout: ext4 `/boot` and the shared Windows ESP at `/boot/efi`. Do not format the ESP.
2. Open a shell with Git: `nix-shell -p git`.
3. Clone this repo to `~/nixos-xps` and `cd` into it.
4. Restore the age key to `~/.config/sops/age/keys.txt`, owned by `justin`, then run `chmod 600 ~/.config/sops/age/keys.txt`.
5. Replace the repo's hardware config with the new one: `cp /etc/nixos/hardware-configuration.nix .`
6. Apply: `sudo env NIX_CONFIG="experimental-features = nix-command flakes" nixos-rebuild switch --flake .#justin-xps`
