# BatchAV Studio - Analyze Files page

$script:AnalyzeXaml = @'
<Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
      xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
      Margin="28,22,28,20">
  <Grid.RowDefinitions>
    <RowDefinition Height="Auto"/>
    <RowDefinition Height="Auto"/>
    <RowDefinition Height="*"/>
    <RowDefinition Height="Auto"/>
  </Grid.RowDefinitions>

  <StackPanel Grid.Row="0">
    <TextBlock Text="Analyze Files" Style="{DynamicResource H1}"/>
    <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,0"
               Text="Read-only ffprobe reports over the working folder (subfolders included). Nothing is modified."/>
  </StackPanel>

  <StackPanel Grid.Row="1" Margin="0,16,0,10">
    <WrapPanel>
      <Button x:Name="AnaCountBtn"  Style="{DynamicResource BtnSecondary}" Content="Count files" Margin="0,0,8,8" ToolTip="Video files per subfolder"/>
      <Button x:Name="AnaResBtn"    Style="{DynamicResource BtnSecondary}" Content="Resolution + codec" Margin="0,0,8,8"/>
      <Button x:Name="AnaDurBtn"    Style="{DynamicResource BtnSecondary}" Content="Durations" Margin="0,0,8,8"/>
      <Button x:Name="AnaAudioBtn"  Style="{DynamicResource BtnSecondary}" Content="Audio track info" Margin="0,0,8,8"/>
      <Button x:Name="AnaStreamBtn" Style="{DynamicResource BtnSecondary}" Content="Full stream summary" Margin="0,0,8,8"/>
      <Button x:Name="AnaSizeBtn"   Style="{DynamicResource BtnSecondary}" Content="File sizes" Margin="0,0,8,8"/>
      <Button x:Name="AnaDupBtn"    Style="{DynamicResource BtnSecondary}" Content="Duplicate durations" Margin="0,0,8,8"/>
      <StackPanel Orientation="Horizontal" Margin="8,0,0,8">
        <TextBlock Text="Extension filter" Style="{DynamicResource Dim}" VerticalAlignment="Center"/>
        <TextBox x:Name="AnaExtFilter" Width="90" Margin="8,0,0,0" MinHeight="30"
                 ToolTip="Optional - limit reports to one extension, e.g. mkv. Leave empty for all media."/>
      </StackPanel>
    </WrapPanel>
  </StackPanel>

  <Border Grid.Row="2" Style="{DynamicResource CardFlat}" Padding="6">
    <Grid>
      <DataGrid x:Name="AnaGrid" IsReadOnly="True"/>
      <TextBlock x:Name="AnaEmptyText" Style="{DynamicResource Dim}" HorizontalAlignment="Center" VerticalAlignment="Center"
                 Text="Pick a report above to scan the working folder."/>
    </Grid>
  </Border>

  <Grid Grid.Row="3" Margin="0,10,0,0">
    <TextBlock x:Name="AnaSummary" Style="{DynamicResource Body}" VerticalAlignment="Center"/>
    <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
      <Button x:Name="AnaCsvBtn"  Style="{DynamicResource BtnGhost}" Content="Export CSV"  IsEnabled="False"/>
      <Button x:Name="AnaJsonBtn" Style="{DynamicResource BtnGhost}" Content="Export JSON" IsEnabled="False"/>
    </StackPanel>
  </Grid>
</Grid>
'@

function Initialize-AnalyzePage {
    $page = Add-Page 'Analyze' $script:AnalyzeXaml
    Bind-Els $page @('AnaCountBtn','AnaResBtn','AnaDurBtn','AnaAudioBtn','AnaStreamBtn','AnaSizeBtn','AnaDupBtn',
                     'AnaExtFilter','AnaGrid','AnaEmptyText','AnaSummary','AnaCsvBtn','AnaJsonBtn')

    $script:AnalyzeRows = @()

    $script:UI.AnaCountBtn.Add_Click({ Start-AnalyzeCount })
    $script:UI.AnaResBtn.Add_Click({    Start-AnalyzeProbe 'Resolution + codec' $script:Ops.AnalyzeVideoInfo $script:VideoExts 'Res' })
    $script:UI.AnaDurBtn.Add_Click({    Start-AnalyzeProbe 'Durations' $script:Ops.AnalyzeDuration ($script:VideoExts + $script:AudioExts) 'Dur' })
    $script:UI.AnaAudioBtn.Add_Click({  Start-AnalyzeProbe 'Audio track info' $script:Ops.AnalyzeAudioInfo ($script:AudioExts + @('.mkv', '.mp4')) 'Audio' })
    $script:UI.AnaStreamBtn.Add_Click({ Start-AnalyzeProbe 'Full stream summary' $script:Ops.AnalyzeStreams $script:VideoExts 'Streams' })
    $script:UI.AnaSizeBtn.Add_Click({   Show-SizeReport })
    $script:UI.AnaDupBtn.Add_Click({    Start-AnalyzeProbe 'Duplicate durations' $script:Ops.AnalyzeDuration ($script:VideoExts + $script:AudioExts) 'Dup' })

    $script:UI.AnaCsvBtn.Add_Click({ Export-AnalyzeReport 'csv' })
    $script:UI.AnaJsonBtn.Add_Click({ Export-AnalyzeReport 'json' })
}

function Get-AnalyzeFiles {
    # recursive scan honoring the optional extension filter
    param([string[]]$DefaultExts)
    $folder = [string]$script:Settings.lastFolder
    if (-not $folder -or -not (Test-Path -LiteralPath $folder)) { return @() }
    $filter = $script:UI.AnaExtFilter.Text.Trim().TrimStart('.').ToLower()
    $exts = if ($filter) { @(".$filter") } else { $DefaultExts }
    @(Get-ChildItem -LiteralPath $folder -File -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $exts -contains $_.Extension.ToLower() -and $_.FullName -notmatch '\\(completed|split|split_completed|temp)\\' } |
        ForEach-Object { @{ Name = $_.Name; FullName = $_.FullName; BaseName = $_.BaseName; Ext = $_.Extension.ToLower() } })
}

function Start-AnalyzeProbe {
    param([string]$Title, [string]$OpBody, [string[]]$Exts, [string]$Report)
    $files = Get-AnalyzeFiles $Exts
    if (@($files).Count -eq 0) { Show-Note 'No matching files found (subfolders included).'; return }
    $script:UI.AnaSummary.Text = "Scanning $(@($files).Count) file(s)..."
    Start-BatchJob -Title "Analyze: $Title" -Items $files -OpBody $OpBody -Params @{} `
        -Throttle ([int]$script:Settings.throttleProbe) -Tag "Analyze$Report" `
        -OnComplete { param($Results, $Stats) Show-AnalyzeReport $Results }.GetNewClosure()
    $script:AnalyzeReportKind = $Report
}

function Start-AnalyzeCount {
    $script:AnalyzeReportKind = 'Count'
    $script:UI.AnaSummary.Text = 'Counting...'
    Start-BatchJob -Title 'Analyze: count files' -Items @(New-TaskItem 'Count files') `
        -OpBody $script:Ops.AnalyzeCount -Params @{} -Throttle 1 -Tag 'AnalyzeCount' `
        -OnComplete { param($Results, $Stats) Show-AnalyzeReport $Results }
}

function Show-SizeReport {
    $script:AnalyzeReportKind = 'Size'
    $files = Get-AnalyzeFiles ($script:VideoExts + $script:AudioExts)
    if (@($files).Count -eq 0) { Show-Note 'No matching files found.'; return }
    $rows = @($files | ForEach-Object {
        $fi = Get-Item -LiteralPath $_.FullName
        [pscustomobject]@{ FileName = $_.Name; 'SizeMB' = [math]::Round($fi.Length / 1MB, 2); Bytes = $fi.Length }
    } | Sort-Object FileName)
    $totalBytes = ($rows | Measure-Object -Property Bytes -Sum).Sum
    Set-AnalyzeGrid $rows @(
        @{ Header = 'FILE'; Bind = 'FileName'; Width = '*' }
        @{ Header = 'SIZE (MB)'; Bind = 'SizeMB'; Width = '120' }
    )
    $script:UI.AnaSummary.Text = 'Total: {0:N1} MB ({1:N3} GB) across {2} files.' -f ($totalBytes / 1MB), ($totalBytes / 1GB), $rows.Count
}

function Show-AnalyzeReport {
    param($Results)
    $rows = @($Results | Where-Object { $_.Kind -eq 'Row' } | ForEach-Object { $_.Data })
    switch ($script:AnalyzeReportKind) {
        'Count' {
            $rows = @($rows | Sort-Object Folder)
            $total = ($Results | Where-Object { $_.Kind -eq 'Total' } | Select-Object -Last 1).Data
            Set-AnalyzeGrid $rows @(
                @{ Header = 'FOLDER'; Bind = 'Folder'; Width = '*' }
                @{ Header = 'VIDEO FILES'; Bind = 'Count'; Width = '130' }
            )
            $script:UI.AnaSummary.Text = "Total: $total video file(s)."
        }
        'Res' {
            $rows = @($rows | ForEach-Object { $_ | Add-Member -NotePropertyName Band -NotePropertyValue (Get-ResBand $_.Height) -PassThru } | Sort-Object FileName)
            Set-AnalyzeGrid $rows @(
                @{ Header = 'FILE'; Bind = 'FileName'; Width = '*' }
                @{ Header = 'RESOLUTION'; Bind = 'Resolution'; Width = '130'; BandColor = $true }
                @{ Header = 'CODEC'; Bind = 'Codec'; Width = '110' }
            )
            $script:UI.AnaSummary.Text = "$($rows.Count) video file(s).   Colors:  4K+ / 1080p / 720p / SD"
        }
        'Dur' {
            $rows = @($rows | Sort-Object FileName)
            Set-AnalyzeGrid $rows @(
                @{ Header = 'FILE'; Bind = 'FileName'; Width = '*' }
                @{ Header = 'DURATION'; Bind = 'Duration'; Width = '130' }
            )
            $totalSec = ($rows | Where-Object { $_.Seconds -gt 0 } | Measure-Object -Property Seconds -Sum).Sum
            $ts = [TimeSpan]::FromSeconds([double]$totalSec)
            $script:UI.AnaSummary.Text = 'Total duration of {0} files: {1:D2}:{2:D2}:{3:D2}' -f $rows.Count, [int]$ts.TotalHours, $ts.Minutes, $ts.Seconds
        }
        'Audio' {
            $rows = @($rows | Sort-Object FileName)
            Set-AnalyzeGrid $rows @(
                @{ Header = 'FILE'; Bind = 'FileName'; Width = '*' }
                @{ Header = 'CODEC'; Bind = 'Codec'; Width = '90' }
                @{ Header = 'BITRATE'; Bind = 'Bitrate'; Width = '90' }
                @{ Header = 'CHANNELS'; Bind = 'Channels'; Width = '90' }
                @{ Header = 'LAYOUT'; Bind = 'Layout'; Width = '110' }
                @{ Header = 'SAMPLE RATE'; Bind = 'SampleRate'; Width = '110' }
            )
            $script:UI.AnaSummary.Text = "$($rows.Count) file(s)."
        }
        'Streams' {
            $rows = @($rows | ForEach-Object { $_ | Add-Member -NotePropertyName Band -NotePropertyValue (Get-ResBand $_.Height) -PassThru } | Sort-Object FileName)
            Set-AnalyzeGrid $rows @(
                @{ Header = 'FILE'; Bind = 'FileName'; Width = '*' }
                @{ Header = 'VIDEO'; Bind = 'Video'; Width = '160'; BandColor = $true }
                @{ Header = 'AUDIO'; Bind = 'Audio'; Width = '220' }
                @{ Header = 'SUBS'; Bind = 'Subtitles'; Width = '60' }
                @{ Header = 'EXT'; Bind = 'Extension'; Width = '110'; MismatchColor = $true }
            )
            $bad = @($rows | Where-Object { $_.Mismatch }).Count
            $script:UI.AnaSummary.Text = "$($rows.Count) file(s)." + $(if ($bad -gt 0) { "  $bad container/extension mismatch(es) marked WRONG." } else { '' })
        }
        'Dup' {
            $dupes = $rows | Where-Object { $_.Seconds -ge 0 } | Group-Object Seconds | Where-Object { $_.Count -gt 1 } | Sort-Object Name
            $flat = [System.Collections.Generic.List[object]]::new()
            foreach ($g in $dupes) {
                foreach ($f in ($g.Group | Sort-Object FileName)) {
                    $flat.Add([pscustomobject]@{ Duration = $f.Duration; FileName = $f.FileName; SharedBy = $g.Count })
                }
            }
            Set-AnalyzeGrid $flat @(
                @{ Header = 'DURATION'; Bind = 'Duration'; Width = '120' }
                @{ Header = 'FILE'; Bind = 'FileName'; Width = '*' }
                @{ Header = 'SHARED BY'; Bind = 'SharedBy'; Width = '100' }
            )
            $script:UI.AnaSummary.Text = if (@($dupes).Count -eq 0) { 'No duplicate durations found.' }
                else { "Found $(@($dupes).Count) duration(s) shared by multiple files." }
        }
    }
}

function Get-ResBand([int]$Height) {
    if ($Height -ge 2160) { return 'UHD' }
    if ($Height -ge 1080) { return 'FHD' }
    if ($Height -ge 720)  { return 'HD' }
    return 'SD'
}

function Set-AnalyzeGrid {
    param($Rows, $Columns)
    $grid = $script:UI.AnaGrid
    $grid.Columns.Clear()
    foreach ($c in $Columns) {
        $col = [System.Windows.Controls.DataGridTextColumn]::new()
        $col.Header = $c.Header
        $col.Binding = [System.Windows.Data.Binding]::new($c.Bind)
        $col.Width = if ($c.Width -eq '*') { [System.Windows.Controls.DataGridLength]::new(1, 'Star') } else { [double]$c.Width }
        if ($c.BandColor) { $col.ElementStyle = New-BandTextStyle }
        if ($c.MismatchColor) { $col.ElementStyle = New-MismatchTextStyle }
        [void]$grid.Columns.Add($col)
    }
    $grid.ItemsSource = $Rows
    $script:AnalyzeRows = @($Rows)
    $script:UI.AnaEmptyText.Visibility = if (@($Rows).Count -eq 0) { 'Visible' } else { 'Collapsed' }
    $script:UI.AnaCsvBtn.IsEnabled = (@($Rows).Count -gt 0)
    $script:UI.AnaJsonBtn.IsEnabled = (@($Rows).Count -gt 0)
}

function New-BandTextStyle {
    $style = [System.Windows.Style]::new([System.Windows.Controls.TextBlock])
    foreach ($pair in @(@('UHD', 'Res4KBrush'), @('FHD', 'ResFHDBrush'), @('HD', 'ResHDBrush'), @('SD', 'ResSDBrush'))) {
        $dt = [System.Windows.DataTrigger]::new()
        $dt.Binding = [System.Windows.Data.Binding]::new('Band')
        $dt.Value = $pair[0]
        [void]$dt.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.TextBlock]::ForegroundProperty, $script:StyleDict[$pair[1]]))
        [void]$style.Triggers.Add($dt)
    }
    $style
}

function New-MismatchTextStyle {
    $style = [System.Windows.Style]::new([System.Windows.Controls.TextBlock])
    $dt = [System.Windows.DataTrigger]::new()
    $dt.Binding = [System.Windows.Data.Binding]::new('Mismatch')
    $dt.Value = $true
    [void]$dt.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.TextBlock]::ForegroundProperty, $script:StyleDict['ErrorBrush']))
    [void]$dt.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.TextBlock]::FontWeightProperty, [System.Windows.FontWeights]::SemiBold))
    [void]$style.Triggers.Add($dt)
    $style
}

function Export-AnalyzeReport([string]$Format) {
    if (@($script:AnalyzeRows).Count -eq 0) { return }
    $dlg = [Microsoft.Win32.SaveFileDialog]::new()
    $dlg.FileName = "batchav-report.$Format"
    $dlg.Filter = if ($Format -eq 'csv') { 'CSV files|*.csv' } else { 'JSON files|*.json' }
    $dlg.InitialDirectory = [string]$script:Settings.lastFolder
    if ($dlg.ShowDialog()) {
        $clean = $script:AnalyzeRows | Select-Object -Property * -ExcludeProperty Band, Mismatch, Bytes, Height, Seconds
        if ($Format -eq 'csv') { $clean | Export-Csv -Path $dlg.FileName -NoTypeInformation -Encoding UTF8 }
        else { $clean | ConvertTo-Json -Depth 4 | Set-Content -Path $dlg.FileName -Encoding UTF8 }
        Write-UiLog 'Success' "Report exported to $($dlg.FileName)"
        Update-LogView
    }
}
