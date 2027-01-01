# synthin

<img src="synth-80/app/icon/128.png" width="80" alt="synth-80"> <img src="juniper/app/icon/128.png" width="80" alt="juniper"> <img src="dexter/app/icon/128.png" width="80" alt="dexter"> <img src="minnow/app/icon/128.png" width="80" alt="minnow"> <img src="sibyl/app/icon/128.png" width="80" alt="sibyl"> <img src="junebug/app/icon/128.png" width="80" alt="junebug"> <img src="weasel/app/icon/128.png" width="80" alt="weasel"> <img src="syrinx/app/icon/128.png" width="80" alt="syrinx"> <img src="hecate/app/icon/128.png" width="80" alt="hecate"> <img src="terrapin/app/icon/128.png" width="80" alt="terrapin">

A collection of polyphonic synthesizers, each one a program and a VST3 plugin, and on the Mac also an Audio Unit:

- **synth-80**, in the tradition of the Deckard's Dream and the Yamaha CS-80: eight keys, two complete voices for each key, and pressure for every finger.
- **Juniper**, after the Roland Jupiter-8: eight keys, two sounds that play together or share the keyboard, an arpeggiator, and buttons in every colour.
- **Dexter**, after the Yamaha DX7: sixteen keys, six operators in 32 algorithms, and it reads DX7 cartridges.
- **Minnow**, after the Minimoog Model D: three oscillators, a ladder of transistors, one key at a time or eight.
- **Sibyl**, after the Sequential Circuits Prophet-5: eight voices that are not quite alike, poly-mod, sync, and two filters.
- **Junebug**, after the Roland Juno-106: one oscillator with a sub oscillator, sliders for everything, and the chorus.
- **Weasel**, after the Buchla Music Easel: a folded sine, two low-pass gates that pluck, a five-step sequencer, and patch cables.
- **Syrinx**, after the Erica Synths Syntrx II: three oscillators, and a matrix of 256 pins that connects everything to everything.
- **Hecate**, after the Make Noise Strega: one oscillator, and a worn delay that disturbs it in return.
- **Terrapin**, after the SOMA Terra: 32 engines, four touch sensors, and a tuning of your own for each of the twelve notes.

It is written in [Blood](https://github.com/anomalyco/blood), a pre-alpha language, without any C. `workspace.blood` pins the compiler to 0.0.29, because every release can break the syntax.

## Build and run

On Linux x86-64 with AVX2: Clang 16 or newer, and the development packages of SDL3, ALSA, libusb and Xlib.

```sh
./build.sh            # programs and plugins into build/
./build.sh install    # also to ~/.local/bin and ~/.vst3, with icons for the desktop
PATH="$HOME/.blood/bin:$PATH" blood test --release
```

On a Mac with Apple silicon and macOS 15 or newer: the command line tools of Xcode and Blood. The bundles have no signature that Apple knows.

```sh
tools/libs.sh macos   # once: SDL3 and libusb
./build.sh            # .app, .component and .vst3 bundles into build/, and a disk image with an installer
./build.sh install    # also to ~/Applications and ~/Library/Audio/Plug-Ins
```

For Windows, from Linux: LLVM (`clang`, `lld-link`, `llvm-lib`, `llvm-ar`) and the libraries that `cargo-xwin` downloads. `XWIN` names their folder if it is not `~/.cache/cargo-xwin/xwin`.

```sh
tools/libs.sh windows # once
./build.sh windows    # into build/windows, and an installer; SDL3.dll belongs next to the programs
```

### Installers

| System | File in `build/` | Programs | Plugins |
|---|---|---|---|
| Windows | `synthin-VERSION-windows.exe` | `C:\Program Files\synthin`, and the start menu | `C:\Program Files\Common Files\VST3` |
| macOS | `synthin-VERSION-macos.dmg` | `/Applications` | `/Library/Audio/Plug-Ins`: Audio Units in `Components`, VST3 in `VST3` |
| Linux | `./build.sh install` | `~/.local/bin`, and the desktop menu | `~/.vst3` |

These are the folders where music software looks for plugins by itself. In both installers you can leave out single programs and plugins. On a Mac you can also install only for yourself; then these folders are in your home folder. On Windows, remove everything in Settings under Installed apps. Your own sounds stay.

Nobody has signed the installers, so Windows and macOS warn before they open them. On Windows, choose *More info* and *Run anyway*. On a Mac, try to open the package once, and then choose *Open Anyway* in System Settings under Privacy & Security.

The sound and the pictures are the same, bit for bit, on all three systems. The Push 2 is only tested on Linux, and MIDI devices are not tested on Windows.

| Option | What it does |
|---|---|
| `--render FILE.wav --preset N --notes 48,55,60 --seconds S` | Plays into a file, without a sound device |
| `--shot FILE.ppm --scale S --bank` | Draws the panel into a file |
| `--push-shot FILE.ppm --page 0-7` | Draws a page of the Push 2 screen into a file |
| `--icon FILE.rgba --size N` | Draws the icon into a file: four bytes for each pixel |

## synth-80

### The sound

Voice I and voice II have the same controls:

- **Oscillator**: feet, saw, square with width and its own PWM, noise.
- **HPF / LPF**: two resonant 12 dB filters in series.
- **Filter contour**: starts at the *initial level* (IL) below the slider, rises to the *attack level* (AL) above it, and falls back to the slider. On release it goes down to IL again.
- **Mixer**: the filtered sound, a pure sine that passes the filter by, and the level.
- **Amplifier**, **velocity** and **touch**: an ADSR, and how far velocity and pressure change brilliance and level.

Both voices share the mix, detune, sub oscillator, ring modulator with its own envelope, portamento or glissando, keyboard response, drift, chorus / ensemble / tremolo, drive, echo and a large reverb. `ONSET` starts each note off pitch, like the CS-80.

### The panel

The colour of a cap tells what it is for, as on the CS-80: white moves the pitch, green the brightness, red the resonance, grey the loudness. Black shapes a contour and yellow ends it.

The value of each control stands under it. A tablet stays lit while its voice is as the tone made it. A tone changes the sliders of its voice only, not what both voices share. One exception: the first tone after a preset turns `DEPTH` of the ring modulator to zero, because that belongs to the preset and makes other tones rough. The colour of a tablet is its family: yellow for strings and plucked sounds, red for brass, white for pipes, green for funk.

The tube shows the sound. While you point at a control, it shows what that control changes and its value; the other voice stays visible behind.

| Do | For |
|---|---|
| Drag up or down, or turn the wheel | Move a control. Shift is finer |
| Double-click | The first position |
| Right-click, then move a controller | MIDI learn. Shift and right-click forgets it |
| Press a tablet | Give one voice a tone: the upper row is for voice I, the lower row for voice II |
| Press `MEMORY` or the tube | The list of complete sounds: 17 of the synth, then your own. `STORE` keeps one |
| Turn the wheel on the tube | The sound before or after |
| Drag along the red ribbon | Bend the pitch |
| `Z S X D C …` and `Q 2 W 3 E …` | Play (program only). Up and down change the octave, left and right the sound |

## Juniper

### The sound

- **LFO**: four waveforms, and a delay that brings it in slowly.
- **VCO modulator**: how far the LFO and envelope 1 move the pitch of either oscillator, and what moves the width of the pulse.
- **VCO-1 and VCO-2**: cross modulation, sync, and a second oscillator that can go down to the speed of an LFO.
- **HPF and VCF**: a high-pass, then a resonant low-pass of 12 or 24 dB, moved by either envelope, the LFO and the keyboard.
- **ENV-1 and ENV-2**: two ADSRs that can be shorter on high keys. The first can work upside down.

There are two of these sounds, *upper* and *lower*. `WHOLE` plays the upper one, `DUAL` both, and `SPLIT` one on each side of the split point. The assign modes are `SOLO`, `UNISON`, `POLY 1` and `POLY 2`; with `POLY 2`, a new chord cuts off the end of the one before. In the split mode, the arpeggiator plays the lower side only.

### The panel

The sliders show one sound at a time: `UPPER` and `LOWER` choose which one. The buttons `1` to `8` and `A` to `H` are the sixteen patches. `WRITE` keeps a sound, `MEMORY` or the display opens the list. The lever at the left bends the pitch, and the four sliders above it say how far. Mouse and computer keyboard work as on synth-80.

## Dexter

### The sound

Six operators, each a sine with an envelope of its own. One can be heard, or move the phase of others; the algorithm says which. The numbers are those of the DX7, from 0 to 99, and so are the curves behind them: envelopes that fall evenly in decibels, keyboard scaling with a break point, velocity, the LFO and the pitch envelope.

New are `BRIGHT`, which turns all modulators up or down at once, `DAC`, which adds the grain of the converter of 1983, unison and portamento, and the effects of the other synths.

### The panel

The DX7 has one slider for 150 numbers. Here each operator has a row with all of its numbers. Drag one up or down, or turn the wheel over it. Teal operators are heard, lilac ones move others.

The 32 pictures along the upper edge choose the algorithm, and the 32 buttons over the keys a voice. A press on `OP 1` to `OP 6` turns an operator off. `WHEEL` and `TOUCH` say how far the modulation wheel and the pressure go, and `MOVES` what they move: the pitch, the level, the bias of the envelopes, or the brightness. As on the DX7, the first two need `PITCH SENS` or `AMP MOD` over zero.

### Cartridges

Put `.syx` files into the folder of your own sounds (see below), as they are: banks of 32 voices or single ones. Their voices stand at the end of the list on the display. The effects and what the hands do are not part of a cartridge and start at their first positions.

## Minnow

### The sound

- **Three oscillators** from 32 to 2 feet, with six waveforms. In the range `LO` they are LFOs. With `OSC. 3 CONTROL` off, the third one no longer follows the keys, and its frequency knob reaches over the whole range.
- **Modulation**: the third oscillator, noise, or some of both, also at the speed of sound. The red rockers send it to the oscillators and to the filter, and the modulation wheel lets it in.
- **Mixer**: every source has a rocker and a volume. `FEEDBACK` is the trick of a cable from the output to the external input: it makes the sound fatter, and in the end it growls.
- **Filter**: four steps of transistors, each of which bends what is loud. Over 8 on `EMPHASIS` it whistles by itself; with both `KEYBOARD CONTROL` rockers on, one can play that whistle.
- **Contours**: attack, decay and sustain. The rocker `DECAY` beside the keys lets a sound ring after the key; without it, it stops at once. `GLIDE` works only with its rocker.

### Playing

`MONO` plays one key at a time. `PRIORITY` chooses between the last key and, as on the original, the lowest one. With `SINGLE`, the contours start only after all keys were up. `UNISON` puts eight voices on a key, and `POLY` plays chords.

The plate in the wood holds what the original never had: these modes, an arpeggiator, velocity, pressure, chorus, drive, echo and reverb.

## Sibyl

### The sound

- **Oscillators A and B**: saw and pulse on A; saw, triangle and pulse on B. The waves of one oscillator add up. `SYNC` ties A to B. B can leave the keys, or run as slowly as an LFO.
- **Poly-mod**: the filter envelope and oscillator B of each voice move the pitch of A, the width of its pulse, or the filter, also at the speed of sound. This is where the bells and the tearing sync sounds come from.
- **Filter**: `REV 1/2` is the one of the first instruments, which bends what is loud in each of its four steps. `REV 3` is the later one, which stays cleaner. Both whistle at full resonance.
- **LFO and wheel-mod**: the modulation wheel lets the LFO, noise, or some of both move what is lit in its row. `INITIAL AMOUNT` lets some of it in without the wheel.
- **`VINTAGE`** says how far the eight voices differ from each other. Each new note takes the voice that has rested longest.

### The panel

There are 40 programs in five banks of eight, as on the original. The buttons `1` to `8` choose a program of the bank that plays. `BANK` goes to the next bank, and the second red figure blinks until you press a program. `PRESET` opens the list, and `RECORD` keeps a sound. Your own sounds have no bank, so the red figures show two dashes.

The plate in the wood holds what the original never had: an arpeggiator, velocity, pressure, chorus, drive, echo and reverb.

## Junebug

### The sound

- **DCO**: one clock makes the pulse, the saw and a square an octave below (`SUB`), so they stay together and no voice drifts. `PWM` makes the pulse narrower, by hand (`MAN`) or with the LFO.
- **HPF** has four places: `0` adds bass, `1` leaves all as it is, `2` and `3` take the bass away.
- **VCF**: four poles that bend what is loud. At full `RES` it whistles, and with `KYBD` at 10 it can be played. The switch beside `ENV` turns the envelope over.
- **VCA**: `ENV` follows the envelope, `GATE` only the key. `LEVEL` makes your sounds equally loud.
- **CHORUS**: `I` is slow and `II` is faster. `I+II` is the fast tremble of the older Juno-60; the Juno-106 could not do it.
- **LFO**: `DELAY` lets it in late. It waits again only when all keys were up.
- **ASSIGN**: `1` lets old notes ring, `2` cuts them when you play a new one, and `UNI` puts all eight voices on one key.

### The panel

Press a `BANK` and then a `PATCH NUMBER`. `GROUP` changes between A, the 64 sounds of the synth, and B, your own sounds in the order of the list. `WRITE` keeps a sound, and `MEMORY` opens the list.

The three levers at the bender say how far it moves the pitch and the filter, and how much of the LFO comes in when you push it away. For that, there is a small lever beside it; the modulation wheel does the same.

The black plate holds what the original never had: an arpeggiator, velocity, pressure, differences between the voices, drive, echo and reverb.

## Weasel

### The sound

- **The complex oscillator** is a sine. `TIMBRE` folds it over and over, which gives the overtones; `WAVESHAPE` mixes in a spike, a square or a triangle.
- **The modulation oscillator** moves the other one: `BALANCED` multiplies them, `AMPLITUDE` and `FREQUENCY` are what they say. In the range `LOW` it is an LFO. It can also be heard through the second gate.
- **The low-pass gates** have a lamp and a light cell inside. The cell wakes quickly and falls asleep slowly, and it closes the loudness and the filter together. That is the sound of a struck piece of wood.
- **The envelope** has a time for `SUSTAIN`, not a level. In `SELF` it starts again when it ends.
- **The pulser, the sequencer and the random voltage** run once for all keys, and each can start the others.

### The panel

Each of the seven jacks under the sliders takes one source: press it, and the cable goes to the next one. The short slider over it says how much comes through. At full depth, a step of the sequencer on `PITCH` moves the note by what the slider says, in semitones.

## Syrinx

### The sound

Everything goes through the matrix. Without a pin, there is silence. The rows are the sources, and the columns are where they go; each press on a pin makes it weak, medium, strong, and takes it out. Music software can move every pin too. In your own sounds, a pin is called `pin.ROW.COLUMN`.

- **Oscillator 3** goes from one swing in half a minute to 5 kHz.
- **The filter** is a high-pass and a low-pass in a row. With much resonance it whistles, and `KEYS` on the plate lets the keys play that whistle.
- **The trapezoid** rises, stays, falls and waits. With `OFF` at its end it waits for a key; below that it starts again by itself. `SIGNAL` is the amplifier that it opens.
- **The delay** has an input and an output in the matrix, so it can feed back through the filter or the ring modulator.
- **The sequencer** of 16 steps plays while a key is down, from that key on.

The original has inputs for other instruments. In their rows, Syrinx has velocity, pressure and the modulation wheel.

## Hecate

### The sound

The oscillator is silent until something activates it: the keys, a constant, the agitation, or the delay itself. What it says goes into the experiment: a delay with six heads that gets darker and noisier the longer it is, with a filter in its feedback. `INTERFERENCE` sends the result back to the oscillator.

- **`TONES`** goes from a triangle over folds and a saw to a pulse with the octaves below it.
- **`DECAY`** is how long the experiment remembers. At its end it does not forget while a key is down. Without a key it always fades.
- **`AGITATION`** rises and falls by itself, from once in a minute to the speed of sound, or once for each key.
- **The bridges:** each of the six square plates takes one of the five round ones. `PRESS` is how hard the fingers touch them; the modulation wheel and pressure add to it.

What drones on the original drones here with `HOLD`. `ALL OFF` ends it within twenty seconds.

## Terrapin

### The sound

`ENGINE` chooses one of 32 instruments: eight for chords, eight experiments, eight basses and eight solo voices. Each gives its own jobs to the four brass sensors `A` to `D`, to `SEA` and `SUN`, and to the six lamps of the triangle. The panel prints these jobs beside them, and the glass says more when the mouse is there.

- **The sensors** stay where you put them. `TOUCH TO` adds pressure and the modulation wheel to one of them, and `SENSORS` is how slowly it falls back.
- **The twelve domes** tune the notes from C to B by up to a semitone. `TUNING` has eight scales to start from, such as just intonation, slendro and seven equal steps.
- **The ball** is the motion sensor of the original: to the side it bends the pitch, and upward it moves the echo. `SWAY` moves it like a restless hand.
- **`LOW RATE`** halves the clock: an octave lower, slower and darker.
- Some experiments split the keyboard at C3 and C4 into three instruments.

The original makes some sounds with its microphone and by feeding its effects back. Terrapin uses the movement of the ball and a short copy of its own sound for these.

## Your own sounds

They are text files, in a folder for each synth:

| System | Folder |
|---|---|
| Linux | `~/.local/share/<synth>/presets` |
| macOS | `~/Library/Application Support/<synth>/presets` |
| Windows | `%APPDATA%\<synth>\presets` |

## MIDI

A program connects to every MIDI device by itself, also when it is plugged in later. On Linux and on a Mac, other programs can connect to its port `MIDI in`. In a plugin, the host brings the MIDI.

Poly and channel pressure, pitch bend, pedal (64), expression (11) and wheel (1) work at once, and so do these controllers. For an MPE controller, turn `MPE` on: each channel then has its own bend over 48 semitones, pressure, and brilliance on 74.

| Number | synth-80 | Juniper | Dexter | Minnow | Sibyl | Junebug |
|---|---|---|---|---|---|---|
| 5, 7 | Portamento, volume | The same | The same | The same | The same | The same |
| 8 | Mix of the voices | Balance of the sounds | | | | |
| 71, 74 | Resonance, brilliance | Resonance, cutoff | Feedback, bright | Emphasis, cutoff | Resonance, cutoff | Resonance, cutoff |
| 72, 73 | | Release, attack | | 73: attack | Release, attack | Release, attack |
| 76, 77 | Sub oscillator | | LFO speed and pitch | | 76: LFO | 76: LFO |
| 91, 93 | Reverb, chorus | The same | The same | The same | The same | The same |
| 94 | Detune | | | | | |
| 65, 75 | | | | Glide on and off, decay | | 65: Glide on and off |

| Number | Weasel | Syrinx | Hecate | Terrapin |
|---|---|---|---|---|
| 5, 7 | Portamento, volume | The same | The same | The same |
| 71, 74 | Timbre, level 1 | Resonance, low-pass | Decay, filter | Sea, sun |
| 72, 73 | Decay, attack | Decay, attack | Release, attack | Release, attack |
| 75, 76 | Pulser, modulation oscillator | High-pass, random speed | Tones, agitation | 76: release of the sensors |
| 77, 78, 79 | | Delay feedback and time, sequencer | 77, 78: time, absorb | |
| 91, 93 | Reverb, echo | 91: reverb | Reverb, blend | 91: effect |
| 16 to 19 | | | | Sensors A to D |
| 65 | | | Glide on and off | |
| 102, 103, 106, 107 | | | | Sway, sensitivity, effect time, drive |

## Push 2

A program finds a Push 2 by itself. In a plugin, press `PUSH 2` on the panel; it works while the editor is open. The first synth that finds the Push has it. When that one ends, the next one takes over within a second.

| On the Push | Does |
|---|---|
| Pads | Play in a scale, each with its own pressure |
| Buttons over the screen | The eight pages of controls |
| Eight encoders | The controls on the screen. Hold Shift for fine steps |
| Buttons under the screen | Voice I, voice II (upper and lower on Juniper), link both, scale, root, preset back and on. On the first three pages of Dexter: the six operators; with Shift, on and off. The synths with one voice use only the last four |
| Octave, Scale, arrows | Octave, next scale, presets |
| Tempo, swing and master encoders | Preset, brilliance, volume |
| Touch strip, pedal | Pitch bend, sustain |

Lights and display always run at full brightness. Connect the power supply of the Push: on USB power alone, its firmware limits the lights to about 7% and the display to about the same.

On Linux, if the display says `PUSH: NO USB`, the pads work but USB access is missing. Copy `packaging/50-push2.rules` to `/etc/udev/rules.d/`, run `sudo udevadm control --reload`, and plug the Push in again.

## The source

- `shared/kit`: all that the synths have in common, without devices. `model.blood` describes a synth as a table of controls; `keys.blood` and `engine.blood` give notes to voices and run the audio; `dsp.blood` and `effects.blood` are the building blocks of sound; `board.blood` is what the threads share, all in atomic words; `panel.blood`, `print.blood`, `keybed.blood` and `screen.blood` draw and read the mouse; `wood.blood`, `annex.blood` and `figures.blood` hold the walnut, the knobs, the small plate, the red figures and the lamps that several synths share; `push.blood` is the mind of the Push.
- `shared/io`: MIDI and USB for each system: `alsa.blood`, `core.blood` (macOS) and `mm.blood` (Windows).
- `shared/app`: the program, on SDL3.
- `shared/plugin`: the plugin. `com.blood` builds the tables of functions that C++ hosts expect, and `au.blood` makes an Audio Unit of the same object; `x11.blood`, `cocoa.blood` and `win32.blood` are its windows.
- `synth-80/`, `juniper/`, `dexter/`, `minnow/`, `sibyl/`, `junebug/`, `weasel/`, `syrinx/`, `hecate/` and `terrapin/`: what makes each synth itself. In `core/`, `params.blood` lists its controls, `voice.blood` computes eight keys side by side in one vector, `sound.blood` joins that to the engine, `factory.blood` has its sounds, and `panel.blood` and `panel_view.blood` its panel. `app/` and `plugin/` only connect it to the shared parts.
- `packaging/`: the scripts of the two installers, their pictures, and the licenses of the parts by others.
- `tools/icons.py`: writes the icon files in `<synth>/app/icon/` from the drawings in `<synth>/core/icon.blood`. Only needed to change an icon: build, run it, and build again.
- `tools/letters.py`: writes the outlines of the lettering into `shared/kit/letters.blood`. Only needed to change the typeface.

A new synth needs a folder like `juniper/`, a line in `workspace.blood`, and its name in `build.sh`.

The tables in `dexter/core/scales.blood` follow measurements of the DX7 by the [msfa](https://github.com/google/music-synthesizer-for-android) project (Apache License 2.0) and by [Dexed](https://github.com/asb2m10/dexed). The code is new.

The lettering is TeX Gyre Heros Condensed, under the GUST Font License (`packaging/GUST-FONT-LICENSE.txt`).
