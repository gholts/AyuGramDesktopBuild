set -euo pipefail
. /work/workspace/scripts/tools.sh

cmake --version
ninja --version
meson --version
python3 --version
xcodebuild -version
sysctl -n hw.ncpu

cd /work/workspace/build
python3 /work/workspace/scripts/patch-prepare.py AyuGramDesktop/Telegram/build/prepare/prepare.py
python3 AyuGramDesktop/Telegram/build/prepare/prepare.py silent
