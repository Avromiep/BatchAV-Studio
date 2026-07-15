# BatchAV Studio - Audio Edit page

$script:AudioXaml = @'
<ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
  <StackPanel Margin="28,22,28,28" MaxWidth="1150" HorizontalAlignment="Left">
    <TextBlock Text="Audio Edit" Style="{DynamicResource H1}"/>
    <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,0"
               Text="Convert, split, extract and chapter audio with ffmpeg. Outputs go to the 'completed' or 'split' subfolders unless noted."/>

    <StackPanel Orientation="Horizontal" Margin="0,18,0,4">
      <RadioButton x:Name="AudTabConvert"  Style="{DynamicResource Chip}" GroupName="AudTab" Content="Convert" IsChecked="True"/>
      <RadioButton x:Name="AudTabSplit"    Style="{DynamicResource Chip}" GroupName="AudTab" Content="Split"/>
      <RadioButton x:Name="AudTabExtract"  Style="{DynamicResource Chip}" GroupName="AudTab" Content="Extract"/>
      <RadioButton x:Name="AudTabChapters" Style="{DynamicResource Chip}" GroupName="AudTab" Content="Chapters"/>
      <RadioButton x:Name="AudTabTools"    Style="{DynamicResource Chip}" GroupName="AudTab" Content="Tools"/>
    </StackPanel>

    <!-- ============ CONVERT ============ -->
    <WrapPanel x:Name="AudPanelConvert">
      <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="MP3 to M4A" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                     Text="Converts every targeted MP3 to AAC in an M4A container. Mono files are automatically upmixed to stereo."/>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="Bitrate (kbps)" Style="{DynamicResource Body}" VerticalAlignment="Center"/>
            <TextBox x:Name="AudM4aBitrate" Width="80" Text="128" Margin="10,0,0,0"/>
          </StackPanel>
          <Button x:Name="AudM4aBtn" Style="{DynamicResource BtnPrimary}" Content="Convert MP3 files" HorizontalAlignment="Left" Margin="0,14,0,0"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="Re-encode M4A / M4B" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                     Text="Re-encodes every targeted M4A/M4B to AAC at a new bitrate (shrink audiobooks, normalize codecs)."/>
          <StackPanel Orientation="Horizontal">
            <TextBlock Text="Bitrate (kbps)" Style="{DynamicResource Body}" VerticalAlignment="Center"/>
            <TextBox x:Name="AudReM4Bitrate" Width="80" Text="128" Margin="10,0,0,0"/>
          </StackPanel>
          <Button x:Name="AudReM4Btn" Style="{DynamicResource BtnPrimary}" Content="Re-encode M4A/M4B files" HorizontalAlignment="Left" Margin="0,14,0,0"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="380" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="Re-encode any audio" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                     Text="Pick an input extension, an output codec and bitrate. Results are saved next to the source files."/>
          <WrapPanel>
            <StackPanel Width="100" Margin="0,0,12,10">
              <TextBlock Text="Input ext" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <ComboBox x:Name="AudAnyInExt"/>
            </StackPanel>
            <StackPanel Width="100" Margin="0,0,12,10">
              <TextBlock Text="Output ext" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="AudAnyOutExt" Text="ac3"/>
            </StackPanel>
            <StackPanel Width="100" Margin="0,0,12,10">
              <TextBlock Text="Codec" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <ComboBox x:Name="AudAnyCodec"/>
            </StackPanel>
            <StackPanel Width="90" Margin="0,0,0,10">
              <TextBlock Text="kbps" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="AudAnyBitrate" Text="128"/>
            </StackPanel>
          </WrapPanel>
          <Button x:Name="AudAnyBtn" Style="{DynamicResource BtnPrimary}" Content="Re-encode" HorizontalAlignment="Left" Margin="0,4,0,0"/>
        </StackPanel>
      </Border>
    </WrapPanel>

    <!-- ============ SPLIT ============ -->
    <WrapPanel x:Name="AudPanelSplit" Visibility="Collapsed">
      <Border Style="{DynamicResource Card}" Width="560" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="Split an audio file" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,12"
                     Text="Extract a segment, or cut one audio file into two parts. Output goes to 'split'."/>
          <TextBlock Text="File" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
          <ComboBox x:Name="AudSplFile" MaxWidth="460" HorizontalAlignment="Left"/>
          <WrapPanel Margin="0,12,0,0">
            <StackPanel Margin="0,0,24,0">
              <TextBlock Text="What to do" Style="{DynamicResource Small}" Margin="0,0,0,6"/>
              <StackPanel Orientation="Horizontal">
                <RadioButton x:Name="AudSplSegment" Style="{DynamicResource Chip}" GroupName="AudSplMode" Content="Extract a segment" IsChecked="True"/>
                <RadioButton x:Name="AudSplTwo" Style="{DynamicResource Chip}" GroupName="AudSplMode" Content="Split into two parts"/>
              </StackPanel>
            </StackPanel>
            <StackPanel>
              <TextBlock Text="Method" Style="{DynamicResource Small}" Margin="0,0,0,6"/>
              <StackPanel Orientation="Horizontal">
                <RadioButton x:Name="AudSplCopy" Style="{DynamicResource Chip}" GroupName="AudSplMethod" Content="Fast copy" IsChecked="True"/>
                <RadioButton x:Name="AudSplTranscode" Style="{DynamicResource Chip}" GroupName="AudSplMethod" Content="Transcode"/>
              </StackPanel>
            </StackPanel>
          </WrapPanel>
          <WrapPanel Margin="0,10,0,0">
            <StackPanel x:Name="AudSplStartRow" Width="140" Margin="0,0,14,0">
              <TextBlock Text="Start time" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="AudSplStart" Text="00:00:00"/>
            </StackPanel>
            <StackPanel x:Name="AudSplDurationRow" Width="140" Margin="0,0,14,0">
              <TextBlock Text="Duration" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="AudSplDuration" Text="00:05:00"/>
            </StackPanel>
            <StackPanel x:Name="AudSplTimeRow" Width="140" Margin="0,0,14,0" Visibility="Collapsed">
              <TextBlock Text="Split at" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="AudSplTime" Text="00:13:52"/>
            </StackPanel>
            <StackPanel x:Name="AudSplCodecRow" Width="110" Margin="0,0,14,0" Visibility="Collapsed">
              <TextBlock Text="Codec" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <ComboBox x:Name="AudSplCodec"/>
            </StackPanel>
            <StackPanel x:Name="AudSplBitrateRow" Width="90" Visibility="Collapsed">
              <TextBlock Text="kbps" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="AudSplBitrate" Text="128"/>
            </StackPanel>
          </WrapPanel>
          <Button x:Name="AudSplBtn" Style="{DynamicResource BtnPrimary}" Content="Split" HorizontalAlignment="Right" Margin="0,14,0,0"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="380" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="Split audiobooks by chapters" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                     Text="Splits every targeted M4A/M4B into one file per embedded chapter (lossless copy). Each book gets its own subfolder named after the file."/>
          <Button x:Name="AudBooksBtn" Style="{DynamicResource BtnPrimary}" Content="Split audiobooks" HorizontalAlignment="Left"/>
        </StackPanel>
      </Border>
    </WrapPanel>

    <!-- ============ EXTRACT ============ -->
    <WrapPanel x:Name="AudPanelExtract" Visibility="Collapsed">
      <Border Style="{DynamicResource Card}" Width="270" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="M4A from MP4" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12" Text="Extracts the audio of every targeted MP4 as AAC in an M4A file."/>
          <Button x:Name="AudExM4aBtn" Style="{DynamicResource BtnPrimary}" Content="Extract" HorizontalAlignment="Left"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="270" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="AC3 from MKV" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                     Text="Encodes the first audio track to AC3, matching the channel layout (stereo / 5.1; 7.1 is downmixed to 5.1 with +50% volume). Saved next to the source."/>
          <StackPanel Orientation="Horizontal" Margin="0,0,0,12">
            <TextBlock Text="kbps" Style="{DynamicResource Body}" VerticalAlignment="Center"/>
            <TextBox x:Name="AudExAc3Bitrate" Width="80" Text="640" Margin="10,0,0,0" ToolTip="e.g. 384 or 640"/>
          </StackPanel>
          <Button x:Name="AudExAc3Btn" Style="{DynamicResource BtnPrimary}" Content="Extract" HorizontalAlignment="Left"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="270" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="MP3 from AVI" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12" Text="Losslessly copies the MP3 audio track out of every targeted AVI."/>
          <Button x:Name="AudExMp3Btn" Style="{DynamicResource BtnPrimary}" Content="Extract" HorizontalAlignment="Left"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="270" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="AAC from AVI" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12" Text="Extracts and re-encodes the audio track of every targeted AVI to AAC."/>
          <StackPanel Orientation="Horizontal" Margin="0,0,0,12">
            <TextBlock Text="kbps" Style="{DynamicResource Body}" VerticalAlignment="Center"/>
            <TextBox x:Name="AudExAacBitrate" Width="80" Text="128" Margin="10,0,0,0"/>
          </StackPanel>
          <Button x:Name="AudExAacBtn" Style="{DynamicResource BtnPrimary}" Content="Extract" HorizontalAlignment="Left"/>
        </StackPanel>
      </Border>
    </WrapPanel>

    <!-- ============ CHAPTERS ============ -->
    <StackPanel x:Name="AudPanelChapters" Visibility="Collapsed">
      <WrapPanel>
        <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
          <StackPanel>
            <TextBlock Text="FFmetadata chapter files" Style="{DynamicResource H2}"/>
            <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,14"
                       Text="Chapters travel as '&lt;name&gt;_ffmetadata.txt' sidecar files. Extract them from M4A/M4B files, edit them in any text editor, then apply them back."/>
            <Button x:Name="AudChapExtractBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Margin="0,0,0,8" Padding="12,9">
              <StackPanel>
                <TextBlock Text="Extract chapters" Style="{DynamicResource H3}"/>
                <TextBlock Text="file.m4b  ->  file_ffmetadata.txt" Style="{DynamicResource Small}" Margin="0,2,0,0"/>
              </StackPanel>
            </Button>
            <Button x:Name="AudChapAddBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Margin="0,0,0,8" Padding="12,9">
              <StackPanel>
                <TextBlock Text="Add / replace chapters" Style="{DynamicResource H3}"/>
                <TextBlock Text="applies file_ffmetadata.txt  ->  completed\file.m4b" Style="{DynamicResource Small}" Margin="0,2,0,0"/>
              </StackPanel>
            </Button>
            <Button x:Name="AudChapDeleteBtn" Style="{DynamicResource BtnSecondary}" HorizontalContentAlignment="Left" Padding="12,9">
              <StackPanel>
                <TextBlock Text="Delete chapters" Style="{DynamicResource H3}"/>
                <TextBlock Text="strips all chapters  ->  completed\file.m4b" Style="{DynamicResource Small}" Margin="0,2,0,0"/>
              </StackPanel>
            </Button>
          </StackPanel>
        </Border>

        <Border Style="{DynamicResource Card}" Width="620" Margin="0,0,16,16" VerticalAlignment="Top">
          <StackPanel>
            <TextBlock Text="Generate chapters from silence" Style="{DynamicResource H2}"/>
            <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                       Text="Scans an audiobook for silent gaps and proposes chapter boundaries at their midpoints. Review the result, then write the ffmetadata file and apply it with 'Add / replace chapters'."/>
            <TextBlock Text="File" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <ComboBox x:Name="ChapFile" MaxWidth="520" HorizontalAlignment="Left"/>
            <Grid Margin="0,14,0,0">
              <Grid.ColumnDefinitions>
                <ColumnDefinition Width="190"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="86"/>
              </Grid.ColumnDefinitions>
              <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
              </Grid.RowDefinitions>
              <TextBlock Grid.Row="0" Grid.Column="0" Text="Minimum silence length" Style="{DynamicResource Body}" VerticalAlignment="Center"
                         ToolTip="Only silences at least this long count as chapter gaps."/>
              <Slider x:Name="ChapSilenceSlider" Grid.Row="0" Grid.Column="1" Minimum="0.5" Maximum="10" Value="3"
                      TickFrequency="0.5" IsSnapToTickEnabled="True"/>
              <TextBlock x:Name="ChapSilenceLabel" Grid.Row="0" Grid.Column="2" Text="3.0 s" Style="{DynamicResource Body}"
                         VerticalAlignment="Center" HorizontalAlignment="Right"/>
              <TextBlock Grid.Row="1" Grid.Column="0" Text="Noise threshold" Style="{DynamicResource Body}" VerticalAlignment="Center"
                         ToolTip="Audio below this level counts as silence. Raise it (e.g. -25 dB) for noisy recordings, lower it (-40 dB) for clean ones."/>
              <Slider x:Name="ChapNoiseSlider" Grid.Row="1" Grid.Column="1" Minimum="-60" Maximum="-10" Value="-30"
                      TickFrequency="1" IsSnapToTickEnabled="True"/>
              <TextBlock x:Name="ChapNoiseLabel" Grid.Row="1" Grid.Column="2" Text="-30 dB" Style="{DynamicResource Body}"
                         VerticalAlignment="Center" HorizontalAlignment="Right"/>
              <TextBlock Grid.Row="2" Grid.Column="0" Text="Minimum chapter length" Style="{DynamicResource Body}" VerticalAlignment="Center"
                         ToolTip="Boundaries that would create a chapter shorter than this are discarded."/>
              <Slider x:Name="ChapMinSlider" Grid.Row="2" Grid.Column="1" Minimum="5" Maximum="300" Value="30"
                      TickFrequency="5" IsSnapToTickEnabled="True"/>
              <TextBlock x:Name="ChapMinLabel" Grid.Row="2" Grid.Column="2" Text="30 s" Style="{DynamicResource Body}"
                         VerticalAlignment="Center" HorizontalAlignment="Right"/>
            </Grid>
            <StackPanel Orientation="Horizontal" Margin="0,14,0,0">
              <Button x:Name="ChapScanBtn" Style="{DynamicResource BtnPrimary}" Content="Scan for silences"/>
              <Button x:Name="ChapWriteBtn" Style="{DynamicResource BtnSecondary}" Content="Write ffmetadata file" Margin="10,0,0,0" IsEnabled="False"/>
            </StackPanel>
            <TextBlock x:Name="ChapSummary" Style="{DynamicResource Dim}" Margin="0,12,0,0"/>
            <DataGrid x:Name="ChapGrid" MaxHeight="240" Margin="0,8,0,0" IsReadOnly="True" Visibility="Collapsed">
              <DataGrid.Columns>
                <DataGridTextColumn Header="#" Binding="{Binding Num}" Width="44"/>
                <DataGridTextColumn Header="TITLE" Binding="{Binding Title}" Width="150"/>
                <DataGridTextColumn Header="START" Binding="{Binding Start}" Width="120"/>
                <DataGridTextColumn Header="END" Binding="{Binding End}" Width="120"/>
                <DataGridTextColumn Header="LENGTH" Binding="{Binding Length}" Width="*"/>
              </DataGrid.Columns>
            </DataGrid>
          </StackPanel>
        </Border>
      </WrapPanel>
    </StackPanel>

    <!-- ============ TOOLS ============ -->
    <WrapPanel x:Name="AudPanelTools" Visibility="Collapsed">
      <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="Raise volume" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                     Text="Boosts the loudness of every targeted M4A/M4B by a percentage and re-encodes to AAC."/>
          <WrapPanel>
            <StackPanel Width="120" Margin="0,0,14,10">
              <TextBlock Text="Increase (%)" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="AudVolPercent" Text="50" ToolTip="50 means 50% louder (volume factor 1.5)"/>
            </StackPanel>
            <StackPanel Width="120" Margin="0,0,0,10">
              <TextBlock Text="Bitrate (kbps)" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="AudVolBitrate" Text="128"/>
            </StackPanel>
          </WrapPanel>
          <Button x:Name="AudVolBtn" Style="{DynamicResource BtnPrimary}" Content="Raise volume" HorizontalAlignment="Left"/>
        </StackPanel>
      </Border>
      <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
        <StackPanel>
          <TextBlock Text="Combine audio files" Style="{DynamicResource H2}"/>
          <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                     Text="Losslessly concatenates all files of one extension (sorted by name) into completed\completed.&lt;ext&gt;."/>
          <StackPanel Orientation="Horizontal" Margin="0,0,0,12">
            <TextBlock Text="Extension" Style="{DynamicResource Body}" VerticalAlignment="Center"/>
            <ComboBox x:Name="AudCmbExt" Width="110" Margin="10,0,0,0"/>
          </StackPanel>
          <Button x:Name="AudCmbBtn" Style="{DynamicResource BtnPrimary}" Content="Combine" HorizontalAlignment="Left"/>
        </StackPanel>
      </Border>
    </WrapPanel>
  </StackPanel>
</ScrollViewer>
'@

function Initialize-AudioPage {
    $page = Add-Page 'Audio' $script:AudioXaml
    Bind-Els $page @(
        'AudTabConvert','AudTabSplit','AudTabExtract','AudTabChapters','AudTabTools',
        'AudPanelConvert','AudPanelSplit','AudPanelExtract','AudPanelChapters','AudPanelTools',
        'AudM4aBitrate','AudM4aBtn','AudReM4Bitrate','AudReM4Btn',
        'AudAnyInExt','AudAnyOutExt','AudAnyCodec','AudAnyBitrate','AudAnyBtn',
        'AudSplFile','AudSplSegment','AudSplTwo','AudSplCopy','AudSplTranscode',
        'AudSplStart','AudSplDuration','AudSplTime','AudSplStartRow','AudSplDurationRow','AudSplTimeRow',
        'AudSplCodecRow','AudSplBitrateRow','AudSplCodec','AudSplBitrate','AudSplBtn','AudBooksBtn',
        'AudExM4aBtn','AudExAc3Bitrate','AudExAc3Btn','AudExMp3Btn','AudExAacBitrate','AudExAacBtn',
        'AudChapExtractBtn','AudChapAddBtn','AudChapDeleteBtn',
        'ChapFile','ChapSilenceSlider','ChapSilenceLabel','ChapNoiseSlider','ChapNoiseLabel',
        'ChapMinSlider','ChapMinLabel','ChapScanBtn','ChapWriteBtn','ChapSummary','ChapGrid',
        'AudVolPercent','AudVolBitrate','AudVolBtn','AudCmbExt','AudCmbBtn')

    # sub-tab switching
    $script:AudioTabs = @{
        Convert = $script:UI.AudPanelConvert; Split = $script:UI.AudPanelSplit
        Extract = $script:UI.AudPanelExtract; Chapters = $script:UI.AudPanelChapters
        Tools = $script:UI.AudPanelTools
    }
    foreach ($pair in @(@('AudTabConvert','Convert'), @('AudTabSplit','Split'), @('AudTabExtract','Extract'),
                        @('AudTabChapters','Chapters'), @('AudTabTools','Tools'))) {
        $btn = $script:UI[$pair[0]]; $btn.Tag = $pair[1]
        $btn.Add_Checked({ param($s, $e)
            foreach ($k in $script:AudioTabs.Keys) { $script:AudioTabs[$k].Visibility = 'Collapsed' }
            $script:AudioTabs[[string]$s.Tag].Visibility = 'Visible'
        })
    }

    foreach ($c in @('aac','ac3','mp3','flac','libopus')) { [void]$script:UI.AudAnyCodec.Items.Add($c) }
    $script:UI.AudAnyCodec.SelectedIndex = 0
    foreach ($c in @('aac','ac3','mp3')) { [void]$script:UI.AudSplCodec.Items.Add($c) }
    $script:UI.AudSplCodec.SelectedIndex = 0

    # file-driven combos
    $script:FileUiHooks.Add({
        Update-FileCombo $script:UI.AudSplFile $script:AudioExts
        Update-FileCombo $script:UI.ChapFile $script:AudioExts
        Update-AudioExtCombos
    })

    # ---- Convert ----
    $script:UI.AudM4aBtn.Add_Click({
        if (-not (Test-Kbps $script:UI.AudM4aBitrate.Text)) { return }
        $targets = Get-JobTargets @('.mp3')
        if (@($targets).Count -eq 0) { Show-Note 'No MP3 files in this folder.'; return }
        Start-BatchJob -Title 'Convert MP3 to M4A' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.Mp3ToM4a -Params @{ Bitrate = $script:UI.AudM4aBitrate.Text.Trim() } `
            -Throttle ([int]$script:Settings.throttleMux)
    })
    $script:UI.AudReM4Btn.Add_Click({
        if (-not (Test-Kbps $script:UI.AudReM4Bitrate.Text)) { return }
        $targets = Get-JobTargets @('.m4a', '.m4b')
        if (@($targets).Count -eq 0) { Show-Note 'No M4A/M4B files in this folder.'; return }
        Start-BatchJob -Title 'Re-encode M4A/M4B' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.ReencodeM4 -Params @{ Bitrate = $script:UI.AudReM4Bitrate.Text.Trim() } `
            -Throttle ([int]$script:Settings.throttleMux)
    })
    $script:UI.AudAnyBtn.Add_Click({
        if (-not (Test-Kbps $script:UI.AudAnyBitrate.Text)) { return }
        $inExt = [string]$script:UI.AudAnyInExt.SelectedItem
        $outExt = $script:UI.AudAnyOutExt.Text.Trim().TrimStart('.')
        if (-not $inExt)  { Show-Note 'Pick an input extension.'; return }
        if (-not $outExt) { Show-Note 'Enter an output extension.'; return }
        $targets = Get-JobTargets @(".$inExt")
        if (@($targets).Count -eq 0) { Show-Note "No .$inExt files in this folder."; return }
        Start-BatchJob -Title "Re-encode .$inExt to .$outExt" -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.ReencodeAny `
            -Params @{ Codec = [string]$script:UI.AudAnyCodec.SelectedItem; Bitrate = $script:UI.AudAnyBitrate.Text.Trim(); OutExt = $outExt } `
            -Throttle ([int]$script:Settings.throttleMux)
    })

    # ---- Split ----
    $updateSplitRows = {
        $two = [bool]$script:UI.AudSplTwo.IsChecked
        $tc  = [bool]$script:UI.AudSplTranscode.IsChecked
        $script:UI.AudSplStartRow.Visibility    = if ($two) { 'Collapsed' } else { 'Visible' }
        $script:UI.AudSplDurationRow.Visibility = if ($two) { 'Collapsed' } else { 'Visible' }
        $script:UI.AudSplTimeRow.Visibility     = if ($two) { 'Visible' } else { 'Collapsed' }
        $script:UI.AudSplCodecRow.Visibility    = if ($tc) { 'Visible' } else { 'Collapsed' }
        $script:UI.AudSplBitrateRow.Visibility  = if ($tc) { 'Visible' } else { 'Collapsed' }
    }
    foreach ($b in @($script:UI.AudSplSegment, $script:UI.AudSplTwo, $script:UI.AudSplCopy, $script:UI.AudSplTranscode)) {
        $b.Add_Checked($updateSplitRows)
    }

    $script:UI.AudSplBtn.Add_Click({
        $file = [string]$script:UI.AudSplFile.SelectedItem
        if (-not $file) { Show-Note 'Pick an audio file to split.'; return }
        $item = $script:FileByName[$file]
        $method = if ($script:UI.AudSplCopy.IsChecked) { 'copy' } else { 'transcode' }
        $params = @{ Mode = $method }
        if ($method -eq 'transcode') {
            if (-not (Test-Kbps $script:UI.AudSplBitrate.Text)) { return }
            $params.Codec = [string]$script:UI.AudSplCodec.SelectedItem
            $params.Bitrate = $script:UI.AudSplBitrate.Text.Trim()
        }
        if ($script:UI.AudSplSegment.IsChecked) {
            if (-not (Test-TimeFormat $script:UI.AudSplStart.Text) -or -not (Test-TimeFormat $script:UI.AudSplDuration.Text)) {
                Show-Note 'Times must look like HH:MM:SS or MM:SS.'; return
            }
            $params.Start = $script:UI.AudSplStart.Text.Trim()
            $params.Duration = $script:UI.AudSplDuration.Text.Trim()
            Start-BatchJob -Title "Split audio segment ($method)" -Items (ConvertTo-JobItems @($item)) `
                -OpBody $script:Ops.SplitAudioSegment -Params $params -Throttle 1
        } else {
            if (-not (Test-TimeFormat $script:UI.AudSplTime.Text)) { Show-Note 'Split time must look like HH:MM:SS or MM:SS.'; return }
            $params.SplitTime = $script:UI.AudSplTime.Text.Trim()
            Start-BatchJob -Title "Split audio into two parts ($method)" -Items (ConvertTo-JobItems @($item)) `
                -OpBody $script:Ops.SplitAudioTwoParts -Params $params -Throttle 1
        }
    })

    $script:UI.AudBooksBtn.Add_Click({
        $targets = Get-JobTargets @('.m4a', '.m4b')
        if (@($targets).Count -eq 0) { Show-Note 'No M4A/M4B files in this folder.'; return }
        Start-BatchJob -Title 'Split audiobooks by chapters' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.SplitAudiobook -Params @{} -Throttle 1
    })

    # ---- Extract ----
    $script:UI.AudExM4aBtn.Add_Click({
        $targets = Get-JobTargets @('.mp4')
        if (@($targets).Count -eq 0) { Show-Note 'No MP4 files in this folder.'; return }
        Start-BatchJob -Title 'Extract M4A from MP4' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.ExtractM4A -Params @{} -Throttle ([int]$script:Settings.throttleMux)
    })
    $script:UI.AudExAc3Btn.Add_Click({
        if (-not (Test-Kbps $script:UI.AudExAc3Bitrate.Text)) { return }
        $targets = Get-JobTargets @('.mkv')
        if (@($targets).Count -eq 0) { Show-Note 'No MKV files in this folder.'; return }
        Start-BatchJob -Title 'Extract AC3 from MKV' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.ExtractAC3 -Params @{ Bitrate = $script:UI.AudExAc3Bitrate.Text.Trim() } `
            -Throttle ([int]$script:Settings.throttleMux)
    })
    $script:UI.AudExMp3Btn.Add_Click({
        $targets = Get-JobTargets @('.avi')
        if (@($targets).Count -eq 0) { Show-Note 'No AVI files in this folder.'; return }
        Start-BatchJob -Title 'Extract MP3 from AVI' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.ExtractMp3Avi -Params @{} -Throttle ([int]$script:Settings.throttleMux)
    })
    $script:UI.AudExAacBtn.Add_Click({
        if (-not (Test-Kbps $script:UI.AudExAacBitrate.Text)) { return }
        $targets = Get-JobTargets @('.avi')
        if (@($targets).Count -eq 0) { Show-Note 'No AVI files in this folder.'; return }
        Start-BatchJob -Title 'Extract AAC from AVI' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.ExtractAacAvi -Params @{ Bitrate = $script:UI.AudExAacBitrate.Text.Trim() } `
            -Throttle ([int]$script:Settings.throttleMux)
    })

    # ---- Chapters ----
    $script:UI.AudChapExtractBtn.Add_Click({
        $targets = Get-JobTargets @('.m4a', '.m4b')
        if (@($targets).Count -eq 0) { Show-Note 'No M4A/M4B files in this folder.'; return }
        Start-BatchJob -Title 'Extract FFmetadata chapters' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.FfmetaExtract -Params @{} -Throttle ([int]$script:Settings.throttleMux)
    })
    $script:UI.AudChapAddBtn.Add_Click({
        $targets = Get-JobTargets @('.m4a', '.m4b')
        if (@($targets).Count -eq 0) { Show-Note 'No M4A/M4B files in this folder.'; return }
        Start-BatchJob -Title 'Add FFmetadata chapters' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.FfmetaAdd -Params @{} -Throttle 1
    })
    $script:UI.AudChapDeleteBtn.Add_Click({
        $targets = Get-JobTargets @('.m4a', '.m4b')
        if (@($targets).Count -eq 0) { Show-Note 'No M4A/M4B files in this folder.'; return }
        Start-BatchJob -Title 'Delete FFmetadata chapters' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.FfmetaDelete -Params @{} -Throttle ([int]$script:Settings.throttleMux)
    })

    # slider labels
    $script:UI.ChapSilenceSlider.Add_ValueChanged({ $script:UI.ChapSilenceLabel.Text = '{0:N1} s' -f $script:UI.ChapSilenceSlider.Value })
    $script:UI.ChapNoiseSlider.Add_ValueChanged({   $script:UI.ChapNoiseLabel.Text = '{0:N0} dB' -f $script:UI.ChapNoiseSlider.Value })
    $script:UI.ChapMinSlider.Add_ValueChanged({     $script:UI.ChapMinLabel.Text = '{0:N0} s' -f $script:UI.ChapMinSlider.Value })

    $script:UI.ChapScanBtn.Add_Click({
        $file = [string]$script:UI.ChapFile.SelectedItem
        if (-not $file) { Show-Note 'Pick an audio file to scan.'; return }
        $item = $script:FileByName[$file]
        $script:UI.ChapWriteBtn.IsEnabled = $false
        $script:UI.ChapGrid.Visibility = 'Collapsed'
        $script:UI.ChapSummary.Text = 'Scanning...'
        $params = @{
            SilenceDur = [math]::Round($script:UI.ChapSilenceSlider.Value, 1)
            NoiseDb    = [math]::Round($script:UI.ChapNoiseSlider.Value)
            MinChapter = [math]::Round($script:UI.ChapMinSlider.Value)
        }
        Start-BatchJob -Title "Scan for chapters ($file)" -Items (ConvertTo-JobItems @($item)) `
            -OpBody $script:Ops.ChapterScan -Params $params -Throttle 1 -Tag 'ChapterScan' `
            -OnComplete { param($Results, $Stats) Show-ChapterScanResult $Results }
    })

    $script:UI.ChapWriteBtn.Add_Click({ Write-ChapterFile })
}

function Select-AudioTab([string]$Name) {
    $btn = $script:UI["AudTab$Name"]
    if ($btn) { $btn.IsChecked = $true }
}

function Update-AudioExtCombos {
    # input-extension combo for "re-encode any" + combine extension combo
    $inCb = $script:UI.AudAnyInExt
    $cur = [string]$inCb.SelectedItem
    $inCb.Items.Clear()
    foreach ($e in ($script:AllFiles | Where-Object { $_.Kind -eq 'Audio' } | Group-Object Ext | ForEach-Object { $_.Name.TrimStart('.') })) {
        [void]$inCb.Items.Add($e)
    }
    if ($cur -and $inCb.Items.Contains($cur)) { $inCb.SelectedItem = $cur } elseif ($inCb.Items.Count -gt 0) { $inCb.SelectedIndex = 0 }

    $cmb = $script:UI.AudCmbExt
    $cur2 = [string]$cmb.SelectedItem
    $cmb.Items.Clear()
    foreach ($e in ($script:AllFiles | Where-Object { $_.Kind -eq 'Audio' } | Group-Object Ext | Where-Object { $_.Count -ge 2 } | ForEach-Object { $_.Name.TrimStart('.') })) {
        [void]$cmb.Items.Add($e)
    }
    if ($cur2 -and $cmb.Items.Contains($cur2)) { $cmb.SelectedItem = $cur2 } elseif ($cmb.Items.Count -gt 0) { $cmb.SelectedIndex = 0 }
}

function Show-ChapterScanResult {
    param($Results)
    $payload = $Results | Where-Object { $_.Kind -eq 'Chapters' } | Select-Object -Last 1
    if (-not $payload) { $script:UI.ChapSummary.Text = 'Scan failed - see the activity log.'; return }
    $data = $payload.Data
    $points = @($data.Points)
    $script:ChapterScan = $data
    if ($points.Count -eq 0) {
        $script:UI.ChapSummary.Text = 'No usable silences found. Try a lower noise threshold (more negative) or a shorter minimum silence.'
        $script:UI.ChapGrid.Visibility = 'Collapsed'
        return
    }
    $rows = [System.Collections.Generic.List[object]]::new()
    for ($i = 0; $i -lt $points.Count; $i++) {
        $start = [double]$points[$i]
        $end = if ($i + 1 -lt $points.Count) { [double]$points[$i + 1] } else { [double]$data.Total }
        $rows.Add([pscustomobject]@{
            Num    = $i + 1
            Title  = 'Chapter {0:D2}' -f ($i + 1)
            Start  = Format-UiTimestamp $start
            End    = Format-UiTimestamp $end
            Length = Format-UiTimestamp ($end - $start)
        })
    }
    $script:UI.ChapGrid.ItemsSource = $rows
    $script:UI.ChapGrid.Visibility = 'Visible'
    $script:UI.ChapSummary.Text = "$($points.Count) chapter(s) proposed for '$($data.File)'. Review below, then write the ffmetadata file."
    $script:UI.ChapWriteBtn.IsEnabled = $true
}

function Write-ChapterFile {
    $data = $script:ChapterScan
    if (-not $data -or @($data.Points).Count -eq 0) { return }
    $points = @($data.Points)
    $total = [double]$data.Total
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension([string]$data.File)
    $metadataFile = "${baseName}_ffmetadata.txt"
    $outputPath = Join-Path $script:Settings.lastFolder $metadataFile

    $lines = @()
    $lines += ';FFMETADATA1'
    $lines += '; ' + ('-' * 68) + '-'
    $lines += '; Template for adding chapters to audiobooks'
    $lines += '; Timebase: 1/1000 = milliseconds (e.g. one minute or 00:01:00.000 = 60000)'
    $lines += '; ' + ('-' * 68) + '-'
    $lines += '; Chapter list generated from silence detection'
    $lines += "; File: $($data.File)  |  Silence >= $($data.SilenceDur)s at $($data.NoiseDb)dB  |  Min chapter: $($data.MinChapter)s"
    $lines += ';'
    $lines += ';   #    Title            Start               End'
    for ($i = 0; $i -lt $points.Count; $i++) {
        $label = 'Chapter {0:D2}' -f ($i + 1)
        $startFmt = Format-UiTimestamp ([double]$points[$i])
        $endFmt = Format-UiTimestamp $(if ($i + 1 -lt $points.Count) { [double]$points[$i + 1] } else { $total })
        $lines += ';   {0:D2}   {1} {2}   -->   {3}' -f ($i + 1), $label.PadRight(16), $startFmt, $endFmt
    }
    $lines += ';'
    $lines += ''
    for ($i = 0; $i -lt $points.Count; $i++) {
        $startMs = [long][math]::Round([double]$points[$i] * 1000)
        $endMs = if ($i + 1 -lt $points.Count) { [long][math]::Round([double]$points[$i + 1] * 1000) } else { [long][math]::Round($total * 1000) }
        $lines += '[CHAPTER]'
        $lines += 'TIMEBASE=1/1000'
        $lines += "START=$startMs"
        $lines += "END=$endMs"
        $lines += 'title=Chapter {0:D2}' -f ($i + 1)
        $lines += ''
    }
    # UTF-8 without BOM, LF line endings (what ffmpeg expects)
    [System.IO.File]::WriteAllText($outputPath, ($lines -join "`n"), [System.Text.UTF8Encoding]::new($false))
    Write-UiLog 'Success' "Wrote '$metadataFile' with $($points.Count) chapter(s). Use 'Add / replace chapters' to apply it."
    Update-LogView
    Refresh-FileList -KeepStatuses
    $script:UI.ChapSummary.Text = "Wrote $metadataFile - apply it with 'Add / replace chapters' on the left."
}

function Format-UiTimestamp([double]$TotalSeconds) {
    $totalMs = [long][math]::Round($TotalSeconds * 1000)
    $ms = [int]($totalMs % 1000)
    $tS = [long][math]::Floor($totalMs / 1000)
    $sec = [int]($tS % 60); $tM = [long][math]::Floor($tS / 60)
    $min = [int]($tM % 60); $hr = [int][math]::Floor($tM / 60)
    '{0:D2}:{1:D2}:{2:D2}.{3:D3}' -f $hr, $min, $sec, $ms
}

function Test-Kbps([string]$Text) {
    if ($Text.Trim() -notmatch '^\d{2,4}$') {
        Show-Note 'Bitrate must be a plain number of kbps, e.g. 128.'
        return $false
    }
    return $true
}
