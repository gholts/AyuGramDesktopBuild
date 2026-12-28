set -euo pipefail
case $1 in
  rust) ;;
  qt_*) find "$1" -mindepth 1 -delete ;;
  tdesktop_rust) rm -rf tdesktop_rust/target wallet-engine/target wallet-engine/bindgen/cpp/bindgen/target ;;
  *) find "$1" \( -name .git -o -name '*.o' -o -name '*.lo' \) -not -path '*/objects-*/*' -prune -exec rm -rf {} + ;;
esac
df -h . | tail -1
