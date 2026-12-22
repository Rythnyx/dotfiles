# Clean up old flox/nix files. This file is sourced by every new shell, so it
# must only define things; nothing is deleted until flox-cleanup is called.
#
# Flox leaves temporary folders in its cache whose links stop `flox gc` from
# removing old packages. This deletes the folders older than a cutoff, then
# runs `flox gc`.
#
# Usage: flox-cleanup [-n] [days]
#   -n    dry run: only list the folders that would be deleted
#   days  delete folders more than this many days old (default: 7)
function flox-cleanup {
  local dry_run=false
  if [[ "$1" == "-n" ]]; then
    dry_run=true
    shift
  fi

  local days="${1:-7}"
  if [[ $# -gt 1 || "$days" != <1-> ]]; then
    echo "Usage: flox-cleanup [-n] [days]" >&2
    return 2
  fi

  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/flox/process"
  local -a old_dirs
  if [[ -d "$cache" ]]; then
    old_dirs=("${(@f)$(command find "$cache" -mindepth 1 -maxdepth 1 -type d -name '.tmp*' -mtime "+$days")}")
    old_dirs=(${old_dirs:#})
  fi

  if $dry_run; then
    (( ${#old_dirs} )) && print -rl -- "${old_dirs[@]}"
    echo "${#old_dirs} folder(s) would be deleted, then flox gc would run"
    return 0
  fi

  if (( ${#old_dirs} )); then
    command rm -rf -- "${old_dirs[@]}" || return
  fi
  echo "Deleted ${#old_dirs} old flox temporary folder(s)"

  command flox gc
}
