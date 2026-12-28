#!/bin/bash

script_dir="$(cd "$(dirname "$0")" && pwd)"

# Load environment variables
source "${script_dir}/lib/env.sh"

# Cache file for holding the current wallpaper
cache_file="$HOME/.cache/current_wallpaper"
blurred="$HOME/.cache/blurred_wallpaper.png"
square="$HOME/.cache/square_wallpaper.png"
rasi_file="$HOME/.cache/current_wallpaper.rasi"

# Use blur settings from env
blur="$BLUR"

# Fallback wallpaper: prefer ~/wallpaper/default.jpg (see lib/env.sh),
# otherwise fall back to the first image found in ~/wallpaper
default_wallpaper="$DEFAULT_WALLPAPER"
if [ ! -f "$default_wallpaper" ]; then
    default_wallpaper=$(find "$USER_WALLPAPERS" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | sort | head -n 1)
fi

# Create cache file if not exists
if [ ! -f $cache_file ] ;then
    touch $cache_file
    echo "$default_wallpaper" > "$cache_file"
fi

# Create rasi file if not exists
if [ ! -f $rasi_file ] ;then
    touch $rasi_file
    echo "* { current-image: url(\"$default_wallpaper\", height); }" > "$rasi_file"
fi

current_wallpaper=$(cat "$cache_file")

case $1 in

    # Load wallpaper from .cache of last session
    "init")
        sleep 1
        if [ -n "$current_wallpaper" ] && [ -f "$current_wallpaper" ]; then
            wallpaper=$current_wallpaper
        elif [ -n "$default_wallpaper" ]; then
            wallpaper=$default_wallpaper
        else
            wallpaper=$(find ~/wallpaper/ -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | shuf -n 1)
        fi
    ;;

    # Select wallpaper with rofi
    "select")
        sleep 0.2
        selected=$( find "$HOME/wallpaper" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) -exec basename {} \; | sort -V | while read rfile
        do
            echo -en "$rfile\x00icon\x1f$HOME/wallpaper/${rfile}\n"
        done | rofi -dmenu -i -replace -config ~/.config/rofi/config-wallpaper.rasi)
        if [ ! "$selected" ]; then
            echo "No wallpaper selected"
            exit
        fi
        wallpaper="$HOME/wallpaper/$selected"
    ;;

    # Change color scheme only (keep current wallpaper)
    "scheme")
        sleep 0.2
        if [ ! -f $cache_file ]; then
            echo "No current wallpaper found"
            exit 1
        fi
        wallpaper=$current_wallpaper

        scheme_selected=$(echo -e "content (default)\nmonochrome (b&w)\nneutral\nvibrant\ntonal-spot\nexpressive\nfidelity\nfruit-salad\nrainbow" | rofi -dmenu -i -p "Select color scheme" -config ~/.config/rofi/config-scheme.rasi)
        if [ ! "$scheme_selected" ]; then
            echo "No scheme selected"
            exit
        fi
        # Extract scheme name (first word before space or parenthesis)
        scheme_arg=$(echo "$scheme_selected" | awk '{print $1}')
        # Override $2 with selected scheme
        set -- "$1" "$scheme_arg"
    ;;

    # Randomly select wallpaper
    *)
        wallpaper=$(find ~/wallpaper/ -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | shuf -n 1)
    ;;

esac

# -----------------------------------------------------
# Save wallpaper path and generate colors with matugen
# -----------------------------------------------------
echo "$wallpaper" > "$cache_file"
echo ":: Wallpaper: $wallpaper"

# Set color scheme type (default: scheme-content)
# Usage: wallpaper.sh [command] [scheme-type]
# Available types: content, monochrome, neutral, tonal-spot, vibrant, expressive, fidelity, fruit-salad, rainbow
scheme_type="${2:-content}"

# Map short names to full scheme names
case "$scheme_type" in
    mono|monochrome) scheme_type="monochrome" ;;
    neutral) scheme_type="neutral" ;;
    content) scheme_type="content" ;;
    tonal|tonal-spot) scheme_type="tonal-spot" ;;
    vibrant) scheme_type="vibrant" ;;
    expressive) scheme_type="expressive" ;;
    fidelity) scheme_type="fidelity" ;;
    fruit-salad) scheme_type="fruit-salad" ;;
    rainbow) scheme_type="rainbow" ;;
    *) scheme_type="content" ;;
esac

echo ":: Using color scheme: scheme-$scheme_type"
matugen image "$wallpaper" --type "scheme-$scheme_type" --prefer saturation

# ----------------------------------------------------- 
# get wallpaper image name
# ----------------------------------------------------- 
newwall=$(echo $wallpaper | sed "s|$HOME/wallpaper/||g")

# -----------------------------------------------------
# Set the new wallpaper
# -----------------------------------------------------
# Random transition type for awww
transition_types=("simple" "fade" "left" "right" "top" "bottom" "wipe" "wave" "grow" "center" "outer")
transition_type="${transition_types[$RANDOM % ${#transition_types[@]}]}"

if [ "$WALLPAPER_ENGINE" == "awww" ] ;then
    # awww
    echo ":: Using awww with transition: $transition_type"
    # Get all connected monitors
    monitors=$(hyprctl monitors -j | jq -r '.[].name' | tr '\n' ',' | sed 's/,$//')
    awww img $wallpaper \
        --outputs "$monitors" \
        --transition-bezier .43,1.19,1,.4 \
        --transition-fps=60 \
        --transition-type=$transition_type \
        --transition-duration=0.7 \
        --transition-pos "$( hyprctl cursorpos )"
elif [ "$WALLPAPER_ENGINE" == "hyprpaper" ] ;then
    # hyprpaper
    echo ":: Using hyprpaper"
    killall hyprpaper
    cat > "$HOME/.config/hypr/hyprpaper.conf" <<EOF
# Preload Wallpapers
preload = $wallpaper

# Set Wallpapers
wallpaper = ,$wallpaper

# Disable Splash
splash = false
EOF
    hyprpaper &
else
    echo ":: Wallpaper Engine disabled"
fi

# ----------------------------------------------------- 
# Reload waybar with new colors
# -----------------------------------------------------
setsid ~/.config/waybar/launch.sh > /dev/null 2>&1 &

if [ "$1" == "init" ] ;then
    echo ":: Init"
else
    sleep 1
    notify-send "Wallpaper" "Applying $newwall..." -h int:value:10 -h string:x-canonical-private-synchronous:wallpaper
fi

# -----------------------------------------------------
# Create blurred and square wallpapers (optimized with caching)
# -----------------------------------------------------
if [ "$1" != "init" ] ;then
    notify-send "Wallpaper" "Processing..." -h int:value:40 -h string:x-canonical-private-synchronous:wallpaper
fi

# Generate hash for caching
wallpaper_hash=$(md5sum "$wallpaper" | cut -d' ' -f1)
cached_blur="$HOME/.cache/wallpaper_blur_${wallpaper_hash}.png"
cached_square="$HOME/.cache/wallpaper_square_${wallpaper_hash}.png"

# Check if cached versions exist
if [[ -f "$cached_blur" && -f "$cached_square" ]]; then
    echo ":: Using cached versions"
    cp "$cached_blur" "$blurred"
    cp "$cached_square" "$square"
else
    echo ":: Generating new versions"

    # Run imagemagick operations in parallel with optimized settings
    {
        if [ ! "$blur" == "0x0" ] ;then
            magick "$wallpaper" -filter box -quality 85 -resize 75% -blur $blur "$blurred"
            echo ":: Created blurred version"
        else
            magick "$wallpaper" -filter box -quality 85 -resize 75% "$blurred"
            echo ":: Created resized version"
        fi
        # Cache the result
        cp "$blurred" "$cached_blur"
    } &

    {
        magick "$wallpaper" -filter box -quality 85 -gravity Center -extent 1:1 "$square"
        echo ":: Created square version"
        # Cache the result
        cp "$square" "$cached_square"
    } &

    # Wait for both operations to complete
    wait
    echo ":: Image processing complete"
fi

if [ "$1" != "init" ] ;then
    notify-send "Wallpaper" "Finalizing..." -h int:value:75 -h string:x-canonical-private-synchronous:wallpaper
fi

# -----------------------------------------------------
# Write selected wallpaper into .cache files
# -----------------------------------------------------
echo "$wallpaper" > "$cache_file"
echo "* { current-image: url(\"$blurred\", height); }" > "$rasi_file"

# -----------------------------------------------------
# Send notification
# -----------------------------------------------------

if [ "$1" == "init" ] ;then
    echo ":: Init"
else
    notify-send "Wallpaper" "Applied $newwall" -h int:value:100 -h string:x-canonical-private-synchronous:wallpaper
fi

# -----------------------------------------------------
# Set SDDM wallpaper (async - runs in background)
# -----------------------------------------------------
if [ "$1" == "init" ] ;then
    echo ":: Skipping SDDM wallpaper update on init"
else
    {
        echo ":: Setting SDDM wallpaper (background)"

        # Create SDDM config directory if it doesn't exist
        if [ ! -d /etc/sddm.conf.d/ ]; then
            sudo mkdir -p /etc/sddm.conf.d 2>/dev/null
        fi

        # Copy SDDM config
        sudo cp "$HOME/.config/sddm/sddm.conf" /etc/sddm.conf.d/ 2>/dev/null

        # Update the SDDM 'silent' theme only if it is installed
        if [ -d /usr/share/sddm/themes/silent ]; then
            # Get file extension
            extension="${wallpaper##*.}"

            # Copy current wallpaper to SDDM theme
            sudo cp "$wallpaper" /usr/share/sddm/themes/silent/Backgrounds/current_wallpaper.$extension

            # Update theme.conf
            sudo cp "$HOME/.config/sddm/theme.conf" /usr/share/sddm/themes/silent/
            sudo sed -i 's/CURRENTWALLPAPER/'"current_wallpaper.$extension"'/' /usr/share/sddm/themes/silent/theme.conf

            echo ":: SDDM wallpaper updated"
        else
            echo ":: SDDM 'silent' theme not found in /usr/share/sddm/themes - skipping theme wallpaper update"
        fi
    } &
    disown
fi

echo "DONE!"
