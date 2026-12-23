#!/usr/bin/env bash

clear_terminal_environment() {
  local target_session=${1:-}
  local variable
  local default_shell=${TMUX_SESSIONIZER_DEFAULT_SHELL:-}

  for variable in TERMINFO TERMINFO_DIRS TERMCAP; do
    tmux set-environment -g -r "$variable"
    if [[ -n $target_session ]]; then
      tmux set-environment -r -t "$target_session" "$variable"
    fi
  done

  if [[ -n $default_shell ]]; then
    tmux set-option -g default-shell "$default_shell"
    tmux set-environment -g SHELL "$default_shell"
    if [[ -n $target_session ]]; then
      tmux set-environment -t "$target_session" SHELL "$default_shell"
    fi
  fi
}

# Re-entered by nix develop so the tmux session can inherit the devshell
# environment. Session environment is used for every pane/window created later.
if [[ ${1:-} == --tmux-devshell ]]; then
  if [[ $# -ne 3 ]]; then
    printf 'tmux-sessionizer: invalid internal invocation\n' >&2
    exit 2
  fi

  selected=$2
  selected_name=$3
  cd "$selected"

  devshell_env=()
  while IFS= read -r -d '' env_entry; do
    env_name=${env_entry%%=*}
    [[ $env_name =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || continue
    case $env_name in
      TMUX|TMUX_PANE|TMUX_SESSIONIZER_DEFAULT_SHELL|TERM|TERMINFO|TERMINFO_DIRS|TERMCAP|LINES|COLUMNS|OLDPWD|_) continue ;;
      SHELL|PS1|PS2|PROMPT_COMMAND|INPUTRC|BASH_ENV|ENV|SHELLOPTS|BASHOPTS) continue ;;
    esac
    devshell_env+=("$env_entry")
  done < <(env -0)

  # Clean up servers started before this fix. New servers load the same removals
  # from tmux.conf before creating their first pane.
  if tmux list-sessions >/dev/null 2>&1; then
    clear_terminal_environment
  fi

  if [[ -z ${TMUX:-} ]]; then
    if tmux has-session -t="$selected_name" 2>/dev/null; then
      clear_terminal_environment "$selected_name"
      for env_entry in "${devshell_env[@]}"; do
        env_name=${env_entry%%=*}
        tmux set-environment -t "$selected_name" "$env_name" "${env_entry#*=}"
      done
      exec tmux attach-session -t "$selected_name"
    else
      tmux_args=()
      for env_entry in "${devshell_env[@]}"; do
        tmux_args+=(-e "$env_entry")
      done
      tmux new-session -d -s "$selected_name" -c "$selected" "${tmux_args[@]}"
      clear_terminal_environment "$selected_name"
      exec tmux attach-session -t "$selected_name"
    fi
  fi

  if ! tmux has-session -t="$selected_name" 2>/dev/null; then
    tmux_args=()
    for env_entry in "${devshell_env[@]}"; do
      tmux_args+=(-e "$env_entry")
    done
    tmux new-session -d -s "$selected_name" -c "$selected" "${tmux_args[@]}"
  else
    for env_entry in "${devshell_env[@]}"; do
      env_name=${env_entry%%=*}
      tmux set-environment -t "$selected_name" "$env_name" "${env_entry#*=}"
    done
  fi

  clear_terminal_environment "$selected_name"
  tmux switch-client -t "$selected_name"
  exit
fi

if [[ $# -eq 1 ]]; then
  selected=$1
else
  selected=$(
    {
      # The nixos-config checkout is always available to the sessionizer.
      [[ -d "$HOME/nixos-config" ]] && printf '%s\n' "$HOME/nixos-config"

      # Add one directory to search per line in this file.
      sessionizer_config="$HOME/.tmux-sessionizer"
      if [[ -f $sessionizer_config ]]; then
        while IFS= read -r directory || [[ -n $directory ]]; do
          # Ignore empty lines and comments.
          [[ -z $directory || $directory == \#* ]] && continue

          # Allow paths relative to the home directory in the config file.
          case $directory in
            \~/*) directory="$HOME/${directory:2}" ;;
            \$HOME/*) directory="$HOME/${directory:6}" ;;
          esac

          if [[ -d $directory ]]; then
            find "$directory" -mindepth 1 -maxdepth 1 -type d
          fi
        done < "$sessionizer_config"
      fi
    } | fzf
  )
fi

if [[ -z $selected ]]; then
  exit 0
fi

selected_name=$(basename "$selected" | tr . _)

if [[ -f "$selected/flake.nix" ]] && grep -r -q -E 'devShells?' \
  --include='*.nix' --exclude-dir=.git --exclude-dir=.direnv --exclude-dir=result "$selected"; then
  selected=$(cd "$selected" && pwd)
  exec nix develop "$selected" --command "$0" --tmux-devshell "$selected" "$selected_name"
fi

if tmux list-sessions >/dev/null 2>&1; then
  clear_terminal_environment
fi

if [[ -z ${TMUX:-} ]]; then
  if tmux has-session -t="$selected_name" 2>/dev/null; then
    clear_terminal_environment "$selected_name"
    exec tmux attach-session -t "$selected_name"
  else
    exec tmux new-session -s "$selected_name" -c "$selected"
  fi
fi

if ! tmux has-session -t="$selected_name" 2>/dev/null; then
  tmux new-session -d -s "$selected_name" -c "$selected"
else
  clear_terminal_environment "$selected_name"
fi

tmux switch-client -t "$selected_name"
