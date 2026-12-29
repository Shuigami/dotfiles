#!/bin/bash
# Rebuilds the GNOME Shell theme used by GDM with our wallpaper and colors.
# Installed root-owned in /usr/local/lib/gdm-theme by install.sh, and run again
# by a pacman hook whenever gnome-shell is upgraded.
#
# Usage: build.sh <gdm.css> <wallpaper.jpg> <input.gresource> <output.gresource>
set -euo pipefail

css=$1 wallpaper=$2 input=$3 output=$4
prefix=/org/gnome/shell/theme

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mapfile -t resources < <(gresource list "$input")
[ "${#resources[@]}" -gt 0 ] || { echo "Empty or unreadable theme: $input" >&2; exit 1; }

{
    echo '<?xml version="1.0" encoding="UTF-8"?>'
    echo "<gresources><gresource prefix=\"$prefix\">"
    for resource in "${resources[@]}"; do
        name=${resource#"$prefix"/}
        mkdir -p "$work/$(dirname "$name")"
        gresource extract "$input" "$resource" > "$work/$name"
        echo "<file>$name</file>"
    done
    echo '<file>gdm-wallpaper.jpg</file>'
    echo '</gresource></gresources>'
} > "$work/theme.gresource.xml"

cp "$wallpaper" "$work/gdm-wallpaper.jpg"
for sheet in "$work"/gnome-shell-{dark,light}.css; do
    [ -f "$sheet" ] && cat "$css" >> "$sheet"
done

glib-compile-resources --sourcedir="$work" --target="$work/out.gresource" "$work/theme.gresource.xml"

# Never install a theme that lost files along the way
[ "$(gresource list "$work/out.gresource" | wc -l)" -eq $((${#resources[@]} + 1)) ] \
    || { echo "Incomplete theme, nothing installed" >&2; exit 1; }

install -m 644 "$work/out.gresource" "$output.new"
mv -f "$output.new" "$output"
