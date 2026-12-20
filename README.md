# tokyoblue

[![build-ublue](https://github.com/adrian-guevara/tokyoblue/actions/workflows/build.yml/badge.svg)](https://github.com/adrian-guevara/tokyoblue/actions/workflows/build.yml)

A custom [Wayblue](https://github.com/wayblueorg/wayblue) Sway image built with [BlueBuild](https://blue-build.org/), designed around a strict separation of concerns:

- **Immutable OS layer (`/usr`)**: Managed here via BlueBuild (system packages, fonts, SDDM theme, and provisioning script).
- **User environment (`$HOME`)**: Managed separately via [mise](https://mise.jdx.dev/) (dotfiles, CLI tools, and Flatpak overrides).

## What's Included

Built on top of `ghcr.io/wayblueorg/sway:latest`:

- **System Packages**: `fish` and `gh` (GitHub CLI) baked directly into the image — zero local `rpm-ostree` layering required.
- **System-Wide Font**: `JetBrainsMono Nerd Font` installed in `/usr/share/fonts/nerd-fonts/` (available to both the desktop session and SDDM).
- **TokyoNight Night SDDM Theme**: Minimalist pure Qt6 QML greeter (`/usr/share/sddm/themes/tokyonight-night`) with sharp `2px` borders, vector SVG wallpaper, and zero external QML dependencies, enabled via `/usr/lib/sddm/sddm.conf.d/99-tokyonight.conf`.
- **Interactive Provisioning (`/usr/bin/setup-user`)**: A generic, secret-free setup script baked into the image to transition to the signed image and bootstrap a user's `mise` dotfiles.

## Installation

### 1. Rebase to the unverified image

From an existing Fedora Atomic / Wayblue installation:

```bash
sudo rpm-ostree rebase ostree-unverified-registry:ghcr.io/adrian-guevara/tokyoblue:latest
systemctl reboot
```

### 2. Switch to the signed image

After rebooting into `tokyoblue`, run:

```bash
setup-user
```

This detects the unverified image, rebases to the Cosign-signed image (`ostree-image-signed:docker://ghcr.io/adrian-guevara/tokyoblue:latest`), and reboots.

### 3. Bootstrap user dotfiles

After the second reboot, run `setup-user` again:

```bash
setup-user
# Or pass your dotfiles repository directly:
setup-user --repo git@github.com:<user>/dotfiles.git
```

The script will:
1. Authenticate interactively with GitHub via `gh auth login --git-protocol ssh --web` (if SSH auth is not already configured).
2. Install `mise` and run `mise bootstrap --adopt` against your dotfiles repository.
3. Apply user Flatpak overrides (`mise run flatpak:overrides`, if defined).
4. Set `/usr/bin/fish` as the default login shell.

## Verification

This image is signed with [Sigstore Cosign](https://docs.sigstore.dev/). You can verify the signature against the public key in this repository:

```bash
cosign verify --key https://raw.githubusercontent.com/adrian-guevara/tokyoblue/main/cosign.pub \
  ghcr.io/adrian-guevara/tokyoblue:latest
```