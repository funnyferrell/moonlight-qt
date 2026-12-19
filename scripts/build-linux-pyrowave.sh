#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPS="$ROOT/.deps"
PREFIX="$DEPS/prefix"
BUILD="$ROOT/build"

GRANITE_COMMIT="fb178c8080d163419e8d20f10715c61c53c1ec9b"
PYROWAVE_COMMIT="a0d2e71e98b85f6a23f62407df21a39e9745b875"

mkdir -p "$DEPS"

if [[ ! -d "$DEPS/Granite/.git" ]]; then
  git clone https://github.com/Themaister/Granite.git "$DEPS/Granite"
fi
git -C "$DEPS/Granite" fetch origin || true
git -C "$DEPS/Granite" checkout "$GRANITE_COMMIT"
git -C "$DEPS/Granite" submodule update --init \
  third_party/volk third_party/khronos/vulkan-headers

if [[ ! -d "$DEPS/pyrowave/.git" ]]; then
  git clone https://github.com/Themaister/pyrowave.git "$DEPS/pyrowave"
fi
git -C "$DEPS/pyrowave" fetch origin || true
git -C "$DEPS/pyrowave" checkout "$PYROWAVE_COMMIT"
ln -sfn ../Granite "$DEPS/pyrowave/Granite"

cmake -S "$DEPS/pyrowave" -B "$DEPS/pyrowave/build" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$PREFIX" \
  -DCMAKE_INSTALL_LIBDIR=lib \
  -DPYROWAVE_DEVEL=OFF
cmake --build "$DEPS/pyrowave/build" -j"$(nproc)"
cmake --install "$DEPS/pyrowave/build"

echo "==> Validating Vulkan GPU PyroWave support..."
LD_LIBRARY_PATH="$PREFIX/lib" "$PREFIX/bin/pyrowave-device-validation"

mkdir -p "$BUILD"
cd "$BUILD"
PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}" \
  qmake6 "$ROOT/moonlight-qt.pro" \
  CONFIG+=release CONFIG+=enable-pyrowave
make -j"$(nproc)"

echo "==> Build complete: $BUILD/app/moonlight"
