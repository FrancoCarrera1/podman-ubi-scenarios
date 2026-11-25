#!/bin/bash
# Copy _common/ into every scenario:
#   - replaces the "# >>> bootstrap ... # <<< bootstrap" region of each setup.sh
#   - copies foreground.sh
# Run with --check to fail (exit 1) if anything is out of sync instead of writing.
set -euo pipefail
cd "$(dirname "$0")/.."
check=0; [ "${1:-}" = "--check" ] && check=1
drift=0
for d in [0-9][0-9]-*/; do
  d=${d%/}
  setup="$d/setup.sh"
  [ -f "$setup" ] || { echo "missing $setup"; drift=1; continue; }
  new=$(awk -v blk="_common/bootstrap.sh" '
    /^# >>> bootstrap/ { while ((getline l < blk) > 0) print l; skip=1; next }
    /^# <<< bootstrap/ { skip=0; next }
    !skip { print }' "$setup")
  if ! grep -q '^# >>> bootstrap' "$setup"; then echo "$setup has no bootstrap markers"; drift=1; continue; fi
  if [ "$new" != "$(cat "$setup")" ]; then
    drift=1; echo "out of sync: $setup"
    [ $check = 0 ] && printf '%s\n' "$new" > "$setup"
  fi
  if ! cmp -s _common/foreground.sh "$d/foreground.sh"; then
    drift=1; echo "out of sync: $d/foreground.sh"
    [ $check = 0 ] && cp _common/foreground.sh "$d/foreground.sh"
  fi
done
[ $check = 1 ] && exit $drift
exit 0
