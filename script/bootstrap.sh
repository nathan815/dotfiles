#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
mode=--dry-run
case "${1:---dry-run}" in
  --dry-run|--dryrun|-d) ;;
  --apply) mode=--apply ;;
  *) echo "Usage: $0 [--dry-run | --apply]" >&2; exit 2 ;;
esac
[[ $# -le 1 ]] || exit 2
if [[ "$OSTYPE" == darwin* ]]; then
  bash "$root/script/bootstrap/mac.sh" "$mode"
else
  echo 'Only linking dotfiles on this platform.'
fi
"$root/script/link.sh" "$mode"
