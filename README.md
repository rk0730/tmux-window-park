# tmux-window-park

[日本語](README_ja.md)

Move a running tmux window out of your tab list and bring it back into the session you are using. Its panes and their processes keep running in the same tmux server while it is parked.

## Install

Requires tmux 3.2 or newer and `fzf` on the tmux server’s `PATH`.

With [TPM](https://github.com/tmux-plugins/tpm), add this before the TPM initialization line in your tmux configuration. Press `prefix + I` to install.

```tmux
set -g @plugin 'rk0730/tmux-window-park'
```

## Use

- `prefix + h` parks the current window. A session must keep at least one window.
- `prefix + H` opens an `fzf` list with each parked window’s name, active pane directory, and command. Press Enter to bring the selected window into the current session, or Esc to cancel.

The parking session appears in `tmux list-sessions`. Killing it closes its parked windows, and stopping the tmux server ends their processes. Unparking adds the window at an available index in the current session.

## Configure

Add the options below before the plugin loads, then reload your tmux configuration. If you omit the key options, the plugin uses `h` and `H` when those keys are free in the prefix table. Set either key option to `none` to disable that shortcut.

```tmux
set -g @window-park-key 'M-h'
set -g @window-unpark-key 'M-H'
set -g @window-park-session '__tmux_window_park'
set -g @window-park-renumber 'on'
```

The default parking session name is `__tmux_window_park`. Choose a name that your regular sessions do not use. If a parking session already exists, rename it with `tmux rename-session` and update the option to match.

`@window-park-renumber` is `off` by default, so the remaining windows keep their numbers when you park a window. Set it to `on` to renumber the remaining windows in the source session in order after parking.
