#!/bin/sh
# ./install.sh [--no-tabs] [--default-terminal] | --uninstall
set -eu
cd "$(dirname "$0")"
data=${XDG_DATA_HOME:-$HOME/.local/share}
libdir=$data/boohere
menus=$data/kio/servicemenus
icons=$data/icons/hicolor/scalable/apps
apps=$data/applications

tabs=yes default_terminal=
for arg; do
    case $arg in
    --no-tabs) tabs= ;;
    --default-terminal) default_terminal=yes ;;
    --uninstall)
        rm -f "$menus"/boohere-*.desktop "$icons"/boohere-*.svg "$libdir/launch"
        rmdir "$libdir" 2>/dev/null || true
        echo "Removed the menu entries. The default terminal setting, if you used it, is unchanged."
        echo "Ghostty's own menu entry stays hidden; re-enable it in Dolphin > Configure > Context Menu."
        exit ;;
    *) echo "usage: $0 [--no-tabs] [--default-terminal] | --uninstall" >&2; exit 2 ;;
    esac
done

command -v ghostty >/dev/null || { echo "ghostty not found in PATH" >&2; exit 1; }
if [ -n "$tabs" ] && ! ghostty +help 2>&1 | grep -q -- '+new-tab'; then
    echo "This Ghostty has no +new-tab (needs 1.4): skipping the tab submenu"
    tabs=
fi
mkdir -p "$libdir" "$menus" "$icons" "$apps"
install -m755 launch "$libdir/launch"
install -m644 icons/*.svg "$icons/"
rm -f "$menus"/boohere-*.desktop
# Early versions installed a `boohere` command
if grep -qs '^# boohere DIR' "$HOME/.local/bin/boohere"; then rm -f "$HOME/.local/bin/boohere"; fi

trim() { printf %s "$1" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'; }

# One service menu file: begin, add entries, finish
begin() { # name window|tab [extra header lines]
    file=$menus/boohere-$1.desktop mode=$2 header=${3:-} actions='' body='' n=10
}
add() { # id label icon command
    n=$((n + 1)) # KDE sorts by action id; number them to keep our order
    actions="${actions}boohere_${mode}_${n}_$1;"
    body="$body
[Desktop Action boohere_${mode}_${n}_$1]
Name=$2
Icon=$3
Exec=\"$libdir/launch\" $mode %f $4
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
        [ -z "$header" ] || echo "$header"
        echo "Actions=$actions"
        printf '%s' "$body"
    } > "$file"
    chmod 755 "$file" # KDE ignores user service menus that aren't executable
}
add_agents() { # where ("top", "actions" or "any")
    while IFS='|' read -r id label cmd icon place; do
        id=$(trim "$id")
        case $id in ''|\#*) continue ;; esac
        cmd=$(trim "$cmd") label=$(trim "$label")
        [ "$1" = any ] || [ "$(trim "$place")" = "$1" ] || continue
        command -v "${cmd%% *}" >/dev/null || {
            [ "$1" = any ] || echo "skipped $id (${cmd%% *} not installed)"
            continue
        }
        [ "$mode" = window ] || label=${label% Here}
        add "$id" "$label" "$(trim "$icon")" "$cmd"
        [ "$1" = any ] || echo "added $id"
    done < agents.conf
}

begin top window "X-KDE-Priority=TopLevel"
add ghostty "Open Ghostty Here" com.mitchellh.ghostty ""
add_agents top
finish

begin actions window
add_agents actions
finish

if [ -n "$tabs" ]; then
    begin tabs tab "X-KDE-Priority=TopLevel
X-KDE-Submenu=New Ghostty Tab"
    add ghostty "Terminal" com.mitchellh.ghostty ""
    add_agents any
    finish
fi

# Ghostty ships its own "Open Ghostty Here" inside Actions; hide the duplicate.
kwriteconfig6 --file kservicemenurc --group Show --key RunGhosttyDir --type bool false

if [ -n "$default_terminal" ]; then
    install -m644 ghostty-here.desktop "$apps/"
    kwriteconfig6 --notify --file kdeglobals --group General --key TerminalApplication 'ghostty +new-window'
    kwriteconfig6 --notify --file kdeglobals --group General --key TerminalService ghostty-here.desktop
    echo "KDE's default terminal is now Ghostty, opened in the right folder"
fi
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1 || true
echo "Done. Reopen Dolphin to see the menu."
