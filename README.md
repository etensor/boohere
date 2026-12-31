# boohere 👻

**Right-click a folder in Dolphin, get Ghostty or your coding agent, right there.**

![Dolphin's context menu with Ghostty, Claude Code, Codex, OpenCode and Antigravity at the top level, and Hermes and GitHub Copilot under Actions](docs/menu.png)

- **In the main menu, not buried under "Actions".** Ghostty, Claude Code, Codex, OpenCode and Antigravity are one click away. Hermes and GitHub Copilot sit in the Actions submenu.
- **The right folder, every time.** Works on a folder or on the empty space inside one.
- **Quit the agent, keep the shell.** The window stays open in the same folder.
- **Only what you have.** Agents that aren't installed are left out of the menu.

## Install

Needs KDE Plasma 6 (Dolphin) and Ghostty with `+new-window` support. Developed on Ghostty 1.4 and Dolphin 26.12.

```sh
git clone https://github.com/etensor/boohere
cd boohere
./install.sh
```

Then reopen Dolphin. No root needed; everything goes in your home folder. The installer also hides Ghostty's own "Open Ghostty Here" entry, so you don't see it twice.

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

There is a command too:

```sh
boohere ~/code/my-app          # Ghostty in that folder
boohere ~/code/my-app codex    # Codex in that folder
```

## Uninstall

```sh
./install.sh --uninstall
```

## Credits

MIT licensed. Agent icons are adapted from [Lobe Icons](https://github.com/lobehub/lobe-icons) (MIT). Logos and names belong to their owners; this project is not affiliated with them, Ghostty or KDE.
