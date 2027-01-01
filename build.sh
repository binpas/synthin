#!/bin/sh
# Builds the programs and the plugins into build/ for the system that it runs on.
#   ./build.sh install    also puts them where the desktop and the hosts look
#   ./build.sh windows    on Linux: builds for Windows into build/windows, and an installer
# On a Mac, a build without `install` also makes a disk image with an installer.
# For Windows and on a Mac, run tools/libs.sh once before.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"
version=0.3.0
# Each synth: its folder, which is also its name, its package, and the four letters that its Audio Unit has for
# ever, because songs name it by them.
synths="synth-80:synth80:Sy80 juniper:juniper:Jnpr dexter:dexter:Dxtr minnow:minnow:Mnnw sibyl:sibyl:Sbyl junebug:junebug:Jnbg weasel:weasel:Wesl syrinx:syrinx:Srnx hecate:hecate:Hcte terrapin:terrapin:Trpn"

# Writes the description that macOS wants in a bundle: file, name, kind, and lines for the end.
plist() {
    cat > "$1" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>$2</string>
<key>CFBundleIdentifier</key><string>io.github.binpas.$2.$3</string>
<key>CFBundleName</key><string>$2</string>
<key>CFBundlePackageType</key><string>$(if [ "$3" = APPL ]; then echo APPL; else echo BNDL; fi)</string>
<key>CFBundleIconFile</key><string>icon</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>$version</string>
<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>NSHighResolutionCapable</key><true/>
${4:-}</dict></plist>
XML
}

on_linux() {
    inside=$name.vst3/Contents/x86_64-linux/$name.so
    mkdir -p "build/${inside%/*}"
    blood build "$package.app.main" -o "build/$name"
    blood build "$package.plugin" --emit cdylib -o "build/$inside"
    [ "$1" = install ] || return 0
    install -Dm755 "build/$name" "$HOME/.local/bin/$name"
    install -Dm755 "build/$inside" "$HOME/.vst3/$inside"
    share=${XDG_DATA_HOME:-$HOME/.local/share}
    install -Dm644 "$name/$name.desktop" "$share/applications/$name.desktop"
    # With its whole path: the search path of a desktop often lacks ~/.local/bin.
    sed -i "s|^Exec=.*|Exec=\"$HOME/.local/bin/$name\"|" "$share/applications/$name.desktop"
    for picture in "$name"/app/icon/*.png; do
        size=$(basename "$picture" .png)
        install -Dm644 "$picture" "$share/icons/hicolor/${size}x$size/apps/$name.png"
    done
    # Desktops that keep a list of icons look again when the folder is newer.
    touch "$share/icons/hicolor"
    echo "installed: ~/.local/bin/$name and ~/.vst3/$name.vst3"
}

on_mac() {
    app=build/$name.app/Contents
    plug=build/$name.vst3/Contents
    unit=build/$name.component
    rm -rf "build/$name.app" "build/$name.vst3" "$unit"
    mkdir -p "$app/MacOS" "$app/Frameworks" "$app/Resources" "$plug/MacOS" "$plug/Resources"
    blood build "$package.app.main" -o "$app/MacOS/$name"
    blood build "$package.plugin" --emit cdylib -o "$plug/MacOS/$name"
    cp shared/app/lib/macos/libSDL3.dylib "$app/Frameworks/"
    cp "$name/app/icon/icon.icns" "$app/Resources/"
    cp "$name/app/icon/icon.icns" "$plug/Resources/"
    plist "$app/Info.plist" "$name" APPL
    plist "$plug/Info.plist" "$name" BNDL
    printf 'BNDL????' > "$plug/PkgInfo"
    # The library is a VST3 plugin and an Audio Unit at once. Only the description tells them apart.
    cp -R "build/$name.vst3" "$unit"
    plist "$unit/Contents/Info.plist" "$name" component "<key>AudioComponents</key><array><dict>
<key>type</key><string>aumu</string>
<key>subtype</key><string>$code</string>
<key>manufacturer</key><string>Bnps</string>
<key>name</key><string>binpas: $name</string>
<key>description</key><string>$name</string>
<key>version</key><integer>$(echo "$version" | awk -F. '{ print ($1 * 256 + $2) * 256 + $3 }')</integer>
<key>factoryFunction</key><string>SynthAudioUnit</string>
<key>tags</key><array><string>Synthesizer</string></array>
<key>resourceUsage</key><dict><key>temporary-exception.files.all.read-write</key><true/></dict>
</dict></array>
"
    # Without a developer account: a signature that names nobody. Apple's processors want at least that.
    codesign --force --deep -s - "build/$name.app" "build/$name.vst3" "$unit" 2>/dev/null
    [ "$1" = install ] || return 0
    plugins=$HOME/Library/Audio/Plug-Ins
    mkdir -p "$HOME/Applications" "$plugins/VST3" "$plugins/Components"
    rm -rf "$HOME/Applications/$name.app" "$plugins/VST3/$name.vst3" "$plugins/Components/$name.component"
    cp -R "build/$name.app" "$HOME/Applications/"
    cp -R "build/$name.vst3" "$plugins/VST3/"
    cp -R "$unit" "$plugins/Components/"
    echo "installed: ~/Applications/$name.app, and in ~/Library/Audio/Plug-Ins: VST3/$name.vst3 and Components/$name.component"
}

for_windows() {
    x=${XWIN:-$HOME/.cache/cargo-xwin/xwin}
    export LIB="$x/crt/lib/x86_64;$x/sdk/lib/um/x86_64;$x/sdk/lib/ucrt/x86_64"
    out=build/windows
    inside=$out/$name.vst3/Contents/x86_64-win
    mkdir -p "$inside"
    blood build "$package.app.main" --target x86_64-pc-windows-msvc -o "$out/$name.exe"
    blood build "$package.plugin" --target x86_64-pc-windows-msvc --emit cdylib -o "$inside/$name.dll"
    mv "$inside/$name.dll" "$inside/$name.vst3"
    rm -f "$inside/$name.lib"
    cp shared/app/lib/windows/SDL3.dll "$out/"
    # A program with a window, and not one that opens a console: 2 in the header instead of 3.
    header=$(od -An -tu4 -j60 -N4 "$out/$name.exe" | tr -d ' ')
    printf '\002' | dd of="$out/$name.exe" bs=1 seek=$((header + 92)) conv=notrunc 2>/dev/null
}

for synth in $synths; do
    name=${synth%%:*}
    code=${synth##*:}
    package=${synth#*:}
    package=${package%:*}
    case ${1:-} in
    windows) for_windows ;;
    *) if [ "$(uname)" = Darwin ]; then on_mac "${1:-}"; else on_linux "${1:-}"; fi ;;
    esac
done

names=
for synth in $synths; do names="$names ${synth%%:*}"; done
case ${1:-} in
windows)
    installer=$PWD/build/synthin-$version-windows.exe
    NSISDIR=$PWD/packaging/lib/nsis packaging/lib/nsis/makensis -V2 -DVERSION="$version" -DOUT="$installer" packaging/windows.nsi
    echo "installer: ${installer#"$PWD/"}"
    ;;
install) ;;
*) if [ "$(uname)" = Darwin ]; then packaging/macos.sh "$version" $names; fi ;;
esac
