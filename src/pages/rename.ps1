# BatchAV Studio - Rename Files page (tvmv)

$script:RenameXaml = @'
<ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
  <StackPanel Margin="28,22,28,28" MaxWidth="820" HorizontalAlignment="Left">
    <TextBlock Text="Rename Files" Style="{DynamicResource H1}"/>
    <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,0"
               Text="TV episode renaming powered by tvmv. Each video (plus any matching subtitle files) is copied to a temp folder, renamed by tvmv (mv -f -x), season/episode casing is normalized to S01E02, and the result lands in 'completed'. Originals stay untouched."/>

    <Border Style="{DynamicResource Card}" Margin="0,20,0,0">
      <StackPanel>
        <StackPanel Orientation="Horizontal">
          <TextBlock Text="&#xE8AC;" Style="{DynamicResource Icon}" Foreground="{DynamicResource AccentBrush}"/>
          <TextBlock Text="Rename TV episodes" Style="{DynamicResource H2}" Margin="10,0,0,0"/>
        </StackPanel>
        <TextBlock x:Name="RenStatusText" Style="{DynamicResource Body}" Margin="0,12,0,0"/>
        <TextBlock x:Name="RenTvmvText" Style="{DynamicResource Small}" Margin="0,6,0,0"/>
        <ItemsControl x:Name="RenFileList" Margin="0,12,0,0" MaxHeight="320"/>
        <Border Style="{DynamicResource Divider}"/>
        <StackPanel Orientation="Horizontal">
          <Button x:Name="RenStartBtn" Style="{DynamicResource BtnPrimary}" Content="Rename all video files"/>
          <TextBlock Style="{DynamicResource Small}" Margin="14,0,0,0" VerticalAlignment="Center"
                     Text="Tip: turn on 'Dry run' in the activity log bar to preview without renaming."/>
        </StackPanel>
      </StackPanel>
    </Border>
  </StackPanel>
</ScrollViewer>
'@

function Initialize-RenamePage {
    $page = Add-Page 'Rename' $script:RenameXaml
    Bind-Els $page @('RenStatusText','RenTvmvText','RenFileList','RenStartBtn')

    $script:FileUiHooks.Add({ Update-RenamePage })

    $script:UI.RenStartBtn.Add_Click({
        $videos = Get-FilesByExt $script:VideoExts
        if (@($videos).Count -eq 0) { Show-Note 'No video files in this folder.'; return }
        if (-not (Test-Path -LiteralPath ([string]$script:Settings.tvmv))) {
            Show-Note "tvmv was not found. Set its path in Settings first."
            return
        }
        Start-BatchJob -Title 'Rename TV episodes (tvmv)' -Items @(New-TaskItem 'TV rename') `
            -OpBody $script:Ops.RenameTv -Params @{} -Throttle 1
    })
}

function Update-RenamePage {
    if (-not $script:UI.RenStatusText) { return }
    $videos = Get-FilesByExt $script:VideoExts
    $script:UI.RenStatusText.Text = "$(@($videos).Count) video file(s) in the working folder will be processed."
    $tvmvOk = Test-Path -LiteralPath ([string]$script:Settings.tvmv)
    $script:UI.RenTvmvText.Text = if ($tvmvOk) { "tvmv: $($script:Settings.tvmv)" } else { "tvmv NOT FOUND - set the path in Settings (download: github.com/keithfancher/tvmv)" }
    $list = $script:UI.RenFileList
    $list.Items.Clear()
    foreach ($v in ($videos | Select-Object -First 40)) {
        [void]$list.Items.Add((New-Text $v.Name 'Dim'))
    }
    if (@($videos).Count -gt 40) {
        [void]$list.Items.Add((New-Text "... and $(@($videos).Count - 40) more" 'Small'))
    }
}
