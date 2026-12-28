# matugen

Generates colour palettes from the current wallpaper and applies them across the desktop environment.

Invoked by `~/.config/hypr/scripts/wallpaper.sh`:

```bash
matugen image "$wallpaper" --type "scheme-$scheme_type" --prefer saturation
```

Every wallpaper or colour-scheme change regenerates all registered templates.

## Templates

Templates are registered in `config.toml` and rendered from `templates/`.

| Template | Output | Consumer |
| --- | --- | --- |
| `kitty-colors.conf` | `~/.config/kitty/colors.conf` | kitty (post-hook: SIGUSR1 reload) |
| `colors.css` | `~/.cache/colors-waybar.css` | Waybar (`style.css` import) |
| `colors-rofi.rasi` | `~/.cache/colors-rofi.rasi` | Rofi configs (import) |
| `colors-wlogout.css` | `~/.cache/colors-wlogout.css` | wlogout (`style.css` import) |
| `hyprlock-colors.conf` | `~/.cache/hyprlock-colors.conf` | Hyprlock (`~/.config/hypr/hyprlock.conf` source) |
| `swaync-style.css` | `~/.config/swaync/style.css` | SwayNC (post-hook: reload) |
| `gtk-3.0-colors.css` | `~/.config/gtk-3.0/colors.css` | GTK3 (post-hook: `gtk.sh` syncs settings) |
| `gtk-4.0-colors.css` | `~/.config/gtk-4.0/colors.css` | GTK4 |
| `colors-hyprland.lua` | `~/.cache/colors-hyprland.lua` | Hyprland (dofile + reload) |
| `btop.theme` | `~/.config/btop/themes/matugen.theme` | btop |
| `yazi-theme.toml` | `~/.config/yazi/theme.toml` | yazi |

**Notes:**
- SwayNC styling is generated. Edit `templates/swaync-style.css`, not the rendered output.
- GTK4 does not require a post-hook.

## Cache dependencies

<badge color="warning">Important</badge>

Several generated files are stored in `~/.cache` but are required by the desktop configuration at runtime.

- **Hyprland** loads `colors-hyprland.lua` through `dofile`.
- **Waybar, Rofi, wlogout, and Hyprlock** import generated colour files.
- **SwayNC** uses its generated stylesheet from `~/.config/swaync`.

Clearing `~/.cache` removes these files and breaks theming, including parts of the Hyprland configuration, until matugen regenerates them.

After clearing the cache, run matugen again using the current wallpaper. For example, re-run `wallpaper.sh select` or invoke matugen manually.

Run matugen once on a fresh install before expecting the colour integrations to work.

## Reload behaviour

Matugen uses `reload_apps = true` with kitty and GTK theme integration enabled.

Additional per-template `post_hook`s handle application-specific reloads:

| Application | Reload mechanism |
| --- | --- |
| kitty | SIGUSR1 |
| SwayNC | `swaync-client -rs && swaync-client -R` |
| GTK | `gtk.sh` syncs settings to gsettings |
| Hyprland | `hyprctl reload` |