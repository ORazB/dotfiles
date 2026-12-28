# Dotfiles
 
![Installation guide: coming soon](https://img.shields.io/badge/installation_guide-coming_soon-orange)
 
Finally decided to document my Linux setup ^_^

![Desktop with anime wallpaper and top bar](readme-assets/desktop.png)

This is my personal **Arch Linux** desktop, built around [**Hyprland**](https://hypr.land/). Pick a wallpaper, and [matugen](https://github.com/InioX/matugen) builds a matching colour palette for the supported apps automatically.
 
> [!WARNING]
> This is my first rice and still a work in progress. The package list may include things you don't need, and some configs still have leftovers from the dotfiles I started from. Read before you copy, and **back up your own configs first**.
 
## Contents
 
- [New to this? Start here](#new-to-this-start-here)
- [What's included](#whats-included)
- [Screenshots](#screenshots)
- [First steps on the desktop](#first-steps-on-the-desktop)
- [Theming](#theming)
- [Troubleshooting](#troubleshooting)
- [Dependency reference](#dependency-reference)
- [Known gaps](#known-gaps)
 
## New to this? Start here
 
| Term | Meaning |
| --- | --- |
| **Dotfiles** | Configuration files, often hidden files starting with a `.` |
| **Rice** | A customized desktop setup |
| **Hyprland** | The program that draws and arranges your windows (a Wayland compositor) |
| **AUR** | Arch User Repository: community packages outside the official repositories |
| **`SUPER` key** | Usually the Windows key |
 
To use these configs, you'll want:
 
- A working Arch Linux install with internet access
- Basic comfort running commands in a terminal
- Hyprland **0.55 or newer**, because this setup is configured in Lua
 
If you're new to Hyprland, keep the [Hyprland wiki](https://wiki.hypr.land/) open alongside this guide.
 
## What's included
 
| Component | Purpose |
| --- | --- |
| [Hyprland](config/hypr/) | Window management, keybindings, and scripts |
| [Matugen](config/matugen/) | Colour generation and application theming |
| [Kitty](config/kitty/) | Terminal |
| [Rofi](config/rofi/) | App launcher and picker menus |
| [Wlogout](config/wlogout/) | Power and session menu |
| [SwayNC](config/swaync/) | Notifications |
| [Hyprlock](config/hyprlock/) | Lock screen assets (config is in `config/hypr/hyprlock.conf`) |
| [GTK 3](config/gtk-3.0/) / [GTK 4](config/gtk-4.0/) | Application theming |
| [Yazi](config/yazi/) | Terminal file manager |
| [Btop](config/btop/) / [htop](config/htop/) | System monitors |
| [Fastfetch](config/fastfetch/) | System information display |
| [Swappy](config/swappy/) | Screenshot annotation |
 
Files under `config/` belong in `~/.config/`. Several folders have their own README with more detail.

## Screenshots

![btop system monitor next to an editor window](readme-assets/workspace.png)

*Workspace: btop (matugen theme) beside an editor.*

![wallpaper picker menu](readme-assets/wallpaper-picker.png)

*Wallpaper picker (`SUPER + CTRL + W`): pick an image and the colours regenerate.*

## First steps on the desktop
 
Try these first:
 
| Keys | Action |
| --- | --- |
| `SUPER + T` | Open a terminal |
| `ALT + SPACE` | Open the app launcher |
| `SUPER + E` | Open the file manager |
| `SUPER + B` | Open the browser |
| `SUPER + CTRL + W` | Change wallpaper |
| `SUPER + SHIFT + W` | Change colour scheme |
| `SUPER + L` | Lock the screen |
| `SUPER + CTRL + Q` | Open the power menu |
 
Screenshots:
 
| Keys | Action |
| --- | --- |
| `PRINT` | Capture the full screen |
| `SUPER + SHIFT + S` | Capture an area |
| `SUPER + PRINT` | Open the screenshot menu |
 
See [keybinding.lua](config/hypr/keybinding.lua) for the full list, including window and workspace movement, monitor focus, Fn keys, and the passthrough submap.
 
## Theming
 
Changing the wallpaper or colour scheme regenerates the registered application themes. See the [Matugen documentation](config/matugen/README.md) for template mappings, generated files, and reload behaviour.
 
## Troubleshooting
 
| Problem | What to check |
| --- | --- |
| No wallpaper or colours | Make sure `~/wallpaper/` has an image, then run `~/.config/hypr/scripts/wallpaper.sh init` |
| Terminal won't start properly | Check that the shell set in `kitty.conf` is installed |
| Icons show as boxes | Install the fonts listed in the [Dependency reference](#dependency-reference) |
| `SUPER + B` does nothing | Set `$BROWSER` in `keybinding.lua` to a browser you have |
| `SUPER + CTRL + Q` does nothing | Install `wlogout` |
| `SUPER + SHIFT + B` does nothing | Expected for now: see [Known gaps](#known-gaps) |
 
## Dependency reference
 
What each package is for. Most are in the official repositories. These need the AUR or a manual install:
 
- `wlogout`: the power menu
- `helium-browser`: my browser. Set your own as `$BROWSER` in `keybinding.lua`
- **Bibata Modern Classic** cursor theme: goes in `~/.local/share/icons/` ([details](config/gtk-3.0/README.md))
 
<details>
<summary>Show packages by purpose</summary>
 
- **Session:** `hyprland` (scripts also call `hyprctl`), `hyprlock`, `hypridle`, `polkit-kde-agent` (authentication prompts, started in `autostart.lua`), `dbus`, and `xdg-desktop-portal-hyprland` (recommended portal support).
- **Wallpaper and colour:** `matugen`, `awww` (current engine, `WALLPAPER_ENGINE` in `environment.lua`), `hyprpaper` (alternative engine), `imagemagick` (blurred and square wallpapers), and `jq`.
- **Notifications, clipboard, and on-screen display:** `swaync`, `swayosd` (brightness, volume, Caps Lock), `cliphist`, `wl-clipboard`, and `libnotify`.
- **Launchers and menus:** `rofi`, `wlogout`.
- **Screenshots:** `grim`, `slurp`, `swappy`.
- **Terminal and shell:** `kitty` and `fish` (the shell set in `kitty.conf`). `fastfetch` is optional.
- **Applications:** `nautilus`, `nano` (Yazi's editor), `yazi`, `btop`, `htop`.
- **File-manager helpers:** `xdg-utils`, `fd`, `ripgrep`.
- **GTK sync:** `glib2` (`gsettings`, used by `gtk.sh`), `gsettings-desktop-schemas`, `adw-gtk-theme` (provides `adw-gtk3-dark`), and `papirus-icon-theme`.
- **Fonts:** FiraCode Nerd Font (including the Propo variant for Hyprlock), Fira Sans (Rofi), Roboto (SwayNC and GTK), and Symbols Nerd Font (SwayNC icons; family order matters, see the [SwayNC README](config/swaync/README.md)).
 
</details>
 
## Some leftover stuff that I will continue to improve on
 
Some stuff point at things that aren't in this repository. You can ignore them unless you want those features.
 
- **Waybar:** `autostart.lua`, `wallpaper.sh`, and `SUPER + SHIFT + B` reference `~/.config/waybar/launch.sh`, and matugen has a Waybar template (output `~/.cache/colors-waybar.css`). No Waybar config is included, so add your own or remove the references.
- **Fish:** Kitty opens `fish` (see `shell` in `kitty.conf`), but no fish config is included, so fish runs with its defaults. Add your own `~/.config/fish/config.fish` if you want one.
- **Home paths:** the fastfetch logo path points at `/home/keita/.config/fastfetch/logo.txt`. Change it to your own home directory.
- **SDDM:** `wallpaper.sh` copies `~/.config/sddm/` and updates an installed SDDM `silent` theme. It skips this quietly if they are absent.

I plan to keep refining this setup, an installation guide is (hopefully) soon.
 