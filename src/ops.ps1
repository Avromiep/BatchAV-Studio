# BatchAV Studio - operation bodies
# Every op is a script *string* executed inside a worker runspace with:
#     param($Item, $P, $T)
#   $Item = @{ Name; FullName; BaseName; Ext }
#   $P    = operation parameters hashtable
#   $T    = tool paths hashtable (ffmpeg / ffprobe / mkvmerge / mkvpropedit / tvmv)
# Helper functions available: Write-JobLog, Set-FileStatus, Add-JobResult,
# Invoke-Tool, Ensure-Dir, Format-Timestamp.  Working directory = working folder.
# The ffmpeg/mkvmerge arguments are ported 1:1 from BatchAV.ps1 v3.5.0.

$script:Ops = @{}

# ======================= MKV TRACKS =======================

$script:Ops.RemoveTracks = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing'
$mArgs = @('-q', '-o', ".\completed\$($Item.Name)")
if ($P.NoAudio) { $mArgs += '--no-audio' }
if ($P.NoSubs)  { $mArgs += '--no-subtitles' }
$mArgs += $Item.Name
$r = Invoke-Tool $T.mkvmerge $mArgs
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'saved to completed\'; Write-JobLog 'Success' "$($Item.Name) - done" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.AddTracks = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing'
$audioFormats = @('eac3', 'ac3', 'aac', 'mp3')
$mArgs = @('-q', '-o', ".\completed\$($Item.Name)", $Item.Name)
$found = @()
if ($P.AddAudio) {
    $match = $null
    foreach ($ext in $audioFormats) {
        $match = Get-ChildItem -Filter "$($Item.BaseName).$ext" -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $match) { $match = Get-ChildItem -Filter "$($Item.BaseName)*$ext" -ErrorAction SilentlyContinue | Select-Object -First 1 }
        if ($match) { break }
    }
    if ($match) {
        $mArgs += @('--language', '0:eng')
        if ($match.Name -match 'DELAY\s*([-]?\d+)ms') {
            $mArgs += @('--sync', "0:$($matches[1])")
            $found += "audio '$($match.Name)' (delay $($matches[1])ms)"
        } else {
            $found += "audio '$($match.Name)'"
        }
        $mArgs += $match.Name
    }
}
if ($P.AddSubs) {
    $subFile = Get-ChildItem -Filter "$($Item.BaseName)*.srt" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($subFile) {
        $mArgs += @('--language', '0:eng', $subFile.Name)
        $found += "subtitle '$($subFile.Name)'"
    }
}
if ($found.Count -eq 0) {
    Set-FileStatus $Item.Name 'Skipped' 'no matching audio/subtitle files'
    Write-JobLog 'Warn' "$($Item.Name): no matching files found."
    return
}
$r = Invoke-Tool $T.mkvmerge $mArgs
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' ("added " + ($found -join ' + ')); Write-JobLog 'Success' "$($Item.Name) - added $($found -join ' + ')" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.DelayAudio = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing'
$r = Invoke-Tool $T.mkvmerge @('-q', '-o', ".\completed\$($Item.Name)", '-y', "1:$($P.Delay)", $Item.Name)
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "audio delayed $($P.Delay) ms"; Write-JobLog 'Success' "$($Item.Name) - audio delayed by $($P.Delay) ms" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.PropEdit = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing'
$cmdArgs = @($Item.Name)
if ($P.RemoveTags)     { $cmdArgs += @('--tags', 'all:') }
if ($P.RemoveChapters) { $cmdArgs += @('--chapters', '') }
if ($P.SetTitle)       { $cmdArgs += @('--edit', 'info', '--set', "title=$($Item.BaseName)") }
if ($P.RemoveAttachments) {
    # delete only the attachments that actually exist (CLI v3.5.0 behavior)
    $probe = Invoke-Tool $T.mkvmerge @('-J', $Item.Name) -ReadOnly -Quiet
    $attCount = 0
    try { $attCount = @(($probe.StdOut | ConvertFrom-Json).attachments).Count } catch { }
    for ($i = 1; $i -le $attCount; $i++) { $cmdArgs += @('--delete-attachment', "$i") }
}
if ($P.ClearVideoName) { $cmdArgs += @('--edit', 'track:v1', '--set', 'name=') }
if ($P.ClearAudioName -or ($P.AudioLang -and $P.AudioLang -ne 'none')) {
    $cmdArgs += @('--edit', 'track:a1')
    if ($P.ClearAudioName) { $cmdArgs += @('--set', 'name=') }
    if ($P.AudioLang -and $P.AudioLang -ne 'none') { $cmdArgs += @('--set', "language=$($P.AudioLang)") }
}
if ($cmdArgs.Count -le 1) {
    Set-FileStatus $Item.Name 'Skipped' 'nothing selected to edit'
    return
}
$r = Invoke-Tool $T.mkvpropedit $cmdArgs
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'properties updated in place'; Write-JobLog 'Success' "$($Item.Name) - properties updated" }
elseif ($r.ExitCode -eq 1) { Set-FileStatus $Item.Name 'Warning' 'mkvpropedit reported warnings' }
else { Set-FileStatus $Item.Name 'Error' }
'@

# ======================= MKV: EXTRACT TRACKS (mkvextract) =======================
# Ported from CLI v3.5.0: lossless track extraction with codec-aware extensions.
# File naming: <base>.<trackID>.<lang>[.<track name>].<ext>

$script:Ops.ExtractSubs = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing' 'reading track list'
$probe = Invoke-Tool $T.mkvmerge @('-J', $Item.Name) -ReadOnly -Quiet
$info = $null
try { $info = $probe.StdOut | ConvertFrom-Json } catch { }
if (-not $info -or -not $info.tracks) {
    Set-FileStatus $Item.Name 'Error' 'could not read track list'
    Write-JobLog 'Error' "$($Item.Name): mkvmerge could not identify the file."
    return
}
$subs = @($info.tracks | Where-Object { $_.type -eq 'subtitles' })
if ($P.EngOnly) {
    $subs = @($subs | Where-Object {
        $_.properties.language -eq 'eng' -or $_.properties.language_ietf -like 'en*'
    })
}
if ($subs.Count -eq 0) {
    $what = if ($P.EngOnly) { 'English subtitle' } else { 'subtitle' }
    Set-FileStatus $Item.Name 'Skipped' "no $what tracks"
    Write-JobLog 'Warn' "$($Item.Name): no $what tracks - skipped."
    return
}
Ensure-Dir 'subtitles'
Set-FileStatus $Item.Name 'Processing' "extracting $($subs.Count) subtitle track(s)"
$specs = foreach ($s in $subs) {
    $ext = switch -Wildcard ($s.properties.codec_id) {
        'S_TEXT/ASS'    { 'ass' }
        'S_TEXT/SSA'    { 'ass' }
        'S_TEXT/UTF8'   { 'srt' }
        'S_TEXT/ASCII'  { 'srt' }
        'S_TEXT/WEBVTT' { 'vtt' }
        'S_HDMV/PGS'    { 'sup' }
        'S_VOBSUB'      { 'idx' }   # mkvextract writes the paired .sub too
        default         { 'sub' }
    }
    $lang = if ($s.properties.language) { $s.properties.language } else { 'und' }
    $name = ''
    if ($s.properties.track_name) {
        $clean = (($s.properties.track_name -replace '[\\/:*?"<>|]', '') -replace '\s+', ' ').Trim()
        if ($clean) { $name = ".$clean" }
    }
    "$($s.id):.\subtitles\$($Item.BaseName).$($s.id).$lang$name.$ext"
}
$r = Invoke-Tool $T.mkvextract (@($Item.Name, 'tracks') + $specs)
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($subs.Count) track(s) saved to subtitles\"; Write-JobLog 'Success' "$($Item.Name) - $($subs.Count) subtitle track(s) extracted" }
elseif ($r.ExitCode -eq 1) { Set-FileStatus $Item.Name 'Warning' 'mkvextract reported warnings' }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.ExtractMkvAudioTracks = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing' 'reading track list'
$probe = Invoke-Tool $T.mkvmerge @('-J', $Item.Name) -ReadOnly -Quiet
$info = $null
try { $info = $probe.StdOut | ConvertFrom-Json } catch { }
if (-not $info -or -not $info.tracks) {
    Set-FileStatus $Item.Name 'Error' 'could not read track list'
    Write-JobLog 'Error' "$($Item.Name): mkvmerge could not identify the file."
    return
}
$auds = @($info.tracks | Where-Object { $_.type -eq 'audio' })
if ($auds.Count -eq 0) {
    Set-FileStatus $Item.Name 'Skipped' 'no audio tracks'
    Write-JobLog 'Warn' "$($Item.Name): no audio tracks - skipped."
    return
}
Ensure-Dir 'audio'
Set-FileStatus $Item.Name 'Processing' "extracting $($auds.Count) audio track(s)"
$specs = foreach ($a in $auds) {
    $ext = switch -Wildcard ($a.properties.codec_id) {
        'A_AC3'     { 'ac3' }
        'A_EAC3'    { 'eac3' }
        'A_DTS'     { 'dts' }
        'A_AAC*'    { 'aac' }
        'A_FLAC'    { 'flac' }
        'A_TRUEHD'  { 'thd' }
        'A_OPUS'    { 'opus' }
        'A_VORBIS'  { 'ogg' }
        'A_MPEG/L3' { 'mp3' }
        'A_PCM*'    { 'wav' }
        default     { 'bin' }
    }
    $lang = if ($a.properties.language) { $a.properties.language } else { 'und' }
    $name = ''
    if ($a.properties.track_name) {
        $clean = (($a.properties.track_name -replace '[\\/:*?"<>|]', '') -replace '\s+', ' ').Trim()
        if ($clean) { $name = ".$clean" }
    }
    "$($a.id):.\audio\$($Item.BaseName).$($a.id).$lang$name.$ext"
}
$r = Invoke-Tool $T.mkvextract (@($Item.Name, 'tracks') + $specs)
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($auds.Count) track(s) saved to audio\"; Write-JobLog 'Success' "$($Item.Name) - $($auds.Count) audio track(s) extracted" }
elseif ($r.ExitCode -eq 1) { Set-FileStatus $Item.Name 'Warning' 'mkvextract reported warnings' }
else { Set-FileStatus $Item.Name 'Error' }
'@

# ======================= VIDEO: CONVERT / RESIZE =======================
# Generic encoder body covering H.265/H.264/AV1, CRF or 2-pass, optional scale.

$script:Ops.EncodeVideo = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
$enc = "lib$($P.Encoder)"
$svt = @()
if ($P.Encoder -eq 'svtav1' -and $P.SvtParams) { $svt = @('-svtav1-params', $P.SvtParams) }
$vf  = @()
if ($P.Width) { $vf = @('-vf', "scale=$($P.Width):-1") }
$out = ".\completed\$($Item.Name)"
if ($P.Mode -eq 'crf') {
    Set-FileStatus $Item.Name 'Processing' "$($P.Encoder) CRF $($P.CRF)"
    Write-JobLog 'Info' "[$((Get-Date).ToString('HH:mm:ss'))] $($Item.Name) - encoding ($($P.Encoder), CRF $($P.CRF))..."
    $r = Invoke-Tool $T.ffmpeg (@('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-c:v', $enc, '-crf', "$($P.CRF)") + $svt + $vf + @('-c:a', 'copy', '-c:s', 'copy', $out, '-y'))
    if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'saved to completed\'; Write-JobLog 'Success' "$($Item.Name) - encode completed" }
    else { Set-FileStatus $Item.Name 'Error' }
} else {
    # 2-pass log lives in TEMP so the working folder stays clean (CLI v3.5.0 behavior)
    $plf = Join-Path $env:TEMP "$($Item.BaseName)_2pass"
    Set-FileStatus $Item.Name 'Processing' "pass 1 of 2 ($($P.Encoder) $($P.Bitrate))"
    Write-JobLog 'Info' "$($Item.Name) - pass 1 ($($P.Encoder), $($P.Bitrate))..."
    $r1 = Invoke-Tool $T.ffmpeg (@('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-c:v', $enc, '-b:v', $P.Bitrate) + $svt + $vf + @('-pass', '1', '-passlogfile', $plf, '-an', '-f', 'null', 'NUL', '-y'))
    if ($r1.ExitCode -eq 0) {
        Set-FileStatus $Item.Name 'Processing' 'pass 2 of 2'
        Write-JobLog 'Info' "$($Item.Name) - pass 2..."
        $r2 = Invoke-Tool $T.ffmpeg (@('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-c:v', $enc, '-b:v', $P.Bitrate) + $svt + $vf + @('-pass', '2', '-passlogfile', $plf, '-c:a', 'copy', '-c:s', 'copy', $out, '-y'))
        if ($r2.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'saved to completed\'; Write-JobLog 'Success' "$($Item.Name) - 2-pass encode completed" }
        else { Set-FileStatus $Item.Name 'Error' 'pass 2 failed' }
    } else {
        Set-FileStatus $Item.Name 'Error' 'pass 1 failed'
    }
    Remove-Item -Path "$plf*" -ErrorAction SilentlyContinue
}
'@

# ======================= VIDEO: SPLIT =======================

$script:Ops.SplitSegment = @'
param($Item, $P, $T)
Ensure-Dir 'split'
Set-FileStatus $Item.Name 'Processing' "extract $($P.Start) + $($P.Duration)"
if ($P.Mode -eq 'copy') {
    $r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', $P.Start, '-i', $Item.Name, '-t', $P.Duration, '-c', 'copy', '-avoid_negative_ts', 'make_zero', ".\split\$($Item.Name)", '-y')
} else {
    $r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', $P.Start, '-i', $Item.Name, '-t', $P.Duration, '-c:v', 'libx265', '-b:v', '600k', '-c:a', 'copy', '-c:s', 'copy', '-avoid_negative_ts', 'make_zero', ".\split\$($Item.Name)", '-y')
}
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'segment saved to split\'; Write-JobLog 'Success' "$($Item.Name) - segment saved to split\" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.SplitTwoParts = @'
param($Item, $P, $T)
$split = $P.SplitTime
if ($P.Mode -eq 'copy') {
    Ensure-Dir 'split'
    $p1 = ".\split\$($Item.BaseName)_part1$($Item.Ext)"
    $p2 = ".\split\$($Item.BaseName)_part2$($Item.Ext)"
    Set-FileStatus $Item.Name 'Processing' "part 1 (0 -> $split)"
    $r1 = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', '0', '-i', $Item.Name, '-t', $split, '-c', 'copy', '-avoid_negative_ts', 'make_zero', $p1, '-y')
    if ($r1.ExitCode -ne 0) { Set-FileStatus $Item.Name 'Error' 'part 1 failed'; return }
    Write-JobLog 'Success' "Part 1 (0 to $split) completed"
    Set-FileStatus $Item.Name 'Processing' "part 2 ($split -> end)"
    $r2 = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', $split, '-i', $Item.Name, '-c', 'copy', '-avoid_negative_ts', 'make_zero', $p2, '-y')
    if ($r2.ExitCode -ne 0) { Set-FileStatus $Item.Name 'Error' 'part 2 failed'; return }
    Write-JobLog 'Success' "Part 2 ($split to end) completed"
    Set-FileStatus $Item.Name 'Completed' 'two parts saved to split\'
    return
}
# Transcode mode: re-encode with dense keyframes, then lossless-split both halves.
Ensure-Dir 'split_completed'
# normalize the split time
$secs = 0.0
if ($split -match '^(\d{1,2}):(\d{2}):(\d{2})(\.\d{1,3})?$') {
    $secs = [int]$Matches[1] * 3600 + [int]$Matches[2] * 60 + [int]$Matches[3]
    if ($Matches[4]) { $secs += [double]('0' + $Matches[4]) }
} elseif ($split -match '^(\d{1,2}):(\d{2})(\.\d{1,3})?$') {
    $secs = [int]$Matches[1] * 60 + [int]$Matches[2]
    if ($Matches[3]) { $secs += [double]('0' + $Matches[3]) }
} else {
    Set-FileStatus $Item.Name 'Error' 'invalid split time'
    Write-JobLog 'Error' "Invalid time '$split'. Use HH:MM:SS, MM:SS, or with .milliseconds."
    return
}
$fmt = Format-Timestamp $secs
$temp = ".\split_completed\$($Item.BaseName)_temp_encoded.mkv"
$p1 = ".\split_completed\$($Item.BaseName)_part1.mkv"
$p2 = ".\split_completed\$($Item.BaseName)_part2.mkv"
Set-FileStatus $Item.Name 'Processing' 'adding keyframes (H.265 600k)'
Write-JobLog 'Info' "$($Item.Name) - re-encoding with keyframes every 0.5s..."
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-c:v', 'libx265', '-b:v', '600k', '-r', '23.976', '-force_key_frames', 'expr:gte(t,n_forced*0.5)', '-avoid_negative_ts', 'make_zero', '-c:a', 'copy', '-c:s', 'copy', $temp, '-y')
if ($r.ExitCode -ne 0) { Set-FileStatus $Item.Name 'Error' 're-encode failed'; return }
# verify keyframes around the split point
$kf = Invoke-Tool $T.ffprobe @('-i', $temp, '-show_frames', '-select_streams', 'v:0', '-print_format', 'json', '-read_intervals', "$($secs-1)%$($secs+1)", '-v', 'quiet') -ReadOnly -Quiet
try {
    $frames = ($kf.StdOut | ConvertFrom-Json).frames
    $keys = @($frames | Where-Object { $_.key_frame -eq 1 } | ForEach-Object { if ($_.pkt_pts_time) { [double]$_.pkt_pts_time } elseif ($_.pts_time) { [double]$_.pts_time } })
    if ($keys.Count -gt 0) { Write-JobLog 'Info' "Keyframes near ${fmt}: $($keys -join ', ')" }
    else { Write-JobLog 'Warn' "No keyframes found near $fmt" }
} catch { Write-JobLog 'Warn' "Could not verify keyframes: $($_.Exception.Message)" }
Set-FileStatus $Item.Name 'Processing' "splitting part 1 (0 -> $fmt)"
$r1 = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $temp, '-t', "$secs", '-c', 'copy', '-copyts', '-start_at_zero', '-avoid_negative_ts', 'make_zero', '-async', '1', $p1, '-y')
if ($r1.ExitCode -ne 0) { Set-FileStatus $Item.Name 'Error' 'part 1 failed'; Remove-Item $temp -Force -ErrorAction SilentlyContinue; return }
Write-JobLog 'Success' 'Part 1 completed'
Set-FileStatus $Item.Name 'Processing' "splitting part 2 ($fmt -> end)"
$r2 = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', "$secs", '-i', $temp, '-c', 'copy', '-copyts', '-start_at_zero', '-avoid_negative_ts', 'make_zero', '-async', '1', $p2, '-y')
if ($r2.ExitCode -ne 0) { Set-FileStatus $Item.Name 'Error' 'part 2 failed'; Remove-Item $temp -Force -ErrorAction SilentlyContinue; return }
Write-JobLog 'Success' 'Part 2 completed'
# verify where part 2 starts
$pr = Invoke-Tool $T.ffprobe @('-i', $p2, '-show_entries', 'format=start_time', '-of', 'json', '-v', 'quiet') -ReadOnly -Quiet
try {
    $stv = ($pr.StdOut | ConvertFrom-Json).format.start_time
    if ($stv) { Write-JobLog 'Info' ("Part 2 starts at: " + [TimeSpan]::FromSeconds([double]$stv).ToString('hh\:mm\:ss\.fff')) }
} catch { }
Remove-Item $temp -Force -ErrorAction SilentlyContinue
Set-FileStatus $Item.Name 'Completed' 'two parts saved to split_completed\'
'@

# ======================= VIDEO: COMBINE / CONTAINER / TOOLS =======================

$script:Ops.ConcatFiles = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
$files = Get-ChildItem -Filter "*.$($P.Ext)" | Sort-Object Name
if (@($files).Count -lt 2) {
    Set-FileStatus $Item.Name 'Error' "need at least 2 .$($P.Ext) files"
    Write-JobLog 'Error' "Need at least 2 files with extension '.$($P.Ext)' to combine."
    return
}
Set-FileStatus $Item.Name 'Processing' "combining $(@($files).Count) files"
Write-JobLog 'Info' "Combining $(@($files).Count) .$($P.Ext) files (sorted by name)..."
foreach ($f in $files) { Write-JobLog 'Info' "  + $($f.Name)" }
$listFile = 'concat_list.txt'
if (-not $Global:JobState.DryRun) {
    $files | ForEach-Object { "file '$($_.Name)'" } | Out-File $listFile -Encoding ASCII
}
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-f', 'concat', '-safe', '0', '-i', $listFile, '-c', 'copy', ".\completed\completed.$($P.Ext)", '-y')
Remove-Item $listFile -ErrorAction SilentlyContinue
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "completed.$($P.Ext) saved to completed\"; Write-JobLog 'Success' "Combined file saved as completed\completed.$($P.Ext)" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.ToMkv = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing'
if ($P.Mode -eq 'transcode') {
    if ($P.Source -eq 'avi') {
        $r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-c:v', "lib$($P.Encoder)", '-crf', "$($P.CRF)", '-c:a', $P.AudioCodec, '-b:a', "$($P.AudioBitrate)k", '-c:s', 'copy', ".\completed\$($Item.BaseName).mkv", '-y')
    } else {
        $r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-c:v', "lib$($P.Encoder)", '-crf', "$($P.CRF)", '-c:a', 'copy', '-c:s', 'copy', ".\completed\$($Item.BaseName).mkv", '-y')
    }
} elseif ($P.Source -eq 'avi') {
    $r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-c', 'copy', ".\completed\$($Item.BaseName).mkv", '-y')
} else {
    # MP4 copy remux via mkvmerge; language flags depend on an audio track being present
    $probe = Invoke-Tool $T.ffprobe @('-v', 'error', '-select_streams', 'a:0', '-show_entries', 'stream=index', '-of', 'csv=p=0', $Item.Name) -ReadOnly -Quiet
    $hasAudio = [bool]($probe.StdOut -and $probe.StdOut.Trim())
    if ($hasAudio) {
        $r = Invoke-Tool $T.mkvmerge @('-q', '-o', ".\completed\$($Item.BaseName).mkv", '--language', '0:und', '--language', '1:en', $Item.Name, '--track-order', '0:0,0:1')
    } else {
        $r = Invoke-Tool $T.mkvmerge @('-q', '-o', ".\completed\$($Item.BaseName).mkv", '--language', '0:und', $Item.Name)
    }
}
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($Item.BaseName).mkv saved to completed\"; Write-JobLog 'Success' "$($Item.Name) - converted to MKV" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.RemoveCC = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing' 'stripping closed captions'
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-codec', 'copy', '-bsf:v', 'filter_units=remove_types=6', ".\completed\$($Item.Name)", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'saved to completed\'; Write-JobLog 'Success' "$($Item.Name) - closed captions removed" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.DownloadM3U8 = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing' 'downloading stream'
Write-JobLog 'Info' "Downloading $($P.Url) -> $($P.Name).mkv ..."
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $P.Url, '-c', 'copy', '-bsf:a', 'aac_adtstoasc', ".\completed\$($P.Name).mkv", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($P.Name).mkv saved to completed\"; Write-JobLog 'Success' "$($P.Name).mkv downloaded" }
else { Set-FileStatus $Item.Name 'Error' }
'@

# ======================= AUDIO: CONVERT =======================

$script:Ops.Mp3ToM4a = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing' 'analyzing channels'
$probe = Invoke-Tool $T.ffprobe @('-loglevel', 'warning', '-i', $Item.Name, '-show_streams', '-select_streams', 'a:0', '-print_format', 'json') -ReadOnly -Quiet
$channels = 2
try { $channels = (($probe.StdOut | ConvertFrom-Json).streams[0]).channels } catch { }
$args = @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-vn', '-acodec', 'aac', '-b:a', "$($P.Bitrate)k")
if ($channels -eq 1) {
    $args += @('-ac', '2')
    Set-FileStatus $Item.Name 'Processing' 'mono - upmixing to stereo'
}
$args += @(".\completed\$($Item.BaseName).m4a", '-y')
$r = Invoke-Tool $T.ffmpeg $args
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($Item.BaseName).m4a saved to completed\"; Write-JobLog 'Success' "$($Item.Name) - converted to M4A" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.ReencodeM4 = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing' "AAC $($P.Bitrate)k"
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-vn', '-acodec', 'aac', '-b:a', "$($P.Bitrate)k", ".\completed\$($Item.Name)", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'saved to completed\'; Write-JobLog 'Success' "$($Item.Name) - re-encoded" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.ReencodeAny = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing' "$($P.Codec) $($P.Bitrate)k"
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-vn', '-acodec', $P.Codec, '-b:a', "$($P.Bitrate)k", "$($Item.BaseName).$($P.OutExt)", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($Item.BaseName).$($P.OutExt) saved next to source"; Write-JobLog 'Success' "$($Item.Name) -> $($Item.BaseName).$($P.OutExt)" }
else { Set-FileStatus $Item.Name 'Error' }
'@

# ======================= AUDIO: SPLIT =======================

$script:Ops.SplitAudioSegment = @'
param($Item, $P, $T)
Ensure-Dir 'split'
Set-FileStatus $Item.Name 'Processing' "extract $($P.Start) + $($P.Duration)"
if ($P.Mode -eq 'copy') {
    $r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', $P.Start, '-i', $Item.Name, '-t', $P.Duration, '-c', 'copy', '-avoid_negative_ts', 'make_zero', ".\split\$($Item.Name)", '-y')
} else {
    $r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', $P.Start, '-i', $Item.Name, '-t', $P.Duration, '-vn', '-acodec', $P.Codec, '-b:a', "$($P.Bitrate)k", '-avoid_negative_ts', 'make_zero', ".\split\$($Item.Name)", '-y')
}
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'segment saved to split\'; Write-JobLog 'Success' "$($Item.Name) - segment saved to split\" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.SplitAudioTwoParts = @'
param($Item, $P, $T)
Ensure-Dir 'split'
$split = $P.SplitTime
$p1 = ".\split\$($Item.BaseName)_part1$($Item.Ext)"
$p2 = ".\split\$($Item.BaseName)_part2$($Item.Ext)"
Set-FileStatus $Item.Name 'Processing' "part 1 (0 -> $split)"
if ($P.Mode -eq 'copy') {
    $r1 = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', '0', '-i', $Item.Name, '-t', $split, '-c', 'copy', '-avoid_negative_ts', 'make_zero', $p1, '-y')
} else {
    $r1 = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', '0', '-i', $Item.Name, '-t', $split, '-vn', '-acodec', $P.Codec, '-b:a', "$($P.Bitrate)k", '-avoid_negative_ts', 'make_zero', $p1, '-y')
}
if ($r1.ExitCode -ne 0) { Set-FileStatus $Item.Name 'Error' 'part 1 failed'; return }
Write-JobLog 'Success' "Part 1 (0 to $split) completed"
Set-FileStatus $Item.Name 'Processing' "part 2 ($split -> end)"
if ($P.Mode -eq 'copy') {
    $r2 = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', $split, '-i', $Item.Name, '-c', 'copy', '-avoid_negative_ts', 'make_zero', $p2, '-y')
} else {
    $r2 = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-ss', $split, '-i', $Item.Name, '-vn', '-acodec', $P.Codec, '-b:a', "$($P.Bitrate)k", '-avoid_negative_ts', 'make_zero', $p2, '-y')
}
if ($r2.ExitCode -ne 0) { Set-FileStatus $Item.Name 'Error' 'part 2 failed'; return }
Write-JobLog 'Success' "Part 2 ($split to end) completed"
Set-FileStatus $Item.Name 'Completed' 'two parts saved to split\'
'@

$script:Ops.SplitAudiobook = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing' 'reading chapters'
$probe = Invoke-Tool $T.ffprobe @('-i', $Item.Name, '-show_chapters', '-print_format', 'json', '-v', 'quiet') -ReadOnly -Quiet
$chapters = $null
try { $chapters = ($probe.StdOut | ConvertFrom-Json).chapters } catch { }
if (-not $chapters -or @($chapters).Count -eq 0) {
    Set-FileStatus $Item.Name 'Skipped' 'no chapters found'
    Write-JobLog 'Warn' "$($Item.Name): no chapters found - skipping."
    return
}
Ensure-Dir $Item.BaseName
Write-JobLog 'Info' "$($Item.Name): splitting into $(@($chapters).Count) chapter file(s)..."
$startTime = 0.0
$errors = 0
for ($i = 0; $i -lt @($chapters).Count; $i++) {
    if ($Global:JobState.Cancel) { Set-FileStatus $Item.Name 'Cancelled'; return }
    $num = $i + 1
    $title = $chapters[$i].tags.title
    if (-not $title) { $title = 'Chapter {0:D2}' -f $num }
    $safeTitle = ($title -replace '[\\/:*?"<>|]') -replace '\s+', ' '
    $outFile = Join-Path $Item.BaseName "$safeTitle - $($Item.BaseName).m4b"
    Set-FileStatus $Item.Name 'Processing' "chapter $num of $(@($chapters).Count)"
    $r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-vn', '-acodec', 'copy', '-ss', "$startTime", '-to', "$($chapters[$i].end_time)", '-map_chapters', '-1', $outFile, '-y')
    if ($r.ExitCode -eq 0) { Write-JobLog 'Success' "  $title" } else { Write-JobLog 'Error' "  failed: $title"; $errors++ }
    $startTime = $chapters[$i].end_time
}
if ($errors -eq 0) { Set-FileStatus $Item.Name 'Completed' "$(@($chapters).Count) chapters in '$($Item.BaseName)\'" }
else { Set-FileStatus $Item.Name 'Warning' "$errors chapter(s) failed" }
'@

# ======================= AUDIO: EXTRACT =======================

$script:Ops.ExtractM4A = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing'
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-vn', '-acodec', 'aac', ".\completed\$($Item.BaseName).m4a", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($Item.BaseName).m4a saved to completed\"; Write-JobLog 'Success' "$($Item.Name) - audio extracted" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.ExtractAC3 = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing' 'analyzing channels'
$probe = Invoke-Tool $T.ffprobe @('-i', $Item.Name, '-show_streams', '-select_streams', 'a:0', '-print_format', 'json', '-v', 'quiet') -ReadOnly -Quiet
$channels = 0
try { $channels = (($probe.StdOut | ConvertFrom-Json).streams[0]).channels } catch { }
$base = @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-map', '0:a:0', '-vn', '-sn', '-acodec', 'ac3', '-b:a', "$($P.Bitrate)k")
switch ($channels) {
    2 { $r = Invoke-Tool $T.ffmpeg ($base + @('-ac', '2', "$($Item.BaseName).ac3", '-y')) }
    6 { $r = Invoke-Tool $T.ffmpeg ($base + @('-ac', '6', "$($Item.BaseName).ac3", '-y')) }
    8 { $r = Invoke-Tool $T.ffmpeg ($base + @('-ac', '6', '-af', 'channelmap=channel_layout=5.1,volume=1.5', "$($Item.BaseName).ac3", '-y')) }
    default {
        Set-FileStatus $Item.Name 'Skipped' "unsupported channel count ($channels)"
        Write-JobLog 'Warn' "$($Item.Name): unsupported channel count ($channels)."
        return
    }
}
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($Item.BaseName).ac3 ($channels ch) saved next to source"; Write-JobLog 'Success' "$($Item.Name) - AC3 extracted ($channels channels)" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.ExtractMp3Avi = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing'
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-map', '0:1', '-vn', '-sn', '-acodec', 'copy', '-map_metadata', '-1', ".\completed\$($Item.BaseName).mp3", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($Item.BaseName).mp3 saved to completed\"; Write-JobLog 'Success' "$($Item.Name) - MP3 extracted" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.ExtractAacAvi = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing'
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-map', '0:1', '-vn', '-sn', '-acodec', 'aac', '-b:a', "$($P.Bitrate)k", '-map_metadata', '-1', ".\completed\$($Item.BaseName).aac", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($Item.BaseName).aac saved to completed\"; Write-JobLog 'Success' "$($Item.Name) - AAC extracted" }
else { Set-FileStatus $Item.Name 'Error' }
'@

# ======================= AUDIO: CHAPTERS (FFMETADATA) =======================

$script:Ops.FfmetaExtract = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing'
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-f', 'ffmetadata', "$($Item.BaseName)_ffmetadata.txt", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "$($Item.BaseName)_ffmetadata.txt created"; Write-JobLog 'Success' "$($Item.Name) - metadata extracted" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.FfmetaAdd = @'
param($Item, $P, $T)
$meta = "$($Item.BaseName)_ffmetadata.txt"
if (-not (Test-Path -LiteralPath $meta)) {
    Set-FileStatus $Item.Name 'Skipped' "no $meta"
    Write-JobLog 'Warn' "$($Item.Name): '$meta' not found - skipping."
    return
}
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing' 'applying chapters'
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-i', $meta, '-map', '0:a', '-map_metadata', '0', '-map_chapters', '1', '-vn', '-acodec', 'copy', ".\completed\$($Item.Name)", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'chapters applied - saved to completed\'; Write-JobLog 'Success' "$($Item.Name) - chapters added" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.FfmetaDelete = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
Set-FileStatus $Item.Name 'Processing' 'stripping chapters'
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-map_chapters', '-1', '-c', 'copy', ".\completed\$($Item.Name)", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' 'saved to completed\'; Write-JobLog 'Success' "$($Item.Name) - chapters removed" }
else { Set-FileStatus $Item.Name 'Error' }
'@

$script:Ops.ChapterScan = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing' 'scanning for silence'
Write-JobLog 'Info' "Scanning '$($Item.Name)' for silences >= $($P.SilenceDur)s at $($P.NoiseDb)dB..."
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-i', $Item.Name, '-af', "silencedetect=noise=$($P.NoiseDb)dB:d=$($P.SilenceDur)", '-f', 'null', 'NUL') -ReadOnly -Quiet
$silenceStarts = @(); $silenceEnds = @()
foreach ($line in ($r.StdErr -split "`r?`n")) {
    if ($line -match 'silence_start:\s*([\d.]+)') { $silenceStarts += [double]$matches[1] }
    if ($line -match 'silence_end:\s*([\d.]+)')   { $silenceEnds   += [double]$matches[1] }
}
if ($silenceStarts.Count -eq 0) {
    Set-FileStatus $Item.Name 'Warning' 'no silences found'
    Write-JobLog 'Warn' 'No silences found matching the criteria. Try a lower dB threshold or shorter duration.'
    Add-JobResult 'Chapters' @{ File = $Item.Name; Points = @(); Total = 0; SilenceDur = $P.SilenceDur; NoiseDb = $P.NoiseDb; MinChapter = $P.MinChapter }
    return
}
Write-JobLog 'Success' "Found $($silenceStarts.Count) silence gap(s)."
# chapter 1 starts at 0; every further chapter starts at the midpoint of its silence
$points = @(0.0)
for ($i = 0; $i -lt $silenceStarts.Count; $i++) {
    if ($i -lt $silenceEnds.Count) { $points += (($silenceStarts[$i] + $silenceEnds[$i]) / 2.0) }
    else { $points += $silenceStarts[$i] }
}
$dr = Invoke-Tool $T.ffprobe @('-v', 'error', '-show_entries', 'format=duration', '-of', 'json', $Item.Name) -ReadOnly -Quiet
$total = 0.0
try { $total = [double](($dr.StdOut | ConvertFrom-Json).format.duration) } catch { }
# drop boundaries that would create a chapter shorter than the minimum
$filtered = @(0.0)
for ($i = 1; $i -lt $points.Count; $i++) {
    $end = if ($i + 1 -lt $points.Count) { $points[$i + 1] } else { $total }
    $len = $end - $points[$i]
    if ($len -ge [double]$P.MinChapter) { $filtered += $points[$i] }
    else { Write-JobLog 'Warn' ("  Skipping boundary at {0} - chapter would only be {1}s" -f (Format-Timestamp $points[$i]), [math]::Round($len, 1)) }
}
Set-FileStatus $Item.Name 'Completed' "$($filtered.Count) chapter(s) proposed"
Add-JobResult 'Chapters' @{ File = $Item.Name; Points = $filtered; Total = $total; SilenceDur = $P.SilenceDur; NoiseDb = $P.NoiseDb; MinChapter = $P.MinChapter }
'@

$script:Ops.RaiseVolume = @'
param($Item, $P, $T)
Ensure-Dir 'completed'
$factor = 1 + ([double]$P.Percent / 100)
Set-FileStatus $Item.Name 'Processing' "volume x$factor"
$r = Invoke-Tool $T.ffmpeg @('-nostdin', '-loglevel', 'warning', '-i', $Item.Name, '-vn', '-acodec', 'aac', '-b:a', "$($P.Bitrate)k", '-af', "volume=$factor", ".\completed\$($Item.Name)", '-y')
if ($r.ExitCode -eq 0) { Set-FileStatus $Item.Name 'Completed' "volume +$($P.Percent)% - saved to completed\"; Write-JobLog 'Success' "$($Item.Name) - volume raised $($P.Percent)%" }
else { Set-FileStatus $Item.Name 'Error' }
'@

# ======================= ANALYZE =======================

$script:Ops.AnalyzeVideoInfo = @'
param($Item, $P, $T)
$r = Invoke-Tool $T.ffprobe @('-v', 'error', '-select_streams', 'v:0', '-show_entries', 'stream=width,height,codec_name', '-of', 'json', $Item.FullName) -ReadOnly -Quiet
try {
    $s = ($r.StdOut | ConvertFrom-Json).streams[0]
    $res = if ($s.width -and $s.height) { "$($s.width)x$($s.height)" } else { 'Unknown' }
    Add-JobResult 'Row' ([pscustomobject]@{ FileName = $Item.Name; Resolution = $res; Height = [int]$s.height; Codec = ([string]$s.codec_name).ToUpper() })
    Set-FileStatus $Item.Name 'Done'
} catch {
    Add-JobResult 'Row' ([pscustomobject]@{ FileName = $Item.Name; Resolution = 'Error'; Height = 0; Codec = 'Error' })
    Set-FileStatus $Item.Name 'Error'
}
'@

$script:Ops.AnalyzeDuration = @'
param($Item, $P, $T)
$r = Invoke-Tool $T.ffprobe @('-v', 'error', '-show_entries', 'format=duration', '-of', 'json', $Item.FullName) -ReadOnly -Quiet
try {
    $sec = [double](($r.StdOut | ConvertFrom-Json).format.duration)
    $ts = [TimeSpan]::FromSeconds($sec)
    $fmt = '{0:D2}:{1:D2}:{2:D2}' -f [int]$ts.TotalHours, $ts.Minutes, $ts.Seconds
    Add-JobResult 'Row' ([pscustomobject]@{ FileName = $Item.Name; Duration = $fmt; Seconds = [math]::Round($sec) })
    Set-FileStatus $Item.Name 'Done'
} catch {
    Add-JobResult 'Row' ([pscustomobject]@{ FileName = $Item.Name; Duration = 'Error'; Seconds = -1 })
    Set-FileStatus $Item.Name 'Error'
}
'@

$script:Ops.AnalyzeAudioInfo = @'
param($Item, $P, $T)
$r = Invoke-Tool $T.ffprobe @('-v', 'error', '-select_streams', 'a:0', '-show_entries', 'stream=codec_name,bit_rate,channels,sample_rate,channel_layout', '-of', 'json', $Item.FullName) -ReadOnly -Quiet
try {
    $s = ($r.StdOut | ConvertFrom-Json).streams[0]
    $bitrate = if ($s.bit_rate -and $s.bit_rate -ne '0') { "$([math]::Round([double]$s.bit_rate / 1000))k" } else { 'N/A' }
    $sample  = if ($s.sample_rate) { "$([math]::Round([double]$s.sample_rate / 1000, 1)) kHz" } else { 'N/A' }
    Add-JobResult 'Row' ([pscustomobject]@{
        FileName = $Item.Name
        Codec = if ($s.codec_name) { $s.codec_name.ToUpper() } else { 'N/A' }
        Bitrate = $bitrate
        Channels = if ($s.channels) { $s.channels } else { 'N/A' }
        Layout = if ($s.channel_layout) { $s.channel_layout } else { 'N/A' }
        SampleRate = $sample
    })
    Set-FileStatus $Item.Name 'Done'
} catch {
    Add-JobResult 'Row' ([pscustomobject]@{ FileName = $Item.Name; Codec = 'Error'; Bitrate = '-'; Channels = '-'; Layout = '-'; SampleRate = '-' })
    Set-FileStatus $Item.Name 'Error'
}
'@

$script:Ops.AnalyzeStreams = @'
param($Item, $P, $T)
$r = Invoke-Tool $T.ffprobe @('-v', 'error', '-show_streams', '-show_format', '-of', 'json', $Item.FullName) -ReadOnly -Quiet
try {
    $json = $r.StdOut | ConvertFrom-Json
    $streams = $json.streams
    $container = [string]$json.format.format_name
    $ext = $Item.Ext
    $mismatch = ($ext -eq '.mp4' -and $container -match 'matroska') -or
                ($ext -eq '.mkv' -and ($container -match 'mov' -or $container -match 'mp4'))
    $v = $streams | Where-Object { $_.codec_type -eq 'video' } | Select-Object -First 1
    $videoInfo = 'None'; $height = 0
    if ($v) { $videoInfo = "$($v.codec_name.ToUpper()) $($v.width)x$($v.height)"; $height = [int]$v.height }
    $a = @($streams | Where-Object { $_.codec_type -eq 'audio' })
    $audioInfo = if ($a.Count -gt 0) {
        ($a | ForEach-Object {
            $lang = if ($_.tags.language) { "[$($_.tags.language)]" } else { '' }
            "$($_.codec_name.ToUpper()) $($_.channels)ch $lang".Trim()
        }) -join ' | '
    } else { 'None' }
    $subCount = @($streams | Where-Object { $_.codec_type -eq 'subtitle' }).Count
    $extDisplay = if ($mismatch) { "$ext (WRONG)" } else { $ext }
    Add-JobResult 'Row' ([pscustomobject]@{ FileName = $Item.Name; Video = $videoInfo; Height = $height; Audio = $audioInfo; Subtitles = $subCount; Extension = $extDisplay; Mismatch = $mismatch })
    Set-FileStatus $Item.Name 'Done'
} catch {
    Add-JobResult 'Row' ([pscustomobject]@{ FileName = $Item.Name; Video = 'Error'; Height = 0; Audio = 'Error'; Subtitles = 0; Extension = 'Error'; Mismatch = $false })
    Set-FileStatus $Item.Name 'Error'
}
'@

$script:Ops.AnalyzeCount = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing'
$videoExtensions = @('*.mp4', '*.mkv', '*.avi', '*.mov', '*.wmv', '*.flv', '*.webm')
$root = (Get-Location).Path
$total = 0
$subDirs = Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue
foreach ($dir in $subDirs) {
    $count = (Get-ChildItem -LiteralPath $dir.FullName -Recurse -Include $videoExtensions -File -ErrorAction SilentlyContinue | Measure-Object).Count
    Add-JobResult 'Row' ([pscustomobject]@{ Folder = $dir.Name; Count = $count })
    $total += $count
}
$rootCount = (Get-ChildItem -Path (Join-Path $root '*') -Include $videoExtensions -File -ErrorAction SilentlyContinue | Measure-Object).Count
if ($rootCount -gt 0) { Add-JobResult 'Row' ([pscustomobject]@{ Folder = '(working folder itself)'; Count = $rootCount }) }
$total += $rootCount
Add-JobResult 'Total' $total
Set-FileStatus $Item.Name 'Done'
'@

# ======================= RENAME (tvmv) =======================

$script:Ops.RenameTv = @'
param($Item, $P, $T)
$root = (Get-Location).Path
if ($Global:JobState.DryRun) {
    Write-JobLog 'Cmd' "[dry run]  tvmv mv -f -x <temp folder> for each video (+ matching subtitles)"
    Set-FileStatus $Item.Name 'Completed' 'dry run'
    return
}
Ensure-Dir 'completed'
Ensure-Dir 'temp'
$videoExtensions = @('*.mp4', '*.mkv', '*.avi', '*.mov', '*.wmv', '*.flv', '*.webm')
$subExtensions   = @('*.srt', '*.ass', '*.ssa', '*.sub', '*.sup')
$videoFiles = @(Get-ChildItem -Path (Join-Path $root '*') -Include $videoExtensions -File -ErrorAction SilentlyContinue)
if ($videoFiles.Count -eq 0) {
    Set-FileStatus $Item.Name 'Skipped' 'no video files found'
    Write-JobLog 'Warn' 'No video files found.'
    return
}
Write-JobLog 'Info' "Found $($videoFiles.Count) video file(s)."
$errors = 0
foreach ($video in $videoFiles) {
    if ($Global:JobState.Cancel) { Set-FileStatus $Item.Name 'Cancelled'; return }
    try {
        Set-FileStatus $Item.Name 'Processing' $video.Name
        Write-JobLog 'Info' "Processing $($video.Name)..."
        $baseName = [System.IO.Path]::GetFileNameWithoutExtension($video.Name)
        $subFiles = Get-ChildItem -Path (Join-Path $root '*') -Include $subExtensions -File -ErrorAction SilentlyContinue |
                    Where-Object { $_.BaseName -like "*$baseName*" }
        $video | Copy-Item -Destination (Join-Path $root 'temp') -Force
        $subFiles | Copy-Item -Destination (Join-Path $root 'temp') -Force
        $r = Invoke-Tool $T.tvmv @('mv', '-f', '-x', (Join-Path $root 'temp'))
        if ($r.ExitCode -ne 0) { $errors++; Write-JobLog 'Error' "tvmv failed for $($video.Name)"; continue }
        # normalize sNNeNN -> SNNENN via a two-step case-safe rename
        Get-ChildItem -LiteralPath (Join-Path $root 'temp') -File | ForEach-Object {
            $tempName = $_.Name -replace '- s(\d+)e(\d+)', '- R$1E$2'
            if ($tempName -ne $_.Name) { Rename-Item $_.FullName -NewName $tempName }
        }
        Get-ChildItem -LiteralPath (Join-Path $root 'temp') -File | ForEach-Object {
            $newName = $_.Name -replace '- R(\d+)E(\d+)', '- S$1E$2'
            if ($newName -ne $_.Name) { Rename-Item $_.FullName -NewName $newName }
        }
        Get-ChildItem -LiteralPath (Join-Path $root 'temp') -File | Move-Item -Destination (Join-Path $root 'completed') -Force
        Write-JobLog 'Success' "$($video.Name) renamed"
    } catch {
        $errors++
        Write-JobLog 'Error' "Error processing $($video.Name): $($_.Exception.Message)"
    }
}
Remove-Item (Join-Path $root 'temp') -Recurse -Force -ErrorAction SilentlyContinue
if ($errors -eq 0) { Set-FileStatus $Item.Name 'Completed' "renamed files in completed\" }
else { Set-FileStatus $Item.Name 'Warning' "$errors file(s) failed" }
'@
