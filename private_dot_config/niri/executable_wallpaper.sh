#!/bin/bash
WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
mkdir -p "$WALLPAPER_DIR"

case "$1" in
random)
    find "$WALLPAPER_DIR" -type f,l \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" \) |
        shuf -n1 | xargs -d '\n' -r awww img --transition-type fade
    ;;
select)
    selected=$(find "$WALLPAPER_DIR" -type f,l \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" \) |
        sort | fzf --preview 'chafa {}' --preview-window=up:70%)
    [[ -n "$selected" ]] && awww img "$selected" --transition-type fade
    ;;
*)
    echo "Usage: $0 {random|select}"
    exit 1
    ;;
esac
