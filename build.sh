#!/bin/bash
set -e

source setup.sh

PACKAGE_NAME=com.logicodeum.ide
PREFIX="data/data/$PACKAGE_NAME/files/usr"

NDK="$ANDROID_NDK"
TOOLCHAIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64"
SYSROOT="$TOOLCHAIN/sysroot/usr/lib"

copy_libcxx() {
    ARCH=$1
    echo "Setting up libc++ for $ARCH"

    case $ARCH in
        arm64)  TARGET=aarch64-linux-android ;;
        arm)    TARGET=arm-linux-androideabi ;;
        x86)    TARGET=i686-linux-android ;;
        x86_64) TARGET=x86_64-linux-android ;;
        *) echo "Unknown arch $ARCH"; exit 1 ;;
    esac

    BUILD_DIR="build-$ARCH"
    INSTALL_DIR="$PWD/$BUILD_DIR/install/$PREFIX"

    mkdir -p "$INSTALL_DIR/lib"

    SRC="$SYSROOT/$TARGET"

    # Copy shared + static
    cp "$SRC/libc++_shared.so" "$INSTALL_DIR/lib/"
    cp "$SRC/libc++_static.a" "$INSTALL_DIR/lib/" 2>/dev/null || true

    # Optional: strip to reduce size
    "$TOOLCHAIN/bin/llvm-strip" "$INSTALL_DIR/lib/libc++_shared.so" || true
}

for arch in arm64 arm x86 x86_64; do
    copy_libcxx $arch
done

echo "Done."
echo "Binaries placed at:"
echo "build-<arch>/install/$PREFIX/lib"
