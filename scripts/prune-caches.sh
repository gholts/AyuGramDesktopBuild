set -uo pipefail
for attempt in 1 2 3 4 5; do
  caches=$(gh cache list --ref "$GITHUB_REF" --limit 100 --json id,key) \
    && jq -e --arg key "$2" 'any(.[]; .key == $key)' <<< "$caches" > /dev/null && break
  [ "$attempt" != 5 ] || exit 1
  sleep 15
done
jq -r --arg prefix "$1" --arg key "$2" '.[] | select((.key | startswith($prefix)) and .key != $key) | .id' <<< "$caches" \
  | xargs -r -n 1 gh cache delete || true
