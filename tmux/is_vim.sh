#!/bin/sh
# Like vim-tmux-navigator's default check, but also inspects the ttys of the
# pane process's children: `atuin pty-proxy` runs the shell on an inner pty,
# so nvim never shows up on #{pane_tty} itself.
# usage: is_vim.sh <pane_tty> <pane_pid>
ttys="$1"
for t in $(pgrep -P "$2" | xargs ps -o tty= -p 2>/dev/null); do
  ttys="$ttys,$t"
done
ps -o state= -o comm= -t "$ttys" \
  | grep -iqE '^[^TXZ ]+ +(\S+/)?g?\.?(view|l?n?vim?x?|fzf)(diff)?(-wrapped)?$'
