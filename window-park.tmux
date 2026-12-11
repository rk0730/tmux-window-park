#!/usr/bin/env bash

plugin_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
script=${plugin_dir//\'/\'\\\'\'}/scripts/window-park.sh

bind_action() {
  local action=$1 option=$2 default_key=$3 note=$4 command=$5
  local key previous_key previous_binding existing_binding
  local active_option="@window-park-active-$action"

  key=$(tmux show-options -gqv "$option")
  previous_key=$(tmux show-options -gqv "$active_option")
  if [[ -n "$previous_key" && "$previous_key" != "${key:-$default_key}" ]]; then
    previous_binding=$(tmux list-keys -N -T prefix "$previous_key" 2>/dev/null)
    if [[ "$previous_binding" == *" $note" ]]; then
      tmux unbind-key -T prefix "$previous_key"
    fi
    tmux set-option -gu "$active_option"
  fi

  [[ "$key" == none ]] && return 0
  if [[ -z "$key" ]]; then
    key=$default_key
    existing_binding=$(tmux list-keys -T prefix "$key" 2>/dev/null)
    previous_binding=$(tmux list-keys -N -T prefix "$key" 2>/dev/null)
    if [[ -n "$existing_binding" && "$previous_binding" != *" $note" ]]; then
      tmux display-message "tmux-window-park: prefix + $key is already bound; set $option to use another key"
      return 0
    fi
  fi

  if [[ "$action" == park ]]; then
    tmux bind-key -T prefix -N "$note" -- "$key" run-shell "$command" || return
  else
    tmux bind-key -T prefix -N "$note" -- "$key" run-shell -b "$command" || return
  fi
  tmux set-option -g "$active_option" "$key"
}

bind_action park @window-park-key h 'tmux-window-park: park window' \
  "'/bin/sh' '$script' park '#{session_id}' '#{window_id}'"
bind_action unpark @window-unpark-key H 'tmux-window-park: unpark window' \
  "'/bin/sh' '$script' open-picker '#{session_id}' #{q:client_name}"
