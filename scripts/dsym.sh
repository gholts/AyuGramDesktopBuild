set -euo pipefail
sudo apt-get install -y -qq llvm > /dev/null
sudo mkdir -p /work
sudo ln -sfn "$GITHUB_WORKSPACE" /work/workspace
mv build/Libraries build/Libraries.unused

release=build/AyuGramDesktop/out/Release
dsymutil "$release/unstripped/AyuGram" -o build/AyuGram.app.dSYM 2>&1 | grep -v 'unable to open object file' || true
uuid=$(llvm-dwarfdump --uuid "$release/AyuGram.app/Contents/MacOS/AyuGram" | awk '{ print $2 }')
[ -n "$uuid" ]
llvm-dwarfdump --uuid build/AyuGram.app.dSYM | grep -F "$uuid"
llvm-dwarfdump --lookup "0x$(llvm-nm "$release/unstripped/AyuGram" | awk '$3 == "_main" { print $1 }')" build/AyuGram.app.dSYM | grep -F 'Line info'
