# Changelog

## 3.1.0 — 2026-07-16

Tracks the updated CLI (BatchAV.ps1 v3.5.0).

### New: Extract tracks with mkvextract

- New **Extract tracks** card on the MKV Tracks page, powered by `mkvextract.exe`
  (part of MKVToolNix, now a managed tool with its own path, status dot and
  auto-detection in Settings)
- **Extract subtitle tracks** — losslessly pulls every subtitle stream out of each
  targeted MKV into a `subtitles` subfolder, with an **English-only** filter option.
  Extensions match the codec automatically: SRT, ASS/SSA, WebVTT, PGS (.sup),
  VobSub (.idx + .sub)
- **Extract audio tracks** — same for audio streams into an `audio` subfolder:
  AC3, E-AC3, DTS, AAC, FLAC, TrueHD, Opus, Vorbis, MP3, PCM (.wav)
- Extracted files are named `name.trackID.language[.track name].ext` so multi-track
  files stay unambiguous
- Both actions support checked-file targeting, dry run, cancel and the job queue
  like every other batch action

### Improvements from the updated CLI

- **Edit MKV properties** now asks mkvmerge how many attachments each file actually
  has and deletes exactly those, instead of blindly deleting slots 1–4
- 2-pass encode log files now live in the Windows temp folder, keeping the working
  folder clean during conversions

## 3.0.0 — 2026-07-15

First release of **BatchAV Studio** — a complete desktop GUI for the *MKVmerge and FFmpeg
Scripting Tool* (`BatchAV.ps1` v2.34.0 by Pete). Every function of the original CLI is
preserved with identical ffmpeg / mkvmerge arguments, wrapped in a modern Fluent-style
Windows app built with WPF hosted in PowerShell 7 (no build step, nothing to compile).

### The app

- Modern dark theme with one-click light theme toggle — every color switches live
- Custom window chrome, collapsible sidebar navigation, editable working-folder bar with
  recent folders, File Explorer folder picking, and drag & drop (drop a folder anywhere
  to switch to it)
- Dashboard with per-type file counts, total size, quick-action cards, and recent folders
- Shared file panel on the MKV / Video / Audio pages: search, checkbox selection
  (All / None / Invert), live per-file status and detail during jobs; nothing checked means
  an action runs on all matching files, exactly like the CLI
- Command palette (`Ctrl+K`) that searches every action, plus keyboard shortcuts
  (`Ctrl+1`–`7` pages, `Ctrl+O` folder, `Ctrl+L` log, `F5` refresh)

### Job engine

- All operations run asynchronously in background runspaces with the original per-task
  parallelism (`ForEach-Object -Parallel` semantics); throttle limits configurable in Settings
- Live color-coded activity log with copy/clear, per-file progress in the status bar,
  and a Windows toast when a job finishes in the background
- Graceful **Cancel** that terminates running ffmpeg / mkvmerge processes and skips
  pending files
- **Job queue** — start another action while one is running and it queues automatically
- **Dry run** mode — logs every command that would run without touching a single file

### MKV Tracks

- Remove audio / subtitle / both tracks
- Add audio and subtitle tracks from matching sidecar files, with automatic
  `DELAY -500ms` filename detection applied as sync offset, and a match preview
- Delay audio track by milliseconds
- Edit MKV properties (mkvpropedit): the CLI's interactive Y/N prompts became checkboxes,
  with defaults matching the old Auto mode, plus a confirmation because files are edited
  in place

### Video Edit

- Convert with preset chips (H.265 600k 2-pass, AV1 CRF 30) or full custom control:
  encoder (x264 / x265 / SVT-AV1), CRF or 2-pass bitrate, SVT-AV1 parameters
- Save and reload your own named encoding presets
- Resize to any width with the three original 1280p presets
- Split: extract a segment or cut into two parts, fast copy or transcode — including the
  keyframe-dense re-encode flow with keyframe verification for exact two-part cuts
- Combine files, MP4/AVI → MKV (copy remux or transcode), remove closed captions,
  download M3U8 streams to MKV

### Audio Edit

- Convert MP3 → M4A (mono automatically upmixed to stereo), re-encode M4A/M4B,
  re-encode any format
- Split segments / two parts (copy or transcode) and split audiobooks into per-chapter
  files (lossless)
- Extract audio: M4A from MP4, AC3 from MKV with channel-layout handling
  (stereo / 5.1 / 7.1 downmix), MP3 and AAC from AVI
- FFmetadata chapters: extract, apply, delete
- **Generate chapters from silence** with sliders for silence length, noise threshold and
  minimum chapter length — proposed chapters shown in a preview table before the
  ffmetadata file is written
- Raise volume, combine audio files

### Analyze Files

- All seven CLI reports as sortable tables: file counts per subfolder, resolution + codec
  (color-coded 4K / 1080p / 720p / SD), durations with total, audio track info, full stream
  summary with container/extension mismatch detection, file sizes with total, duplicate
  durations
- Export any report to CSV or JSON

### Rename Files

- The tvmv TV-episode renaming flow with subtitle matching and S01E02 case normalization

### Settings & setup

- Tool paths for mkvmerge, mkvpropedit, ffmpeg, ffprobe and tvmv with File Explorer
  browsing, live found/missing indicators, and one-click auto-detect (standard install
  locations, PATH, and the app's own tools folder — no hardcoded drive letters anywhere)
- **Install missing tools** button: MKVToolNix and FFmpeg via winget, tvmv from its
  official GitHub releases; on machines without winget it installs winget itself or falls
  back to portable FFmpeg — every step narrated in the activity log
- Startup prompt when tools are missing: install automatically, locate them in a custom
  location, or dismiss
- Startup folder choice: reopen the last used folder or always start in your media folder
- Parallel processing limits, theme, and notification preferences — all persisted per user,
  along with window size and custom presets

### Credits

All media processing is done by FFmpeg, MKVToolNix and tvmv. Original CLI tool and
workflow by Pete; FFmpeg Windows builds by Gyan Doshi (gyan.dev).
