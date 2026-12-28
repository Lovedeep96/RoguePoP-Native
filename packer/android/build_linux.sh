#!/usr/bin/env bash
# Linux (bash) port of packer/android/build.sh for building Peanuts Native / Rogue PoP Native's
# on-device packer stage on ubuntu-24.04 (e.g., GitHub Actions) or a local Linux workstation.
#
# Requirements: ANDROID_NDK_HOME (NDK 28+), cmake, ninja, curl, tar, python3, git, dotnet (10.0 SDK)
# Usage: bash packer/android/build_linux.sh <work dir> [all|python|zbic|tools]
set -euo pipefail

W="${1:?usage: build_linux.sh <work dir> [all|python|zbic|tools]}"
WHAT="${2:-all}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
mkdir -p "$W"
W="$(cd "$W" && pwd)"

NDK="${ANDROID_NDK_HOME:-}"
if [[ -z "$NDK" || ! -d "$NDK/toolchains/llvm/prebuilt" ]]; then
  echo "[RED] ANDROID_NDK_HOME is not set or missing toolchains/llvm/prebuilt" >&2
  exit 1
fi
BIN="$(find "$NDK/toolchains/llvm/prebuilt" -maxdepth 2 -type d -name bin | head -n 1)"
CC=("$BIN/clang" "--target=aarch64-linux-android33")
CXX=("$BIN/clang++" "--target=aarch64-linux-android33")
PYV="3.14.6"

fetch() {
  local url="$1" sha="$2" name f
  name="$(basename "$url")"
  f="$W/dl/$name"
  mkdir -p "$W/dl"
  if [[ ! -f "$f" ]]; then
    curl -sSfL -o "$f.part" "$url"
    mv "$f.part" "$f"
  fi
  if [[ "$(sha256sum "$f" | awk '{print $1}')" != "$sha" ]]; then
    echo "[RED] $f: SHA-256 mismatch" >&2
    exit 1
  fi
}

S="$W/stage"
if [[ "$WHAT" == "all" || "$WHAT" == "python" ]]; then
  fetch "https://www.python.org/ftp/python/$PYV/python-$PYV-aarch64-linux-android.tar.gz" "38bbe77d3167b5cd554e03b1021324926f09f3825202b065951dd7638e9c37e5"
  fetch "https://files.pythonhosted.org/packages/dd/9c/28b11f64e2425774efb21c206a6e952cfce6e3e2ef3e4b63cdae32ccd8a5/capstone-5.0.7.tar.gz" "796bdd69b05fa124fc2aa2e74b9a0b3d4c4e7f3e02add5e583cf2f3bca282ede"
  fetch "https://files.pythonhosted.org/packages/57/51/f1b86d93029f418033dddf9b9f79c8d2641e7454080478ee2aab5123173e/lz4-4.4.5.tar.gz" "5f0b9e53c1e82e88c10d7c180069363980136b9d7a8306c4dca4f760d60c39f0"

  rm -rf "$W/src" "$W/py" "$S" "$W/build"
  mkdir -p "$W/src" "$W/py" "$S/lib" "$S/bin" "$S/python/lib" "$W/build"
  tar -xzf "$W/dl/python-$PYV-aarch64-linux-android.tar.gz" -C "$W/py"
  tar -xzf "$W/dl/capstone-5.0.7.tar.gz" -C "$W/src"
  tar -xzf "$W/dl/lz4-4.4.5.tar.gz" -C "$W/src"

  P="$W/py/prefix"
  INC="$P/include/python3.14"
  SFX="cpython-314-aarch64-linux-android.so"
  cp -R "$P/lib/python3.14" "$S/python/lib/"
  rm -rf "$S/python/lib/python3.14/"{test,idlelib,tkinter,turtledemo,ensurepip,lib2to3} \
         "$S/python/lib/python3.14/lib-dynload/_ctypes_test.$SFX" \
         "$S/python/lib/python3.14/lib-dynload/"*test*.$SFX
  SP="$S/python/lib/python3.14/site-packages"
  mkdir -p "$SP"

  cmake -S "$W/src/capstone-5.0.7/src" -B "$W/build/capstone" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-33 \
    -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON \
    -DCAPSTONE_ARCHITECTURE_DEFAULT=OFF -DCAPSTONE_ARM64_SUPPORT=ON \
    -DCAPSTONE_BUILD_TESTS=OFF -DCAPSTONE_BUILD_CSTOOL=OFF \
    -DCAPSTONE_INSTALL=OFF -DCMAKE_SHARED_LINKER_FLAGS="-Wl,-z,max-page-size=16384" > "$W/build/capstone.log"
  ninja -C "$W/build/capstone" >> "$W/build/capstone.log"
  cp -R "$W/src/capstone-5.0.7/capstone" "$SP/"
  mkdir -p "$SP/capstone/lib"
  cp -L "$W/build/capstone/libcapstone.so" "$SP/capstone/lib/libcapstone.so"
  "$BIN/llvm-strip" --strip-debug "$SP/capstone/lib/libcapstone.so"

  L="$W/src/lz4-4.4.5"
  mkdir -p "$SP/lz4/block" "$SP/lz4/frame"
  cp "$L/lz4/__init__.py" "$L/lz4/version.py" "$SP/lz4/"
  cp "$L/lz4/block/__init__.py" "$SP/lz4/block/"
  cp "$L/lz4/frame/"*.py "$SP/lz4/frame/"
  EXT=(-shared -fPIC -O2 "-I$INC" "-I$L/lz4libs" "-L$P/lib" -lpython3.14 -Wl,-z,max-page-size=16384)
  "${CC[@]}" "${EXT[@]}" -o "$SP/lz4/_version.$SFX" "$L/lz4/_version.c" "$L/lz4libs/lz4.c" "$L/lz4libs/lz4hc.c"
  "${CC[@]}" "${EXT[@]}" -o "$SP/lz4/block/_block.$SFX" "$L/lz4/block/_block.c" "$L/lz4libs/lz4.c" "$L/lz4libs/lz4hc.c"
  "${CC[@]}" "${EXT[@]}" -o "$SP/lz4/frame/_frame.$SFX" "$L/lz4/frame/_frame.c" "$L/lz4libs/lz4.c" "$L/lz4libs/lz4hc.c" "$L/lz4libs/lz4frame.c" "$L/lz4libs/xxhash.c"

  cp "$P/lib/libpython3.14.so" "$S/lib/"
  "${CC[@]}" -shared -fPIC -O2 -Wall "-I$INC" -o "$S/lib/libnxpack.so" "$HERE/dm_pack.c" "-L$P/lib" -lpython3.14 -Wl,-z,max-page-size=16384
  "${CC[@]}" -O2 -Wall -o "$S/bin/dm_pack_cli" "$HERE/dm_pack_cli.c" "-L$S/lib" -lnxpack -lpython3.14 -Wl,-rpath,'$ORIGIN/../lib'
  find "$S/python" -name __pycache__ -prune -exec rm -rf {} +
fi

if [[ "$WHAT" == "all" || "$WHAT" == "python" || "$WHAT" == "zbic" ]]; then
  [[ -d "$S/lib" ]] || { echo "[RED] $S has no lib/: run python first" >&2; exit 1; }
  sh "$REPO/third_party/zstd-zbic/build.sh" "$S/lib/libzbicdec.so" "${CC[@]}" -Wall
  "$BIN/llvm-strip" --strip-debug "$S/lib/libzbicdec.so"

  "${CC[@]}" -shared -fPIC -O2 -Wall -Werror "-ffile-prefix-map=$REPO=." \
    -Wl,-soname,libcra.so -Wl,-z,max-page-size=16384 \
    -o "$S/lib/libcra.so" "$REPO/packer/cra_unscramble.c"
  "$BIN/llvm-strip" --strip-debug "$S/lib/libcra.so"

  sh "$REPO/packer/vk_android_spv_native/build.sh" "$S/lib/libdmsh_spvn.so" "${CC[@]}"
  "$BIN/llvm-strip" --strip-debug "$S/lib/libdmsh_spvn.so"

  sh "$REPO/packer/rwspin_native/build.sh" "$S/lib/libdmsh_rwspin.so" "${CC[@]}"
  "$BIN/llvm-strip" --strip-debug "$S/lib/libdmsh_rwspin.so"

  sh "$REPO/third_party/ooz/build.sh" "$S/lib/libunoodle.so" "${CXX[@]}"
  "$BIN/llvm-strip" --strip-debug "$S/lib/libunoodle.so"
fi

if [[ "$WHAT" == "all" || "$WHAT" == "tools" ]]; then
  [[ -d "$S/lib" ]] || { echo "[RED] $S has no lib/: run python first" >&2; exit 1; }

  # 1. Translator (libdmsh_xlate.so via .NET 10 NativeAOT)
  G="$REPO/packer/dmsh_xlate_android"
  mkdir -p "$G/obj" "$W/xlate/lib"
  python3 "$REPO/packer/xlate_tree.py" > "$G/obj/tree.sha"
  rm -rf "$G/obj/Release/net10.0/linux-bionic-arm64/native"
  PATH="$BIN:$PATH" dotnet publish "$G/dmsh_xlate_android.csproj" -c Release -nologo -v quiet \
    -o "$W/xlate/lib" -p:NativeLib=Shared -p:OutputType=Library
  mv -f "$W/xlate/lib/dmsh_xlate.so" "$W/xlate/lib/libdmsh_xlate.so"

  # 2. SPIRV-Tools validator (libSPIRV-Tools-shared.so)
  TAG="vulkan-sdk-1.4.363.0"
  mkdir -p "$W/spvtools"
  [[ -d "$W/spvtools/src" ]] || git clone -q --depth 1 -b "$TAG" https://github.com/KhronosGroup/SPIRV-Tools.git "$W/spvtools/src"
  [[ -d "$W/spvtools/src/external/spirv-headers" ]] || git clone -q --depth 1 -b "$TAG" https://github.com/KhronosGroup/SPIRV-Headers.git "$W/spvtools/src/external/spirv-headers"
  cmake -S "$W/spvtools/src" -B "$W/spvtools/build-android" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-33 \
    -DCMAKE_BUILD_TYPE=Release -DSPIRV_SKIP_TESTS=ON -DSPIRV_WERROR=OFF \
    -DCMAKE_SHARED_LINKER_FLAGS="-Wl,-z,max-page-size=16384" > "$W/spvtools/cmake.log"
  ninja -C "$W/spvtools/build-android" SPIRV-Tools-shared > "$W/spvtools/ninja.log"
  "$BIN/llvm-strip" -o "$W/spvtools/libSPIRV-Tools-shared.so" "$W/spvtools/build-android/source/libSPIRV-Tools-shared.so"

  cp "$W/xlate/lib/libdmsh_xlate.so" "$W/spvtools/libSPIRV-Tools-shared.so" "$S/lib/"
  python3 "$REPO/packer/xlate_tree.py" --check-lib "$S/lib/libdmsh_xlate.so"
fi

if [[ "$WHAT" == "all" || "$WHAT" == "python" || "$WHAT" == "zbic" ]]; then
  sh "$REPO/engine/peanuts/pack_worker/build.sh" "$S" "$W/py/prefix/include/python3.14"
fi

du -sh "$S/lib/"* "$S/python" "$S/bin/"* 2>/dev/null || true
