# Cue Banks Lite

A free Godot 4 editor dock that groups numbered audio takes into families and writes one `AudioStreamRandomizer` resource per family.

- Free and MIT licensed.
- Built with an AI coding assistant.

## What it does

1. Pick a folder inside `res://`. The plugin scans `.wav`, `.ogg` and `.mp3` files.
2. Files are grouped by stripping a trailing number: `step_01`, `step-2` and `step 3` all become the family `step`.
3. Each family shows its take count and any numbering gaps.
4. Set the playback mode (random no repeats, random, sequential), `random_pitch` and `random_volume_offset_db`.
5. Write one `.tres` per family into an output folder you choose.

Single-file families are listed but skipped.

## Lite limit

At most 3 families are written per run. Extra families are shown greyed out.

Cue Banks for Godot 4 (full version) exports every family, with weights and auditioning: https://bhoz4.itch.io/cue-banks?utm_source=godot-asset-library&utm_medium=plugin

## Install

1. Copy `addons/cue_banks_lite` into your project's `addons` folder.
2. Open Project Settings > Plugins and enable "Cue Banks Lite".
3. Find the "Cue Banks" dock in the bottom-right dock area.

Requires Godot 4.2 or newer.

## Sample

The `sample/` folder has two families, `step` and `coin`, with three short WAV takes each, for trying the plugin.
