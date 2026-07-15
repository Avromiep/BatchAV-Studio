# BatchAV Studio - Dashboard page

$script:DashboardXaml = @'
<ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
  <StackPanel Margin="28,22,28,28" MaxWidth="1150" HorizontalAlignment="Left">
    <TextBlock Text="Dashboard" Style="{DynamicResource H1}"/>
    <TextBlock x:Name="DashFolderText" Style="{DynamicResource Dim}" Margin="0,6,0,0"
               Text="Set a working folder to get started - everything in BatchAV Studio operates on that folder."/>

    <!-- stats -->
    <WrapPanel Margin="0,20,0,0">
      <Border Style="{DynamicResource Card}" Width="170" Margin="0,0,14,14" Padding="16,13">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE81E;" Style="{DynamicResource Icon}" Foreground="{DynamicResource AccentBrush}" FontSize="14"/>
            <TextBlock Text="MKV files" Style="{DynamicResource Dim}" Margin="8,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock x:Name="DashStatMkv" Text="0" Style="{DynamicResource H1}" FontSize="30" Margin="0,6,0,0"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="170" Margin="0,0,14,14" Padding="16,13">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE714;" Style="{DynamicResource Icon}" Foreground="{DynamicResource InfoBrush}" FontSize="14"/>
            <TextBlock Text="Other video" Style="{DynamicResource Dim}" Margin="8,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock x:Name="DashStatVideo" Text="0" Style="{DynamicResource H1}" FontSize="30" Margin="0,6,0,0"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="170" Margin="0,0,14,14" Padding="16,13">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE8D6;" Style="{DynamicResource Icon}" Foreground="{DynamicResource SuccessBrush}" FontSize="14"/>
            <TextBlock Text="Audio" Style="{DynamicResource Dim}" Margin="8,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock x:Name="DashStatAudio" Text="0" Style="{DynamicResource H1}" FontSize="30" Margin="0,6,0,0"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="170" Margin="0,0,14,14" Padding="16,13">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE8BE;" Style="{DynamicResource Icon}" Foreground="{DynamicResource WarnBrush}" FontSize="14"/>
            <TextBlock Text="Subtitles" Style="{DynamicResource Dim}" Margin="8,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock x:Name="DashStatSubs" Text="0" Style="{DynamicResource H1}" FontSize="30" Margin="0,6,0,0"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="190" Margin="0,0,14,14" Padding="16,13">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xEDA2;" Style="{DynamicResource Icon}" Foreground="{DynamicResource Res4KBrush}" FontSize="14"/>
            <TextBlock Text="Total size" Style="{DynamicResource Dim}" Margin="8,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock x:Name="DashStatSize" Text="0 MB" Style="{DynamicResource H1}" FontSize="30" Margin="0,6,0,0"/>
        </StackPanel>
      </Border>
    </WrapPanel>

    <!-- quick actions -->
    <TextBlock Text="Quick actions" Style="{DynamicResource H2}" Margin="0,16,0,12"/>
    <WrapPanel>
      <Button x:Name="DashQaConvert" Style="{DynamicResource BtnSecondary}" Width="252" Margin="0,0,14,14"
              HorizontalContentAlignment="Left" Padding="16,13">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE9A1;" Style="{DynamicResource Icon}" Foreground="{DynamicResource AccentBrush}"/>
            <TextBlock Text="Convert video" Style="{DynamicResource H3}" Margin="9,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock Text="Re-encode MKVs to H.265 or AV1 with presets or full custom control."
                     Style="{DynamicResource Dim}" Margin="0,7,0,0" TextWrapping="Wrap"/>
        </StackPanel>
      </Button>
      <Button x:Name="DashQaStrip" Style="{DynamicResource BtnSecondary}" Width="252" Margin="0,0,14,14"
              HorizontalContentAlignment="Left" Padding="16,13">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE74D;" Style="{DynamicResource Icon}" Foreground="{DynamicResource ErrorBrush}"/>
            <TextBlock Text="Remove tracks" Style="{DynamicResource H3}" Margin="9,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock Text="Strip audio and subtitle tracks out of MKV files in one pass."
                     Style="{DynamicResource Dim}" Margin="0,7,0,0" TextWrapping="Wrap"/>
        </StackPanel>
      </Button>
      <Button x:Name="DashQaChapters" Style="{DynamicResource BtnSecondary}" Width="252" Margin="0,0,14,14"
              HorizontalContentAlignment="Left" Padding="16,13">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE7C3;" Style="{DynamicResource Icon}" Foreground="{DynamicResource SuccessBrush}"/>
            <TextBlock Text="Chapters from silence" Style="{DynamicResource H3}" Margin="9,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock Text="Scan an audiobook for silent gaps and generate a chapter file automatically."
                     Style="{DynamicResource Dim}" Margin="0,7,0,0" TextWrapping="Wrap"/>
        </StackPanel>
      </Button>
      <Button x:Name="DashQaAnalyze" Style="{DynamicResource BtnSecondary}" Width="252" Margin="0,0,14,14"
              HorizontalContentAlignment="Left" Padding="16,13">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE9D9;" Style="{DynamicResource Icon}" Foreground="{DynamicResource InfoBrush}"/>
            <TextBlock Text="Analyze files" Style="{DynamicResource H3}" Margin="9,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <TextBlock Text="Resolutions, codecs, durations, stream layouts, sizes and duplicates."
                     Style="{DynamicResource Dim}" Margin="0,7,0,0" TextWrapping="Wrap"/>
        </StackPanel>
      </Button>
    </WrapPanel>

    <!-- recent folders -->
    <TextBlock Text="Recent folders" Style="{DynamicResource H2}" Margin="0,16,0,12"/>
    <StackPanel x:Name="DashRecentList"/>
    <TextBlock x:Name="DashRecentEmpty" Text="Folders you work in will show up here."
               Style="{DynamicResource Dim}"/>
  </StackPanel>
</ScrollViewer>
'@

function Initialize-DashboardPage {
    $page = Add-Page 'Dashboard' $script:DashboardXaml
    Bind-Els $page @('DashFolderText','DashStatMkv','DashStatVideo','DashStatAudio','DashStatSubs',
                     'DashStatSize','DashQaConvert','DashQaStrip','DashQaChapters','DashQaAnalyze',
                     'DashRecentList','DashRecentEmpty')

    $script:UI.DashQaConvert.Add_Click({  Show-Page 'Video';  Select-VideoTab 'Convert' })
    $script:UI.DashQaStrip.Add_Click({    Show-Page 'Mkv' })
    $script:UI.DashQaChapters.Add_Click({ Show-Page 'Audio';  Select-AudioTab 'Chapters' })
    $script:UI.DashQaAnalyze.Add_Click({  Show-Page 'Analyze' })
}

function Update-DashboardStats {
    if (-not $script:UI.DashStatMkv) { return }
    $mkv   = @($script:AllFiles | Where-Object { $_.Ext -eq '.mkv' }).Count
    $video = @($script:AllFiles | Where-Object { $_.Kind -eq 'Video' -and $_.Ext -ne '.mkv' }).Count
    $audio = @($script:AllFiles | Where-Object { $_.Kind -eq 'Audio' }).Count
    $subs  = @($script:AllFiles | Where-Object { $_.Kind -eq 'Subtitle' }).Count
    $sizeMb = ($script:AllFiles | Measure-Object -Property SizeMB -Sum).Sum
    $script:UI.DashStatMkv.Text   = "$mkv"
    $script:UI.DashStatVideo.Text = "$video"
    $script:UI.DashStatAudio.Text = "$audio"
    $script:UI.DashStatSubs.Text  = "$subs"
    $script:UI.DashStatSize.Text  = if ($sizeMb -ge 1024) { "{0:N1} GB" -f ($sizeMb / 1024) } else { "{0:N0} MB" -f [double]$sizeMb }
    $script:UI.DashFolderText.Text =
        if ($script:Settings.lastFolder) { "Working folder: $($script:Settings.lastFolder)" }
        else { 'Set a working folder to get started - everything in BatchAV Studio operates on that folder.' }
    Update-RecentFolderList
}

function Update-RecentFolderList {
    $list = $script:UI.DashRecentList
    if (-not $list) { return }
    $list.Children.Clear()
    $recents = @($script:Settings.recentFolders)
    $script:UI.DashRecentEmpty.Visibility = if ($recents.Count -eq 0) { 'Visible' } else { 'Collapsed' }
    foreach ($r in $recents) {
        $btn = [System.Windows.Controls.Button]::new()
        $btn.Style = $script:StyleDict['BtnGhost']
        $btn.HorizontalAlignment = 'Left'
        $btn.HorizontalContentAlignment = 'Left'
        $sp = [System.Windows.Controls.StackPanel]::new()
        $sp.Orientation = 'Horizontal'
        $ic = [System.Windows.Controls.TextBlock]::new()
        $ic.Text = [char]0xE8B7
        $ic.FontFamily = $script:StyleDict['IconFont']
        $ic.FontSize = 12
        $ic.VerticalAlignment = 'Center'
        $tx = [System.Windows.Controls.TextBlock]::new()
        $tx.Text = $r
        $tx.Margin = '8,0,0,0'
        [void]$sp.Children.Add($ic)
        [void]$sp.Children.Add($tx)
        $btn.Content = $sp
        $btn.Tag = $r
        $btn.Add_Click({ param($s, $e) Set-WorkingFolder ([string]$s.Tag) | Out-Null })
        [void]$list.Children.Add($btn)
    }
}
