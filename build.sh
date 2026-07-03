#!/usr/bin/env bash
# Build DoS-Tool.asi (Windows x64) on Linux using the same clang -> MSVC-ABI
# toolchain + xwin SDK that built Dumper-7.dll and the PAYDAY3 tool.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
KIT="${KIT:-/home/rob/Code/dumper7-linux-build}"
BUILD="$HERE/build"

[[ -d "$KIT/xwin-sdk" ]] || { echo "!! Missing $KIT/xwin-sdk (run the Dumper-7 build kit first)"; exit 1; }

# Auto-discover the generated CppSDK folder (Dumper-7 nests it under a version dir).
SDK_DIR="${SDK_DIR:-$(find "$KIT/output/DoS-SDK" -type d -name CppSDK 2>/dev/null | head -1)}"
[[ -n "$SDK_DIR" && -d "$SDK_DIR/SDK" ]] || {
    echo "!! No DoS CppSDK found under $KIT/output/DoS-SDK."
    echo "   Generate it first (inject Dumper-7 into DoS, press End), then copy it there."
    exit 1
}
echo ">> Using SDK: $SDK_DIR"

cmake -S "$HERE" -B "$BUILD" -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE="$KIT/msvc-clang-toolchain.cmake" \
  -DXWIN_SDK="$KIT/xwin-sdk" \
  -DSDK_DIR="$SDK_DIR" \
  -DCMAKE_BUILD_TYPE=Release

cmake --build "$BUILD" --config Release -j"$(nproc)"

echo ">> Built: $(find "$BUILD" -name 'DoS-Tool.asi')"
