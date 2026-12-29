#!/bin/bash
# Usage: sudo install.sh [theme]     theme GDM from ~/.config/themes/<theme> (default: dune)
#        sudo install.sh --restore   put the original GDM look back
set -euo pipefail

here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
target=${GDM_THEME_TARGET:-/usr/share/gnome-shell/gnome-shell-theme.gresource}
dest=${GDM_THEME_DEST:-/usr/local/lib/gdm-theme}
hook=${GDM_THEME_HOOK:-/etc/pacman.d/hooks/gdm-theme.hook}
monitors=${GDM_THEME_MONITORS:-/etc/xdg/monitors.xml}

[ -w "$(dirname "$target")" ] || { echo "Run this with sudo." >&2; exit 1; }

if [ "${1:-}" = --restore ]; then
    rm -f "$hook"
    [ -f "$dest/original.gresource" ] || { echo "Nothing to restore."; exit 0; }
    install -m 644 "$dest/original.gresource" "$target"
    if [ -f "$dest/monitors.xml" ] && cmp -s "$dest/monitors.xml" "$monitors"; then rm -f "$monitors"; fi
    rm -rf "$dest"
    echo "Original GDM theme restored."
    exit 0
fi

theme_dir=$here/../../themes/${1:-dune}
[ -f "$theme_dir/colors.txt" ] || { echo "Unknown theme: ${1:-dune}" >&2; exit 1; }

install -d -m 755 "$dest"
install -m 755 "$here/build.sh" "$dest/build.sh"

# Fill the @color@ placeholders
css=$(<"$here/gdm.css")
while IFS=': ' read -r key value; do
    [[ $value =~ ^#[0-9a-fA-F]{6}$ ]] || continue
    css=${css//"@$key@"/$value}
    css=${css//"@$key-rgb@"/$((16#${value:1:2})), $((16#${value:3:2})), $((16#${value:5:2}))}
done < "$theme_dir/colors.txt"
if grep -q '@[a-z-]*@' <<< "$css"; then echo "Missing color in $theme_dir/colors.txt" >&2; exit 1; fi
printf '%s\n' "$css" > "$dest/gdm.css"

magick "$theme_dir/wp.jpg" -resize '1920x1080^' -gravity center -extent 1920x1080 -quality 92 "$dest/wallpaper.jpg"
chmod 644 "$dest/gdm.css" "$dest/wallpaper.jpg"

# Keep the pristine theme: an upgraded gnome-shell brings a new one
cat > "$dest/apply.sh" <<EOF
#!/bin/bash
set -euo pipefail
if ! gresource list '$target' | grep -q gdm-wallpaper; then
    install -m 644 '$target' '$dest/original.gresource'
fi
'$dest/build.sh' '$dest/gdm.css' '$dest/wallpaper.jpg' '$dest/original.gresource' '$target'
EOF
chmod 755 "$dest/apply.sh"
"$dest/apply.sh"

# Keep the login screen at 100 %, unless someone else already configured it
if [ ! -e "$monitors" ] || cmp -s "$dest/monitors.xml" "$monitors"; then
    if python3 "$here/monitors.py" > "$dest/monitors.xml.new"; then
        mv -f "$dest/monitors.xml.new" "$dest/monitors.xml"
        chmod 644 "$dest/monitors.xml"
        install -D -m 644 "$dest/monitors.xml" "$monitors"
    else
        rm -f "$dest/monitors.xml.new"
    fi
else
    echo "$monitors already exists: login screen size left alone." >&2
fi

install -d -m 755 "$(dirname "$hook")"
cat > "$hook" <<EOF
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = gnome-shell

[Action]
Description = Applying the GDM theme...
When = PostTransaction
Exec = $dest/apply.sh
EOF

echo "GDM theme '${1:-dune}' installed. It shows at the next login."
echo "Undo with: sudo $here/install.sh --restore"
