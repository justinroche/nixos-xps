## New TorGuard VPN config

1. Download the WireGuard config.
2. Run `sops secrets/users.yaml` and set `torguard-wireguard-private-key` to the config's `PrivateKey`.
3. Update `vpn.torguard` in `environment.nix` with `Address`, `DNS`, `MTU`, `PublicKey`, and `Endpoint`.
4. Run `rebuild`, then start the VPN.
5. Delete the downloaded config.

While VPN is up, all DNS goes to Tailscale's resolver (configured in the Tailscale admin console), which overrides, forwarding names to the global nameservers, keeping it off the router's DNS.

## Rebuild the repo from scratch

Requires a backup of the age private key.

1. Install NixOS with user `justin`. Keep the split boot layout: ext4 `/boot` and the shared Windows ESP at `/boot/efi`. Do not format the ESP.
2. Open a shell with Git: `nix-shell -p git`.
3. Clone this repo to `~/nixos-xps` and `cd` into it.
4. Restore the age key to `~/.config/sops/age/keys.txt`, owned by `justin`, then run `chmod 600 ~/.config/sops/age/keys.txt`.
5. Replace the repo's hardware config with the new one: `cp /etc/nixos/hardware-configuration.nix .`
6. Apply: `sudo env NIX_CONFIG="experimental-features = nix-command flakes" nixos-rebuild switch --flake .#justin-xps`
