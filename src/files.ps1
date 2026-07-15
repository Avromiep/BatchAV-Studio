# BatchAV Studio - working folder + shared file list

$script:VideoExts = @('.mp4', '.mkv', '.avi', '.mov', '.wmv', '.flv', '.webm')
$script:AudioExts = @('.m4a', '.m4b', '.mp3', '.aac', '.ac3', '.eac3', '.flac', '.wav', '.ogg')
$script:SubExts   = @('.srt', '.ass', '.ssa', '.sub', '.sup')
$script:MetaExts  = @('.txt')

$script:AllFiles   = [System.Collections.ObjectModel.ObservableCollection[BatchAV.FileItem]]::new()
$script:FileByName = @{}
$script:PageFilter = $null   # extension allow-list for the current page (null = show all media)

function Get-FileKind([string]$ext) {
    if ($script:VideoExts -contains $ext) { return 'Video' }
    if ($script:AudioExts -contains $ext) { return 'Audio' }
    if ($script:SubExts   -contains $ext) { return 'Subtitle' }
    if ($ext -eq '.txt') { return 'Metadata' }
    return 'Other'
}

function Set-WorkingFolder {
    param([string]$Path, [switch]$Quiet)
    if (-not $Path) { return $false }
    $Path = $Path.Trim().Trim('"')
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        if (-not $Quiet) {
            Write-UiLog 'Error' "Folder not found: $Path"
            Update-LogView
        }
        return $false
    }
    $Path = (Get-Item -LiteralPath $Path).FullName
    $script:Settings.lastFolder = $Path
    $script:UI.FolderBox.Text = $Path
    Add-RecentFolder $Path
    Refresh-FileList
    Update-DashboardStats
    if (-not $Quiet) {
        Write-UiLog 'Info' "Working folder: $Path"
        Update-LogView
    }
    return $true
}

function Refresh-FileList {
    param([switch]$KeepStatuses)
    $folder = [string]$script:Settings.lastFolder
    $oldStatus = @{}
    if ($KeepStatuses) {
        foreach ($f in $script:AllFiles) {
            if ($f.Status) { $oldStatus[$f.FullName] = @($f.Status, $f.Detail, $f.IsSelected) }
        }
    }
    $script:AllFiles.Clear()
    $script:FileByName = @{}
    if ($folder -and (Test-Path -LiteralPath $folder -PathType Container)) {
        $interesting = $script:VideoExts + $script:AudioExts + $script:SubExts
        $files = Get-ChildItem -LiteralPath $folder -File -ErrorAction SilentlyContinue |
            Where-Object { $interesting -contains $_.Extension.ToLower() -or $_.Name -like '*_ffmetadata.txt' } |
            Sort-Object Name
        foreach ($f in $files) {
            $item = [BatchAV.FileItem]::new()
            $item.Name     = $f.Name
            $item.FullName = $f.FullName
            $item.BaseName = $f.BaseName
            $item.Ext      = $f.Extension.ToLower()
            $item.Kind     = Get-FileKind $f.Extension.ToLower()
            $item.SizeMB   = [math]::Round($f.Length / 1MB, 2)
            if ($KeepStatuses -and $oldStatus.ContainsKey($f.FullName)) {
                $item.Status = $oldStatus[$f.FullName][0]
                $item.Detail = $oldStatus[$f.FullName][1]
                $item.IsSelected = $oldStatus[$f.FullName][2]
            }
            $script:AllFiles.Add($item)
            $script:FileByName[$item.Name] = $item
        }
    }
    Update-FileView
    Update-FileDependentUi
}

function Update-FileView {
    # applies page extension filter + search text
    $view = [System.Windows.Data.CollectionViewSource]::GetDefaultView($script:AllFiles)
    $search = ''
    if ($script:UI.FileSearch) { $search = [string]$script:UI.FileSearch.Text }
    $filterExts = $script:PageFilter
    $view.Filter = {
        param($x)
        if ($filterExts -and -not ($filterExts -contains $x.Ext)) { return $false }
        if ($search -and $x.Name.IndexOf($search, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) { return $false }
        return $true
    }.GetNewClosure()
    $visible = 0
    foreach ($i in $script:AllFiles) { if ($view.PassesFilter($i)) { $visible++ } }
    $checked = @($script:AllFiles | Where-Object { $_.IsSelected }).Count
    $script:UI.FileCountText.Text =
        if ($checked -gt 0) { "$visible shown - $checked checked (actions run on checked files)" }
        else { "$visible shown - none checked (actions run on all matching files)" }
    $script:UI.FileHintText.Visibility = if ($visible -eq 0) { 'Visible' } else { 'Collapsed' }
}

function Update-FileDependentUi {
    # pages refresh their own file-driven combos through this hook list
    foreach ($cb in $script:FileUiHooks) {
        try { & $cb } catch { }
    }
    Update-FileView
}

$script:FileUiHooks = [System.Collections.Generic.List[scriptblock]]::new()

function Get-FilesByExt {
    # visible-model helper: all files in the folder whose extension is in the list
    param([string[]]$Exts)
    @($script:AllFiles | Where-Object { $Exts -contains $_.Ext })
}

function Get-JobTargets {
    <#
      The selection contract used by every batch action:
      - checked files matching the required extensions win
      - otherwise every file in the folder with a matching extension (original CLI behavior)
    #>
    param([string[]]$Exts)
    $matching = Get-FilesByExt $Exts
    $checked = @($matching | Where-Object { $_.IsSelected })
    if ($checked.Count -gt 0) { return ,$checked }
    return ,$matching
}

function Reset-FileStatuses {
    foreach ($f in $script:AllFiles) { $f.Status = ''; $f.Detail = '' }
}
