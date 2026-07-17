# BatchAV Studio

A modern desktop GUI for the **MKVmerge and FFmpeg Scripting Tool** (`BatchAV.ps1` v3.5.0 by Pete).
Every CLI function is preserved and wrapped in a clean, dark-themed, Fluent-style Windows app.

![tech](https://img.shields.io/badge/tech-WPF%20%2B%20PowerShell%207-blue)

## Run it

- Double-click **`Launch BatchAV.cmd`**, or
- `pwsh -File BatchAV-GUI.ps1`

Requires **PowerShell 7.4+** on Windows (no .NET SDK, no build step, nothing to install for the app itself).

### Media tools it drives

| Tool | Install |
|---|---|
| FFmpeg / ffprobe | `winget install Gyan.FFmpeg` |
| MKVToolNix (mkvmerge, mkvextract, mkvpropedit) | `winget install MoritzBunkus.MKVToolNix` |
| tvmv (TV renaming, optional) | [github.com/keithfancher/tvmv](https://github.com/keithfancher/tvmv/releases/latest) |

Paths are auto-detected (standard install locations + PATH) and can be overridden in **Settings**.
A banner warns you at startup if anything is missing.

## Highlights

- **Working-folder model** (same as the CLI): pick a folder in the top bar; actions run on its files.
  Outputs go to `completed\` / `split\` subfolders exactly like the original script.
- **Shared file list** on the MKV / Video / Audio pages - search, check files to limit an action to
  them (nothing checked = all matching files, the original behavior), live per-file status during jobs.
- **Async job engine** - jobs run in background runspaces with the original per-task parallelism
  (`ForEach-Object -Parallel` semantics, throttles configurable in Settings), real-time colored
  activity log, per-file progress, graceful **Cancel** (kills running ffmpeg/mkvmerge processes),
  and a **job queue** (start another action while one runs - it queues).
- **Dry run** - flip the checkbox in the log bar to see every command that *would* run.
- **Command palette** - `Ctrl+K`, type, Enter.
- **Dark / light theme**, saved presets for encoders, Windows toast when a background job finishes,
  drag & drop a folder anywhere to switch to it.

## Feature map (CLI → GUI)

| CLI menu | GUI page |
|---|---|
| 2 MKV Tracks (remove/add/delay/propedit/mkvextract) | **MKV Tracks** |
| 3 Video Edit (convert/resize/split/combine/to-MKV/remove CC/M3U8) | **Video Edit** (sub-tabs) |
| 4 Audio Edit (convert/split/extract/chapters/volume/combine) | **Audio Edit** (sub-tabs) |
| 5 Analyze Files (7 reports) | **Analyze Files** (+ CSV/JSON export) |
| 6 Rename Files (tvmv) | **Rename Files** |
| 7 Settings / changelog / ffmpeg version check | **Settings** |

Notable upgrades over the CLI while keeping identical ffmpeg/mkvmerge arguments:

- 2-pass encodes get a unique `-passlogfile` per file, fixing the log-file collision the CLI had
  when two encodes ran in parallel.
- `Split Audio (Transcode)` had a `$using:` scope bug in the CLI - fixed here.
- "Generate chapters from silence" shows the proposed chapters in a table before writing the
  ffmetadata file.
- Analyze reports are sortable grids with color-coded resolutions and export buttons.
- MKV property editing replaces the interactive Y/N prompts with checkboxes (defaults = Auto mode)
  and asks for confirmation because it edits files in place.

## Keyboard shortcuts

| Keys | Action |
|---|---|
| `Ctrl+K` | Command palette |
| `Ctrl+O` | Browse for working folder |
| `Ctrl+1` … `Ctrl+7` | Switch page |
| `Ctrl+L` | Toggle activity log |
| `F5` | Refresh file list |

## Layout

```
BatchAV-GUI.ps1          entry point + window wiring
Launch BatchAV.cmd       double-click launcher
src/
  xaml/Styles.xaml       theme brushes + Fluent control styles
  xaml/MainWindow.xaml   window shell (chrome, sidebar, file panel, log, status bar)
  types.ps1              FileItem (INotifyPropertyChanged) for live grid updates
  settings.ps1           %APPDATA%\BatchAV Studio\settings.json + presets.json
  theme.ps1              dark/light palette engine
  engine.ps1             background-runspace job engine (queues, cancel, dry run, toasts)
  ops.ps1                all ffmpeg/mkvmerge operation bodies (ported 1:1 from the CLI)
  files.ps1              working folder + shared file list
  pages/*.ps1            one file per page (XAML + event wiring)
```
