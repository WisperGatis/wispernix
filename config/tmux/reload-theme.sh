# Lancé par Noctalia après chaque rendu du thème tmux (post_hook, home/multiplexers.nix).
# Relit la config dans chaque serveur tmux en cours, quel que soit son socket.
# Journal : ~/.cache/tmux-theme-reload.log (pour vérifier que le hook tourne).
log="$HOME/.cache/tmux-theme-reload.log"
mkdir -p "$(dirname "$log")"
{
  echo "--- $(date '+%F %T') hook run, TMUX_TMPDIR=${TMUX_TMPDIR:-} XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-}"
  uid=$(id -u)
  dirs="${TMUX_TMPDIR:-${XDG_RUNTIME_DIR:-/run/user/$uid}} /tmp"
  found=0
  for d in $dirs; do
    for sock in "$d"/tmux-"$uid"/*; do
      [ -S "$sock" ] || continue
      found=1
      if TMUX= tmux -S "$sock" source-file "$HOME/.config/tmux/tmux.conf"; then
        echo "reloaded $sock"
      else
        echo "failed $sock"
      fi
    done
  done
  [ "$found" = 1 ] || echo "no tmux server socket found"
} >> "$log" 2>&1
exit 0
