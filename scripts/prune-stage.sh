set -euo pipefail
case $1 in
  rust|tdesktop_rust|tlottie|wallet-engine|tinyasr|tinylid|tmath|tmarkdown|patches) ;;
  qt_*) find "$1" -mindepth 1 -maxdepth 1 ! -name '*.h' ! -name configure -exec rm -rf {} + ;;
  *) find "$1" \( -name '*.o' -o -name '*.lo' \) -type f -delete; find "$1" -name .git -prune -exec rm -rf {} + ;;
esac
df -h . | tail -1
