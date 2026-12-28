set -euo pipefail

CMAKE_VERSION=4.5.2
CMAKE_SHA256=55d0cc30ab949dfa074a84cce5b90b45554ed035e032cd6470bc8dae09e86778
MICROMAMBA_VERSION=2.10.0-1
MICROMAMBA_SHA256=488515013ecdeb3756bb81439a58d612866abecd0b3f3bbbc69de5e31a04efff

root=/work/workspace/build
bin=$root/bin
export MAMBA_ROOT_PREFIX=$root/mamba
export MAMBA_SSL_VERIFY="${SSL_CERT_FILE:-<system>}"

git config --global --replace-all safe.directory '*'

if [ ! -f "$bin/.ready" ]; then
  rm -rf "$bin" "$MAMBA_ROOT_PREFIX" "$root/cmake"
  mkdir -p "$bin" "$MAMBA_ROOT_PREFIX" "$root/cmake"

  curl -fsSL --retry 5 -o "$root/cmake.tar.gz" "https://github.com/Kitware/CMake/releases/download/v$CMAKE_VERSION/cmake-$CMAKE_VERSION-macos-universal.tar.gz"
  echo "$CMAKE_SHA256  $root/cmake.tar.gz" | shasum -a 256 -c -
  tar -xzf "$root/cmake.tar.gz" -C "$root/cmake" --strip-components 1
  rm "$root/cmake.tar.gz"
  ln -s "$root/cmake/CMake.app/Contents/bin/cmake" "$bin/cmake"

  curl -fsSL --retry 5 -o "$bin/micromamba" "https://github.com/mamba-org/micromamba-releases/releases/download/$MICROMAMBA_VERSION/micromamba-osx-arm64"
  echo "$MICROMAMBA_SHA256  $bin/micromamba" | shasum -a 256 -c -
  chmod +x "$bin/micromamba"
  "$bin/micromamba" create -y -n tools --file /work/workspace/scripts/tools.lock

  for tool in python3 ninja meson nasm wget pkg-config \
      autoconf autoheader autom4te autoreconf automake aclocal libtoolize; do
    printf '#!/bin/sh\nexec "%s/envs/tools/bin/%s" "$@"\n' "$MAMBA_ROOT_PREFIX" "$tool" > "$bin/$tool"
    chmod +x "$bin/$tool"
  done
  touch "$bin/.ready"
fi

export PATH=$bin:$PATH
echo started > "$root/status"
