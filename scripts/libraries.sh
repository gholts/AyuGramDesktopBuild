set -euo pipefail
. /work/workspace/scripts/tools.sh

cd /work/workspace/build
python3 ../scripts/patch-prepare.py AyuGramDesktop/Telegram/build/prepare/prepare.py
python3 ../scripts/run-limited.py 17400 python3 AyuGramDesktop/Telegram/build/prepare/prepare.py silent
