#!/bin/sh
# Packs the bundles in build/ into a disk image with an installer: packaging/macos.sh VERSION synth...
# Run by build.sh. The installer puts programs into Applications and plugins into Library/Audio/Plug-Ins,
# for all users or only for the one who runs it. What it writes has no quarantine mark, so hosts load the
# plugins although Apple does not know who signed them.
set -eu
cd "$(dirname "$0")/.."
version=$1
shift
out=$PWD/build/synthin-$version-macos.dmg
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/parts" "$work/image"

# One package: bundle, folder where it goes, identifier.
part() {
    rm -rf "$work/root"
    mkdir "$work/root"
    cp -R "$1" "$work/root/"
    pkgbuild --analyze --root "$work/root" "$work/part.plist" >/dev/null
    # Otherwise the installer looks for an older copy anywhere on the disk and writes over that one.
    plutil -replace 0.BundleIsRelocatable -bool NO "$work/part.plist"
    pkgbuild --quiet --root "$work/root" --component-plist "$work/part.plist" --install-location "$2" --identifier "$3" --version "$version" "$work/parts/$3.pkg"
}
choices= apps= plugins= units=
for name in "$@"; do
    for kind in app vst3 component; do
        id=io.github.binpas.$name.$kind
        case $kind in
            app) part "build/$name.app" /Applications "$id"; apps="$apps<line choice=\"$id\"/>" ;;
            vst3) part "build/$name.vst3" /Library/Audio/Plug-Ins/VST3 "$id"; plugins="$plugins<line choice=\"$id\"/>" ;;
            component) part "build/$name.component" /Library/Audio/Plug-Ins/Components "$id"; units="$units<line choice=\"$id\"/>" ;;
        esac
        choices="$choices<choice id=\"$id\" title=\"$name\"><pkg-ref id=\"$id\"/></choice><pkg-ref id=\"$id\" version=\"$version\">$id.pkg</pkg-ref>
"
    done
done
cat > "$work/distribution.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<installer-gui-script minSpecVersion="2">
<title>synthin $version</title>
<options customize="allow" require-scripts="false" hostArchitectures="arm64"/>
<domains enable_anywhere="false" enable_currentUserHome="true" enable_localSystem="true"/>
<volume-check><allowed-os-versions><os-version min="15.0"/></allowed-os-versions></volume-check>
<choices-outline><line choice="apps">$apps</line><line choice="units">$units</line><line choice="plugins">$plugins</line></choices-outline>
<choice id="apps" title="Programs" description="Ten synthesizers for the folder Applications."/>
<choice id="units" title="Audio Units" description="The same ten for GarageBand, Logic Pro and other music software, in Library/Audio/Plug-Ins/Components."/>
<choice id="plugins" title="VST3 plugins" description="The same ten for Cubase, Reaper, Bitwig and other music software, in Library/Audio/Plug-Ins/VST3."/>
$choices</installer-gui-script>
XML
productbuild --quiet --distribution "$work/distribution.xml" --package-path "$work/parts" "$work/image/Install synthin.pkg"
cp packaging/THIRD-PARTY.txt "$work/image/Third-party licenses.txt"
cat > "$work/image/Read me first.txt" <<TEXT
synthin $version: synth-80, Juniper, Dexter, Minnow, Sibyl, Junebug, Weasel, Syrinx, Hecate and Terrapin

For a Mac with Apple silicon and macOS 15 or newer.

1. Open "Install synthin.pkg". The Mac says that it cannot check it, because it is not signed by a
   developer that Apple knows. Choose Done.
2. Open System Settings, Privacy & Security, and scroll down to Security. Choose "Open Anyway".
3. Follow the installer. "Customize" lets you leave out single programs or plugins.

The programs go to Applications, and the plugins to /Library/Audio/Plug-Ins: the Audio Units into Components
and the others into VST3. If you install only for yourself, these folders are in your home folder. Your music
software finds the plugins when it starts the next time.

GarageBand: make a new software instrument track, and open Smart Controls (B). Under Plug-ins, click the
instrument and choose AU Instruments, binpas, and the synth. GarageBand and Logic Pro may ask once whether they
may lower their security settings, because a synth writes the sounds that you store into its own folder.

To remove a synth, delete its program, its .component and its .vst3. Your own sounds are in
~/Library/Application Support, in a folder with the name of each synth.
TEXT
rm -f "$out"
hdiutil create -quiet -volname "synthin $version" -srcfolder "$work/image" -format ULFO -ov "$out"
echo "installer: ${out#"$PWD/"}"
