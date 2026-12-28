set -euo pipefail
caches=$(gh cache list --limit 100 --json id,key)
jq -e --arg key "$2" 'any(.[]; .key == $key)' <<< "$caches" > /dev/null || exit 0
jq -r --arg prefix "$1" --arg key "$2" '.[] | select((.key | startswith($prefix)) and .key != $key) | .id' <<< "$caches" \
  | xargs -r -n 1 gh cache delete
