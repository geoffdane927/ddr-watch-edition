# DDR Watch Edition

A four-lane Dance Dance Revolution-inspired rhythm game for the Garmin Instinct 2. The game is designed around the watch's physical buttons and its built-in tone generator.

## Current implementation

The first watch-app scaffold is now in the repository:

- Monkey C Connect IQ app entry point and input delegate.
- Four-lane playfield drawn with native graphics primitives (no external art assets required).
- Falling notes, hit window, score, combo, misses, start/replay flow.
- Python MIDI converter for generating three chart difficulties.
- Monophonic tone sequence generation using **highest active MIDI pitch wins**.

This is an initial development scaffold. It has not yet been compiled with the Garmin SDK or tested on an Instinct 2. The four-button mapping and tone playback behavior need device/simulator validation.

## Repository layout

- `manifest.xml`, `monkey.jungle` — Connect IQ project configuration.
- `source/` — Monkey C watch application.
- `source/GeneratedData.mc` — generated chart/audio data (currently contains a small demo fallback).
- `resources/strings/` — app name resource.
- `tools/midi_to_chart.py` — MIDI parser, difficulty generator, and tone-track generator.
- `tools/requirements.txt` — Python dependencies.
- `Dance Dance Revolution - Butterfly.mid` — MIDI file supplied for the initial Butterfly template.

## Requirements

- Garmin Instinct 2.
- Garmin Connect IQ SDK.
- Visual Studio Code with the Garmin Monkey C extension, or the SDK's `monkeyc` compiler.
- Python 3.9 or newer.

## Generate charts from your MIDI

From the repository root on Windows:

```powershell
py -m pip install -r tools/requirements.txt
py tools/midi_to_chart.py "Dance Dance Revolution - Butterfly.mid" --title "Butterfly"
```

The script writes `source/GeneratedData.mc`. Run it again whenever you replace the MIDI file or add a different song. The generated data is compiled into the watch app; the watch does not need to parse a MIDI file itself.

You can use another MIDI file and title:

```powershell
py tools/midi_to_chart.py "path\to\your-song.mid" --title "Your Song"
```

The converter currently creates:
- **Easy:** wider spacing between steps.
- **Normal:** medium note spacing.
- **Hard:** all detected onset groups.

The four lanes are assigned deterministically from the MIDI pitch. Chord notes that begin in the same short timing bucket are reduced to one step using the highest pitch, so a single button press can represent that instant.

## Highest-note-only audio

The Instinct 2 tone generator is monophonic for this use. The converter therefore creates a timeline from every MIDI note-on/note-off boundary. For each time slice:

1. Find all MIDI notes that are currently active.
2. Select the note with the greatest MIDI pitch.
3. Emit only that pitch as a tone.
4. If it ends while a lower note remains active, return to the next-highest active pitch.
5. Emit a quiet placeholder segment when no notes are active, preserving the timing of rests.

This means overlapping chords and instruments never request simultaneous tones. It follows the highest active melody line rather than arpeggiating chords.

## Controls

The initial input delegate maps four Connect IQ key events to lanes:

| Lane | Physical corner | Connect IQ key |
|---|---|---|
| 1 | Top-left | Light |
| 2 | Top-right | Enter / GPS |
| 3 | Bottom-left | Down |
| 4 | Bottom-right | Escape / Back |

The middle-left Up/Menu button starts the song from the title screen; Menu cycles difficulty. This uses the four corner controls for gameplay and keeps the middle-left button for menu actions. Physical key delivery still needs to be verified on the Instinct 2.

## Build and install

1. Install the Garmin Connect IQ SDK and Monkey C extension.
2. Open this repository folder in Visual Studio Code.
3. Generate `source/GeneratedData.mc` using the command above.
4. Use the Monkey C extension's **Build for Device** command and select **Instinct 2**.
5. Copy the generated `.PRG` file to the watch's `GARMIN/APPS` folder, or use the extension's supported device installation workflow.

A developer key may be required by the SDK build process. The exact command-line build invocation depends on the local SDK installation and signing key.

## Known prototype limitations

- The app has not yet been compiled or tested on hardware.
- Tone profiles are currently submitted as one sequence; maximum practical sequence length and tone timing must be checked on the watch.
- A 1 Hz tone profile is used as a rest placeholder to preserve timing. If the Instinct 2 does not treat this as silent, the audio scheduler will need a different rest implementation.
- The first chart-generation pass uses pitch-based lane assignment and simple spacing rules; it is not yet a full StepMania-style chart authoring system.
- The UI uses simple drawn shapes and text rather than bitmap artwork.

## Copyright and music

Only use MIDI files you have the right or permission to use. Do not redistribute copyrighted arrangements without permission. The MIDI file currently in the repository was added by the repository owner; this project does not provide other song arrangements.
