# DDR Watch Edition

A Dance Dance Revolution-inspired rhythm game for the Garmin Instinct 2, designed to be played directly on the watch with its physical buttons.

The goal is to turn MIDI songs into compact note charts that can run on the watch without a paired smartphone during gameplay.

## Project goals
- Play four-lane rhythm charts using the Instinct 2's physical buttons.
- Import MIDI files supplied by the user.
- Generate multiple chart difficulties from the same MIDI source.
- Keep watch-side chart data compact for a wearable device.
- Build and install the app using the Garmin Connect IQ SDK.

## Current status
The watch application, MIDI conversion tool, difficulty generation, and build workflow are planned but are not implemented yet.

## Requirements
- Garmin Instinct 2
- Garmin Connect IQ SDK and Monkey C tools
- Visual Studio Code with the Monkey C extension (recommended)
- Python 3 for the planned MIDI conversion utility

The app is intended to run locally on the watch. A phone connection should not be required to play songs once the app has been built and installed.

## Adding your MIDI files
You will provide the MIDI files for the songs you want to play. The initial example song is Butterfly by Smile.dk; the repository includes the user-provided MIDI file at the repository root.

When the converter is added, the intended workflow will be:
1. Put your legally obtained MIDI file in the project's MIDI input folder.
2. Run the chart-building script.
3. Generate Easy, Normal, and Hard charts.
4. Build the Connect IQ app.
5. Install the resulting app on the Instinct 2.

The exact input folder and command will be documented when the converter is implemented. The MIDI file will be the source of truth, so changing songs should not require editing the watch application's source code.

## Monophonic watch audio: highest-note priority
The Instinct 2's beep playback can produce only one tone at a time. The MIDI playback/conversion logic must therefore reduce overlapping MIDI notes to a single audible note:

- At every moment, consider all MIDI notes that are currently held/active.
- Play only the active note with the highest pitch.
- If that highest note ends while a lower note is still active, switch to the next-highest active note.
- If two or more notes have the same pitch, treat them as one audible pitch rather than trying to play them together.
- When no MIDI notes are active, stop the tone.

This is a highest-pitch-priority monophonic mix, not a chord/arpeggio. It preserves the top line when the source MIDI contains chords or multiple instruments and avoids trying to sound multiple beeps simultaneously.

## Planned difficulty levels
- Easy: simpler patterns with fewer simultaneous or closely spaced steps.
- Normal: more varied patterns with moderate note density.
- Hard: denser patterns and more challenging sequences.

Exact chart-generation rules will be tuned during implementation and testing on the watch.

## Controls
The game is intended to use four physical buttons as the four rhythm lanes. The final lane-to-button mapping will be documented after verifying the Instinct 2's Connect IQ input events and testing on-device.

## Copyright and music
You provide the MIDI files and are responsible for having the rights or permission needed to use them. Do not commit copyrighted MIDI arrangements unless you have permission to redistribute them. The project code and chart-generation tools are separate from the music files.

## Planned project contents
- A Monkey C Connect IQ watch application.
- A Python MIDI-to-chart converter.
- Difficulty-generation logic.
- A monophonic MIDI playback track using highest-active-pitch priority.
- Generated chart resources packaged with the watch app.
- Build and installation instructions for the Garmin Instinct 2.

More detailed commands will be added as these components are implemented.
