# BatchAV Studio - Video Edit page

$script:VideoXaml = @'
<ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
              xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
              VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
  <StackPanel Margin="28,22,28,28" MaxWidth="1150" HorizontalAlignment="Left">
    <TextBlock Text="Video Edit" Style="{DynamicResource H1}"/>
    <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,0"
               Text="Convert, resize, split, combine and remux video with ffmpeg. Encodes copy audio and subtitles untouched. Output goes to 'completed' (or 'split') subfolders."/>

    <StackPanel Orientation="Horizontal" Margin="0,18,0,4">
      <RadioButton x:Name="VidTabConvert" Style="{DynamicResource Chip}" GroupName="VidTab" Content="Convert" IsChecked="True"/>
      <RadioButton x:Name="VidTabResize"  Style="{DynamicResource Chip}" GroupName="VidTab" Content="Resize"/>
      <RadioButton x:Name="VidTabSplit"   Style="{DynamicResource Chip}" GroupName="VidTab" Content="Split"/>
      <RadioButton x:Name="VidTabCombine" Style="{DynamicResource Chip}" GroupName="VidTab" Content="Combine"/>
      <RadioButton x:Name="VidTabToMkv"   Style="{DynamicResource Chip}" GroupName="VidTab" Content="Convert to MKV"/>
      <RadioButton x:Name="VidTabTools"   Style="{DynamicResource Chip}" GroupName="VidTab" Content="Tools"/>
    </StackPanel>

    <!-- ============ CONVERT ============ -->
    <Border x:Name="VidPanelConvert" Style="{DynamicResource Card}" MaxWidth="740" HorizontalAlignment="Left">
      <StackPanel>
        <TextBlock Text="Convert MKV video" Style="{DynamicResource H2}"/>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,12"
                   Text="Re-encodes the video stream of every targeted MKV; audio and subtitles are stream-copied."/>
        <TextBlock Text="Presets" Style="{DynamicResource Small}" Margin="0,0,0,6"/>
        <WrapPanel>
          <RadioButton x:Name="VidPresetH265" Style="{DynamicResource Chip}" GroupName="VidPreset" Content="H.265 - 600k 2-pass"
                       ToolTip="The classic BatchAV preset: libx265, 600 kbps, two passes."/>
          <RadioButton x:Name="VidPresetAV1" Style="{DynamicResource Chip}" GroupName="VidPreset" Content="AV1 - CRF 30"
                       ToolTip="SVT-AV1 at CRF 30 with lookahead=0:preset=9."/>
          <ComboBox x:Name="VidPresetCombo" MinWidth="150" Margin="4,0,8,8" ToolTip="Your saved presets"/>
          <Button x:Name="VidPresetSave" Style="{DynamicResource BtnGhost}" Content="Save current..." Padding="8,5" Margin="0,0,0,8"
                  ToolTip="Save the settings below as a named preset"/>
        </WrapPanel>
        <Border Style="{DynamicResource Divider}"/>
        <Grid>
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="Auto"/>
            <ColumnDefinition Width="*"/>
          </Grid.ColumnDefinitions>
          <StackPanel Grid.Column="0" Width="300">
            <TextBlock Text="Encoder" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <ComboBox x:Name="VidEncoder" Width="280" HorizontalAlignment="Left"/>
            <TextBlock Text="Rate control" Style="{DynamicResource Small}" Margin="0,12,0,6"/>
            <StackPanel Orientation="Horizontal">
              <RadioButton x:Name="VidModeCrf" Style="{DynamicResource Chip}" GroupName="VidMode" Content="Quality (CRF)" IsChecked="True"
                           ToolTip="Constant quality, single pass. Lower CRF = better quality and bigger file."/>
              <RadioButton x:Name="VidModeBitrate" Style="{DynamicResource Chip}" GroupName="VidMode" Content="Bitrate (2-pass)"
                           ToolTip="Two-pass encode targeting an average bitrate. Predictable file size."/>
            </StackPanel>
          </StackPanel>
          <StackPanel Grid.Column="1" Margin="16,0,0,0">
            <StackPanel x:Name="VidCrfRow">
              <TextBlock Text="CRF value" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="VidCrf" Width="110" HorizontalAlignment="Left" Text="30"
                       ToolTip="Typical range: 18 (near lossless) to 35 (small). AV1 default 30, x265 default 24."/>
            </StackPanel>
            <StackPanel x:Name="VidBitrateRow" Visibility="Collapsed">
              <TextBlock Text="Video bitrate" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
              <TextBox x:Name="VidBitrate" Width="110" HorizontalAlignment="Left" Text="600k"
                       ToolTip="e.g. 600k, 800k, 1M"/>
            </StackPanel>
            <StackPanel x:Name="VidSvtRow" Visibility="Collapsed">
              <TextBlock Text="SVT-AV1 parameters" Style="{DynamicResource Small}" Margin="0,12,0,4"/>
              <TextBox x:Name="VidSvtParams" Width="240" HorizontalAlignment="Left" Text="lookahead=0:preset=9"
                       ToolTip="Passed as -svtav1-params. preset 0 (slowest/best) to 13 (fastest)."/>
            </StackPanel>
          </StackPanel>
        </Grid>
        <Border Style="{DynamicResource Divider}"/>
        <Grid>
          <TextBlock x:Name="VidTargetsText" Style="{DynamicResource Dim}" VerticalAlignment="Center"/>
          <Button x:Name="VidStartBtn" Style="{DynamicResource BtnPrimary}" Content="Start converting" HorizontalAlignment="Right"/>
        </Grid>
      </StackPanel>
    </Border>

    <!-- ============ RESIZE ============ -->
    <Border x:Name="VidPanelResize" Style="{DynamicResource Card}" MaxWidth="740" HorizontalAlignment="Left" Visibility="Collapsed">
      <StackPanel>
        <TextBlock Text="Resize MKV video" Style="{DynamicResource H2}"/>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,12"
                   Text="Downscales to a target width (height follows the aspect ratio) while re-encoding."/>
        <TextBlock Text="Presets" Style="{DynamicResource Small}" Margin="0,0,0,6"/>
        <WrapPanel>
          <RadioButton x:Name="RzPreset1" Style="{DynamicResource Chip}" GroupName="RzPreset" Content="1280p - H.265 CRF 25"/>
          <RadioButton x:Name="RzPreset2" Style="{DynamicResource Chip}" GroupName="RzPreset" Content="1280p - H.265 600k 2-pass"/>
          <RadioButton x:Name="RzPreset3" Style="{DynamicResource Chip}" GroupName="RzPreset" Content="1280p - AV1 500k 2-pass"/>
        </WrapPanel>
        <Border Style="{DynamicResource Divider}"/>
        <WrapPanel>
          <StackPanel Width="150" Margin="0,0,16,0">
            <TextBlock Text="Target width" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="RzWidth" Text="1280" ToolTip="Output width in pixels, e.g. 1280 or 1920. Height is calculated automatically."/>
          </StackPanel>
          <StackPanel Width="240" Margin="0,0,16,0">
            <TextBlock Text="Encoder" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <ComboBox x:Name="RzEncoder"/>
          </StackPanel>
          <StackPanel Margin="0,0,16,0">
            <TextBlock Text="Rate control" Style="{DynamicResource Small}" Margin="0,0,0,6"/>
            <StackPanel Orientation="Horizontal">
              <RadioButton x:Name="RzModeCrf" Style="{DynamicResource Chip}" GroupName="RzMode" Content="CRF"/>
              <RadioButton x:Name="RzModeBitrate" Style="{DynamicResource Chip}" GroupName="RzMode" Content="Bitrate (2-pass)" IsChecked="True"/>
            </StackPanel>
          </StackPanel>
          <StackPanel x:Name="RzCrfRow" Width="110" Margin="0,0,16,0" Visibility="Collapsed">
            <TextBlock Text="CRF" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="RzCrf" Text="25"/>
          </StackPanel>
          <StackPanel x:Name="RzBitrateRow" Width="110" Margin="0,0,16,0">
            <TextBlock Text="Bitrate" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="RzBitrate" Text="600k"/>
          </StackPanel>
        </WrapPanel>
        <Border Style="{DynamicResource Divider}"/>
        <Grid>
          <TextBlock x:Name="RzTargetsText" Style="{DynamicResource Dim}" VerticalAlignment="Center"/>
          <Button x:Name="RzStartBtn" Style="{DynamicResource BtnPrimary}" Content="Start resizing" HorizontalAlignment="Right"/>
        </Grid>
      </StackPanel>
    </Border>

    <!-- ============ SPLIT ============ -->
    <Border x:Name="VidPanelSplit" Style="{DynamicResource Card}" MaxWidth="740" HorizontalAlignment="Left" Visibility="Collapsed">
      <StackPanel>
        <TextBlock Text="Split video" Style="{DynamicResource H2}"/>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,12"
                   Text="Extract a segment, or cut one MKV into two parts at a timestamp."/>
        <TextBlock Text="File" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
        <ComboBox x:Name="SplFile" MaxWidth="480" HorizontalAlignment="Left"/>
        <WrapPanel Margin="0,14,0,0">
          <StackPanel Margin="0,0,24,0">
            <TextBlock Text="What to do" Style="{DynamicResource Small}" Margin="0,0,0,6"/>
            <StackPanel Orientation="Horizontal">
              <RadioButton x:Name="SplModeSegment" Style="{DynamicResource Chip}" GroupName="SplMode" Content="Extract a segment" IsChecked="True"/>
              <RadioButton x:Name="SplModeTwo" Style="{DynamicResource Chip}" GroupName="SplMode" Content="Split into two parts"/>
            </StackPanel>
          </StackPanel>
          <StackPanel>
            <TextBlock Text="Method" Style="{DynamicResource Small}" Margin="0,0,0,6"/>
            <StackPanel Orientation="Horizontal">
              <RadioButton x:Name="SplMethodCopy" Style="{DynamicResource Chip}" GroupName="SplMethod" Content="Fast copy" IsChecked="True"
                           ToolTip="Instant, lossless, but cuts snap to existing keyframes - the cut point can be off by a few seconds."/>
              <RadioButton x:Name="SplMethodTranscode" Style="{DynamicResource Chip}" GroupName="SplMethod" Content="Transcode (H.265 600k)"
                           ToolTip="Re-encodes so the cut lands exactly where you asked. Slower."/>
            </StackPanel>
          </StackPanel>
        </WrapPanel>
        <WrapPanel Margin="0,12,0,0">
          <StackPanel x:Name="SplStartRow" Width="150" Margin="0,0,16,0">
            <TextBlock Text="Start time" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="SplStart" Text="00:00:00" ToolTip="HH:MM:SS or MM:SS (fractions allowed: 00:01:30.500)"/>
          </StackPanel>
          <StackPanel x:Name="SplDurationRow" Width="150" Margin="0,0,16,0">
            <TextBlock Text="Duration" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="SplDuration" Text="00:05:00" ToolTip="Length of the extracted segment"/>
          </StackPanel>
          <StackPanel x:Name="SplTimeRow" Width="150" Margin="0,0,16,0" Visibility="Collapsed">
            <TextBlock Text="Split at" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="SplTime" Text="00:13:52" ToolTip="Part 1 = start to here, part 2 = here to end"/>
          </StackPanel>
        </WrapPanel>
        <TextBlock x:Name="SplKeyframeNote" Style="{DynamicResource Small}" Margin="0,10,0,0" Visibility="Collapsed"
                   Text="Two-part transcode first re-encodes with a keyframe every 0.5 s, then splits losslessly - both parts start exactly on a keyframe. Output goes to 'split_completed'."/>
        <Border Style="{DynamicResource Divider}"/>
        <Button x:Name="SplStartBtn" Style="{DynamicResource BtnPrimary}" Content="Split" HorizontalAlignment="Right"/>
      </StackPanel>
    </Border>

    <!-- ============ COMBINE ============ -->
    <Border x:Name="VidPanelCombine" Style="{DynamicResource Card}" MaxWidth="740" HorizontalAlignment="Left" Visibility="Collapsed">
      <StackPanel>
        <TextBlock Text="Combine files" Style="{DynamicResource H2}"/>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,12"
                   Text="Losslessly concatenates all files of one extension (sorted by name) into completed\completed.&lt;ext&gt;. Files must share codecs and parameters."/>
        <StackPanel Orientation="Horizontal">
          <TextBlock Text="Extension" Style="{DynamicResource Body}" VerticalAlignment="Center"/>
          <ComboBox x:Name="CmbExt" Width="110" Margin="10,0,0,0"/>
        </StackPanel>
        <ItemsControl x:Name="CmbList" Margin="0,12,0,0" MaxHeight="180"/>
        <Border Style="{DynamicResource Divider}"/>
        <Button x:Name="CmbStartBtn" Style="{DynamicResource BtnPrimary}" Content="Combine" HorizontalAlignment="Right"/>
      </StackPanel>
    </Border>

    <!-- ============ TO MKV ============ -->
    <Border x:Name="VidPanelToMkv" Style="{DynamicResource Card}" MaxWidth="740" HorizontalAlignment="Left" Visibility="Collapsed">
      <StackPanel>
        <TextBlock Text="Convert to MKV" Style="{DynamicResource H2}"/>
        <TextBlock Style="{DynamicResource Dim}" Margin="0,6,0,12"
                   Text="Remux (fast, lossless) or transcode MP4 / AVI files into MKV containers."/>
        <WrapPanel>
          <StackPanel Margin="0,0,24,0">
            <TextBlock Text="Source" Style="{DynamicResource Small}" Margin="0,0,0,6"/>
            <StackPanel Orientation="Horizontal">
              <RadioButton x:Name="TmSrcMp4" Style="{DynamicResource Chip}" GroupName="TmSrc" Content="MP4" IsChecked="True"/>
              <RadioButton x:Name="TmSrcAvi" Style="{DynamicResource Chip}" GroupName="TmSrc" Content="AVI"/>
            </StackPanel>
          </StackPanel>
          <StackPanel>
            <TextBlock Text="Method" Style="{DynamicResource Small}" Margin="0,0,0,6"/>
            <StackPanel Orientation="Horizontal">
              <RadioButton x:Name="TmMethodCopy" Style="{DynamicResource Chip}" GroupName="TmMethod" Content="Copy (lossless)" IsChecked="True"/>
              <RadioButton x:Name="TmMethodTranscode" Style="{DynamicResource Chip}" GroupName="TmMethod" Content="Transcode"/>
            </StackPanel>
          </StackPanel>
        </WrapPanel>
        <WrapPanel x:Name="TmTranscodeRow" Margin="0,10,0,0" Visibility="Collapsed">
          <StackPanel Width="240" Margin="0,0,16,0">
            <TextBlock Text="Video encoder" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <ComboBox x:Name="TmEncoder"/>
          </StackPanel>
          <StackPanel Width="90" Margin="0,0,16,0">
            <TextBlock Text="CRF" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="TmCrf" Text="24"/>
          </StackPanel>
          <StackPanel x:Name="TmAudioRow" Width="130" Margin="0,0,16,0" Visibility="Collapsed">
            <TextBlock Text="Audio codec" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <ComboBox x:Name="TmAudioCodec"/>
          </StackPanel>
          <StackPanel x:Name="TmAudioBrRow" Width="120" Visibility="Collapsed">
            <TextBlock Text="Audio kbps" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="TmAudioBitrate" Text="96"/>
          </StackPanel>
        </WrapPanel>
        <Border Style="{DynamicResource Divider}"/>
        <Grid>
          <TextBlock x:Name="TmTargetsText" Style="{DynamicResource Dim}" VerticalAlignment="Center"/>
          <Button x:Name="TmStartBtn" Style="{DynamicResource BtnPrimary}" Content="Convert to MKV" HorizontalAlignment="Right"/>
        </Grid>
      </StackPanel>
    </Border>

    <!-- ============ TOOLS ============ -->
    <StackPanel x:Name="VidPanelTools" Visibility="Collapsed">
      <WrapPanel>
        <Border Style="{DynamicResource Card}" Width="356" Margin="0,0,16,16" VerticalAlignment="Top">
          <StackPanel>
            <TextBlock Text="Remove closed captions" Style="{DynamicResource H2}"/>
            <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                       Text="Strips embedded EIA-608/708 closed captions from the video stream of every targeted MKV without re-encoding (removes SEI NAL units of type 6)."/>
            <Button x:Name="CcStartBtn" Style="{DynamicResource BtnPrimary}" Content="Remove closed captions" HorizontalAlignment="Left"/>
          </StackPanel>
        </Border>
        <Border Style="{DynamicResource Card}" Width="440" Margin="0,0,16,16" VerticalAlignment="Top">
          <StackPanel>
            <TextBlock Text="Download M3U8 stream to MKV" Style="{DynamicResource H2}"/>
            <TextBlock Style="{DynamicResource Dim}" Margin="0,8,0,12"
                       Text="Downloads an HLS (.m3u8) stream and saves it losslessly as an MKV in the 'completed' folder."/>
            <TextBlock Text="Stream URL" Style="{DynamicResource Small}" Margin="0,0,0,4"/>
            <TextBox x:Name="M3uUrl" ToolTip="https://example.com/stream.m3u8"/>
            <TextBlock Text="Output name (without extension)" Style="{DynamicResource Small}" Margin="0,10,0,4"/>
            <TextBox x:Name="M3uName" Width="260" HorizontalAlignment="Left"/>
            <Button x:Name="M3uStartBtn" Style="{DynamicResource BtnPrimary}" Content="Download" HorizontalAlignment="Left" Margin="0,14,0,0"/>
          </StackPanel>
        </Border>
      </WrapPanel>
    </StackPanel>
  </StackPanel>
</ScrollViewer>
'@

function Initialize-VideoPage {
    $page = Add-Page 'Video' $script:VideoXaml
    Bind-Els $page @(
        'VidTabConvert','VidTabResize','VidTabSplit','VidTabCombine','VidTabToMkv','VidTabTools',
        'VidPanelConvert','VidPanelResize','VidPanelSplit','VidPanelCombine','VidPanelToMkv','VidPanelTools',
        'VidPresetH265','VidPresetAV1','VidPresetCombo','VidPresetSave',
        'VidEncoder','VidModeCrf','VidModeBitrate','VidCrf','VidBitrate','VidSvtParams',
        'VidCrfRow','VidBitrateRow','VidSvtRow','VidTargetsText','VidStartBtn',
        'RzPreset1','RzPreset2','RzPreset3','RzWidth','RzEncoder','RzModeCrf','RzModeBitrate',
        'RzCrf','RzBitrate','RzCrfRow','RzBitrateRow','RzTargetsText','RzStartBtn',
        'SplFile','SplModeSegment','SplModeTwo','SplMethodCopy','SplMethodTranscode',
        'SplStart','SplDuration','SplTime','SplStartRow','SplDurationRow','SplTimeRow','SplKeyframeNote','SplStartBtn',
        'CmbExt','CmbList','CmbStartBtn',
        'TmSrcMp4','TmSrcAvi','TmMethodCopy','TmMethodTranscode','TmTranscodeRow',
        'TmEncoder','TmCrf','TmAudioRow','TmAudioCodec','TmAudioBrRow','TmAudioBitrate','TmTargetsText','TmStartBtn',
        'CcStartBtn','M3uUrl','M3uName','M3uStartBtn')

    # sub-tab switching
    $tabs = @{
        Convert = $script:UI.VidPanelConvert; Resize = $script:UI.VidPanelResize
        Split = $script:UI.VidPanelSplit; Combine = $script:UI.VidPanelCombine
        ToMkv = $script:UI.VidPanelToMkv; Tools = $script:UI.VidPanelTools
    }
    $script:VideoTabs = $tabs
    foreach ($pair in @(@('VidTabConvert','Convert'), @('VidTabResize','Resize'), @('VidTabSplit','Split'),
                        @('VidTabCombine','Combine'), @('VidTabToMkv','ToMkv'), @('VidTabTools','Tools'))) {
        $btn = $script:UI[$pair[0]]; $key = $pair[1]
        $btn.Tag = $key
        $btn.Add_Checked({ param($s, $e)
            foreach ($k in $script:VideoTabs.Keys) { $script:VideoTabs[$k].Visibility = 'Collapsed' }
            $script:VideoTabs[[string]$s.Tag].Visibility = 'Visible'
        })
    }

    # encoder combos
    foreach ($cb in @($script:UI.VidEncoder, $script:UI.RzEncoder, $script:UI.TmEncoder)) {
        Add-EncoderItems $cb
    }
    foreach ($c in @('aac','ac3','mp3')) { [void]$script:UI.TmAudioCodec.Items.Add($c) }
    $script:UI.TmAudioCodec.SelectedIndex = 0

    # ---- Convert wiring ----
    $script:UI.VidPresetH265.Add_Checked({
        Set-ComboByTag $script:UI.VidEncoder 'x265'
        $script:UI.VidModeBitrate.IsChecked = $true
        $script:UI.VidBitrate.Text = '600k'
    })
    $script:UI.VidPresetAV1.Add_Checked({
        Set-ComboByTag $script:UI.VidEncoder 'svtav1'
        $script:UI.VidModeCrf.IsChecked = $true
        $script:UI.VidCrf.Text = '30'
        $script:UI.VidSvtParams.Text = 'lookahead=0:preset=9'
    })
    $script:UI.VidModeCrf.Add_Checked({     $script:UI.VidCrfRow.Visibility = 'Visible';   $script:UI.VidBitrateRow.Visibility = 'Collapsed' })
    $script:UI.VidModeBitrate.Add_Checked({ $script:UI.VidCrfRow.Visibility = 'Collapsed'; $script:UI.VidBitrateRow.Visibility = 'Visible' })
    $script:UI.VidEncoder.Add_SelectionChanged({
        $enc = Get-ComboTag $script:UI.VidEncoder
        $script:UI.VidSvtRow.Visibility = if ($enc -eq 'svtav1') { 'Visible' } else { 'Collapsed' }
        Update-VideoTargetsText
    })

    $script:UI.VidPresetSave.Add_Click({ Save-EncodePreset 'convert' })
    $script:UI.VidPresetCombo.Add_SelectionChanged({
        $p = $script:UI.VidPresetCombo.SelectedItem
        if ($p -and $p -isnot [string]) {
            Set-ComboByTag $script:UI.VidEncoder ([string]$p.Tag.encoder)
            if ([string]$p.Tag.mode -eq 'crf') { $script:UI.VidModeCrf.IsChecked = $true; $script:UI.VidCrf.Text = [string]$p.Tag.value }
            else { $script:UI.VidModeBitrate.IsChecked = $true; $script:UI.VidBitrate.Text = [string]$p.Tag.value }
            if ($p.Tag.svt) { $script:UI.VidSvtParams.Text = [string]$p.Tag.svt }
        }
    })

    $script:UI.VidStartBtn.Add_Click({
        $targets = Get-JobTargets @('.mkv')
        if (@($targets).Count -eq 0) { Show-Note 'No MKV files in this folder.'; return }
        $enc = Get-ComboTag $script:UI.VidEncoder
        $params = Get-EncodeParams -Encoder $enc -CrfChecked $script:UI.VidModeCrf.IsChecked `
            -CrfText $script:UI.VidCrf.Text -BitrateText $script:UI.VidBitrate.Text -SvtText $script:UI.VidSvtParams.Text
        if (-not $params) { return }
        Start-BatchJob -Title "Convert video ($($params.Label))" -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.EncodeVideo -Params $params -Throttle (Get-EncoderThrottle $enc)
    })

    # ---- Resize wiring ----
    $script:UI.RzPreset1.Add_Checked({ Set-ComboByTag $script:UI.RzEncoder 'x265'; $script:UI.RzModeCrf.IsChecked = $true;     $script:UI.RzCrf.Text = '25';     $script:UI.RzWidth.Text = '1280' })
    $script:UI.RzPreset2.Add_Checked({ Set-ComboByTag $script:UI.RzEncoder 'x265'; $script:UI.RzModeBitrate.IsChecked = $true; $script:UI.RzBitrate.Text = '600k'; $script:UI.RzWidth.Text = '1280' })
    $script:UI.RzPreset3.Add_Checked({ Set-ComboByTag $script:UI.RzEncoder 'svtav1'; $script:UI.RzModeBitrate.IsChecked = $true; $script:UI.RzBitrate.Text = '500k'; $script:UI.RzWidth.Text = '1280' })
    $script:UI.RzModeCrf.Add_Checked({     $script:UI.RzCrfRow.Visibility = 'Visible';   $script:UI.RzBitrateRow.Visibility = 'Collapsed' })
    $script:UI.RzModeBitrate.Add_Checked({ $script:UI.RzCrfRow.Visibility = 'Collapsed'; $script:UI.RzBitrateRow.Visibility = 'Visible' })

    $script:UI.RzStartBtn.Add_Click({
        $targets = Get-JobTargets @('.mkv')
        if (@($targets).Count -eq 0) { Show-Note 'No MKV files in this folder.'; return }
        if ($script:UI.RzWidth.Text -notmatch '^\d{2,5}$') { Show-Note 'Width must be a number, e.g. 1280.'; return }
        $enc = Get-ComboTag $script:UI.RzEncoder
        $params = Get-EncodeParams -Encoder $enc -CrfChecked $script:UI.RzModeCrf.IsChecked `
            -CrfText $script:UI.RzCrf.Text -BitrateText $script:UI.RzBitrate.Text -SvtText 'lookahead=0:preset=9'
        if (-not $params) { return }
        $params.Width = $script:UI.RzWidth.Text.Trim()
        Start-BatchJob -Title "Resize to $($params.Width)px ($($params.Label))" -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.EncodeVideo -Params $params -Throttle (Get-EncoderThrottle $enc)
    })

    # ---- Split wiring ----
    $script:FileUiHooks.Add({ Update-FileCombo $script:UI.SplFile @('.mkv') })
    $script:UI.SplModeSegment.Add_Checked({
        $script:UI.SplStartRow.Visibility = 'Visible'; $script:UI.SplDurationRow.Visibility = 'Visible'
        $script:UI.SplTimeRow.Visibility = 'Collapsed'
        Update-SplitNote
    })
    $script:UI.SplModeTwo.Add_Checked({
        $script:UI.SplStartRow.Visibility = 'Collapsed'; $script:UI.SplDurationRow.Visibility = 'Collapsed'
        $script:UI.SplTimeRow.Visibility = 'Visible'
        Update-SplitNote
    })
    $script:UI.SplMethodCopy.Add_Checked({ Update-SplitNote })
    $script:UI.SplMethodTranscode.Add_Checked({ Update-SplitNote })

    $script:UI.SplStartBtn.Add_Click({
        $file = [string]$script:UI.SplFile.SelectedItem
        if (-not $file) { Show-Note 'Pick an MKV file to split.'; return }
        $item = $script:FileByName[$file]
        $method = if ($script:UI.SplMethodCopy.IsChecked) { 'copy' } else { 'transcode' }
        if ($script:UI.SplModeSegment.IsChecked) {
            if (-not (Test-TimeFormat $script:UI.SplStart.Text) -or -not (Test-TimeFormat $script:UI.SplDuration.Text)) {
                Show-Note 'Times must look like HH:MM:SS or MM:SS (fractions allowed).'; return
            }
            Start-BatchJob -Title "Split segment ($method)" -Items (ConvertTo-JobItems @($item)) `
                -OpBody $script:Ops.SplitSegment `
                -Params @{ Start = $script:UI.SplStart.Text.Trim(); Duration = $script:UI.SplDuration.Text.Trim(); Mode = $method } -Throttle 1
        } else {
            if (-not (Test-TimeFormat $script:UI.SplTime.Text)) {
                Show-Note 'Split time must look like HH:MM:SS or MM:SS (fractions allowed).'; return
            }
            Start-BatchJob -Title "Split into two parts ($method)" -Items (ConvertTo-JobItems @($item)) `
                -OpBody $script:Ops.SplitTwoParts `
                -Params @{ SplitTime = $script:UI.SplTime.Text.Trim(); Mode = $method } -Throttle 1
        }
    })

    # ---- Combine wiring ----
    $script:FileUiHooks.Add({ Update-CombineExtCombo })
    $script:UI.CmbExt.Add_SelectionChanged({ Update-CombineList })
    $script:UI.CmbStartBtn.Add_Click({
        $ext = [string]$script:UI.CmbExt.SelectedItem
        if (-not $ext) { Show-Note 'Pick a file extension to combine.'; return }
        Start-BatchJob -Title "Combine .$ext files" -Items @(New-TaskItem "Combine .$ext") `
            -OpBody $script:Ops.ConcatFiles -Params @{ Ext = $ext } -Throttle 1
    })

    # ---- To MKV wiring ----
    $updateTm = {
        $transcode = [bool]$script:UI.TmMethodTranscode.IsChecked
        $avi = [bool]$script:UI.TmSrcAvi.IsChecked
        $script:UI.TmTranscodeRow.Visibility = if ($transcode) { 'Visible' } else { 'Collapsed' }
        $script:UI.TmAudioRow.Visibility   = if ($transcode -and $avi) { 'Visible' } else { 'Collapsed' }
        $script:UI.TmAudioBrRow.Visibility = if ($transcode -and $avi) { 'Visible' } else { 'Collapsed' }
        Update-VideoTargetsText
    }
    $script:UI.TmMethodCopy.Add_Checked($updateTm)
    $script:UI.TmMethodTranscode.Add_Checked($updateTm)
    $script:UI.TmSrcMp4.Add_Checked($updateTm)
    $script:UI.TmSrcAvi.Add_Checked($updateTm)

    $script:UI.TmStartBtn.Add_Click({
        $src = if ($script:UI.TmSrcAvi.IsChecked) { 'avi' } else { 'mp4' }
        $targets = Get-JobTargets @(".$src")
        if (@($targets).Count -eq 0) { Show-Note "No .$src files in this folder."; return }
        $mode = if ($script:UI.TmMethodTranscode.IsChecked) { 'transcode' } else { 'copy' }
        $params = @{ Source = $src; Mode = $mode }
        $throttle = [int]$script:Settings.throttleMux
        if ($mode -eq 'transcode') {
            if ($script:UI.TmCrf.Text -notmatch '^\d{1,2}$') { Show-Note 'CRF must be a number, e.g. 24.'; return }
            $params.Encoder = Get-ComboTag $script:UI.TmEncoder
            $params.CRF = $script:UI.TmCrf.Text.Trim()
            if ($src -eq 'avi') {
                if ($script:UI.TmAudioBitrate.Text -notmatch '^\d{2,4}$') { Show-Note 'Audio bitrate must be a number of kbps, e.g. 96.'; return }
                $params.AudioCodec = [string]$script:UI.TmAudioCodec.SelectedItem
                $params.AudioBitrate = $script:UI.TmAudioBitrate.Text.Trim()
            }
            $throttle = Get-EncoderThrottle $params.Encoder
        }
        Start-BatchJob -Title "$($src.ToUpper()) to MKV ($mode)" -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.ToMkv -Params $params -Throttle $throttle
    })

    # ---- Tools wiring ----
    $script:UI.CcStartBtn.Add_Click({
        $targets = Get-JobTargets @('.mkv')
        if (@($targets).Count -eq 0) { Show-Note 'No MKV files in this folder.'; return }
        Start-BatchJob -Title 'Remove closed captions' -Items (ConvertTo-JobItems $targets) `
            -OpBody $script:Ops.RemoveCC -Params @{} -Throttle ([int]$script:Settings.throttleMux)
    })
    $script:UI.M3uStartBtn.Add_Click({
        $url = $script:UI.M3uUrl.Text.Trim()
        $name = $script:UI.M3uName.Text.Trim()
        if (-not $url)  { Show-Note 'Enter the M3U8 stream URL.'; return }
        if (-not $name) { Show-Note 'Enter an output file name.'; return }
        $name = $name -replace '[\\/:*?"<>|]', ''
        Start-BatchJob -Title "Download $name.mkv" -Items @(New-TaskItem "$name.mkv") `
            -OpBody $script:Ops.DownloadM3U8 -Params @{ Url = $url; Name = $name } -Throttle 1
    })

    # target-count labels
    $script:FileUiHooks.Add({ Update-VideoTargetsText })
    Update-SplitNote
}

function Select-VideoTab([string]$Name) {
    $btn = $script:UI["VidTab$Name"]
    if ($btn) { $btn.IsChecked = $true }
}

function Update-SplitNote {
    $show = $script:UI.SplModeTwo.IsChecked -and $script:UI.SplMethodTranscode.IsChecked
    $script:UI.SplKeyframeNote.Visibility = if ($show) { 'Visible' } else { 'Collapsed' }
}

function Update-VideoTargetsText {
    if ($script:UI.VidTargetsText) {
        $n = @(Get-JobTargets @('.mkv')).Count
        $script:UI.VidTargetsText.Text = "Will process $n MKV file(s)."
        $script:UI.RzTargetsText.Text  = "Will process $n MKV file(s)."
    }
    if ($script:UI.TmTargetsText) {
        $src = if ($script:UI.TmSrcAvi.IsChecked) { '.avi' } else { '.mp4' }
        $n = @(Get-JobTargets @($src)).Count
        $script:UI.TmTargetsText.Text = "Will process $n $src file(s)."
    }
}

function Update-CombineExtCombo {
    $cb = $script:UI.CmbExt
    $current = [string]$cb.SelectedItem
    $cb.Items.Clear()
    $exts = $script:AllFiles | Group-Object Ext | Where-Object { $_.Count -ge 2 } | ForEach-Object { $_.Name.TrimStart('.') }
    foreach ($e in $exts) { [void]$cb.Items.Add($e) }
    if ($current -and $cb.Items.Contains($current)) { $cb.SelectedItem = $current }
    elseif ($cb.Items.Count -gt 0) { $cb.SelectedIndex = 0 }
    Update-CombineList
}

function Update-CombineList {
    $list = $script:UI.CmbList
    if (-not $list) { return }
    $list.Items.Clear()
    $ext = [string]$script:UI.CmbExt.SelectedItem
    if (-not $ext) { return }
    $files = @($script:AllFiles | Where-Object { $_.Ext -eq ".$ext" } | Sort-Object Name)
    $i = 1
    foreach ($f in $files) {
        [void]$list.Items.Add((New-Text ("{0}.  {1}" -f $i, $f.Name) 'Dim'))
        $i++
    }
}

function Add-EncoderItems([System.Windows.Controls.ComboBox]$Combo) {
    foreach ($e in @(@('H.264 (libx264)', 'x264'), @('H.265 / HEVC (libx265)', 'x265'), @('AV1 (SVT-AV1)', 'svtav1'))) {
        $it = [System.Windows.Controls.ComboBoxItem]::new()
        $it.Content = $e[0]
        $it.Tag = $e[1]
        [void]$Combo.Items.Add($it)
    }
    $Combo.SelectedIndex = 1
}

function Get-ComboTag([System.Windows.Controls.ComboBox]$Combo) {
    if ($Combo.SelectedItem) { return [string]$Combo.SelectedItem.Tag }
    return ''
}

function Set-ComboByTag([System.Windows.Controls.ComboBox]$Combo, [string]$Tag) {
    foreach ($it in $Combo.Items) {
        if ([string]$it.Tag -eq $Tag) { $Combo.SelectedItem = $it; return }
    }
}

function Get-EncoderThrottle([string]$Encoder) {
    if ($Encoder -eq 'svtav1') { return [int]$script:Settings.throttleAV1 }
    return [int]$script:Settings.throttleEncode
}

function Get-EncodeParams {
    param([string]$Encoder, [bool]$CrfChecked, [string]$CrfText, [string]$BitrateText, [string]$SvtText)
    if (-not $Encoder) { Show-Note 'Pick an encoder.'; return $null }
    $params = @{ Encoder = $Encoder }
    if ($Encoder -eq 'svtav1') { $params.SvtParams = $SvtText.Trim() }
    if ($CrfChecked) {
        if ($CrfText.Trim() -notmatch '^\d{1,2}$') { Show-Note 'CRF must be a number between 0 and 63.'; return $null }
        $params.Mode = 'crf'
        $params.CRF = $CrfText.Trim()
        $params.Label = "$Encoder CRF $($params.CRF)"
    } else {
        if ($BitrateText.Trim() -notmatch '^\d+(k|K|m|M)?$') { Show-Note "Bitrate must look like 600k or 1M."; return $null }
        $params.Mode = '2pass'
        $params.Bitrate = $BitrateText.Trim()
        $params.Label = "$Encoder $($params.Bitrate) 2-pass"
    }
    return $params
}

function Save-EncodePreset([string]$Kind) {
    $enc = Get-ComboTag $script:UI.VidEncoder
    $mode = if ($script:UI.VidModeCrf.IsChecked) { 'crf' } else { '2pass' }
    $value = if ($mode -eq 'crf') { $script:UI.VidCrf.Text.Trim() } else { $script:UI.VidBitrate.Text.Trim() }
    $name = Show-InputDialog 'Save preset' 'Preset name:' "$enc $value"
    if (-not $name) { return }
    $script:Presets.Add([pscustomobject]@{
        name = $name; kind = $Kind; encoder = $enc; mode = $mode; value = $value
        svt = $script:UI.VidSvtParams.Text.Trim()
    })
    Save-Presets
    Update-PresetCombo
    Write-UiLog 'Success' "Preset '$name' saved."
    Update-LogView
}

function Update-PresetCombo {
    $cb = $script:UI.VidPresetCombo
    $cb.Items.Clear()
    foreach ($p in $script:Presets | Where-Object { $_.kind -eq 'convert' }) {
        $it = [System.Windows.Controls.ComboBoxItem]::new()
        $it.Content = [string]$p.name
        $it.Tag = $p
        [void]$cb.Items.Add($it)
    }
}
