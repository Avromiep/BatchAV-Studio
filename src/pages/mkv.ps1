# BatchAV Studio - MKV Tracks page

$script:MkvXaml = @'
<ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
  <StackPanel Margin="28,22,28,28" MaxWidth="1150" HorizontalAlignment="Left">
    <TextBlock Text="MKV Tracks" Style="{DynamicResource H1}"/>
    <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,0"
               Text="Remux MKV files with mkvmerge - remove or add tracks, fix audio sync, batch-edit properties. Output goes to the 'completed' subfolder; originals are never touched (except property edits)."/>

    <WrapPanel Margin="0,20,0,0">

      <!-- Remove tracks -->
      <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE74D;" Style="{DynamicResource Icon}" Foreground="{DynamicResource ErrorBrush}"/>
            <TextBlock Text="Remove tracks" Style="{DynamicResource H2}" Margin="10,0,0,0"/>
          </StackPanel>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,14"
                     Text="Strip whole track classes out of every targeted MKV. The video stream always stays."/>
          <Button x:Name="MkvRemoveAudioBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Margin="0,0,0,8" Padding="12,9">
            <StackPanel>
              <TextBlock Text="Remove audio tracks" Style="{DynamicResource H3}"/>
              <TextBlock Text="mkvmerge --no-audio" Style="{DynamicResource Small}" Margin="0,2,0,0"/>
            </StackPanel>
          </Button>
          <Button x:Name="MkvRemoveSubsBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Margin="0,0,0,8" Padding="12,9">
            <StackPanel>
              <TextBlock Text="Remove subtitle tracks" Style="{DynamicResource H3}"/>
              <TextBlock Text="mkvmerge --no-subtitles" Style="{DynamicResource Small}" Margin="0,2,0,0"/>
            </StackPanel>
          </Button>
          <Button x:Name="MkvRemoveBothBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Padding="12,9">
            <StackPanel>
              <TextBlock Text="Remove audio + subtitles" Style="{DynamicResource H3}"/>
              <TextBlock Text="mkvmerge --no-audio --no-subtitles" Style="{DynamicResource Small}" Margin="0,2,0,0"/>
            </StackPanel>
          </Button>
        </StackPanel>
      </Border>

      <!-- Add tracks -->
      <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE710;" Style="{DynamicResource Icon}" Foreground="{DynamicResource SuccessBrush}"/>
            <TextBlock Text="Add tracks" Style="{DynamicResource H2}" Margin="10,0,0,0"/>
          </StackPanel>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,10"
                     Text="Merges sidecar files that share the MKV's name: audio (.eac3 / .ac3 / .aac / .mp3) and subtitles (.srt), tagged English. 'DELAY -500ms' in an audio filename is applied automatically as sync offset."/>
          <Button x:Name="MkvPreviewBtn" Style="{DynamicResource BtnGhost}" HorizontalAlignment="Left" Padding="8,4" Margin="0,0,0,8">
            <StackPanel Orientation="Horizontal">
              <TextBlock Text="&#xE8FF;" FontFamily="{DynamicResource IconFont}" FontSize="12" VerticalAlignment="Center"/>
              <TextBlock Text="Preview matches" Margin="6,0,0,0"/>
            </StackPanel>
          </Button>
          <ItemsControl x:Name="MkvMatchList" Margin="0,0,0,10" MaxHeight="130"/>
          <Button x:Name="MkvAddAudioBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Margin="0,0,0,8" Padding="12,9">
            <TextBlock Text="Add audio tracks" Style="{DynamicResource H3}"/>
          </Button>
          <Button x:Name="MkvAddSubsBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Margin="0,0,0,8" Padding="12,9">
            <TextBlock Text="Add subtitle tracks" Style="{DynamicResource H3}"/>
          </Button>
          <Button x:Name="MkvAddBothBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Padding="12,9">
            <TextBlock Text="Add audio + subtitles" Style="{DynamicResource H3}"/>
          </Button>
        </StackPanel>
      </Border>

      <!-- Delay audio -->
      <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE916;" Style="{DynamicResource Icon}" Foreground="{DynamicResource WarnBrush}"/>
            <TextBlock Text="Delay audio track" Style="{DynamicResource H2}" Margin="10,0,0,0"/>
          </StackPanel>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                     Text="Shift track 1 (the audio) of a single MKV by a number of milliseconds. Positive = later, negative = earlier."/>
          <TextBlock Text="File" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
          <ComboBox x:Name="MkvDelayFile"/>
          <TextBlock Text="Delay (ms)" Style="{DynamicResource Small}" Margin="0,10,0,4"/>
          <Grid>
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="130"/>
              <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <TextBox x:Name="MkvDelayMs" Grid.Column="0" Text="0" ToolTip="Examples: 25, -1000"/>
            <Button x:Name="MkvDelayBtn" Grid.Column="1" Style="{DynamicResource BtnPrimary}"
                    Content="Apply delay" Margin="10,0,0,0" HorizontalAlignment="Left"/>
          </Grid>
        </StackPanel>
      </Border>

      <!-- Extract tracks (mkvextract) -->
      <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE896;" Style="{DynamicResource Icon}" Foreground="{DynamicResource InfoBrush}"/>
            <TextBlock Text="Extract tracks" Style="{DynamicResource H2}" Margin="10,0,0,0"/>
          </StackPanel>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,10"
                     Text="Losslessly pulls streams out of every targeted MKV with mkvextract. Files are named name.trackID.language.ext with the right extension per codec (srt / ass / sup / ac3 / dts / flac / ...)."/>
          <CheckBox x:Name="MkvXSubsEng" Content="English subtitles only" Margin="0,0,0,10"
                    ToolTip="Only extract subtitle tracks tagged eng / en-*"/>
          <Button x:Name="MkvXSubsBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Margin="0,0,0,8" Padding="12,9">
            <StackPanel>
              <TextBlock Text="Extract subtitle tracks" Style="{DynamicResource H3}"/>
              <TextBlock Text="saved to the 'subtitles' subfolder" Style="{DynamicResource Small}" Margin="0,2,0,0"/>
            </StackPanel>
          </Button>
          <Button x:Name="MkvXAudioBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Padding="12,9">
            <StackPanel>
              <TextBlock Text="Extract audio tracks" Style="{DynamicResource H3}"/>
              <TextBlock Text="saved to the 'audio' subfolder" Style="{DynamicResource Small}" Margin="0,2,0,0"/>
            </StackPanel>
          </Button>
        </StackPanel>
      </Border>

      <!-- Edit properties -->
      <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="&#xE70F;" Style="{DynamicResource Icon}" Foreground="{DynamicResource AccentBrush}"/>
            <TextBlock Text="Edit MKV properties" Style="{DynamicResource H2}" Margin="10,0,0,0"/>
          </StackPanel>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                     Text="mkvpropedit changes files IN PLACE (no copy). The defaults below match the original 'Auto' mode - untick anything you want to keep."/>
          <CheckBox x:Name="MkvPropTitle"    Content="Set title from filename" IsChecked="True" Margin="0,0,0,7"/>
          <CheckBox x:Name="MkvPropTags"     Content="Remove all tags" IsChecked="True" Margin="0,0,0,7"/>
          <CheckBox x:Name="MkvPropChapters" Content="Remove all chapters" IsChecked="True" Margin="0,0,0,7"/>
          <CheckBox x:Name="MkvPropAttach"   Content="Remove attachments (1-4)" IsChecked="True" Margin="0,0,0,7"/>
          <CheckBox x:Name="MkvPropVName"    Content="Clear video track name" IsChecked="True" Margin="0,0,0,7"/>
          <CheckBox x:Name="MkvPropAName"    Content="Clear audio track name" IsChecked="True" Margin="0,0,0,10"/>
          <StackPanel Orientation="Horizontal" Margin="0,0,0,12">
            <TextBlock Text="Audio language" Style="{DynamicResource Body}" VerticalAlignment="Center"/>
            <ComboBox x:Name="MkvPropLang" Width="110" Margin="10,0,0,0"/>
          </StackPanel>
          <Button x:Name="MkvPropRunBtn" Style="{DynamicResource BtnPrimary}" Content="Apply to MKV files" HorizontalAlignment="Left"/>
        </StackPanel>
      </Border>

    </WrapPanel>
  </StackPanel>
</ScrollViewer>
'@

function Initialize-MkvPage {
    $page = Add-Page 'Mkv' $script:MkvXaml
    Bind-Els $page @('MkvRemoveAudioBtn','MkvRemoveSubsBtn','MkvRemoveBothBtn',
                     'MkvPreviewBtn','MkvMatchList','MkvAddAudioBtn','MkvAddSubsBtn','MkvAddBothBtn',
                     'MkvDelayFile','MkvDelayMs','MkvDelayBtn',
                     'MkvXSubsEng','MkvXSubsBtn','MkvXAudioBtn',
                     'MkvPropTitle','MkvPropTags','MkvPropChapters','MkvPropAttach','MkvPropVName',
                     'MkvPropAName','MkvPropLang','MkvPropRunBtn')

    # language list (ISO 639-2 codes from the original script)
    foreach ($lang in @('eng','none','spa','fre','ger','ita','jpn','chi','kor','rus','por','ara','hin','ben','tha','heb','nld','nor','swe','tur','pol','und')) {
        [void]$script:UI.MkvPropLang.Items.Add($lang)
    }
    $script:UI.MkvPropLang.SelectedIndex = 0

    # keep the delay-file combo in sync with the folder
    $script:FileUiHooks.Add({
        Update-FileCombo $script:UI.MkvDelayFile @('.mkv')
    })

    $script:UI.MkvRemoveAudioBtn.Add_Click({ Start-MkvRemove -NoAudio $true  -NoSubs $false -Label 'Remove audio tracks' })
    $script:UI.MkvRemoveSubsBtn.Add_Click({  Start-MkvRemove -NoAudio $false -NoSubs $true  -Label 'Remove subtitle tracks' })
    $script:UI.MkvRemoveBothBtn.Add_Click({  Start-MkvRemove -NoAudio $true  -NoSubs $true  -Label 'Remove audio + subtitle tracks' })

    $script:UI.MkvAddAudioBtn.Add_Click({ Start-MkvAdd -Audio $true  -Subs $false -Label 'Add audio tracks' })
    $script:UI.MkvAddSubsBtn.Add_Click({  Start-MkvAdd -Audio $false -Subs $true  -Label 'Add subtitle tracks' })
    $script:UI.MkvAddBothBtn.Add_Click({  Start-MkvAdd -Audio $true  -Subs $true  -Label 'Add audio + subtitle tracks' })

    $script:UI.MkvPreviewBtn.Add_Click({ Update-MkvMatchPreview })

    $script:UI.MkvXSubsBtn.Add_Click({
        $targets = Get-JobTargets @('.mkv')
        if (@($targets).Count -eq 0) { Show-Note 'No MKV files in this folder.'; return }
        $eng = [bool]$script:UI.MkvXSubsEng.IsChecked
        $label = if ($eng) { 'Extract English subtitle tracks' } else { 'Extract subtitle tracks' }
        Start-BatchJob -Title $label -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.ExtractSubs -Params @{ EngOnly = $eng } `
            -Throttle ([int]$script:Settings.throttleMux)
    })
    $script:UI.MkvXAudioBtn.Add_Click({
        $targets = Get-JobTargets @('.mkv')
        if (@($targets).Count -eq 0) { Show-Note 'No MKV files in this folder.'; return }
        Start-BatchJob -Title 'Extract audio tracks' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.ExtractMkvAudioTracks -Params @{} `
            -Throttle ([int]$script:Settings.throttleMux)
    })

    $script:UI.MkvDelayBtn.Add_Click({
        $file = [string]$script:UI.MkvDelayFile.SelectedItem
        if (-not $file) { Show-Note 'Pick an MKV file to delay.'; return }
        $delay = $script:UI.MkvDelayMs.Text.Trim()
        if ($delay -notmatch '^-?\d+$') { Show-Note 'Delay must be a whole number of milliseconds (e.g. 25 or -1000).'; return }
        $item = $script:FileByName[$file]
        Start-BatchJob -Title "Delay audio $delay ms" -Items (ConvertTo-JobItems @($item)) `
            -OpBody $script:Ops.DelayAudio -Params @{ Delay = $delay } -Throttle 1
    })

    $script:UI.MkvPropRunBtn.Add_Click({
        $targets = Get-JobTargets @('.mkv')
        if (@($targets).Count -eq 0) { Show-Note 'No MKV files in this folder.'; return }
        $msg = "mkvpropedit will modify $(@($targets).Count) MKV file(s) IN PLACE (no backup copy is made).`n`nContinue?"
        if (-not (Confirm-Action 'Edit MKV properties' $msg)) { return }
        $params = @{
            SetTitle          = [bool]$script:UI.MkvPropTitle.IsChecked
            RemoveTags        = [bool]$script:UI.MkvPropTags.IsChecked
            RemoveChapters    = [bool]$script:UI.MkvPropChapters.IsChecked
            RemoveAttachments = [bool]$script:UI.MkvPropAttach.IsChecked
            ClearVideoName    = [bool]$script:UI.MkvPropVName.IsChecked
            ClearAudioName    = [bool]$script:UI.MkvPropAName.IsChecked
            AudioLang         = [string]$script:UI.MkvPropLang.SelectedItem
        }
        Start-BatchJob -Title 'Edit MKV properties' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.PropEdit -Params $params -Throttle ([int]$script:Settings.throttleMux)
    })
}

function Start-MkvRemove {
    param([bool]$NoAudio, [bool]$NoSubs, [string]$Label)
    $targets = Get-JobTargets @('.mkv')
    if (@($targets).Count -eq 0) { Show-Note 'No MKV files in this folder.'; return }
    Start-BatchJob -Title $Label -Items (ConvertTo-JobItems $targets) `
        -OpBody $script:Ops.RemoveTracks -Params @{ NoAudio = $NoAudio; NoSubs = $NoSubs } `
        -Throttle ([int]$script:Settings.throttleMux)
}

function Start-MkvAdd {
    param([bool]$Audio, [bool]$Subs, [string]$Label)
    $targets = Get-JobTargets @('.mkv')
    if (@($targets).Count -eq 0) { Show-Note 'No MKV files in this folder.'; return }
    Start-BatchJob -Title $Label -Items (ConvertTo-JobItems $targets) `
        -OpBody $script:Ops.AddTracks -Params @{ AddAudio = $Audio; AddSubs = $Subs } `
        -Throttle ([int]$script:Settings.throttleMux)
}

function Update-MkvMatchPreview {
    $list = $script:UI.MkvMatchList
    $list.Items.Clear()
    $audioFormats = @('eac3', 'ac3', 'aac', 'mp3')
    $mkvs = Get-FilesByExt @('.mkv')
    if (@($mkvs).Count -eq 0) {
        $tb = New-Text 'No MKV files in this folder.' 'Dim'
        [void]$list.Items.Add($tb)
        return
    }
    foreach ($mkv in $mkvs) {
        $matches_ = @()
        foreach ($fmt in $audioFormats) {
            $hit = $script:AllFiles | Where-Object { $_.Ext -eq ".$fmt" -and ($_.BaseName -eq $mkv.BaseName -or $_.BaseName -like "$($mkv.BaseName)*") } | Select-Object -First 1
            if ($hit) {
                $delay = ''
                if ($hit.Name -match 'DELAY\s*([-]?\d+)ms') { $delay = " (delay $($matches[1])ms)" }
                $matches_ += "$($hit.Name)$delay"
                break
            }
        }
        $sub = $script:AllFiles | Where-Object { $_.Ext -eq '.srt' -and $_.BaseName -like "$($mkv.BaseName)*" } | Select-Object -First 1
        if ($sub) { $matches_ += $sub.Name }
        $text = if ($matches_.Count -gt 0) { "$($mkv.Name)  <-  $($matches_ -join ' + ')" } else { "$($mkv.Name)  <-  no matches" }
        $style = if ($matches_.Count -gt 0) { 'Body' } else { 'Small' }
        [void]$list.Items.Add((New-Text $text $style))
    }
}
