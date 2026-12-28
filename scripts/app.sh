set -euo pipefail
. /work/workspace/scripts/tools.sh

arch=$1
archs=$arch
[ "$arch" = arm64 ] || archs="x86_64;arm64"

cd /work/workspace/build/AyuGramDesktop/Telegram
python3 configure.py \
  -D TDESKTOP_API_ID=2040 \
  -D TDESKTOP_API_HASH=b18441a1ff607e10a989891a5462e627 \
  -D CMAKE_CONFIGURATION_TYPES=Release \
  -D CMAKE_OSX_ARCHITECTURES="$archs" \
  -D DESKTOP_APP_MAC_ARCH="$arch" \
  -D CMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
  -D CMAKE_XCODE_ATTRIBUTE_GCC_GENERATE_DEBUGGING_SYMBOLS=YES \
  -D CMAKE_XCODE_ATTRIBUTE_DEBUG_INFORMATION_FORMAT=dwarf-with-dsym \
  -D CMAKE_XCODE_ATTRIBUTE_COMPILATION_CACHE_ENABLE_CACHING=YES \
  -D CMAKE_XCODE_ATTRIBUTE_COMPILATION_CACHE_ENABLE_DIAGNOSTIC_REMARKS=YES \
  -D CMAKE_XCODE_ATTRIBUTE_COMPILATION_CACHE_CAS_PATH=/work/workspace/build/CompilationCache \
  -D CMAKE_XCODE_ATTRIBUTE_COMPILATION_CACHE_LIMIT_SIZE=6G

cmake --build ../out --config Release --target Telegram --parallel

cd ../out/Release
xcrun dwarfdump --uuid AyuGram.app/Contents/MacOS/AyuGram AyuGram.app.dSYM
strip -Sx AyuGram.app/Contents/MacOS/AyuGram
python3 ../../Telegram/build/sign_mac.py --identity - --entitlements ../../Telegram/Telegram/Telegram.entitlements AyuGram.app
