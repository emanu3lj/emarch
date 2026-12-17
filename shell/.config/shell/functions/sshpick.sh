# s: pick a machine from ~/.ssh/config with fzf and ssh into it.
# The preview shows where the alias really goes (host, user, port).
# Extra arguments go to ssh, e.g. `s -L 8080:localhost:80` for a tunnel.
s() {
  local host
  host=$(
    awk 'tolower($1) == "host" { for (i = 2; i <= NF; i++) if ($i !~ /[*?!]/) print $i }' ~/.ssh/config |
      fzf --height=40% --reverse --prompt='ssh> ' \
        --preview 'ssh -G {} | grep -E "^(hostname|user|port) "'
  ) || return
  ssh "$@" "$host"
}
