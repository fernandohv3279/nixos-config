# nixos-config

My NixOS + Home Manager setup (Hyprland, waybar, kitty).

```
flake.nix                    inputs (nixpkgs, home-manager, claude-code) and machines
hosts/laptop/                system config for the laptop (hostname "nixos")
home.nix                     user config: Hyprland, waybar, kitty, user packages
```

## Daily use

```sh
# apply changes (new files must be `git add`ed first)
sudo nixos-rebuild switch --flake ~/nixos-config

# update all inputs, then apply
nix flake update --flake ~/nixos-config

# update only Claude Code
nix flake update claude-code --flake ~/nixos-config

# something broke: boot the previous generation from the boot menu, or
sudo nixos-rebuild switch --rollback

# free disk space: delete generations older than 14 days and unused packages
# (runs once; avoid -d, which deletes every old generation you could roll back to)
sudo nix-collect-garbage --delete-older-than 14d
```

## Reinstall from scratch

1. Install NixOS from the ISO (UEFI). Create user `fer`, keep hostname `nixos`.
2. Boot into the new system, connect to Wi-Fi (`nmtui`), then:

   ```sh
   nix-shell -p git
   git clone https://github.com/fernandohv3279/nixos-config ~/nixos-config
   cd ~/nixos-config

   # this machine's disks/drivers replace the old ones
   cp /etc/nixos/hardware-configuration.nix hosts/laptop/
   git add -A

   # flakes aren't enabled yet on a fresh install, so enable them for this one command
   sudo NIX_CONFIG="experimental-features = nix-command flakes" \
     nixos-rebuild switch --flake .#nixos
   ```

3. Reboot (needed for sound) and log in (Hyprland).
4. Set up an SSH key for GitHub (`gh` is only needed this once), then commit
   and push the new hardware file:

   ```sh
   nix-shell -p gh --run "gh auth login"   # GitHub.com -> SSH -> generate new key -> browser
   cd ~/nixos-config
   git remote set-url origin git@github.com:fernandohv3279/nixos-config.git
   git commit -am "new hardware" && git push
   ```

## New machine (e.g. a desktop)

Copy `hosts/laptop/` to `hosts/<name>/`, put that machine's
`hardware-configuration.nix` in it, set `networking.hostName = "<name>"`, and
add a matching `nixosConfigurations.<name>` entry in `flake.nix`.

## TODO

- Rewrite the Hyprland config in `home.nix` in the new Lua format
  (`wayland.windowManager.hyprland.configType = "lua"`). Until then every
  rebuild shows a warning about `configType`; it's harmless.
