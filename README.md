# tmux-window-park

[日本語](README_ja.md)

Move a running tmux window out of your tab list and bring it back into the session you are using. Its panes and their processes keep running in the same tmux server while it is parked.

## Install

Requires tmux 3.2 or newer and `fzf` on the tmux server’s `PATH`.

With [TPM](https://github.com/tmux-plugins/tpm), add this before the TPM initialization line in your tmux configuration. Press `prefix + I` to install.

```tmux
set -g @plugin 'rk0730/tmux-window-park'
```

For a local checkout, add the following line with your checkout path and reload your tmux configuration.

```tmux
run-shell '~/path/to/tmux-window-park/window-park.tmux'
```

## Use

- `prefix + h` parks the current window. A session must keep at least one window.
- `prefix + H` opens an `fzf` list with each parked window’s name, active pane directory, and command. Press Enter to bring the selected window into the current session, or Esc to cancel.

The parking session appears in `tmux list-sessions`. Killing it closes its parked windows, and stopping the tmux server ends their processes. Unparking adds the window at an available index in the current session.

## Configure

Put options before the plugin loads, then reload the tmux configuration. Omitted key options use `h` and `H` when those keys are free in the prefix table. A key set explicitly takes precedence over a binding already loaded for that key. Set either key option to `none` to disable that shortcut.

```tmux
set -g @window-park-key 'M-h'
set -g @window-unpark-key 'M-H'
set -g @window-park-session '__tmux_window_park'
```

The default storage session is `__tmux_window_park`. Pick a name unused by your ordinary sessions. To rename an existing parking session, rename it with `tmux rename-session` and update the option to match.
