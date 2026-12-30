#!/bin/sh
# Gets the two libraries that a build for another system needs: SDL3 for the window, and libusb for the
# display of the Push. For Windows also NSIS, which makes the installer.
# Usage: tools/libs.sh windows (on Linux, with cargo-xwin) or tools/libs.sh macos (on a Mac).
set -eu
cd "$(dirname "$0")/.."
sdl=3.4.22
usb=1.0.30
io=$PWD/shared/io/lib/$1
app=$PWD/shared/app/lib/$1
nsis=$PWD/packaging/lib/nsis
mkdir -p "$io" "$app"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl -sL "https://github.com/libusb/libusb/releases/download/v$usb/libusb-$usb.tar.bz2" | tar xj -C "$work"
cd "$work/libusb-$usb"
case $1 in
windows)
    x=${XWIN:-$HOME/.cache/cargo-xwin/xwin}
    common="core.c descriptor.c hotplug.c io.c strerror.c sync.c"
    own="events_windows.c threads_windows.c windows_common.c windows_usbdk.c windows_winusb.c"
    for f in $common $(for n in $own; do echo "os/$n"; done); do
        clang --target=x86_64-pc-windows-msvc -O2 -fms-compatibility -Wno-everything -D_WIN32_WINNT=_WIN32_WINNT_VISTA -D_CRT_SECURE_NO_WARNINGS \
            -isystem "$x/crt/include" -isystem "$x/sdk/include/ucrt" -isystem "$x/sdk/include/um" -isystem "$x/sdk/include/shared" \
            -Ilibusb -Ilibusb/os -Imsvc -c "libusb/$f" -o "$(basename "$f" .c).obj"
    done
    llvm-lib /nologo /out:"$io/libusb-1.0.lib" ./*.obj
    curl -sL "https://github.com/libsdl-org/SDL/releases/download/release-$sdl/SDL3-devel-$sdl-VC.zip" -o "$work/sdl.zip"
    unzip -qoj "$work/sdl.zip" "SDL3-$sdl/lib/x64/SDL3.lib" "SDL3-$sdl/lib/x64/SDL3.dll" -d "$app"
    # NSIS 3.13 as Debian builds it: the program, and what goes into the installers.
    mkdir "$work/nsis"
    cd "$work/nsis"
    for deb in 1b9b3ad657d11d664bd55db216c4f8c6e92972f2 56eab7f8c13bc31c102c426b680655226b0dea9f; do
        curl -sL "https://snapshot.debian.org/file/$deb" -o part.deb
        echo "$deb  part.deb" | sha1sum -c --quiet
        llvm-ar x part.deb
        tar xf data.tar.*
        rm data.tar.*
    done
    rm -rf "$nsis"
    mkdir -p "$nsis"
    cp -r usr/bin/makensis usr/share/nsis/* "$nsis/"
    ;;
macos)
    export MACOSX_DEPLOYMENT_TARGET=15.0
    ./configure --disable-shared --enable-static --prefix="$work/out" CFLAGS="-O2 -arch arm64" >/dev/null
    make -j8 >/dev/null 2>&1
    cp libusb/.libs/libusb-1.0.a "$io/"
    curl -sL "https://github.com/libsdl-org/SDL/releases/download/release-$sdl/SDL3-$sdl.dmg" -o "$work/sdl.dmg"
    at=$(hdiutil attach -nobrowse -readonly "$work/sdl.dmg" 2>/dev/null | awk -F'\t' '/Volumes/ { print $NF }')
    # One file for this processor, which a program finds next to itself.
    lipo -thin arm64 "$at/SDL3.xcframework/macos-arm64_x86_64/SDL3.framework/Versions/A/SDL3" -output "$app/libSDL3.dylib"
    chmod u+w "$app/libSDL3.dylib"
    install_name_tool -id @rpath/libSDL3.dylib "$app/libSDL3.dylib" 2>/dev/null
    codesign --force -s - "$app/libSDL3.dylib" 2>/dev/null
    hdiutil detach -quiet "$at"
    ;;
esac
