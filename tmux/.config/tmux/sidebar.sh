#!/usr/bin/env bash
# Session sidebar: a narrow pane down the left of every tmux window that lists
# all sessions. Hooks in tmux.conf run `sync`; the pane itself runs `render`.
#
#   sidebar.sh sync [window]    add, fix or prune the sidebar of one window
#   sidebar.sh toggle [window]  turn sidebars off / back on everywhere
#   sidebar.sh render           the program running inside the sidebar pane
#
# Inside the sidebar: j/k or arrows + Enter, 1-9, or a mouse click switches
# session. Esc or q gives focus back to the pane you came from.
# Width: `set -g @sidebar-width 24` in tmux.conf.

set -u
SELF=$0
HEADER=2 # rows above the first session: title + blank line

width() {
  local w
  w=$(tmux show -gqv @sidebar-width)
  echo "${w:-24}"
}

# The window's top-level columns, left to right: "<pane> <width>", where
# <pane> spans the column's full width (so resize-pane -x on it resizes the
# whole column), or "-" when no single pane does (e.g. a tiled grid).
columns() {
  # tmux 3.8 reports the layout as JSON: t = p(ane) / h(orizontal) / v(ertical).
  # A pane directly inside a vertical stack spans that stack's full width.
  tmux display -p -t "$1" '#{window_layout}' |
    jq -r '.L | select(.t == "h") | .c[] | "\(
      if .t == "p" then .I
      elif .t == "v" then ([.c[] | select(.t == "p") | .I][0] // "-")
      else "-" end) \(.w)"'
}

# Set the sidebar to $3 columns and rescale the columns to its right so they
# keep their proportions. A bare resize-pane would give the whole difference
# to the first one, and every terminal resize would skew the layout further.
fit() {
  local win=$1 bar=$2 w=$3 ww=$4 id cw i n total=0 avail
  local -a ids=() widths=() cmd=(resize-pane -t "$bar" -x "$w")
  [[ $(tmux show -wqv -t "$win" @sidebar-stuck) == "$ww" ]] && return 0
  while read -r id cw; do ids+=("$id") widths+=("$cw"); done < <(columns "$win")
  n=${#ids[@]}
  if [[ ${ids[0]:-} == "$bar" ]] && ((n > 2)) && [[ " ${ids[*]:1:n-2} " != *' - '* ]]; then
    for ((i = 1; i < n; i++)); do total=$((total + widths[i])); done
    avail=$((total + widths[0] - w))
    # Left to right; each resize takes from / gives to the next column, and
    # the last one gets whatever is left.
    for ((i = 1; i < n - 1; i++)); do
      cmd+=(';' resize-pane -t "${ids[i]}" -x $(((widths[i] * avail + total / 2) / total)))
    done
  fi
  tmux "${cmd[@]}"
  # Every resize fires window-layout-changed, which runs sync again. If the
  # width can't be reached (columns at their minimum) that never ends, so give
  # up on this window until its size changes.
  [[ $(tmux display -p -t "$bar" '#{pane_width}') == "$w" ]] ||
    tmux set -wq -t "$win" @sidebar-stuck "$ww"
}

sync() {
  local win=${1:-} out row cmd ww=0 zoomed=0 visible=0 panes=0 w id pw pid left full keep='' kw=0 kpid=''
  [[ -n $win ]] || win=$(tmux display -p '#{window_id}' 2>/dev/null) || return 0

  # Several hooks fire per event (switch session = session change + resize).
  # Take turns, so two of them can't both see "no sidebar" and add one each.
  # Safe because tmux runs the hooks with `run-shell -b` and never waits on us.
  exec 9>"${XDG_RUNTIME_DIR:-/tmp}/tmux-sidebar.lock"
  flock -w 2 9 || return 0

  # One snapshot of the window. Hooks run concurrently, so the pane count and
  # the sidebar list must come from the same call or they can disagree.
  out=$(tmux list-panes -t "$win" -F '#{window_width} #{window_zoomed_flag} #{&&:#{session_attached},#{window_active}} #{pane_id} #{pane_width} #{pane_pid} #{pane_at_left} #{&&:#{pane_at_top},#{pane_at_bottom}}	#{pane_start_command}' 2>/dev/null) || return 0
  local -a found=()
  while IFS=$'\t' read -r row cmd; do
    read -r ww zoomed visible id pw pid left full <<<"$row"
    panes=$((panes + 1))
    [[ $cmd == *'sidebar.sh render'* ]] && found+=("$id $pw $pid $left $full")
  done <<<"$out"

  # The last real pane closed: don't leave the sidebar alone in the window.
  if ((${#found[@]} > 0 && ${#found[@]} == panes)); then
    tmux kill-window -t "$win"
    return 0
  fi
  ((zoomed)) && return 0 # pane geometry means nothing while zoomed

  for row in "${found[@]}"; do
    read -r id pw pid left full <<<"$row"
    if [[ -z $keep && $left == 1 && $full == 1 ]]; then
      keep=$id kw=$pw kpid=$pid
    else
      # A duplicate from two hooks racing, or a layout moved it off the left
      # edge. Kill it; the code below puts a fresh one back.
      tmux kill-pane -t "$id"
    fi
  done

  [[ $(tmux show -gqv @sidebar) == off ]] && return 0
  w=$(width)
  if [[ -z $keep ]]; then
    # Only windows someone is looking at; the rest get theirs when visited.
    # Created lazily so tmuxp can lay out its panes first.
    ((visible && ww >= 3 * w)) &&
      tmux split-window -hbdf -l "$w" -t "$win" -c '#{pane_current_path}' "$SELF render"
  elif ((kw != w)); then
    # In a narrow terminal, let tmux scale it like any other pane instead.
    ((ww >= 3 * w)) && fit "$win" "$keep" "$w" "$ww"
  elif ((visible)); then
    kill -USR1 "$kpid" 2>/dev/null # just switched here: redraw now
  fi
  return 0
}

toggle() {
  if [[ $(tmux show -gqv @sidebar) == off ]]; then
    tmux set -g @sidebar on
    sync "${1:-}"
  else
    tmux set -g @sidebar off
    tmux list-panes -a -F '#{pane_id}	#{pane_start_command}' |
      while IFS=$'\t' read -r id cmd; do
        [[ $cmd == *'sidebar.sh render'* ]] && tmux kill-pane -t "$id"
      done
  fi
}

# --- render -----------------------------------------------------------------

names=() counts=() cur='' sel=-1 visible=1 last=''

draw() {
  local out pw ph active i num nw row pre frame
  out=$(tmux list-sessions -F '#{session_name}:#{session_windows}' \; \
    display -p -t "$TMUX_PANE" '#{session_name}:#{pane_width}:#{pane_height}:#{pane_active}:#{&&:#{session_attached},#{window_active}}' 2>/dev/null) ||
    exit 0 # server gone

  local -a lines
  mapfile -t lines <<<"$out"
  IFS=: read -r cur pw ph active visible <<<"${lines[-1]}"
  unset 'lines[-1]'
  names=() counts=()
  for row in "${lines[@]}"; do # session names can't contain ':'
    names+=("${row%%:*}")
    counts+=("${row##*:}")
  done

  # The cursor only shows while the sidebar has focus, starting on this session.
  if ((!active)); then
    sel=-1
  elif ((sel < 0)); then
    for i in "${!names[@]}"; do [[ ${names[i]} == "$cur" ]] && sel=$i; done
  fi
  ((sel >= ${#names[@]})) && sel=$((${#names[@]} - 1))

  nw=$((pw - 7))
  ((nw < 1)) && nw=1
  frame=$'\e[1;90m SESSIONS\e[0m\e[K\n\e[K\n'
  for i in "${!names[@]}"; do
    ((i >= ph - HEADER)) && break
    num=' '
    ((i < 9)) && num=$((i + 1))
    pre=''
    ((i == sel)) && pre=$'\e[7m'
    if [[ ${names[i]} == "$cur" ]]; then
      printf -v row '%s\e[1;34m▌%s %-*.*s %2s \e[0m' "$pre" "$num" "$nw" "$nw" "${names[i]}" "${counts[i]}"
    else
      printf -v row '%s \e[90m%s\e[39m %-*.*s \e[90m%2s\e[39m \e[0m' "$pre" "$num" "$nw" "$nw" "${names[i]}" "${counts[i]}"
    fi
    frame+=$row$'\e[K\n'
  done
  frame=${frame%$'\n'} # no newline after the last row, or the pane scrolls

  if [[ $frame != "$last" ]]; then
    printf '\e[H%s\e[J' "$frame"
    last=$frame
  fi
}

hand_back() {
  sel=-1
  tmux last-pane -t "$TMUX_PANE" 2>/dev/null || tmux select-pane -t "$TMUX_PANE" -R
}

pick() {
  (($1 >= 0 && $1 < ${#names[@]})) || return 0
  local target=${names[$1]}
  hand_back
  tmux switch-client -t "=$target"
}

move() {
  local n=${#names[@]}
  ((n)) || return 0
  ((sel < 0)) && sel=0
  sel=$(((sel + $1 + n) % n))
}

render() {
  local tty key k2 k3 c seq b x y
  tty=$(stty -g)
  stty -echo -icanon
  # Hide cursor, no line wrap, report focus changes and mouse clicks (SGR).
  printf '\e[?25l\e[?7l\e[?1004h\e[?1000h\e[?1006h'
  trap 'printf "\e[?25h\e[?7h\e[?1004l\e[?1000l\e[?1006l"; stty "$tty"' EXIT
  trap 'last=' WINCH USR1 # force a full redraw

  while :; do
    draw
    # Poll for session changes; slowly while nobody can see this pane.
    IFS= read -rsn1 -t "$( ((visible)) && echo 1 || echo 5)" key || continue
    case $key in
    j) move 1 ;;
    k) move -1 ;;
    '') pick "$sel" ;; # Enter
    [1-9]) pick $((key - 1)) ;;
    q) hand_back ;;
    $'\e')
      IFS= read -rsn1 -t 0.05 k2 || { hand_back; continue; } # bare Esc
      [[ $k2 == '[' ]] || continue
      IFS= read -rsn1 -t 0.05 k3 || continue
      case $k3 in
      A) move -1 ;;
      B) move 1 ;;
      I | O) last='' ;; # focus in/out: show or hide the cursor
      '<')               # mouse: ESC [ < button ; x ; y (M=press, m=release)
        seq=''
        while IFS= read -rsn1 -t 0.05 c && [[ $c != [Mm] ]]; do seq+=$c; done
        IFS=';' read -r b x y <<<"$seq"
        [[ $c == M && $b == 0 ]] && pick $((y - HEADER - 1))
        ;;
      esac
      ;;
    esac
  done
}

case ${1:-} in
render) render ;;
sync) sync "${2:-}" ;;
toggle) toggle "${2:-}" ;;
*)
  echo "usage: ${0##*/} render | sync [window] | toggle [window]" >&2
  exit 1
  ;;
esac
