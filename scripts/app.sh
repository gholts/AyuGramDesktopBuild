set -euo pipefail
. /work/workspace/scripts/tools.sh

version=$1

cd /work/workspace/build/AyuGramDesktop/Telegram
python3 configure.py \
  -D TDESKTOP_API_ID=2040 \
  -D TDESKTOP_API_HASH=b18441a1ff607e10a989891a5462e627 \
  -D CMAKE_CONFIGURATION_TYPES=Release \
  -D CMAKE_OSX_ARCHITECTURES=arm64 \
  -D DESKTOP_APP_MAC_ARCH=arm64 \
  -D CMAKE_C_FLAGS=-g -D CMAKE_CXX_FLAGS=-g -D CMAKE_OBJC_FLAGS=-g -D CMAKE_OBJCXX_FLAGS=-g \
  -D CMAKE_XCODE_ATTRIBUTE_DEBUG_INFORMATION_FORMAT=dwarf \
  -D CMAKE_XCODE_ATTRIBUTE_CLANG_DEBUG_INFORMATION_LEVEL=line-tables-only \
  -D CMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
  -D CMAKE_XCODE_ATTRIBUTE_COMPILATION_CACHE_ENABLE_CACHING=YES \
  -D CMAKE_XCODE_ATTRIBUTE_COMPILATION_CACHE_CAS_PATH=/work/workspace/build/CompilationCache \
  -D CMAKE_XCODE_ATTRIBUTE_COMPILATION_CACHE_LIMIT_SIZE=6G

export LLVM_CAS_MAX_MAPPING_SIZE=8589934592
python3 /work/workspace/scripts/run-limited.py 17400 cmake --build ../out --config Release --target Telegram --parallel

cd ../out/Release
binary=AyuGram.app/Contents/MacOS/AyuGram
mv /work/workspace/build/Libraries /work/workspace/build/Libraries.unused
xcrun dsymutil "$binary" -o AyuGram.app.dSYM
[ "$(lipo -archs "$binary")" = arm64 ]
[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' AyuGram.app/Contents/Info.plist)" = "$version" ]
uuid=$(xcrun dwarfdump --uuid "$binary" | awk '{ print $2 }')
[ -n "$uuid" ]
xcrun dwarfdump --uuid AyuGram.app.dSYM | grep -F "$uuid"
xcrun dwarfdump --lookup "0x$(nm "$binary" | awk '$3 == "_main" { print $1 }')" AyuGram.app.dSYM | grep -F 'Line info'
strip -Sx "$binary"
python3 ../../Telegram/build/sign_mac.py --identity - --entitlements ../../Telegram/Telegram/Telegram.entitlements AyuGram.app
