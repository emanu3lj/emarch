# panecd: cd every other pane in the current tmux window to this pane's directory.
# Only panes sitting at a shell prompt are touched; panes running a program
# (nvim, a server, ...) are skipped so keystrokes don't land in them.
panecd() {
  if [[ -z $TMUX ]]; then
    echo "panecd: not inside tmux" >&2
    return 1
  fi

  local dir pane cmd
  dir=$(printf '%q' "$PWD")

  while read -r pane cmd; do
    [[ $pane == "$TMUX_PANE" ]] && continue
    case $cmd in
      bash | zsh | fish | sh)
        # C-u clears anything half-typed; the leading space keeps the cd out
        # of history (HISTCONTROL=ignoreboth).
        tmux send-keys -t "$pane" C-u " cd -- $dir" Enter
        ;;
      *)
        echo "panecd: skipped $pane (running $cmd)" >&2
        ;;
    esac
  done < <(tmux list-panes -t "$TMUX_PANE" -F '#{pane_id} #{pane_current_command}')
}
