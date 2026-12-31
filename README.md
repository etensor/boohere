# boohere 👻

**Right-click a folder in Dolphin, get Ghostty or your coding agent, right there.**

![Dolphin's context menu with Ghostty, Claude Code, Codex, OpenCode and Antigravity, and a New Ghostty Tab submenu listing every agent](docs/menu.png)

- **In the main menu, not buried under "Actions".** Ghostty, Claude Code, Codex, OpenCode and Antigravity are one click away. Hermes and GitHub Copilot sit in the Actions submenu.
- **Window or tab.** The main entries open a new window. **New Ghostty Tab** adds a tab to the Ghostty window you used last.
- **The right folder, every time.** Works on a folder or on the empty space inside one.
- **Quit the agent, keep the shell.** The window stays open in the same folder.
- **Only what you have.** Agents that aren't installed are left out of the menu.

## Install

Needs KDE Plasma 6 (Dolphin) and Ghostty 1.4. Older versions with `+new-window` work too, without the tab submenu.

```sh
git clone https://github.com/etensor/boohere
cd boohere
./install.sh
```

Then reopen Dolphin. No root needed; everything goes in your home folder. The installer also hides Ghostty's own "Open Ghostty Here" entry, so you don't see it twice.

Don't want the tab submenu? `./install.sh --no-tabs`.

### Does Dolphin open Ghostty in the wrong folder?

```sh
./install.sh --default-terminal
```

This makes Ghostty KDE's default terminal, and fixes Dolphin's built-in **Open Terminal Here** (Alt+Shift+F4).

KDE tells a terminal which folder to use only through the working directory it starts it in. `ghostty --gtk-single-instance=true` hands over to the Ghostty already running and that folder is lost, so you land wherever you were last. `ghostty +new-window` passes it along.

## Customize

Edit [`agents.conf`](agents.conf) and run `./install.sh` again:

```
# id  | menu label        | command           | icon           | where
claude | Claude Code Here | claude            | boohere-claude | top
resume | Claude, Continue | claude --continue | boohere-claude | top
```

`top` is the main menu and `actions` is the submenu. The order in the file is the order in the menu.

## Is it heavy?

No. Nothing runs in the background: the menu is a few text files, and every window and tab shares the one Ghostty process. A tab adds about 30 MB, much the same as a window. The agent you start in it is what takes memory.

## Uninstall

```sh
./install.sh --uninstall
```

## Credits

MIT licensed. Agent icons are adapted from [Lobe Icons](https://github.com/lobehub/lobe-icons) (MIT). Logos and names belong to their owners; this project is not affiliated with them, Ghostty or KDE.
