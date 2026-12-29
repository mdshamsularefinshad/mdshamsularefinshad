#!/usr/bin/env bash
# Puts a design into img/today, the folder that the homepage shows. settings.txt says which one.
#   .github/design.sh          after a change in the repository
#   .github/design.sh next     every night: the next design, if the daily change is on
set -euo pipefail
cd "$(dirname "$0")/.."

fail() { echo "settings.txt: $1. The homepage stays as it is." >&2; exit 1; }
setting() { { grep -i "^ *$1 *:" settings.txt || true; } | head -n 1 | cut -d: -f2- | tr -d '\r' | tr 'A-Z' 'a-z' | xargs | tr ' ' '-'; }

wish=$(setting design)
daily=$(setting 'daily change')
icon=$(setting icon)

designs=()
chosen=''
for folder in img/designs/*/; do
  name=$(basename "$folder")                       # 1-the-fix
  designs+=("$name")
  case "$wish" in "$name" | "${name#*-}" | "${name%%-*}") chosen=$name ;; esac
done
[ -n "$chosen" ] || fail "there is no design \"$wish\""
case "$daily" in yes | no) ;; *) fail "the daily change is \"yes\" or \"no\", not \"$daily\"" ;; esac

# The signs of the button, drawn on a field of 24 by 24. The designs are stored with the book.
book='M12 6.6C9.8 5 6.8 4.6 3 4.6V18.2C6.8 18.2 9.8 18.6 12 20.2C14.2 18.6 17.2 18.2 21 18.2V4.6C17.2 4.6 14.2 5 12 6.6V20.2'
case "$icon" in
  book) sign=$book ;;
  page) sign='M5.5 3H14L18.5 7.5V21H5.5ZM14 3V7.5H18.5M9 12.2H15M9 16.2H15' ;;
  arrow) sign='M4.5 12H19.5M13 5.5L19.5 12L13 18.5' ;;
  arrow-out) sign='M7 17L17 7M8.5 7H17V15.5' ;;
  *) fail "there is no icon \"$icon\"" ;;
esac

# state.txt remembers the design of today, and the wish it began with: only a new wish interrupts the daily change.
today=''
begun=''
if [ -f img/today/state.txt ]; then
  today=$(sed -n 's/^today: //p' img/today/state.txt)
  begun=$(sed -n 's/^wish: //p' img/today/state.txt)
fi
if [ "$daily" = no ] || [ "$chosen" != "$begun" ] || [ ! -d "img/designs/$today" ]; then
  today=$chosen
elif [ "${1:-}" = next ]; then
  for i in "${!designs[@]}"; do
    if [ "${designs[$i]}" = "$today" ]; then
      today=${designs[$(((i + 1) % ${#designs[@]}))]}
      break
    fi
  done
fi

mkdir -p img/today
for file in dark light phone-dark phone-light; do
  sed "s|d=\"$book\"|d=\"$sign\"|" "img/designs/$today/$file.svg" > "img/today/$file.svg"
done
printf 'today: %s\nwish: %s\n' "$today" "$chosen" > img/today/state.txt
echo "$today, $icon"
