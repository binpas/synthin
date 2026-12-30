# synth-80

A polyphonic synthesizer in the tradition of the Deckard's Dream and the Yamaha CS-80, as a program and as a VST3 plugin. Eight keys, two complete voices for each key, and pressure for every finger.

It is written in [Blood](https://github.com/anomalyco/blood), a pre-alpha language, without any C. `workspace.blood` pins the compiler to 0.0.20, because every release can break the syntax.

## Build and run

Linux x86-64 with AVX2, Clang 16 or newer, and the development packages of SDL3, ALSA, libusb and Xlib.

```sh
./build.sh            # build/synth-80 and build/synth-80.vst3
./build.sh install    # also to ~/.local/bin and ~/.vst3
PATH="$HOME/.blood/bin:$PATH" blood test --release
```

| Option | What it does |
|---|---|
| `--render FILE.wav --preset N --notes 48,55,60 --seconds S` | Plays into a file, without a sound device |
| `--shot FILE.ppm --scale S --bank` | Draws the panel into a file |
| `--push-shot FILE.ppm --page 0-7` | Draws a page of the Push 2 screen into a file |

## The sound

Voice I and voice II have the same controls:

- **Oscillator**: feet, saw, square with width and its own PWM, noise.
- **HPF / LPF**: two resonant 12 dB filters in series.
- **Filter contour**: starts at the *initial level* (IL) below the slider, rises to the *attack level* (AL) above it, and falls back to the slider. On release it goes down to IL again.
- **Mixer**: the filtered sound, a pure sine that passes the filter by, and the level.
- **Amplifier**, **velocity** and **touch**: an ADSR, and how far velocity and pressure change brilliance and level.

Both voices share the mix, detune, sub oscillator, ring modulator with its own envelope, portamento or glissando, keyboard response, drift, chorus / ensemble / tremolo, drive, echo and a large reverb. `ONSET` starts each note off pitch, like the CS-80.

## The panel

The colour of a cap tells what it is for, as on the CS-80: white moves the pitch, green the brightness, red the resonance, grey the loudness. Black shapes a contour and yellow ends it.

The value of each control stands under it. A tablet stays lit while its voice is as the tone made it. A tone changes the sliders of its voice only, not what both voices share. The colour of a tablet is its family: yellow for strings and plucked sounds, red for brass, white for pipes, green for funk.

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

Presets of your own are text files in `~/.local/share/synth-80/presets`.

## MIDI

The program connects to every MIDI device by itself, also when it is plugged in later. Other programs can connect to its port `synth-80: MIDI in`. In the plugin, the host brings the MIDI.

Poly and channel pressure, pitch bend, pedal (64), expression (11) and wheel (1) work at once; so do 5 portamento, 7 volume, 8 mix, 71 resonance, 74 brilliance, 76 and 77 sub oscillator, 91 reverb, 93 chorus and 94 detune. For an MPE controller, turn `MPE` on: each channel then has its own bend over 48 semitones, pressure, and brilliance on 74.

## Push 2

The program finds a Push 2 by itself. In the plugin, press `PUSH 2` on the panel; it works while the editor is open. Only one program at a time can have the display.

| On the Push | Does |
|---|---|
| Pads | Play in a scale, each with its own pressure |
| Buttons over the screen | The eight pages of controls |
| Eight encoders | The controls on the screen. Hold Shift for fine steps |
| Buttons under the screen | Voice I, voice II, link both, scale, root, preset back and on |
| Octave, Scale, arrows | Octave, next scale, presets |
| Tempo, swing and master encoders | Preset, brilliance, volume |
| Touch strip, pedal | Pitch bend, sustain |

Lights and display always run at full brightness. Connect the power supply of the Push: on USB power alone, its firmware limits the lights to about 7% and the display to about the same.

If the tube says `PUSH: NO USB`, the pads work but USB access is missing. Copy `packaging/50-push2.rules` to `/etc/udev/rules.d/`, run `sudo udevadm control --reload`, and plug the Push in again.

## The source

- `core/`: the synth, without devices. `voice.blood` computes the eight keys side by side in one vector; `engine.blood` is the audio thread; `board.blood` is what the threads share, all in atomic words; `panel.blood` is the layout and the mouse, `panel_view.blood` the look, `screen.blood` the tube, `print.blood` the lettering; `push.blood` is the mind of the Push.
- `io/`: the ALSA sequencer and libusb, on two threads.
- `app/`: the program, on SDL3.
- `vst3/`: the plugin. `com.blood` builds the tables of functions that C++ hosts expect.
- `tools/letters.py`: writes the outlines of the lettering into `core/letters.blood`. Only needed to change the typeface.

The lettering is TeX Gyre Heros Condensed, under the GUST Font License (`packaging/GUST-FONT-LICENSE.txt`).
