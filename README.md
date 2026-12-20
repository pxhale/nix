# nix

My personal NixOS and Home Manager configuration, with notes on how I set it up.
This is a record of my own system rather than a turnkey configuration; host
files and paths may need adapting on another machine.

## Home Manager setup

The standalone Home Manager configuration is in `home-manager/` and currently
targets `x86_64-linux` and the `phoenix` user. On non-NixOS systems, install
Nix (for example, with Determinate Nix) and copy this directory's contents to
`~/.config/home-manager`:

```bash
git clone https://github.com/pxhale/nix.git ~/nix
mkdir -p ~/.config/home-manager
cp -r ~/nix/home-manager/. ~/.config/home-manager/
```

In `~/.config/home-manager`, initialize and activate the configuration:

```bash
cd ~/.config/home-manager
nix run home-manager -- init --switch .
```

For subsequent updates, run this from any directory:

```bash
home-manager switch
```

Make sure `home.username` and `home.homeDirectory` in `home.nix` match the
account using Home Manager. This flake follows `nixpkgs-unstable` and Home
Manager `master`; without a committed `home-manager/flake.lock`, input
revisions are not pinned.

## Home Manager on NixOS

On NixOS, Home Manager is included as a module in the system flake. The root
flake in `/etc/nixos/flake.nix` imports the same
[`home-manager/home.nix`](./home-manager/home.nix) used by the standalone
setup. NixOS and Home Manager are rebuilt and activated together; **do not run
`home-manager switch` separately on NixOS**.

### First-time setup

1. Install NixOS and keep the machine's generated
   `/etc/nixos/hardware-configuration.nix`. If it has not been generated yet,
   run `sudo nixos-generate-config`.
2. Ensure flakes are enabled before the first flake rebuild. If they are not,
   add this to the existing `/etc/nixos/configuration.nix` and apply it once
   with `sudo nixos-rebuild switch`:

   ```nix
   nix.settings.experimental-features = [ "nix-command" "flakes" ];
   ```

   This repository also sets these features for subsequent rebuilds.

3. Back up the existing `/etc/nixos/configuration.nix` before copying: the
   desktop configuration below **replaces it**. Make sure the backup path does
   not already exist:

   ```bash
   sudo cp -i /etc/nixos/configuration.nix /etc/nixos/configuration.nix.backup
   ```

   Review that backup and transfer any settings you need, such as NVIDIA
   drivers, Wake-on-LAN, and your existing `system.stateVersion`, into the new
   `/etc/nixos/configuration.nix` after copying. Leave the machine-generated
   `/etc/nixos/hardware-configuration.nix` untouched.

4. Clone this repository as a temporary source, then copy the desktop files
   and shared Home Manager profile into `/etc/nixos`:

   ```bash
   git clone https://github.com/pxhale/nix.git ~/nix
   cd ~/nix
   # For another NixOS host, replace "desktop" with its host directory.
   sudo cp -r hosts/desktop/. /etc/nixos/
   sudo cp -r --parents home-manager/home.nix home-manager/modules /etc/nixos/
   ```

   The files should be at these paths. The `modules/` directory is copied
   recursively, so future modules are included automatically.

   ```text
   /etc/nixos/
   ├── flake.nix                               # NixOS flake entry point
   ├── flake.lock                              # created on first flake command
   ├── configuration.nix                       # NixOS system settings
   ├── hardware-configuration.nix              # generated on this machine
   └── home-manager/
       ├── home.nix                             # shared Home Manager profile
       └── modules/
           └── zsh.nix                          # imported Zsh settings
   ```

   The installed `flake.nix` imports `configuration.nix` and
   `home-manager/home.nix`, so preserve those relative paths. The
   `home-manager/flake.nix` file is only for the standalone setup and is not
   needed in `/etc/nixos`. The desktop flake is intended to run after copying
   these files; the repository keeps the desktop files together under
   `hosts/desktop` so other machines can have their own configurations. A
   future macOS host would need its own nix-darwin setup and instructions;
   the NixOS copy and rebuild commands do not apply to macOS.

5. Apply the system and Home Manager configuration together:

   ```bash
   # Use this same command for the initial setup and every later update.
   sudo nixos-rebuild switch --flake /etc/nixos#rtx-nixos
   ```

That rebuild command activates both the system and Home Manager. Once the
files have been copied to `/etc/nixos`, the temporary
`~/nix` clone is no longer needed and can be removed; rebuilds use only files
under `/etc/nixos`. Edit `/etc/nixos/configuration.nix` directly for later
system changes. The configuration assumes the `phoenix` user and `rtx-nixos`
configuration name. NVIDIA drivers and Wake-on-LAN are not enabled by default;
configure them for a machine that needs them.

After a successful rebuild, keep or delete `configuration.nix.backup` as you
prefer. If you previously copied the nested
`/etc/nixos/hosts/desktop/configuration.nix`, the new flake does not use it.

The NixOS configuration allows unfree packages for this Home Manager profile.
It also grants `phoenix` passwordless sudo for all commands as a personal
convenience; remove that rule if you do not want unrestricted passwordless root
access on the machine.
