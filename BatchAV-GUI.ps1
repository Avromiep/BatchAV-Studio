# =============================================================================
#  BatchAV Studio - modern desktop GUI for the MKVmerge and FFmpeg Scripting Tool
#  WPF hosted in PowerShell 7+.  Run:  pwsh -File BatchAV-GUI.ps1
#  (or double-click "Launch BatchAV.cmd")
# =============================================================================
#Requires -Version 7.4

$ErrorActionPreference = 'Stop'
$script:AppVersion = '3.1.0'
$script:SrcDir = Join-Path $PSScriptRoot 'src'

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml

# ---- load modules (order matters) -------------------------------------------
. (Join-Path $script:SrcDir 'types.ps1')
. (Join-Path $script:SrcDir 'settings.ps1')
. (Join-Path $script:SrcDir 'theme.ps1')
. (Join-Path $script:SrcDir 'engine.ps1')
. (Join-Path $script:SrcDir 'files.ps1')
. (Join-Path $script:SrcDir 'ops.ps1')

Load-Settings
Load-Presets

# ---- parse XAML ---------------------------------------------------------------
function Read-Xaml([string]$Path) {
    $xml = [System.Xml.XmlReader]::Create($Path)
    try { return [System.Windows.Markup.XamlReader]::Load($xml) } finally { $xml.Close() }
}

$script:StyleDict = Read-Xaml (Join-Path $script:SrcDir 'xaml\Styles.xaml')
$script:Window    = Read-Xaml (Join-Path $script:SrcDir 'xaml\MainWindow.xaml')
[void]$script:Window.Resources.MergedDictionaries.Add($script:StyleDict)

# ---- UI element registry --------------------------------------------------------
$script:UI = @{}

function Bind-Els {
    param($Root, [string[]]$Names)
    foreach ($n in $Names) {
        $el = $Root.FindName($n)
        if (-not $el) { throw "XAML element '$n' not found" }
        $script:UI[$n] = $el
    }
}

Bind-Els $script:Window @(
    'RootBorder','Root','AppTitleText','FolderBox','RecentBtn','BrowseBtn','OpenFolderBtn','RefreshBtn',
    'PaletteBtn','ThemeBtn','ThemeIcon','MinBtn','MaxBtn','CloseBtn',
    'DepsBanner','DepsText','DepsInstallBtn','DepsSettingsBtn','DepsCloseBtn',
    'SidebarCol','NavDashboard','NavMkv','NavVideo','NavAudio','NavAnalyze','NavRename','NavSettings',
    'VersionText','CollapseBtn','SidebarFooter',
    'FilePanel','FilePanelToggle','FileCountText','FileSearch','SelAllBtn','SelNoneBtn','SelInvBtn',
    'AddFilesBtn','FilePanelBody','FileGrid','FileHintText','PageHost',
    'LogPanel','LogToggleBtn','LogToggleIcon','LogHintText','DryRunCheck','AutoScrollCheck',
    'LogCopyBtn','LogClearBtn','LogList',
    'StatusDot','StatusText','QueueText','ProgressText','JobProgress','CancelBtn',
    'PaletteOverlay','PaletteBox','PaletteList')

$script:UI.VersionText.Text = "v$script:AppVersion"

# ---- small UI helpers -------------------------------------------------------------
function New-Text([string]$Text, [string]$StyleKey = 'Body') {
    $tb = [System.Windows.Controls.TextBlock]::new()
    $tb.Text = $Text
    $tb.Style = $script:StyleDict[$StyleKey]
    $tb
}

function Show-Note([string]$Message) {
    [void][System.Windows.MessageBox]::Show($script:Window, $Message, 'BatchAV Studio',
        [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information)
}

function Confirm-Action([string]$Title, [string]$Message) {
    $r = [System.Windows.MessageBox]::Show($script:Window, $Message, $Title,
        [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Warning)
    return $r -eq [System.Windows.MessageBoxResult]::Yes
}

function Show-InputDialog([string]$Title, [string]$Prompt, [string]$Default = '') {
    $dlg = [System.Windows.Window]::new()
    $dlg.Title = $Title
    $dlg.Owner = $script:Window
    $dlg.WindowStartupLocation = 'CenterOwner'
    $dlg.SizeToContent = 'WidthAndHeight'
    $dlg.ResizeMode = 'NoResize'
    $dlg.Background = $script:StyleDict['CardBrush']
    $dlg.WindowStyle = 'ToolWindow'
    [void]$dlg.Resources.MergedDictionaries.Add($script:StyleDict)
    $sp = [System.Windows.Controls.StackPanel]::new()
    $sp.Margin = '18'
    $sp.Width = 320
    $lbl = New-Text $Prompt 'Body'
    $box = [System.Windows.Controls.TextBox]::new()
    $box.Text = $Default
    $box.Margin = '0,10,0,14'
    $ok = [System.Windows.Controls.Button]::new()
    $ok.Content = 'OK'
    $ok.Style = $script:StyleDict['BtnPrimary']
    $ok.HorizontalAlignment = 'Right'
    $ok.MinWidth = 90
    $ok.IsDefault = $true
    $ok.Add_Click({ $dlg.DialogResult = $true }.GetNewClosure())
    [void]$sp.Children.Add($lbl); [void]$sp.Children.Add($box); [void]$sp.Children.Add($ok)
    $dlg.Content = $sp
    $box.Focus() | Out-Null
    $box.SelectAll()
    if ($dlg.ShowDialog()) { return $box.Text.Trim() }
    return $null
}

function Test-TimeFormat([string]$Text) {
    $Text.Trim() -match '^(\d{1,2}:)?\d{1,2}:\d{2}(\.\d{1,3})?$'
}

function Update-FileCombo {
    # fills a ComboBox with the names of folder files matching the extensions
    param([System.Windows.Controls.ComboBox]$Combo, [string[]]$Exts)
    $current = [string]$Combo.SelectedItem
    $Combo.Items.Clear()
    foreach ($f in (Get-FilesByExt $Exts)) { [void]$Combo.Items.Add($f.Name) }
    if ($current -and $Combo.Items.Contains($current)) { $Combo.SelectedItem = $current }
    elseif ($Combo.Items.Count -gt 0) { $Combo.SelectedIndex = 0 }
}

# ---- pages ------------------------------------------------------------------------
$script:Pages = @{}

function Add-Page([string]$Name, [string]$Xaml) {
    $sr = [System.IO.StringReader]::new($Xaml)
    $xr = [System.Xml.XmlReader]::Create($sr)
    $root = [System.Windows.Markup.XamlReader]::Load($xr)
    $root.Visibility = 'Collapsed'
    [void]$script:UI.PageHost.Children.Add($root)
    $script:Pages[$Name] = $root
    return $root
}

. (Join-Path $script:SrcDir 'pages\dashboard.ps1')
. (Join-Path $script:SrcDir 'pages\mkv.ps1')
. (Join-Path $script:SrcDir 'pages\video.ps1')
. (Join-Path $script:SrcDir 'pages\audio.ps1')
. (Join-Path $script:SrcDir 'pages\analyze.ps1')
. (Join-Path $script:SrcDir 'pages\rename.ps1')
. (Join-Path $script:SrcDir 'pages\settingspage.ps1')

Initialize-DashboardPage
Initialize-MkvPage
Initialize-VideoPage
Initialize-AudioPage
Initialize-AnalyzePage
Initialize-RenamePage
Initialize-SettingsPage

# page name -> (nav button, file panel extension filter or $null to hide panel)
$script:PageMeta = @{
    Dashboard = @{ Nav = $script:UI.NavDashboard; Filter = $null }
    Mkv       = @{ Nav = $script:UI.NavMkv;       Filter = @('.mkv') + $script:AudioExts + @('.srt') }
    Video     = @{ Nav = $script:UI.NavVideo;     Filter = $script:VideoExts }
    Audio     = @{ Nav = $script:UI.NavAudio;     Filter = $script:AudioExts + @('.txt') }
    Analyze   = @{ Nav = $script:UI.NavAnalyze;   Filter = $null }
    Rename    = @{ Nav = $script:UI.NavRename;    Filter = $null }
    Settings  = @{ Nav = $script:UI.NavSettings;  Filter = $null }
}

function Show-Page([string]$Name) {
    foreach ($k in $script:Pages.Keys) { $script:Pages[$k].Visibility = 'Collapsed' }
    $script:Pages[$Name].Visibility = 'Visible'
    $meta = $script:PageMeta[$Name]
    if (-not $meta.Nav.IsChecked) { $meta.Nav.IsChecked = $true }
    $script:PageFilter = $meta.Filter
    $script:UI.FilePanel.Visibility = if ($meta.Filter) { 'Visible' } else { 'Collapsed' }
    Update-FileView
    $script:CurrentPage = $Name
}

foreach ($name in @('Dashboard','Mkv','Video','Audio','Analyze','Rename','Settings')) {
    $nav = $script:PageMeta[$name].Nav
    $nav.Add_Checked({ param($s, $e)
        foreach ($k in $script:PageMeta.Keys) {
            if ($script:PageMeta[$k].Nav -eq $s) { Show-Page $k; break }
        }
    })
}

# ---- window chrome ---------------------------------------------------------------
$script:UI.MinBtn.Add_Click({ $script:Window.WindowState = 'Minimized' })
$script:UI.MaxBtn.Add_Click({
    $script:Window.WindowState = if ($script:Window.WindowState -eq 'Maximized') { 'Normal' } else { 'Maximized' }
})
$script:UI.CloseBtn.Add_Click({ $script:Window.Close() })
$script:Window.Add_StateChanged({
    if ($script:Window.WindowState -eq 'Maximized') {
        $script:UI.Root.Margin = '7'
        $script:UI.MaxBtn.Content = [char]0xE923
    } else {
        $script:UI.Root.Margin = '0'
        $script:UI.MaxBtn.Content = [char]0xE922
    }
})

# ---- sidebar collapse ---------------------------------------------------------------
$script:NavLabels = @{}
foreach ($k in $script:PageMeta.Keys) { $script:NavLabels[$k] = [string]$script:PageMeta[$k].Nav.Content }
$script:SidebarCollapsed = $false
$script:UI.CollapseBtn.Add_Click({
    $script:SidebarCollapsed = -not $script:SidebarCollapsed
    if ($script:SidebarCollapsed) {
        $script:UI.SidebarCol.Width = [System.Windows.GridLength]::new(62)
        foreach ($k in $script:PageMeta.Keys) {
            $nav = $script:PageMeta[$k].Nav
            $nav.Content = ''
            $nav.ToolTip = $script:NavLabels[$k]
            $nav.Padding = '0'
            $nav.HorizontalContentAlignment = 'Center'
        }
        $script:UI.VersionText.Visibility = 'Collapsed'
        $script:UI.SidebarFooter.Margin = '0,10,0,0'
        $script:UI.CollapseBtn.HorizontalAlignment = 'Center'
        $script:UI.CollapseBtn.Content = [char]0xE76C
        $script:UI.CollapseBtn.ToolTip = 'Expand sidebar'
    } else {
        $script:UI.SidebarCol.Width = [System.Windows.GridLength]::new(212)
        foreach ($k in $script:PageMeta.Keys) {
            $nav = $script:PageMeta[$k].Nav
            $nav.Content = $script:NavLabels[$k]
            $nav.ToolTip = $null
            $nav.Padding = '15,0,10,0'
            $nav.HorizontalContentAlignment = 'Left'
        }
        $script:UI.VersionText.Visibility = 'Visible'
        $script:UI.SidebarFooter.Margin = '18,10,14,0'
        $script:UI.CollapseBtn.HorizontalAlignment = 'Right'
        $script:UI.CollapseBtn.Content = [char]0xE76B
        $script:UI.CollapseBtn.ToolTip = 'Collapse sidebar'
    }
})

# ---- working folder controls ---------------------------------------------------------
function Select-Folder([string]$Initial = '') {
    # File Explorer folder picker; returns the chosen path or $null
    if ('Microsoft.Win32.OpenFolderDialog' -as [type]) {
        $dlg = [Microsoft.Win32.OpenFolderDialog]::new()
        if ($Initial -and (Test-Path -LiteralPath $Initial)) { $dlg.InitialDirectory = $Initial }
        if ($dlg.ShowDialog($script:Window)) { return $dlg.FolderName }
    } else {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = [System.Windows.Forms.FolderBrowserDialog]::new()
        if ($Initial) { $dlg.SelectedPath = $Initial }
        if ($dlg.ShowDialog() -eq 'OK') { return $dlg.SelectedPath }
    }
    return $null
}

function Invoke-BrowseFolder {
    $picked = Select-Folder ([string]$script:Settings.lastFolder)
    if ($picked) { Set-WorkingFolder $picked | Out-Null }
}

$script:UI.BrowseBtn.Add_Click({ Invoke-BrowseFolder })
$script:UI.RefreshBtn.Add_Click({ Refresh-FileList; Update-DashboardStats; Write-UiLog 'Info' 'File list refreshed.'; Update-LogView })
$script:UI.OpenFolderBtn.Add_Click({
    if ($script:Settings.lastFolder -and (Test-Path -LiteralPath $script:Settings.lastFolder)) {
        Start-Process explorer.exe -ArgumentList $script:Settings.lastFolder
    }
})
$script:UI.FolderBox.Add_KeyDown({ param($s, $e)
    if ($e.Key -eq 'Return') {
        if (Set-WorkingFolder $script:UI.FolderBox.Text) { $script:UI.FileSearch.Focus() | Out-Null }
    }
})
$script:UI.RecentBtn.Add_Click({
    $menu = [System.Windows.Controls.ContextMenu]::new()
    $recents = @($script:Settings.recentFolders)
    if ($recents.Count -eq 0) {
        $mi = [System.Windows.Controls.MenuItem]::new()
        $mi.Header = '(no recent folders)'
        $mi.IsEnabled = $false
        [void]$menu.Items.Add($mi)
    }
    foreach ($r in $recents) {
        $mi = [System.Windows.Controls.MenuItem]::new()
        $mi.Header = $r
        $mi.Tag = $r
        $mi.Add_Click({ param($s2, $e2) Set-WorkingFolder ([string]$s2.Tag) | Out-Null })
        [void]$menu.Items.Add($mi)
    }
    $menu.PlacementTarget = $script:UI.RecentBtn
    $menu.IsOpen = $true
})

# ---- theme -------------------------------------------------------------------------
$script:UI.ThemeBtn.Add_Click({
    $next = if ($script:Settings.theme -eq 'Dark') { 'Light' } else { 'Dark' }
    Apply-Theme $next
    Save-Settings
    if ($script:UI.SetThemeDark) {
        if ($next -eq 'Dark') { $script:UI.SetThemeDark.IsChecked = $true } else { $script:UI.SetThemeLight.IsChecked = $true }
    }
})

# ---- dependency banner ----------------------------------------------------------------
$script:DepsBannerDismissed = $false
$script:UI.DepsInstallBtn.Add_Click({ Show-Page 'Settings'; Start-ToolInstall })
$script:UI.DepsSettingsBtn.Add_Click({ Show-Page 'Settings' })
$script:UI.DepsCloseBtn.Add_Click({ $script:DepsBannerDismissed = $true; $script:UI.DepsBanner.Visibility = 'Collapsed' })

# ---- file panel ----------------------------------------------------------------------
$script:UI.FileGrid.ItemsSource = $script:AllFiles
# status column color styling (cannot BasedOn a merged style at parse time)
foreach ($col in $script:UI.FileGrid.Columns) {
    if ($col.Header -eq 'STATUS') { $col.ElementStyle = $script:StyleDict['StatusText'] }
}
$script:UI.FileSearch.Add_TextChanged({ Update-FileView })

function Get-VisibleFiles {
    $view = [System.Windows.Data.CollectionViewSource]::GetDefaultView($script:AllFiles)
    @($script:AllFiles | Where-Object { $view.PassesFilter($_) })
}
$script:UI.SelAllBtn.Add_Click({  foreach ($f in Get-VisibleFiles) { $f.IsSelected = $true };  Update-FileView })
$script:UI.SelNoneBtn.Add_Click({ foreach ($f in $script:AllFiles) { $f.IsSelected = $false }; Update-FileView })
$script:UI.SelInvBtn.Add_Click({  foreach ($f in Get-VisibleFiles) { $f.IsSelected = -not $f.IsSelected }; Update-FileView })
$script:UI.FileGrid.Add_MouseLeftButtonUp({ Update-FileView })

$script:UI.FilePanelToggle.Add_Click({
    $collapsed = $script:UI.FilePanelBody.Visibility -eq 'Collapsed'
    $script:UI.FilePanelBody.Visibility = if ($collapsed) { 'Visible' } else { 'Collapsed' }
    $script:UI.FilePanelToggle.Content = if ($collapsed) { [string][char]0xE70D } else { [string][char]0xE76C }
})

$script:UI.AddFilesBtn.Add_Click({
    if (-not $script:Settings.lastFolder) { Show-Note 'Set a working folder first.'; return }
    $dlg = [Microsoft.Win32.OpenFileDialog]::new()
    $dlg.Multiselect = $true
    $dlg.Title = 'Copy files into the working folder'
    if ($dlg.ShowDialog($script:Window)) {
        $copied = 0
        foreach ($f in $dlg.FileNames) {
            try {
                $dest = Join-Path $script:Settings.lastFolder ([System.IO.Path]::GetFileName($f))
                if ($f -ne $dest) { Copy-Item -LiteralPath $f -Destination $dest -Force; $copied++ }
            } catch { Write-UiLog 'Error' "Copy failed: $f" }
        }
        Write-UiLog 'Info' "Copied $copied file(s) into the working folder."
        Refresh-FileList
        Update-DashboardStats
        Update-LogView
    }
})

# ---- drag & drop -----------------------------------------------------------------------
$script:Window.Add_PreviewDragOver({ param($s, $e)
    if ($e.Data.GetDataPresent([System.Windows.DataFormats]::FileDrop)) {
        $e.Effects = [System.Windows.DragDropEffects]::Copy
        $e.Handled = $true
    }
})
$script:Window.Add_Drop({ param($s, $e)
    if (-not $e.Data.GetDataPresent([System.Windows.DataFormats]::FileDrop)) { return }
    $paths = @($e.Data.GetData([System.Windows.DataFormats]::FileDrop))
    if ($paths.Count -eq 0) { return }
    $first = $paths[0]
    if (Test-Path -LiteralPath $first -PathType Container) {
        Set-WorkingFolder $first | Out-Null
        return
    }
    # files: jump to their folder and check them
    $parent = Split-Path -Parent $first
    if ($parent -ne [string]$script:Settings.lastFolder) { Set-WorkingFolder $parent | Out-Null }
    foreach ($p in $paths) {
        $n = [System.IO.Path]::GetFileName($p)
        if ($script:FileByName.ContainsKey($n)) { $script:FileByName[$n].IsSelected = $true }
    }
    Update-FileView
})

# ---- log panel -----------------------------------------------------------------------
function Toggle-LogPanel {
    $collapsed = $script:UI.LogList.Visibility -eq 'Collapsed'
    $script:UI.LogList.Visibility = if ($collapsed) { 'Visible' } else { 'Collapsed' }
    $script:UI.LogToggleIcon.Text = if ($collapsed) { [string][char]0xE70D } else { [string][char]0xE76C }
    $script:Settings.logExpanded = $collapsed
}
$script:UI.LogToggleBtn.Add_Click({ Toggle-LogPanel })
$script:UI.LogClearBtn.Add_Click({ $script:UI.LogList.Items.Clear() })
$script:UI.LogCopyBtn.Add_Click({
    $text = ($script:UI.LogList.Items | ForEach-Object { $_.Text }) -join "`r`n"
    if ($text) { [System.Windows.Clipboard]::SetText($text) }
})
$script:UI.DryRunCheck.Add_Click({
    $script:UI.LogHintText.Text = if ($script:UI.DryRunCheck.IsChecked) { 'DRY RUN - commands are logged, nothing is executed' } else { '' }
})
$script:UI.CancelBtn.Add_Click({ Cancel-CurrentJob })

# ---- command palette --------------------------------------------------------------------
$script:PaletteActions = @(
    @{ Name = 'Go to Dashboard';                Hint = 'navigation'; Action = { Show-Page 'Dashboard' } }
    @{ Name = 'Go to MKV Tracks';               Hint = 'navigation'; Action = { Show-Page 'Mkv' } }
    @{ Name = 'Go to Video Edit';               Hint = 'navigation'; Action = { Show-Page 'Video' } }
    @{ Name = 'Go to Audio Edit';               Hint = 'navigation'; Action = { Show-Page 'Audio' } }
    @{ Name = 'Go to Analyze Files';            Hint = 'navigation'; Action = { Show-Page 'Analyze' } }
    @{ Name = 'Go to Rename Files';             Hint = 'navigation'; Action = { Show-Page 'Rename' } }
    @{ Name = 'Go to Settings';                 Hint = 'navigation'; Action = { Show-Page 'Settings' } }
    @{ Name = 'Convert video (H.265 / AV1)';    Hint = 'video';      Action = { Show-Page 'Video'; Select-VideoTab 'Convert' } }
    @{ Name = 'Resize video';                   Hint = 'video';      Action = { Show-Page 'Video'; Select-VideoTab 'Resize' } }
    @{ Name = 'Split video';                    Hint = 'video';      Action = { Show-Page 'Video'; Select-VideoTab 'Split' } }
    @{ Name = 'Combine video files';            Hint = 'video';      Action = { Show-Page 'Video'; Select-VideoTab 'Combine' } }
    @{ Name = 'Convert MP4 / AVI to MKV';       Hint = 'video';      Action = { Show-Page 'Video'; Select-VideoTab 'ToMkv' } }
    @{ Name = 'Remove closed captions';         Hint = 'video';      Action = { Show-Page 'Video'; Select-VideoTab 'Tools' } }
    @{ Name = 'Download M3U8 stream';           Hint = 'video';      Action = { Show-Page 'Video'; Select-VideoTab 'Tools' } }
    @{ Name = 'Remove audio / subtitle tracks'; Hint = 'mkv';        Action = { Show-Page 'Mkv' } }
    @{ Name = 'Add audio / subtitle tracks';    Hint = 'mkv';        Action = { Show-Page 'Mkv' } }
    @{ Name = 'Extract subtitle tracks (mkvextract)'; Hint = 'mkv';  Action = { Show-Page 'Mkv' } }
    @{ Name = 'Extract audio tracks (mkvextract)';    Hint = 'mkv';  Action = { Show-Page 'Mkv' } }
    @{ Name = 'Delay audio track';              Hint = 'mkv';        Action = { Show-Page 'Mkv' } }
    @{ Name = 'Edit MKV properties';            Hint = 'mkv';        Action = { Show-Page 'Mkv' } }
    @{ Name = 'Convert MP3 to M4A';             Hint = 'audio';      Action = { Show-Page 'Audio'; Select-AudioTab 'Convert' } }
    @{ Name = 'Re-encode audio';                Hint = 'audio';      Action = { Show-Page 'Audio'; Select-AudioTab 'Convert' } }
    @{ Name = 'Split audio / audiobooks';       Hint = 'audio';      Action = { Show-Page 'Audio'; Select-AudioTab 'Split' } }
    @{ Name = 'Extract audio from video';       Hint = 'audio';      Action = { Show-Page 'Audio'; Select-AudioTab 'Extract' } }
    @{ Name = 'Generate chapters from silence'; Hint = 'audio';      Action = { Show-Page 'Audio'; Select-AudioTab 'Chapters' } }
    @{ Name = 'Raise audio volume';             Hint = 'audio';      Action = { Show-Page 'Audio'; Select-AudioTab 'Tools' } }
    @{ Name = 'Toggle dark / light theme';      Hint = 'app';        Action = { $next = if ($script:Settings.theme -eq 'Dark') { 'Light' } else { 'Dark' }; Apply-Theme $next; Save-Settings } }
    @{ Name = 'Toggle dry run';                 Hint = 'app';        Action = { $script:UI.DryRunCheck.IsChecked = -not $script:UI.DryRunCheck.IsChecked } }
    @{ Name = 'Refresh file list';              Hint = 'app';        Action = { Refresh-FileList; Update-DashboardStats } }
    @{ Name = 'Browse for working folder';      Hint = 'app';        Action = { Invoke-BrowseFolder } }
)

function Open-Palette {
    $script:UI.PaletteOverlay.Visibility = 'Visible'
    $script:UI.PaletteBox.Text = ''
    Update-PaletteList
    $script:UI.PaletteBox.Focus() | Out-Null
}
function Close-Palette { $script:UI.PaletteOverlay.Visibility = 'Collapsed' }

function Update-PaletteList {
    $filter = $script:UI.PaletteBox.Text.Trim()
    $list = $script:UI.PaletteList
    $list.Items.Clear()
    foreach ($a in $script:PaletteActions) {
        if ($filter -and $a.Name.IndexOf($filter, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
        $item = [System.Windows.Controls.ListBoxItem]::new()
        $item.Style = $script:StyleDict['PaletteItemStyle']
        $g = [System.Windows.Controls.Grid]::new()
        $t1 = New-Text $a.Name 'Body'
        $t2 = New-Text $a.Hint 'Small'
        $t2.HorizontalAlignment = 'Right'
        [void]$g.Children.Add($t1); [void]$g.Children.Add($t2)
        $item.Content = $g
        $item.Tag = $a
        $item.Add_PreviewMouseLeftButtonUp({ param($s, $e) Close-Palette; & $s.Tag.Action })
        [void]$list.Items.Add($item)
    }
    if ($list.Items.Count -gt 0) { $list.SelectedIndex = 0 }
}

$script:UI.PaletteBtn.Add_Click({ Open-Palette })
$script:UI.PaletteBox.Add_TextChanged({ Update-PaletteList })
$script:UI.PaletteBox.Add_PreviewKeyDown({ param($s, $e)
    switch ($e.Key) {
        'Escape' { Close-Palette; $e.Handled = $true }
        'Return' {
            if ($script:UI.PaletteList.SelectedItem) {
                $a = $script:UI.PaletteList.SelectedItem.Tag
                Close-Palette
                & $a.Action
            }
            $e.Handled = $true
        }
        'Down' { if ($script:UI.PaletteList.SelectedIndex -lt $script:UI.PaletteList.Items.Count - 1) { $script:UI.PaletteList.SelectedIndex++ }; $e.Handled = $true }
        'Up'   { if ($script:UI.PaletteList.SelectedIndex -gt 0) { $script:UI.PaletteList.SelectedIndex-- }; $e.Handled = $true }
    }
})
$script:UI.PaletteOverlay.Add_MouseLeftButtonDown({ param($s, $e)
    if ($e.OriginalSource -eq $script:UI.PaletteOverlay) { Close-Palette }
})

# ---- keyboard shortcuts ----------------------------------------------------------------
$script:Window.Add_PreviewKeyDown({ param($s, $e)
    $ctrl = [System.Windows.Input.Keyboard]::Modifiers -band [System.Windows.Input.ModifierKeys]::Control
    if ($ctrl) {
        switch ($e.Key) {
            'K'  { Open-Palette; $e.Handled = $true }
            'O'  { Invoke-BrowseFolder; $e.Handled = $true }
            'L'  { Toggle-LogPanel; $e.Handled = $true }
            'D1' { Show-Page 'Dashboard'; $e.Handled = $true }
            'D2' { Show-Page 'Mkv';       $e.Handled = $true }
            'D3' { Show-Page 'Video';     $e.Handled = $true }
            'D4' { Show-Page 'Audio';     $e.Handled = $true }
            'D5' { Show-Page 'Analyze';   $e.Handled = $true }
            'D6' { Show-Page 'Rename';    $e.Handled = $true }
            'D7' { Show-Page 'Settings';  $e.Handled = $true }
        }
    } elseif ($e.Key -eq 'F5') {
        Refresh-FileList; Update-DashboardStats
        $e.Handled = $true
    } elseif ($e.Key -eq 'Escape' -and $script:UI.PaletteOverlay.Visibility -eq 'Visible') {
        Close-Palette
        $e.Handled = $true
    }
})

# ---- shutdown --------------------------------------------------------------------------
$script:Window.Add_Closing({ param($s, $e)
    if ($script:CurrentJob) {
        if (-not (Confirm-Action 'Job running' "A job is still running. Cancel it and exit?")) {
            $e.Cancel = $true
            return
        }
        Cancel-CurrentJob
    }
    $script:Settings.winWidth = [int]$script:Window.Width
    $script:Settings.winHeight = [int]$script:Window.Height
    $script:Settings.winMaximized = $script:Window.WindowState -eq 'Maximized'
    Save-Settings
    if ($script:NotifyIcon) { $script:NotifyIcon.Dispose() }
})

# ---- startup ---------------------------------------------------------------------------
$script:Window.Width = [double]$script:Settings.winWidth
$script:Window.Height = [double]$script:Settings.winHeight
if ($script:Settings.winMaximized) { $script:Window.WindowState = 'Maximized' }
if (-not $script:Settings.logExpanded) {
    $script:UI.LogList.Visibility = 'Collapsed'
    $script:UI.LogToggleIcon.Text = [string][char]0xE76C
}

Apply-Theme ([string]$script:Settings.theme)
Update-DepsBanner
Update-PresetCombo
Initialize-JobPump
Show-Page 'Dashboard'

Write-UiLog 'Head' "BatchAV Studio v$script:AppVersion ready - ports the MKVmerge and FFmpeg Scripting Tool v3.5.0."
Write-UiLog 'Info' 'Tip: press Ctrl+K to search every action. Enable "Dry run" to preview commands without touching files.'
Update-LogView

$startFolder = if ($env:BATCHAV_FOLDER) { $env:BATCHAV_FOLDER }
               elseif ($script:Settings.startupMode -eq 'fixed' -and $script:Settings.defaultFolder) { [string]$script:Settings.defaultFolder }
               elseif ($script:Settings.rememberFolder -and $script:Settings.lastFolder) { [string]$script:Settings.lastFolder }
               else { $null }
if ($startFolder -and (Test-Path -LiteralPath $startFolder -PathType Container)) {
    Set-WorkingFolder $startFolder -Quiet | Out-Null
}

# ---- first-run helper: auto-detect ran at load; if tools are still missing, offer to
# ---- install them or locate them in a custom location (skipped during automated tests)
if (-not $env:BATCHAV_SHOT -and -not $env:BATCHAV_TEST) {
    $script:Window.Add_ContentRendered({
        if ($script:Settings.askMissingTools -and (Get-MissingTools).Count -gt 0) {
            Show-MissingToolsPrompt
        }
    })
}

# ---- automation hook (dot-sources a script into app scope; used by self-tests) ----------
if ($env:BATCHAV_TEST -and (Test-Path -LiteralPath $env:BATCHAV_TEST)) {
    . $env:BATCHAV_TEST
}

# ---- automated screenshot hook (used by tests: set BATCHAV_SHOT to an output dir) -------
if ($env:BATCHAV_SHOT) {
    $script:Window.Add_ContentRendered({
        try {
            $outDir = $env:BATCHAV_SHOT
            New-Item -ItemType Directory -Path $outDir -Force | Out-Null
            $shots = @(
                @('Dashboard', $null), @('Mkv', $null), @('Video', $null), @('Audio', $null),
                @('Audio-Chapters', { Show-Page 'Audio'; Select-AudioTab 'Chapters' }),
                @('Video-Split', { Show-Page 'Video'; Select-VideoTab 'Split' }),
                @('Analyze', $null), @('Rename', $null), @('Settings', $null),
                @('Dashboard-Light', { Apply-Theme 'Light'; Show-Page 'Dashboard' })
            )
            foreach ($shot in $shots) {
                $name = $shot[0]
                if ($shot[1]) { & $shot[1] } else { Show-Page $name }
                $script:Window.UpdateLayout()
                $script:Window.Dispatcher.Invoke({}, [System.Windows.Threading.DispatcherPriority]::ApplicationIdle)
                $w = [int]$script:UI.RootBorder.ActualWidth
                $h = [int]$script:UI.RootBorder.ActualHeight
                $rtb = [System.Windows.Media.Imaging.RenderTargetBitmap]::new($w, $h, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
                $rtb.Render($script:UI.RootBorder)
                $enc = [System.Windows.Media.Imaging.PngBitmapEncoder]::new()
                $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtb))
                $fs = [System.IO.FileStream]::new((Join-Path $outDir "page-$name.png"), 'Create')
                $enc.Save($fs)
                $fs.Close()
            }
            Apply-Theme 'Dark'
        } catch {
            Set-Content -Path (Join-Path $env:BATCHAV_SHOT 'error.txt') -Value ($_ | Out-String)
        }
        $script:Window.Close()
    })
}

[void]$script:Window.ShowDialog()
