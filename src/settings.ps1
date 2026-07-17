# BatchAV Studio - settings, presets and window-state persistence
# Stored under %APPDATA%\BatchAV Studio

$script:SettingsDir   = Join-Path $env:APPDATA 'BatchAV Studio'
$script:SettingsPath  = Join-Path $script:SettingsDir 'settings.json'
$script:PresetsPath   = Join-Path $script:SettingsDir 'presets.json'

function Get-DefaultSettings {
    # Auto-detect tool locations: configured path, winget links, Program Files, PATH,
    # and the app's own tools folder (where "Install missing tools" puts portable downloads).
    function Find-Tool([string]$exe, [string[]]$candidates) {
        foreach ($c in $candidates) { if ($c -and (Test-Path -LiteralPath $c)) { return $c } }
        $cmd = Get-Command $exe -ErrorAction SilentlyContinue
        if ($cmd) { return $cmd.Source }
        $toolsDir = Join-Path $env:LOCALAPPDATA 'BatchAV Studio\tools'
        if (Test-Path -LiteralPath $toolsDir) {
            $hit = Get-ChildItem -LiteralPath $toolsDir -Recurse -Filter $exe -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($hit) { return $hit.FullName }
        }
        return $candidates[0]  # keep the conventional path so the user sees what is expected
    }
    [ordered]@{
        # No literal drive letters: everything derives from environment variables so the app
        # works on any computer. The first candidate doubles as the "expected location" shown
        # in Settings when a tool is missing.
        mkvmerge      = Find-Tool 'mkvmerge.exe'    @("$env:ProgramFiles\MKVToolNix\mkvmerge.exe", "${env:ProgramFiles(x86)}\MKVToolNix\mkvmerge.exe")
        mkvextract    = Find-Tool 'mkvextract.exe'  @("$env:ProgramFiles\MKVToolNix\mkvextract.exe", "${env:ProgramFiles(x86)}\MKVToolNix\mkvextract.exe")
        mkvpropedit   = Find-Tool 'mkvpropedit.exe' @("$env:ProgramFiles\MKVToolNix\mkvpropedit.exe", "${env:ProgramFiles(x86)}\MKVToolNix\mkvpropedit.exe")
        ffmpeg        = Find-Tool 'ffmpeg.exe'      @("$env:LOCALAPPDATA\Microsoft\WinGet\Links\ffmpeg.exe")
        ffprobe       = Find-Tool 'ffprobe.exe'     @("$env:LOCALAPPDATA\Microsoft\WinGet\Links\ffprobe.exe")
        # tvmv has no standard install location: auto-detect only checks the app's own tools
        # folder and PATH. Anywhere else (a custom drive, a tools folder, etc.) - the user
        # points at it with the Browse button in Settings.
        tvmv          = Find-Tool 'tvmv.exe'        @("$env:LOCALAPPDATA\BatchAV Studio\tools\tvmv\tvmv.exe")
        theme         = 'Dark'          # Dark | Light
        throttleMux   = 4               # mkvmerge / stream copy jobs
        throttleEncode= 2               # x264 / x265 encodes
        throttleAV1   = 1               # SVT-AV1 encodes
        throttleProbe = 8               # ffprobe analysis
        notifications = $true
        askMissingTools = $true   # offer install/locate dialog at startup when tools are missing
        rememberFolder= $true
        lastFolder    = ''
        defaultFolder = ''      # user's media folder; used when startupMode = 'fixed'
        startupMode   = 'last'  # 'last' = reopen last used folder, 'fixed' = always open defaultFolder
        recentFolders = @()
        winWidth      = 1360
        winHeight     = 860
        winMaximized  = $false
        logExpanded   = $true
    }
}

function Load-Settings {
    $defaults = Get-DefaultSettings
    $script:Settings = @{}
    foreach ($k in $defaults.Keys) { $script:Settings[$k] = $defaults[$k] }
    if (Test-Path -LiteralPath $script:SettingsPath) {
        try {
            $saved = Get-Content -LiteralPath $script:SettingsPath -Raw | ConvertFrom-Json
            foreach ($p in $saved.PSObject.Properties) {
                if ($script:Settings.ContainsKey($p.Name)) { $script:Settings[$p.Name] = $p.Value }
            }
        } catch { }
    }
    # Re-detect any tool path that no longer exists (e.g. moved install)
    $fresh = Get-DefaultSettings
    foreach ($tool in 'mkvmerge','mkvextract','mkvpropedit','ffmpeg','ffprobe','tvmv') {
        if (-not (Test-Path -LiteralPath ([string]$script:Settings[$tool]))) { $script:Settings[$tool] = $fresh[$tool] }
    }
    if ($script:Settings.recentFolders -isnot [System.Collections.IEnumerable] -or $script:Settings.recentFolders -is [string]) {
        $script:Settings.recentFolders = @()
    }
    $script:Settings.recentFolders = @($script:Settings.recentFolders | Where-Object { $_ })
}

function Save-Settings {
    try {
        if (-not (Test-Path -LiteralPath $script:SettingsDir)) {
            New-Item -ItemType Directory -Path $script:SettingsDir -Force | Out-Null
        }
        $script:Settings | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $script:SettingsPath -Encoding UTF8
    } catch { }
}

function Add-RecentFolder([string]$path) {
    if (-not $path) { return }
    $list = @($path) + @($script:Settings.recentFolders | Where-Object { $_ -and $_ -ne $path })
    $script:Settings.recentFolders = @($list | Select-Object -First 8)
    if ($script:Settings.rememberFolder) { $script:Settings.lastFolder = $path }
    Save-Settings
}

# ---- Encoding presets (user-defined) -------------------------------------

function Load-Presets {
    $script:Presets = [System.Collections.Generic.List[object]]::new()
    if (Test-Path -LiteralPath $script:PresetsPath) {
        try {
            $saved = Get-Content -LiteralPath $script:PresetsPath -Raw | ConvertFrom-Json
            foreach ($p in @($saved)) { if ($p.name) { $script:Presets.Add($p) } }
        } catch { }
    }
}

function Save-Presets {
    try {
        if (-not (Test-Path -LiteralPath $script:SettingsDir)) {
            New-Item -ItemType Directory -Path $script:SettingsDir -Force | Out-Null
        }
        ConvertTo-Json @($script:Presets) -Depth 5 | Set-Content -LiteralPath $script:PresetsPath -Encoding UTF8
    } catch { }
}

function Get-ToolPaths {
    # Plain hashtable handed to worker runspaces
    @{
        mkvmerge    = [string]$script:Settings.mkvmerge
        mkvextract  = [string]$script:Settings.mkvextract
        mkvpropedit = [string]$script:Settings.mkvpropedit
        ffmpeg      = [string]$script:Settings.ffmpeg
        ffprobe     = [string]$script:Settings.ffprobe
        tvmv        = [string]$script:Settings.tvmv
    }
}
