set -euo pipefail

CMAKE_VERSION=4.5.2
MICROMAMBA_VERSION=2.10.0-1

root=/work/workspace/build
bin=$root/bin
export MAMBA_ROOT_PREFIX=$root/mamba
export MAMBA_SSL_VERIFY="${SSL_CERT_FILE:-<system>}"

git config --global --replace-all safe.directory '*'

if [ ! -f "$bin/.ready" ]; then
  rm -rf "$bin" "$MAMBA_ROOT_PREFIX" "$root/cmake"
  mkdir -p "$bin" "$MAMBA_ROOT_PREFIX" "$root/cmake"

  curl -fsSL --retry 5 "https://github.com/Kitware/CMake/releases/download/v$CMAKE_VERSION/cmake-$CMAKE_VERSION-macos-universal.tar.gz" \
    | tar -xz -C "$root/cmake" --strip-components 1
  ln -s "$root/cmake/CMake.app/Contents/bin/cmake" "$bin/cmake"

  curl -fsSL --retry 5 -o "$bin/micromamba" "https://github.com/mamba-org/micromamba-releases/releases/download/$MICROMAMBA_VERSION/micromamba-osx-arm64"
  chmod +x "$bin/micromamba"
  "$bin/micromamba" create -y -n tools -c conda-forge --override-channels \
    python=3.13 ninja meson nasm autoconf automake libtool pkg-config wget

  for tool in python3 ninja meson nasm wget pkg-config \
      autoconf autoheader autom4te autoreconf automake aclocal libtoolize; do
    printf '#!/bin/sh\nexec "%s/envs/tools/bin/%s" "$@"\n' "$MAMBA_ROOT_PREFIX" "$tool" > "$bin/$tool"
    chmod +x "$bin/$tool"
  done
  touch "$bin/.ready"
fi

export PATH=$bin:$PATH
