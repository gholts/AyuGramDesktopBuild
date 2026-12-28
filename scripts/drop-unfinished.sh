shopt -s nullglob
for root in build/Libraries build/ThirdParty; do
  for stage in "$root"/*/; do
    name=$(basename "$stage")
    [ "$name" = local ] || [ "$name" = cache_keys ] || [ -f "$root/cache_keys/$name" ] || sudo rm -rf "$stage"
  done
done
