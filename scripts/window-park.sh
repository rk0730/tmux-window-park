#!/bin/sh

action=$1
current_session=$2
storage_name=$(tmux show-options -gqv @window-park-session)
storage_name=${storage_name:-__tmux_window_park}

get_storage() {
  storage_session=$(tmux display-message -p -t "=$storage_name:" '#{session_id}' 2>/dev/null) || return 1
  [ -n "$storage_session" ] || return 1
  keeper_window=$(tmux show-options -qv -t "$storage_session" @window-park-keeper)
}

show_message() {
  tmux display-message -t "$current_session:" "tmux-window-park: $1"
}

case "$storage_name" in
  *[.:]*) show_message 'The storage session name cannot contain a period or colon'; exit 1 ;;
esac

park_window() {
  current_window=$1
  # Serialize the last-window check and creation of the shared storage session.
  tmux wait-for -L tmux-window-park || return 1
  trap 'tmux wait-for -U tmux-window-park' EXIT
  trap 'exit 1' HUP INT TERM

  if get_storage; then
    if [ "$current_session" = "$storage_session" ]; then
      show_message 'Already in the storage session'
      return 0
    fi
    if [ -z "$keeper_window" ]; then
      show_message "Session '$storage_name' already exists. Choose another @window-park-session"
      return 1
    fi
  fi

  windows=$(tmux list-windows -t "$current_session" -F '#{window_id}') || return 1
  case "$windows" in
    *'
'*) ;;
    *) show_message 'Cannot park the last window in a session'; return 0 ;;
  esac

  if [ -z "$storage_session" ]; then
    storage=$(tmux new-session -d -P -F '#{session_id}:#{window_id}' \
      -s "$storage_name" -n '_keeper' 'exec sleep 2147483647' \; \
      set-option -t "=$storage_name:" destroy-unattached off) || return 1
    storage_session=${storage%%:*}
    keeper_window=${storage#*:}
    tmux set-option -t "$storage_session" @window-park-keeper "$keeper_window" || return 1
  fi

  tmux move-window -d -s "$current_session:$current_window" -t "$storage_session:" || return 1
  if [ "$(tmux show-options -gqv @window-park-renumber)" = on ]; then
    tmux move-window -r -t "$current_session:" || return 1
  fi
  show_message "Parked in $storage_name"
}

unpark_window() {
  if ! get_storage; then
    printf 'No parked windows\n'
    sleep 1
    return 0
  fi
  if [ -z "$keeper_window" ]; then
    printf "Session '%s' already exists. Choose another @window-park-session.\n" "$storage_name"
    sleep 2
    return 1
  fi
  if [ "$current_session" = "$storage_session" ]; then
    printf 'Open the picker from the session where you want the window to appear.\n'
    sleep 2
    return 1
  fi
  if ! command -v fzf >/dev/null 2>&1; then
    printf 'Install fzf to choose a parked window.\n'
    sleep 2
    return 1
  fi

  tab=$(printf '\t')
  windows=$(tmux list-windows -t "$storage_session" -f "#{!=:#{window_id},$keeper_window}" \
    -F "#{window_id}${tab}#{window_name}  #{pane_current_path}  [#{pane_current_command}]") || return 1
  if [ -z "$windows" ]; then
    printf 'No parked windows\n'
    sleep 1
    return 0
  fi

  selected=$(printf '%s\n' "$windows" | FZF_DEFAULT_OPTS= FZF_DEFAULT_OPTS_FILE= \
    fzf --reverse --prompt='unpark> ' --delimiter="$tab" --with-nth=2..) || return 0
  target_window=${selected%%"$tab"*}
  case "$target_window" in
    @[0-9]*) ;;
    *) return 1 ;;
  esac
  case "${target_window#@}" in
    *[!0-9]*) return 1 ;;
  esac

  if ! tmux move-window -s "$storage_session:$target_window" -t "$current_session:"; then
    show_message 'Could not unpark the selected window'
    return 1
  fi
}

case "$action" in
  park) park_window "$3" ;;
  open-picker) tmux display-popup -c "$3" -E /bin/sh "$0" unpark "$current_session" ;;
  unpark) unpark_window ;;
esac
