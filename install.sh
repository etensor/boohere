#!/bin/sh
# ./install.sh [--default-terminal] | --uninstall
set -eu
cd "$(dirname "$0")"
data=${XDG_DATA_HOME:-$HOME/.local/share}
bin=$HOME/.local/bin
menus=$data/kio/servicemenus
icons=$data/icons/hicolor/scalable/apps
apps=$data/applications

case ${1:-} in
--uninstall)
    rm -f "$bin/boohere" "$menus"/boohere-*.desktop "$icons"/boohere-*.svg
    echo "Removed the menu entries. The default terminal setting, if you used it, is unchanged."
    echo "Ghostty's own menu entry stays hidden; re-enable it in Dolphin > Configure > Context Menu."
    exit ;;
--default-terminal|'') ;;
*) echo "usage: $0 [--default-terminal | --uninstall]" >&2; exit 2 ;;
esac

command -v ghostty >/dev/null || { echo "ghostty not found in PATH" >&2; exit 1; }
mkdir -p "$bin" "$menus" "$icons" "$apps"
install -m755 boohere "$bin/boohere"
install -m644 icons/*.svg "$icons/"
rm -f "$menus"/boohere-*.desktop

trim() { printf %s "$1" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'; }

# menu FILE PRIORITY: one service menu file, filled by add()
begin() {
    file=$menus/boohere-$1.desktop; priority=$2; actions=; body=
}
add() { # id label icon command
    actions="$actions$1;"
    body="$body
[Desktop Action $1]
Name=$2
Icon=$3
Exec=\"$bin/boohere\" %f $4
"
}
finish() {
    [ -n "$actions" ] || return 0
    {
        echo "[Desktop Entry]"
        echo "Type=Service"
        echo "MimeType=inode/directory;"
        echo "X-KDE-Protocols=file"
        echo "X-KDE-RequiredNumberOfUrls=1"
        [ -z "$priority" ] || echo "X-KDE-Priority=$priority"
        echo "Actions=$actions"
        printf '%s' "$body"
    } > "$file"
    chmod 755 "$file" # KDE ignores user service menus that aren't executable
}

for where in top actions; do
    if [ $where = top ]; then
        begin top TopLevel
        add boohere_00_ghostty "Open Ghostty Here" com.mitchellh.ghostty ""
    else
        begin actions ""
    fi
    n=10
    while IFS='|' read -r id label cmd icon place; do
        id=$(trim "$id")
        case $id in ''|\#*) continue ;; esac
        cmd=$(trim "$cmd")
        [ "$(trim "$place")" = $where ] || continue
        command -v "${cmd%% *}" >/dev/null || { echo "skipped $id (${cmd%% *} not installed)"; continue; }
        n=$((n + 1)) # KDE sorts by action id; number them to keep agents.conf order
        add "boohere_${n}_$id" "$(trim "$label")" "$(trim "$icon")" "$cmd"
        echo "added $id"
    done < agents.conf
    finish
done

# Ghostty ships its own "Open Ghostty Here" inside Actions; hide the duplicate.
kwriteconfig6 --file kservicemenurc --group Show --key RunGhosttyDir --type bool false

if [ "${1:-}" = --default-terminal ]; then
    install -m644 ghostty-here.desktop "$apps/"
    kwriteconfig6 --notify --file kdeglobals --group General --key TerminalApplication 'ghostty +new-window'
    kwriteconfig6 --notify --file kdeglobals --group General --key TerminalService ghostty-here.desktop
    echo "KDE's default terminal is now Ghostty, opened in the right folder"
fi
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1 || true
echo "Done. Reopen Dolphin to see the menu."
