# dhmsDots

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=flat&logo=arch-linux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=flat&logo=wayland&logoColor=black)
![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?style=flat&logo=gnubash&logoColor=white)

**[Read the wiki](https://github.com/dhms013/dhmsDots/wiki)** for installation, keybindings, customization and troubleshooting.

Personal Hyprland **supplement** and post-install bootstrap for Arch Linux.
This is my personal setup — not a distro, just my stuff.
It exists so I can reinstall Arch + Hyprland and get my daily-driver setup back with one command.

---

## Table of Contents

1. [About](#about)
2. [Preview](#preview)
3. [Default Apps](#default-apps)
4. [Virtual Machines](#virtual-machines)
5. [Dependencies](#dependencies)
6. [Dotfiles](#dotfiles)
7. [Installation](#installation)
8. [Special Thanks](#special-thanks)

---

## About

Based on [Omarchy](https://omarchy.org/), my first linux setup, although it has been customized to suit my needs

- **Post-install** helper for Hyprland configs
- Installs my base packages from pacman & AUR
- Stows my dotfiles safely
- Restores my preferred defaults for Hyprland usage
- This repo is aiming to be a keyboard-driven Hyprland setup.
- `$mainMod` is usually the Windows key, but I swap it with `ALT`. Check the config in [input.lua](./hypr/.config/hypr/input.lua)
- Contains a few themes from the [Omarchy community](https://learn.omacom.io/2/the-omarchy-manual/90/extra-themes) — easily install or update themes using `theme-install`

> ⚠️ **IMPORTANT KEYBINDS**
> `SUPER + SHIFT + /` — Open keybinds info

This repo assumes **Arch Linux with Hyprland** is already installed.

---

## Preview

<details>
<summary>Click to view screenshots</summary>
<br>
<img width="1920" height="1080" alt="theme-dhms" src="https://github.com/user-attachments/assets/ea589257-2bbf-46f1-b1d8-e2e219d8a7de" />
<br>
<img width="1920" height="1080" alt="theme-tokyo-night" src="https://github.com/user-attachments/assets/6b91be1e-3b48-4f6e-8306-749f3359651a" />
<br>
<img width="1920" height="1080" alt="theme-osaka-jade" src="https://github.com/user-attachments/assets/5a97150e-ce4a-44a9-8b44-ac52ed1b15eb" />
<br>
<img width="1920" height="1080" alt="theme-catppuccin" src="https://github.com/user-attachments/assets/85da755e-be67-42e9-9248-327c0d8ca4df" />
<br>
</details>

<details>
<summary>Backgrounds selector</summary>

https://github.com/user-attachments/assets/cebc5e71-5bb4-4d33-ae37-b55f1a9cb6b2

</details>

<details>
<summary>Themes selector</summary>

https://github.com/user-attachments/assets/f42e008c-e6d3-4096-b669-aa020dcfa951

</details>

---

## Default Apps

My Hyprland config uses the following defaults:

| Purpose      | App          |
|--------------|--------------|
| Terminal     | foot         |
| Editor       | nvim         |
| File manager | yazi         |
| Browser      | helium-browser |
| AUR Helper   | [Paru](https://github.com/morganamilo/paru)         |

Except for Paru, these apps are referenced directly in Hyprland keybinds.

---

## Virtual Machines

Run a Windows VM in Docker using the dockur image. Docker is enabled on demand
when you install the VM and is never a required package. Removing the VM stops the
Docker service; the packages stay installed.

- **Windows 11** — `dockurr/windows`, hands-free install, connect over RDP.

Install asks for a username/password up front; they are injected into the
unattended install and remembered in `~/.config/dhms-vm/windows/credentials`
(0600), so `dhms-vm launch` can log in over RDP.

Install from the shell menu (`Setup > Install > Windows`) or:

```bash
dhms-vm install          # set up Windows 11
dhms-vm status           # show VM status
dhms-vm launch           # connect over RDP (stops the VM when RDP closes, unless -k)
dhms-vm stop             # shut down
dhms-vm remove           # delete the VM and its disk, stop Docker
```

Requires `/dev/kvm` and at least ~10 GB free in addition to the disk you
allocate. Guest disks live in `~/.windows-vm`, which `remove` deletes; shared folders default to
`~/Windows` and are kept. The guest can only reach those paths — nothing else on the host.

---

## Dependencies

- Hyprland installed (basic setup)
- uwsm — starts the shell and most apps, and my package list does not install it
- Bash — I never use zsh or fish
- Internet connection~

---

## Dotfiles

This repo manages configs for:

- bash
- btop
- fastfetch
- fcitx5
- foot
- ghostty
- herdr
- hypr
- hyprland-preview-share-picker
- imv
- kitty
- mpv
- nvim
- shell — the dhms desktop shell (Quickshell, adapted from [Omarchy](https://omarchy.org/)) — [docs](./shell/.config/shell/README.md)
- sddm theme
- starship — rendered by the theme engine into `~/.config/themes/current/theme/starship.toml` (not stowed directly)
- themes
- tmux
- uwsm (yes, I use uwsm because it's just easier 🤣)
- yazi

Most of these are stowed. fcitx5, imv, mpv, uwsm and yazi are copied from [config](./config/README.md) instead, along with a few smaller files.

---

## Installation

> ⚠️ **Heads up** — existing configs will be **replaced**. Stowed ones are first moved to `.bak.<timestamp>`, but the files copied from [config](./config/README.md) overwrite yours without a backup. Back them up before running the installer.

### 1. One-line command

1. Install Arch + Hyprland
2. Run this command
```bash
curl -fsSL https://raw.githubusercontent.com/dhms013/dhmsDots/main/install.sh | bash
```

---

### 2. Manual

1. Install Arch + Hyprland
2. Clone the repo
```bash
git clone --depth=1 https://github.com/dhms013/dhmsDots.git $HOME/.dhmsDots
```
3. Run the installer
```bash
cd $HOME/.dhmsDots
bash install.sh
```

This will:
- Install all listed packages
- Stow dotfiles and copy the extra configs
- Enable services, set default apps, and set up the browsers, the `dhms` theme and the SDDM theme
- Run the [migrations](./packages/migrations/README.md)
- Remove `htop`, `vim`, `dolphin` and `dunst` if they are installed

The installer reboots at the end. If a step fails, it lists that step and does not
reboot: fix the error and run `bash install.sh` again.

After changing something, run `dhms test`; see [tests](./tests/README.md).

---

## Special Thanks

1. [Omarchy](https://omarchy.org/) — my first Linux setup, provided so much inspiration for this repo
2. [Typecraft Dev](https://github.com/typecraft-dev) — [install.sh](./install.sh) is adapted from [Crucible](https://github.com/typecraft-dev/crucible/tree/main)

---

> *Made for personal use. Feel free to take whatever's useful.*
