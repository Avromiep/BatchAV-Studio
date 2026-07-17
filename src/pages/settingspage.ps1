# BatchAV Studio - Settings page

$script:SettingsXaml = @'
<ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
  <StackPanel Margin="28,22,28,28" MaxWidth="860" HorizontalAlignment="Left">
    <TextBlock Text="Settings" Style="{DynamicResource H1}"/>
    <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,0"
               Text="Everything is saved automatically to your user profile."/>

    <!-- tool paths -->
    <Border Style="{DynamicResource Card}" Margin="0,20,0,0">
      <StackPanel>
        <Grid>
          <TextBlock Text="Tool paths" Style="{DynamicResource H2}"/>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
            <Button x:Name="SetInstallBtn" Style="{DynamicResource BtnPrimary}" Padding="10,5" Content="Install missing tools"
                    ToolTip="Installs MKVToolNix and FFmpeg via winget (the official way) and downloads tvmv from its GitHub releases page. Shows exactly what it will do before starting."/>
            <Button x:Name="SetDetectBtn" Style="{DynamicResource BtnGhost}" Content="Auto-detect" Margin="8,0,0,0"
                    ToolTip="Search standard install locations and PATH for each tool"/>
          </StackPanel>
        </Grid>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,14"
                   Text="BatchAV Studio drives these command-line tools. A green dot means the file exists."/>
        <StackPanel x:Name="SetToolRows"/>
        <TextBlock Style="{DynamicResource Small}" Margin="0,8,0,0"
                   Text="Install commands:  winget install MoritzBunkus.MKVToolNix    |    winget install Gyan.FFmpeg    |    tvmv: github.com/keithfancher/tvmv/releases"/>
      </StackPanel>
    </Border>

    <!-- performance -->
    <Border Style="{DynamicResource Card}" Margin="0,16,0,0">
      <StackPanel>
        <TextBlock Text="Parallel processing" Style="{DynamicResource H2}"/>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,14"
                   Text="How many files run at once per job type. Higher = faster but heavier on CPU and disk. The CLI defaults are 4 / 2 / 1 / 8."/>
        <WrapPanel>
          <StackPanel Width="180" Margin="0,0,18,0">
            <TextBlock Text="Remux / copy (mkvmerge)" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="SetThrMux" Width="70" HorizontalAlignment="Left"/>
          </StackPanel>
          <StackPanel Width="180" Margin="0,0,18,0">
            <TextBlock Text="x264 / x265 encodes" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="SetThrEnc" Width="70" HorizontalAlignment="Left"/>
          </StackPanel>
          <StackPanel Width="180" Margin="0,0,18,0">
            <TextBlock Text="SVT-AV1 encodes" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="SetThrAv1" Width="70" HorizontalAlignment="Left"/>
          </StackPanel>
          <StackPanel Width="180">
            <TextBlock Text="Analysis (ffprobe)" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="SetThrProbe" Width="70" HorizontalAlignment="Left"/>
          </StackPanel>
        </WrapPanel>
      </StackPanel>
    </Border>

    <!-- startup folder -->
    <Border Style="{DynamicResource Card}" Margin="0,16,0,0">
      <StackPanel>
        <TextBlock Text="Startup folder" Style="{DynamicResource H2}"/>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,12"
                   Text="Which working folder opens when BatchAV Studio starts - point it at the folder where you keep your videos. You can always switch folders from the bar at the top of the window."/>
        <StackPanel Orientation="Horizontal">
          <RadioButton x:Name="SetStartLast"  Style="{DynamicResource Chip}" GroupName="SetStart" Content="Reopen the last folder I used"/>
          <RadioButton x:Name="SetStartFixed" Style="{DynamicResource Chip}" GroupName="SetStart" Content="Always start in this folder:"/>
        </StackPanel>
        <Grid x:Name="SetDefaultRow" Margin="0,6,0,0">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="Auto"/>
          </Grid.ColumnDefinitions>
          <TextBox x:Name="SetDefaultFolder" Grid.Column="0"
                   ToolTip="Your media folder - type a path here or click Choose folder"/>
          <Button x:Name="SetDefaultBrowse" Grid.Column="1" Style="{DynamicResource BtnSecondary}" Margin="8,0,0,0"
                  ToolTip="Pick your media folder in File Explorer">
            <StackPanel Orientation="Horizontal">
              <TextBlock Text="&#xE8B7;" FontFamily="{DynamicResource IconFont}" FontSize="13" VerticalAlignment="Center"/>
              <TextBlock Text="Choose folder..." Margin="7,0,0,0" VerticalAlignment="Center"/>
            </StackPanel>
          </Button>
        </Grid>
      </StackPanel>
    </Border>

    <!-- appearance / behavior -->
    <Border Style="{DynamicResource Card}" Margin="0,16,0,0">
      <StackPanel>
        <TextBlock Text="Appearance and behavior" Style="{DynamicResource H2}"/>
        <StackPanel Orientation="Horizontal" Margin="0,14,0,0">
          <TextBlock Text="Theme" Style="{DynamicResource Body}" VerticalAlignment="Center" Width="120"/>
          <RadioButton x:Name="SetThemeDark" Style="{DynamicResource Chip}" GroupName="SetTheme" Content="Dark"/>
          <RadioButton x:Name="SetThemeLight" Style="{DynamicResource Chip}" GroupName="SetTheme" Content="Light"/>
        </StackPanel>
        <CheckBox x:Name="SetNotify" Content="Show a Windows notification when a job finishes in the background" Margin="0,10,0,0"/>
      </StackPanel>
    </Border>

    <!-- ffmpeg version -->
    <Border Style="{DynamicResource Card}" Margin="0,16,0,0">
      <StackPanel>
        <Grid>
          <TextBlock Text="FFmpeg version" Style="{DynamicResource H2}"/>
          <Button x:Name="SetFfCheckBtn" Style="{DynamicResource BtnSecondary}" Content="Check version + updates" HorizontalAlignment="Right"/>
        </Grid>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,0"
                   Text="Shows the installed FFmpeg build and asks winget whether a newer Gyan.FFmpeg release exists. Results appear in the activity log."/>
      </StackPanel>
    </Border>

    <!-- about -->
    <Border Style="{DynamicResource Card}" Margin="0,16,0,0">
      <StackPanel>
        <TextBlock Text="About" Style="{DynamicResource H2}"/>
        <TextBlock Style="{DynamicResource Body}" Margin="0,10,0,0" Text="BatchAV Studio 3.1.0"/>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,4,0,0"
                   Text="Desktop interface for the 'MKVmerge and FFmpeg Scripting Tool' v3.5.0 by Pete. All processing is done by FFmpeg, MKVToolNix and tvmv - thanks to their developers, and to Gyan Doshi for the Windows FFmpeg builds (gyan.dev/ffmpeg)."/>
        <TextBlock Style="{DynamicResource Small}" Margin="0,8,0,0"
                   Text="Settings folder: %APPDATA%\BatchAV Studio"/>
      </StackPanel>
    </Border>
  </StackPanel>
</ScrollViewer>
'@

$script:OpFfmpegVersion = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing'
$r = Invoke-Tool $T.ffmpeg @('-version') -ReadOnly -Quiet
if ($r.ExitCode -ne 0) {
    Write-JobLog 'Error' "Could not run FFmpeg. Check the path: $($T.ffmpeg)"
    Set-FileStatus $Item.Name 'Error'
    return
}
$lines = $r.StdOut -split "`r?`n"
$installedVersion = $null
if ($lines[0] -match 'version\s+(\S+)') {
    $full = $matches[1]
    Write-JobLog 'Success' "Installed FFmpeg: $full"
    if ($full -match '^(\d+(\.\d+)+)') { $installedVersion = $matches[1] } else { $installedVersion = $full }
}
$configLine = $lines | Where-Object { $_ -match '^configuration:' } | Select-Object -First 1
if ($configLine) {
    $flags = ($configLine -replace '^configuration:\s*', '') -split ' --' | Where-Object { $_ }
    $videoCodecs = @('libx264','libx265','libxvid','libvpx','libaom','libsvtav1','librav1e','libvvenc','libxavs2','libxeve','libxevd','libdavs2','libuavs3d','libtheora')
    $audioCodecs = @('libmp3lame','libopus','libvorbis','aac','ac3','eac3','libtwolame','libshine','libgsm','libspeex','libcodec2')
    $hardware    = @('cuda','nvenc','amf','vaapi','d3d11va','d3d12va','dxva2','cuvid','libvpl')
    $vc = @($flags | Where-Object { $_ -match "enable-(lib)?($($videoCodecs -join '|'))" }).Count
    $ac = @($flags | Where-Object { $_ -match "enable-(lib)?($($audioCodecs -join '|'))" }).Count
    $hw = @($flags | Where-Object { $_ -match "enable-($($hardware -join '|'))" }).Count
    Write-JobLog 'Info' "Enabled libraries - video codecs: $vc, audio codecs: $ac, hardware acceleration: $hw (total flags: $(@($flags).Count))"
}
Write-JobLog 'Info' 'Asking winget about Gyan.FFmpeg updates...'
$latestVer = $null
try {
    $listOutput = winget list --id Gyan.FFmpeg --source winget 2>$null | Select-String 'Gyan.FFmpeg'
    if ($listOutput) {
        $columns = $listOutput.ToString() -split '\s+'
        $available = $columns[3]
        if ($available -match '\d+\.\d+') { $latestVer = $available } else { $latestVer = $installedVersion }
    } else {
        Write-JobLog 'Warn' 'Could not find Gyan.FFmpeg in winget list.'
    }
} catch {
    Write-JobLog 'Warn' "winget check failed: $($_.Exception.Message)"
}
if ($latestVer -and $installedVersion -and ([version]$installedVersion -lt [version]$latestVer)) {
    Write-JobLog 'Warn' "Update available: $latestVer  -  run: winget upgrade Gyan.FFmpeg"
} elseif ($installedVersion) {
    Write-JobLog 'Success' "FFmpeg is up to date ($installedVersion)."
}
Set-FileStatus $Item.Name 'Done'
'@

# Installs missing tools: MKVToolNix + FFmpeg through winget (the same commands the
# original script recommends), tvmv from its official GitHub releases page.
$script:OpInstallTools = @'
param($Item, $P, $T)
Set-FileStatus $Item.Name 'Processing'
if ($Global:JobState.DryRun) {
    if ($P.InstallMkv)    { Write-JobLog 'Cmd' '[dry run]  winget install --id MoritzBunkus.MKVToolNix' }
    if ($P.InstallFfmpeg) { Write-JobLog 'Cmd' '[dry run]  winget install --id Gyan.FFmpeg' }
    if ($P.InstallTvmv)   { Write-JobLog 'Cmd' '[dry run]  download latest windows release from github.com/keithfancher/tvmv' }
    Set-FileStatus $Item.Name 'Completed' 'dry run'
    return
}
$errors = 0
if ($P.InstallMkv -or $P.InstallFfmpeg) {
    $winget = (Get-Command winget -ErrorAction SilentlyContinue).Source
    if (-not $winget) {
        # No winget on this machine - try to install the Windows App Installer itself
        Write-JobLog 'Warn' 'winget is not installed on this computer. Trying to install the Windows App Installer (which provides winget)...'
        try {
            $msix = Join-Path $env:TEMP 'Microsoft.DesktopAppInstaller.msixbundle'
            Invoke-WebRequest 'https://aka.ms/getwinget' -OutFile $msix -TimeoutSec 300
            Import-Module Appx -UseWindowsPowerShell -WarningAction SilentlyContinue -ErrorAction Stop
            Add-AppxPackage -Path $msix -ErrorAction Stop
            Remove-Item $msix -Force -ErrorAction SilentlyContinue
            $winget = (Get-Command winget -ErrorAction SilentlyContinue).Source
            if (-not $winget) {
                $alias = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\winget.exe'
                if (Test-Path $alias) { $winget = $alias }
            }
            if ($winget) { Write-JobLog 'Success' 'winget installed.' }
        } catch {
            Write-JobLog 'Warn' "Could not install winget automatically: $($_.Exception.Message)"
        }
    }
    if (-not $winget) {
        # Plan B - no winget at all: portable FFmpeg (no admin needed), manual page for MKVToolNix
        Write-JobLog 'Warn' 'Continuing without winget.'
        if ($P.InstallFfmpeg) {
            try {
                Write-JobLog 'Info' 'Downloading portable FFmpeg from gyan.dev (the official Windows build used by the original script)...'
                $destDir = Join-Path $env:LOCALAPPDATA 'BatchAV Studio\tools\ffmpeg'
                New-Item -ItemType Directory -Path $destDir -Force | Out-Null
                $zip = Join-Path $env:TEMP 'ffmpeg-release-essentials.zip'
                Invoke-WebRequest 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile $zip -TimeoutSec 600
                Write-JobLog 'Info' 'Extracting FFmpeg...'
                Expand-Archive -Path $zip -DestinationPath $destDir -Force
                Remove-Item $zip -Force -ErrorAction SilentlyContinue
                $ff = Get-ChildItem $destDir -Recurse -Filter 'ffmpeg.exe'  | Select-Object -First 1
                $fp = Get-ChildItem $destDir -Recurse -Filter 'ffprobe.exe' | Select-Object -First 1
                if ($ff -and $fp) {
                    Add-JobResult 'ToolPath' @{ tool = 'ffmpeg';  path = $ff.FullName }
                    Add-JobResult 'ToolPath' @{ tool = 'ffprobe'; path = $fp.FullName }
                    Write-JobLog 'Success' "Portable FFmpeg installed to $destDir"
                } else {
                    Write-JobLog 'Error' 'ffmpeg.exe / ffprobe.exe not found in the downloaded archive.'
                    $errors++
                }
            } catch {
                Write-JobLog 'Error' "Portable FFmpeg download failed: $($_.Exception.Message)"
                $errors++
            }
        }
        if ($P.InstallMkv) {
            Write-JobLog 'Warn' 'MKVToolNix has no portable install without winget - opening its official download page. Run the installer, then click Auto-detect in Settings.'
            Add-JobResult 'OpenUrl' 'https://mkvtoolnix.download/downloads.html#windows'
        }
    } else {
        $packages = @()
        if ($P.InstallMkv)    { $packages += ,@('MoritzBunkus.MKVToolNix', 'MKVToolNix (mkvmerge + mkvpropedit)') }
        if ($P.InstallFfmpeg) { $packages += ,@('Gyan.FFmpeg', 'FFmpeg (ffmpeg + ffprobe)') }
        foreach ($pkg in $packages) {
            if ($Global:JobState.Cancel) { Set-FileStatus $Item.Name 'Cancelled'; return }
            Write-JobLog 'Info' "Installing $($pkg[1]) via winget... this can take a few minutes and may show a Windows UAC prompt."
            Write-JobLog 'Cmd' "winget install --id $($pkg[0]) --source winget --silent"
            $out = & $winget install --id $pkg[0] --source winget --silent --disable-interactivity --accept-source-agreements --accept-package-agreements 2>&1 |
                   ForEach-Object { $_.ToString() }
            if ($LASTEXITCODE -eq 0) {
                Write-JobLog 'Success' "$($pkg[1]) installed."
            } elseif (($out -join ' ') -match 'already installed|No newer package|Found an existing package') {
                Write-JobLog 'Warn' "$($pkg[1]) appears to be installed already - use Auto-detect or Browse to point at it."
            } else {
                $tail = (@($out) | Where-Object { $_ -and $_ -notmatch '^[\s\-\\|/]*$' } | Select-Object -Last 3) -join '  |  '
                Write-JobLog 'Error' "$($pkg[1]) install failed (exit $LASTEXITCODE). $tail"
                $errors++
            }
        }
    }
}
if ($P.InstallTvmv) {
    Write-JobLog 'Info' 'Fetching the latest tvmv release from GitHub...'
    try {
        $rel = Invoke-RestMethod 'https://api.github.com/repos/keithfancher/tvmv/releases/latest' -TimeoutSec 30
        $asset = $rel.assets | Where-Object { $_.name -match '(?i)win' -and $_.name -notmatch '(?i)linux|mac|darwin' } | Select-Object -First 1
        if (-not $asset) {
            Write-JobLog 'Error' "No Windows build found in the latest tvmv release ($($rel.tag_name)). Download it manually from github.com/keithfancher/tvmv/releases and set the path in Settings."
            $errors++
        } else {
            $destDir = Join-Path $env:LOCALAPPDATA 'BatchAV Studio\tools\tvmv'
            New-Item -ItemType Directory -Path $destDir -Force | Out-Null
            $dl = Join-Path $env:TEMP $asset.name
            Write-JobLog 'Info' ("Downloading {0} ({1:N1} MB) from the official tvmv releases page..." -f $asset.name, ($asset.size / 1MB))
            Invoke-WebRequest $asset.browser_download_url -OutFile $dl -TimeoutSec 300
            if ($asset.name -match '\.zip$') {
                Expand-Archive -Path $dl -DestinationPath $destDir -Force
                Remove-Item $dl -Force -ErrorAction SilentlyContinue
            } else {
                Move-Item $dl (Join-Path $destDir 'tvmv.exe') -Force
            }
            $exe = Get-ChildItem $destDir -Recurse -Filter 'tvmv.exe' | Select-Object -First 1
            if ($exe) {
                Add-JobResult 'ToolPath' @{ tool = 'tvmv'; path = $exe.FullName }
                Write-JobLog 'Success' "tvmv $($rel.tag_name) installed to $($exe.FullName)"
                Write-JobLog 'Info' 'Note: tvmv needs a TMDB API key on first use - see github.com/keithfancher/tvmv#readme.'
            } else {
                Write-JobLog 'Error' 'tvmv.exe was not found inside the downloaded archive.'
                $errors++
            }
        }
    } catch {
        Write-JobLog 'Error' "tvmv download failed: $($_.Exception.Message). Download it manually from github.com/keithfancher/tvmv/releases."
        $errors++
    }
}
if ($errors -eq 0) { Set-FileStatus $Item.Name 'Completed' 'tools installed' }
else { Set-FileStatus $Item.Name 'Warning' "$errors step(s) failed" }
'@

$script:ToolLabels = [ordered]@{
    mkvmerge    = 'mkvmerge.exe (MKVToolNix)'
    mkvextract  = 'mkvextract.exe (MKVToolNix)'
    mkvpropedit = 'mkvpropedit.exe (MKVToolNix)'
    ffmpeg      = 'ffmpeg.exe'
    ffprobe     = 'ffprobe.exe'
    tvmv        = 'tvmv.exe (TV renaming)'
}

function Get-MissingTools {
    @($script:ToolLabels.Keys | Where-Object { -not (Test-Path -LiteralPath ([string]$script:Settings[$_])) })
}

function Invoke-LocateTools {
    # sequential File Explorer pickers, one per missing tool; Cancel skips that tool
    param([string[]]$Keys)
    foreach ($key in $Keys) {
        $dlg = [Microsoft.Win32.OpenFileDialog]::new()
        $dlg.Title = "Locate $key.exe  -  press Cancel if you don't have it"
        $dlg.Filter = "$key.exe|$key.exe|Programs (*.exe)|*.exe"
        $dlg.FileName = "$key.exe"
        if (-not $dlg.ShowDialog($script:Window)) { continue }
        $script:Settings[$key] = $dlg.FileName
        if ($script:ToolRowMap[$key]) { $script:ToolRowMap[$key].Box.Text = $dlg.FileName }
        Write-UiLog 'Success' "$key set to $($dlg.FileName)"
    }
    Save-Settings
    Update-ToolStatusDots
    Update-DepsBanner
    Update-FileDependentUi
    Update-LogView
}

function Show-MissingToolsPrompt {
    $missing = Get-MissingTools
    if ($missing.Count -eq 0) { return }

    $dlg = [System.Windows.Window]::new()
    $dlg.Title = 'Tools not found'
    $dlg.Owner = $script:Window
    $dlg.WindowStartupLocation = 'CenterOwner'
    $dlg.SizeToContent = 'WidthAndHeight'
    $dlg.ResizeMode = 'NoResize'
    $dlg.WindowStyle = 'ToolWindow'
    $dlg.Background = $script:StyleDict['CardBrush']
    [void]$dlg.Resources.MergedDictionaries.Add($script:StyleDict)

    $sp = [System.Windows.Controls.StackPanel]::new()
    $sp.Margin = '20'
    $sp.MaxWidth = 460

    $head = New-Text 'Some tools were not found on this computer:' 'Body'
    [void]$sp.Children.Add($head)
    foreach ($m in $missing) {
        $line = New-Text ("    -  " + $script:ToolLabels[$m]) 'Dim'
        $line.Margin = '0,4,0,0'
        [void]$sp.Children.Add($line)
    }
    $expl = New-Text 'BatchAV Studio can install them for you (winget / official downloads), or - if they are already installed somewhere custom, like another drive - you can point to them yourself.' 'Dim'
    $expl.Margin = '0,12,0,0'
    [void]$sp.Children.Add($expl)

    $ask = [System.Windows.Controls.CheckBox]::new()
    $ask.Content = "Don't ask again when the app starts"
    $ask.Margin = '0,14,0,0'
    [void]$sp.Children.Add($ask)

    $btnRow = [System.Windows.Controls.StackPanel]::new()
    $btnRow.Orientation = 'Horizontal'
    $btnRow.HorizontalAlignment = 'Right'
    $btnRow.Margin = '0,18,0,0'
    $mk = {
        param($Label, $StyleKey, $Choice)
        $b = [System.Windows.Controls.Button]::new()
        $b.Content = $Label
        $b.Style = $script:StyleDict[$StyleKey]
        $b.Margin = '8,0,0,0'
        $b.Tag = $Choice
        $b.Add_Click({ param($s, $e) $dlg.Tag = [string]$s.Tag; $dlg.Close() }.GetNewClosure())
        $b
    }
    [void]$btnRow.Children.Add((& $mk 'Install automatically' 'BtnPrimary' 'install'))
    [void]$btnRow.Children.Add((& $mk 'I have them - locate manually...' 'BtnSecondary' 'locate'))
    [void]$btnRow.Children.Add((& $mk 'Not now' 'BtnGhost' 'skip'))
    [void]$sp.Children.Add($btnRow)

    $dlg.Content = $sp
    [void]$dlg.ShowDialog()

    if ($ask.IsChecked) {
        $script:Settings.askMissingTools = $false
        Save-Settings
    }
    switch ([string]$dlg.Tag) {
        'install' { Start-ToolInstall -SkipConfirm }
        'locate'  { Invoke-LocateTools $missing }
    }
}

function Start-ToolInstall {
    param([switch]$SkipConfirm)
    $needMkv    = -not ((Test-Path -LiteralPath ([string]$script:Settings.mkvmerge)) -and (Test-Path -LiteralPath ([string]$script:Settings.mkvextract)) -and (Test-Path -LiteralPath ([string]$script:Settings.mkvpropedit)))
    $needFfmpeg = -not ((Test-Path -LiteralPath ([string]$script:Settings.ffmpeg)) -and (Test-Path -LiteralPath ([string]$script:Settings.ffprobe)))
    $needTvmv   = -not (Test-Path -LiteralPath ([string]$script:Settings.tvmv))
    if (-not ($needMkv -or $needFfmpeg -or $needTvmv)) {
        Show-Note 'All tools are already installed and found - nothing to do.'
        return
    }
    $plan = @()
    if ($needMkv)    { $plan += '  -  MKVToolNix  -  installed via winget (official package MoritzBunkus.MKVToolNix)' }
    if ($needFfmpeg) { $plan += '  -  FFmpeg  -  installed via winget (official package Gyan.FFmpeg)' }
    if ($needTvmv)   { $plan += "  -  tvmv  -  downloaded from its official GitHub releases page`n     into %LOCALAPPDATA%\BatchAV Studio\tools" }
    if (-not $SkipConfirm) {
        $msg = "This will install:`n`n$($plan -join "`n")`n`nWindows may show a UAC (administrator) prompt during the winget installs. Progress appears in the activity log. Continue?"
        if (-not (Confirm-Action 'Install missing tools' $msg)) { return }
    }
    Start-BatchJob -Title 'Install missing tools' -Items @(New-TaskItem 'Install tools') `
        -OpBody $script:OpInstallTools `
        -Params @{ InstallMkv = $needMkv; InstallFfmpeg = $needFfmpeg; InstallTvmv = $needTvmv } `
        -Throttle 1 -Tag 'InstallTools' `
        -OnComplete {
            param($Results, $Stats)
            # apply tool paths reported by the installer (tvmv, portable ffmpeg/ffprobe)
            foreach ($r in $Results) {
                if ($r.Kind -eq 'ToolPath') {
                    $script:Settings[[string]$r.Data.tool] = [string]$r.Data.path
                    if ($script:ToolRowMap[[string]$r.Data.tool]) {
                        $script:ToolRowMap[[string]$r.Data.tool].Box.Text = [string]$r.Data.path
                    }
                }
                if ($r.Kind -eq 'OpenUrl') {
                    try { Start-Process ([string]$r.Data) } catch { }
                }
            }
            # re-detect everything else at the standard locations
            $fresh = Get-DefaultSettings
            foreach ($t in @('mkvmerge','mkvextract','mkvpropedit','ffmpeg','ffprobe','tvmv')) {
                if (-not (Test-Path -LiteralPath ([string]$script:Settings[$t]))) {
                    $script:Settings[$t] = $fresh[$t]
                    if ($script:ToolRowMap[$t]) { $script:ToolRowMap[$t].Box.Text = [string]$fresh[$t] }
                }
            }
            Save-Settings
            Update-ToolStatusDots
            Update-DepsBanner
            Update-FileDependentUi
        }
}

function Initialize-SettingsPage {
    $page = Add-Page 'Settings' $script:SettingsXaml
    Bind-Els $page @('SetInstallBtn','SetDetectBtn','SetToolRows','SetThrMux','SetThrEnc','SetThrAv1','SetThrProbe',
                     'SetStartLast','SetStartFixed','SetDefaultRow','SetDefaultFolder','SetDefaultBrowse',
                     'SetThemeDark','SetThemeLight','SetNotify','SetFfCheckBtn')

    $script:UI.SetInstallBtn.Add_Click({ Start-ToolInstall })

    # tool path rows
    $script:ToolRowMap = @{}
    foreach ($tool in @(
        @('mkvmerge',    'mkvmerge.exe    (MKVToolNix)'),
        @('mkvextract',  'mkvextract.exe  (MKVToolNix)'),
        @('mkvpropedit', 'mkvpropedit.exe (MKVToolNix)'),
        @('ffmpeg',      'ffmpeg.exe'),
        @('ffprobe',     'ffprobe.exe'),
        @('tvmv',        'tvmv.exe (TV renaming)'))) {
        Add-ToolRow $tool[0] $tool[1]
    }

    $script:UI.SetDetectBtn.Add_Click({
        $fresh = Get-DefaultSettings
        foreach ($t in @('mkvmerge','mkvextract','mkvpropedit','ffmpeg','ffprobe','tvmv')) {
            $script:Settings[$t] = $fresh[$t]
            $script:ToolRowMap[$t].Box.Text = [string]$fresh[$t]
        }
        Save-Settings
        Update-ToolStatusDots
        Update-DepsBanner
    })

    # throttles
    $thrMap = @(
        @($script:UI.SetThrMux,   'throttleMux'),
        @($script:UI.SetThrEnc,   'throttleEncode'),
        @($script:UI.SetThrAv1,   'throttleAV1'),
        @($script:UI.SetThrProbe, 'throttleProbe'))
    foreach ($pair in $thrMap) {
        $box = $pair[0]; $key = $pair[1]
        $box.Text = [string]$script:Settings[$key]
        $box.Tag = $key
        $box.Add_LostFocus({ param($s, $e)
            if ($s.Text -match '^\d{1,2}$' -and [int]$s.Text -ge 1) {
                $script:Settings[[string]$s.Tag] = [int]$s.Text
                Save-Settings
            } else {
                $s.Text = [string]$script:Settings[[string]$s.Tag]
            }
        })
    }

    # theme + behavior
    if ($script:Settings.theme -eq 'Light') { $script:UI.SetThemeLight.IsChecked = $true } else { $script:UI.SetThemeDark.IsChecked = $true }
    $script:UI.SetThemeDark.Add_Checked({  Apply-Theme 'Dark';  Save-Settings })
    $script:UI.SetThemeLight.Add_Checked({ Apply-Theme 'Light'; Save-Settings })
    $script:UI.SetNotify.IsChecked = [bool]$script:Settings.notifications
    $script:UI.SetNotify.Add_Click({ $script:Settings.notifications = [bool]$script:UI.SetNotify.IsChecked; Save-Settings })

    # startup folder - the box and button always work; using either switches to 'fixed' mode
    $script:UI.SetDefaultFolder.Text = [string]$script:Settings.defaultFolder
    if ($script:Settings.startupMode -eq 'fixed') { $script:UI.SetStartFixed.IsChecked = $true } else { $script:UI.SetStartLast.IsChecked = $true }
    $script:UI.SetStartLast.Add_Checked({  $script:Settings.startupMode = 'last';  Save-Settings })
    $script:UI.SetStartFixed.Add_Checked({ $script:Settings.startupMode = 'fixed'; Save-Settings })
    $script:UI.SetDefaultFolder.Add_LostFocus({
        $path = $script:UI.SetDefaultFolder.Text.Trim().Trim('"')
        $script:Settings.defaultFolder = $path
        if ($path) { $script:UI.SetStartFixed.IsChecked = $true }
        Save-Settings
    })
    $script:UI.SetDefaultBrowse.Add_Click({
        $picked = Select-Folder ([string]$script:Settings.defaultFolder)
        if ($picked) {
            $script:Settings.defaultFolder = $picked
            $script:UI.SetDefaultFolder.Text = $picked
            $script:UI.SetStartFixed.IsChecked = $true
            Save-Settings
        }
    })

    $script:UI.SetFfCheckBtn.Add_Click({
        Start-BatchJob -Title 'Check FFmpeg version' -Items @(New-TaskItem 'FFmpeg version') `
            -OpBody $script:OpFfmpegVersion -Params @{} -Throttle 1
    })
}

function Add-ToolRow([string]$Key, [string]$Label) {
    $grid = [System.Windows.Controls.Grid]::new()
    $grid.Margin = '0,0,0,10'
    foreach ($w in @(230, 0, 44, 30)) {
        $cd = [System.Windows.Controls.ColumnDefinition]::new()
        $cd.Width = if ($w -eq 0) { [System.Windows.GridLength]::new(1, 'Star') } else { [System.Windows.GridLength]::new($w) }
        [void]$grid.ColumnDefinitions.Add($cd)
    }
    $lbl = New-Text $Label 'Body'
    $lbl.VerticalAlignment = 'Center'
    [System.Windows.Controls.Grid]::SetColumn($lbl, 0)

    $box = [System.Windows.Controls.TextBox]::new()
    $box.Text = [string]$script:Settings[$Key]
    $box.Tag = $Key
    $box.Add_LostFocus({ param($s, $e)
        $script:Settings[[string]$s.Tag] = $s.Text.Trim()
        Save-Settings
        Update-ToolStatusDots
        Update-DepsBanner
        Update-FileDependentUi
    })
    [System.Windows.Controls.Grid]::SetColumn($box, 1)

    $browse = [System.Windows.Controls.Button]::new()
    $browse.Style = $script:StyleDict['IconBtn']
    $browse.Content = [char]0xE8B7
    $browse.ToolTip = 'Browse for the executable'
    $browse.Tag = $Key
    $browse.Add_Click({ param($s, $e)
        $key2 = [string]$s.Tag
        $dlg = [Microsoft.Win32.OpenFileDialog]::new()
        $dlg.Title = "Locate $key2.exe"
        $dlg.Filter = "$key2.exe|$key2.exe|Programs (*.exe)|*.exe"
        $dlg.FileName = "$key2.exe"
        $current = [string]$script:Settings[$key2]
        if ($current) {
            $dir = Split-Path -Parent $current -ErrorAction SilentlyContinue
            if ($dir -and (Test-Path -LiteralPath $dir)) { $dlg.InitialDirectory = $dir }
        }
        if ($dlg.ShowDialog()) {
            $script:Settings[[string]$s.Tag] = $dlg.FileName
            $script:ToolRowMap[[string]$s.Tag].Box.Text = $dlg.FileName
            Save-Settings
            Update-ToolStatusDots
            Update-DepsBanner
        }
    })
    [System.Windows.Controls.Grid]::SetColumn($browse, 2)

    $dot = [System.Windows.Shapes.Ellipse]::new()
    $dot.Width = 10; $dot.Height = 10
    $dot.HorizontalAlignment = 'Center'; $dot.VerticalAlignment = 'Center'
    [System.Windows.Controls.Grid]::SetColumn($dot, 3)

    [void]$grid.Children.Add($lbl)
    [void]$grid.Children.Add($box)
    [void]$grid.Children.Add($browse)
    [void]$grid.Children.Add($dot)
    [void]$script:UI.SetToolRows.Children.Add($grid)
    $script:ToolRowMap[$Key] = @{ Box = $box; Dot = $dot }
    Update-ToolStatusDots
}

function Update-ToolStatusDots {
    foreach ($key in $script:ToolRowMap.Keys) {
        $ok = Test-Path -LiteralPath ([string]$script:Settings[$key])
        $script:ToolRowMap[$key].Dot.Fill = $script:StyleDict[$(if ($ok) { 'SuccessBrush' } else { 'ErrorBrush' })]
        $script:ToolRowMap[$key].Dot.ToolTip = if ($ok) { 'Found' } else { 'Not found at this path' }
    }
}

function Update-DepsBanner {
    $missing = @()
    if (-not ((Test-Path -LiteralPath ([string]$script:Settings.mkvmerge)) -and (Test-Path -LiteralPath ([string]$script:Settings.mkvextract)))) { $missing += 'MKVToolNix' }
    if (-not (Test-Path -LiteralPath ([string]$script:Settings.ffmpeg)))   { $missing += 'FFmpeg' }
    if (-not (Test-Path -LiteralPath ([string]$script:Settings.tvmv)))     { $missing += 'tvmv' }
    if ($missing.Count -gt 0 -and -not $script:DepsBannerDismissed) {
        $script:UI.DepsText.Text = "Missing tools: $($missing -join ', '). Media operations that need them will fail until the paths are set."
        $script:UI.DepsBanner.Visibility = 'Visible'
    } else {
        $script:UI.DepsBanner.Visibility = 'Collapsed'
    }
}
