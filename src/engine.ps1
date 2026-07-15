# BatchAV Studio - async job engine
# Jobs run in a background runspace (optionally fanning out with ForEach-Object -Parallel),
# communicate through thread-safe queues, and are pumped into the UI by a DispatcherTimer.
# Cancellation kills tracked child PIDs and skips files that have not started yet.

# ---- shared state handed to worker runspaces -------------------------------
function New-JobState {
    $s = [hashtable]::Synchronized(@{})
    $s.Log     = [System.Collections.Concurrent.ConcurrentQueue[object]]::new()
    $s.Status  = [System.Collections.Concurrent.ConcurrentQueue[object]]::new()
    $s.Results = [System.Collections.Concurrent.ConcurrentQueue[object]]::new()
    $s.Pids    = [hashtable]::Synchronized(@{})
    $s.Cancel  = $false
    $s.Running = $false
    $s.DryRun  = $false
    $s
}

# ---- helper functions injected into every worker runspace ------------------
$script:WorkerHelpers = @'
function Write-JobLog {
    param($Level, $Message)
    $Global:JobState.Log.Enqueue([pscustomobject]@{ T = (Get-Date).ToString('HH:mm:ss'); Level = [string]$Level; Message = [string]$Message })
}
function Set-FileStatus {
    param($File, $Status, $Detail = '')
    $Global:JobState.Status.Enqueue([pscustomobject]@{ File = [string]$File; Status = [string]$Status; Detail = [string]$Detail })
}
function Add-JobResult {
    param($Kind, $Data)
    $Global:JobState.Results.Enqueue([pscustomobject]@{ Kind = [string]$Kind; Data = $Data })
}
function Ensure-Dir {
    param($Path)
    if (-not $Global:JobState.DryRun) {
        New-Item -ItemType Directory -Path $Path -Force -ErrorAction SilentlyContinue | Out-Null
    }
}
function Format-Timestamp {
    param([double]$TotalSeconds)
    $totalMs = [long][math]::Round($TotalSeconds * 1000)
    $ms  = [int]($totalMs % 1000)
    $tS  = [long][math]::Floor($totalMs / 1000)
    $sec = [int]($tS % 60)
    $tM  = [long][math]::Floor($tS / 60)
    $min = [int]($tM % 60)
    $hr  = [int][math]::Floor($tM / 60)
    '{0:D2}:{1:D2}:{2:D2}.{3:D3}' -f $hr, $min, $sec, $ms
}
function Invoke-Tool {
    # Runs an external tool with PID tracking so Cancel can kill it.
    # -ReadOnly tools (ffprobe) still execute during a dry run; everything else is only logged.
    param(
        [string]$Exe,
        [object[]]$Arguments,
        [switch]$ReadOnly,
        [switch]$Quiet
    )
    $argList = @($Arguments | ForEach-Object { [string]$_ })
    $exeName = [System.IO.Path]::GetFileNameWithoutExtension($Exe)
    $display = ($argList | ForEach-Object { if ($_ -match '[\s"]') { '"' + ($_ -replace '"','\"') + '"' } else { $_ } }) -join ' '
    if ($Global:JobState.DryRun -and -not $ReadOnly) {
        Write-JobLog 'Cmd' "[dry run]  $exeName $display"
        return [pscustomobject]@{ ExitCode = 0; StdOut = ''; StdErr = ''; DryRun = $true }
    }
    if (-not $ReadOnly) { Write-JobLog 'Cmd' "$exeName $display" }
    if (-not (Test-Path -LiteralPath $Exe)) {
        Write-JobLog 'Error' "$exeName not found at '$Exe' - set the path in Settings."
        return [pscustomobject]@{ ExitCode = -1; StdOut = ''; StdErr = "tool not found: $Exe"; DryRun = $false }
    }
    $psi = [System.Diagnostics.ProcessStartInfo]::new()
    $psi.FileName = $Exe
    foreach ($a in $argList) { [void]$psi.ArgumentList.Add($a) }
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.WorkingDirectory = (Get-Location).Path
    try {
        $proc = [System.Diagnostics.Process]::Start($psi)
    } catch {
        Write-JobLog 'Error' "Failed to start $exeName - $($_.Exception.Message)"
        return [pscustomobject]@{ ExitCode = -1; StdOut = ''; StdErr = $_.Exception.Message; DryRun = $false }
    }
    $Global:JobState.Pids[$proc.Id] = $true
    $outTask = $proc.StandardOutput.ReadToEndAsync()
    $errTask = $proc.StandardError.ReadToEndAsync()
    $proc.WaitForExit()
    [void]$Global:JobState.Pids.Remove($proc.Id)
    $res = [pscustomobject]@{ ExitCode = $proc.ExitCode; StdOut = $outTask.Result; StdErr = $errTask.Result; DryRun = $false }
    if ($res.ExitCode -ne 0 -and -not $Quiet -and -not $Global:JobState.Cancel) {
        $tail = (@($res.StdErr -split "`r?`n") | Where-Object { $_ -and $_ -notmatch '^\s*$' } | Select-Object -Last 3) -join '  |  '
        if ($tail) { Write-JobLog 'Error' "$exeName : $tail" }
    }
    $res
}
'@

# ---- worker runspace entry script ------------------------------------------
$script:WorkerScript = @'
param($State, $Items, $Params, $OpBody, $Helpers, $Throttle, $Tools, $WorkDir)
$Global:JobState = $State
try {
    if ($WorkDir -and (Test-Path -LiteralPath $WorkDir)) { Set-Location -LiteralPath $WorkDir }
    . ([scriptblock]::Create($Helpers))
    if ($Throttle -le 1 -or @($Items).Count -le 1) {
        foreach ($item in $Items) {
            if ($State.Cancel) { Set-FileStatus $item.Name 'Cancelled'; continue }
            try {
                & ([scriptblock]::Create($OpBody)) $item $Params $Tools
            } catch {
                Write-JobLog 'Error' ("{0}: {1}" -f $item.Name, $_.Exception.Message)
                Set-FileStatus $item.Name 'Error' $_.Exception.Message
            }
        }
    } else {
        $Items | ForEach-Object -Parallel {
            $item = $_
            $State = $using:State
            $Global:JobState = $State
            if ($using:WorkDir -and (Test-Path -LiteralPath $using:WorkDir)) { Set-Location -LiteralPath $using:WorkDir }
            . ([scriptblock]::Create($using:Helpers))
            if ($State.Cancel) { Set-FileStatus $item.Name 'Cancelled'; return }
            try {
                & ([scriptblock]::Create($using:OpBody)) $item ($using:Params) ($using:Tools)
            } catch {
                Write-JobLog 'Error' ("{0}: {1}" -f $item.Name, $_.Exception.Message)
                Set-FileStatus $item.Name 'Error' $_.Exception.Message
            }
        } -ThrottleLimit $Throttle
    }
} catch {
    $State.Log.Enqueue([pscustomobject]@{ T = (Get-Date).ToString('HH:mm:ss'); Level = 'Error'; Message = "Job failed: $($_.Exception.Message)" })
} finally {
    $State.Running = $false
}
'@

# ---- engine state -----------------------------------------------------------
$script:JobState   = New-JobState
$script:CurrentJob = $null
$script:JobQueue   = [System.Collections.Generic.Queue[object]]::new()
$script:NotifyIcon = $null

function Write-UiLog {
    # Log from the UI thread (uses the same queue so ordering is preserved)
    param($Level, $Message)
    $script:JobState.Log.Enqueue([pscustomobject]@{ T = (Get-Date).ToString('HH:mm:ss'); Level = $Level; Message = [string]$Message })
}

function ConvertTo-JobItems {
    # FileItem (WPF-bound) -> plain hashtables safe to hand to another thread
    param([object[]]$Files)
    @($Files | ForEach-Object {
        @{ Name = $_.Name; FullName = $_.FullName; BaseName = $_.BaseName; Ext = $_.Ext }
    })
}

function New-TaskItem {
    param([string]$Label)
    @{ Name = $Label; FullName = ''; BaseName = $Label; Ext = '' }
}

function Start-BatchJob {
    <#
      Queues or starts a job.
        Title     - human readable, shown in status bar + log
        Items     - array of hashtables (Name/FullName/BaseName/Ext)
        OpBody    - operation script text: param($Item,$P,$T)
        Params    - hashtable of operation parameters
        Throttle  - max parallel items
        Tag       - identifies the kind of job for OnComplete consumers
        OnComplete- optional scriptblock run on UI thread: param($Results, $Stats)
    #>
    param(
        [string]$Title,
        [object[]]$Items,
        [string]$OpBody,
        [hashtable]$Params = @{},
        [int]$Throttle = 1,
        [string]$Tag = '',
        [scriptblock]$OnComplete = $null
    )
    if (-not $Items -or @($Items).Count -eq 0) {
        Write-UiLog 'Warn' "$Title - nothing to do (no matching files)."
        Update-LogView
        return
    }
    $desc = @{
        Title      = $Title
        Items      = @($Items)
        OpBody     = $OpBody
        Params     = $Params
        Throttle   = [math]::Max(1, $Throttle)
        Tag        = $Tag
        OnComplete = $OnComplete
        WorkDir    = [string]$script:Settings.lastFolder
    }
    if ($script:CurrentJob) {
        $script:JobQueue.Enqueue($desc)
        Write-UiLog 'Info' "Queued: $Title ($(@($Items).Count) item(s)) - will start when the current job finishes."
        foreach ($i in $desc.Items) { Set-UiFileStatus $i.Name 'Queued' '' }
        Update-QueueText
        Update-LogView
        return
    }
    Invoke-JobStart $desc
}

function Invoke-JobStart {
    param($Desc)
    $script:JobState.Cancel  = $false
    $script:JobState.Running = $true
    $script:JobState.DryRun  = [bool]$script:UI.DryRunCheck.IsChecked
    $script:JobState.Pids.Clear()

    $Desc.Stats = @{ Ok = 0; Err = 0; Warn = 0; Cancelled = 0; Skipped = 0; Done = 0 }
    $Desc.ResultList = [System.Collections.Generic.List[object]]::new()
    $Desc.Started = Get-Date
    $script:CurrentJob = $Desc

    foreach ($i in $Desc.Items) { Set-UiFileStatus $i.Name 'Queued' '' }

    $dryTag = if ($script:JobState.DryRun) { '  [DRY RUN]' } else { '' }
    Write-UiLog 'Head' ("=== {0} - {1} item(s){2} ===" -f $Desc.Title, @($Desc.Items).Count, $dryTag)

    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'MTA'
    $rs.Open()
    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    [void]$ps.AddScript($script:WorkerScript)
    [void]$ps.AddArgument($script:JobState)
    [void]$ps.AddArgument($Desc.Items)
    [void]$ps.AddArgument($Desc.Params)
    [void]$ps.AddArgument($Desc.OpBody)
    [void]$ps.AddArgument($script:WorkerHelpers)
    [void]$ps.AddArgument($Desc.Throttle)
    [void]$ps.AddArgument((Get-ToolPaths))
    [void]$ps.AddArgument($Desc.WorkDir)
    $Desc.PowerShell = $ps
    $Desc.Runspace   = $rs
    $Desc.Handle     = $ps.BeginInvoke()

    # status bar
    $script:UI.StatusText.Text = $Desc.Title
    $script:UI.StatusDot.Fill  = $script:StyleDict['AccentBrush']
    $script:UI.JobProgress.Visibility = 'Visible'
    $script:UI.JobProgress.Maximum = [math]::Max(1, @($Desc.Items).Count)
    $script:UI.JobProgress.Value = 0
    $script:UI.ProgressText.Text = "0 / $(@($Desc.Items).Count)"
    $script:UI.CancelBtn.Visibility = 'Visible'
    Update-QueueText
}

function Cancel-CurrentJob {
    if (-not $script:CurrentJob) { return }
    $script:JobState.Cancel = $true
    Write-UiLog 'Warn' "Cancelling '$($script:CurrentJob.Title)' - stopping running processes..."
    foreach ($procId in @($script:JobState.Pids.Keys)) {
        try { Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue } catch { }
    }
    # also drop anything still waiting in the queue
    if ($script:JobQueue.Count -gt 0) {
        Write-UiLog 'Warn' "Cleared $($script:JobQueue.Count) queued job(s)."
        $script:JobQueue.Clear()
        Update-QueueText
    }
}

function Update-QueueText {
    $script:UI.QueueText.Text = if ($script:JobQueue.Count -gt 0) { "$($script:JobQueue.Count) job(s) queued" } else { '' }
}

function Set-UiFileStatus {
    param([string]$Name, [string]$Status, [string]$Detail = '')
    $item = $script:FileByName[$Name]
    if ($item) {
        $item.Status = $Status
        if ($PSBoundParameters.ContainsKey('Detail')) { $item.Detail = $Detail }
    }
}

# ---- log rendering -----------------------------------------------------------
$script:LogBrushMap = @{
    'Info'    = 'TextDimBrush'
    'Cmd'     = 'TextFaintBrush'
    'Success' = 'SuccessBrush'
    'Warn'    = 'WarnBrush'
    'Error'   = 'ErrorBrush'
    'Head'    = 'AccentBrush'
}

function Add-LogLine {
    param($Entry)
    $tb = [System.Windows.Controls.TextBlock]::new()
    $tb.FontFamily = if ($Entry.Level -eq 'Cmd') { $script:StyleDict['MonoFont'] } else { $script:StyleDict['UiFont'] }
    $tb.FontSize = if ($Entry.Level -eq 'Cmd') { 11.5 } else { 12 }
    if ($Entry.Level -eq 'Head') { $tb.FontWeight = 'SemiBold' }
    $brushKey = $script:LogBrushMap[$Entry.Level]
    if (-not $brushKey) { $brushKey = 'TextDimBrush' }
    $tb.Foreground = $script:StyleDict[$brushKey]
    $tb.Text = "[{0}]  {1}" -f $Entry.T, $Entry.Message
    $tb.TextTrimming = 'CharacterEllipsis'
    $tb.ToolTip = $Entry.Message
    [void]$script:UI.LogList.Items.Add($tb)
    if ($script:UI.LogList.Items.Count -gt 3000) {
        for ($i = 0; $i -lt 500; $i++) { $script:UI.LogList.Items.RemoveAt(0) }
    }
}

function Update-LogView {
    $added = $false
    $entry = $null
    while ($script:JobState.Log.TryDequeue([ref]$entry)) {
        Add-LogLine $entry
        $added = $true
    }
    if ($added -and $script:UI.AutoScrollCheck.IsChecked -and $script:UI.LogList.Items.Count -gt 0) {
        $script:UI.LogList.ScrollIntoView($script:UI.LogList.Items[$script:UI.LogList.Items.Count - 1])
    }
}

# ---- UI pump ------------------------------------------------------------------
$script:TerminalStatuses = @('Completed', 'Error', 'Cancelled', 'Skipped', 'Warning', 'Done')

function Initialize-JobPump {
    $script:JobTimer = [System.Windows.Threading.DispatcherTimer]::new()
    $script:JobTimer.Interval = [timespan]::FromMilliseconds(130)
    $script:JobTimer.Add_Tick({
        try { Update-JobPump } catch { }
    })
    $script:JobTimer.Start()
}

function Update-JobPump {
    Update-LogView

    # results
    $res = $null
    while ($script:JobState.Results.TryDequeue([ref]$res)) {
        if ($script:CurrentJob) { $script:CurrentJob.ResultList.Add($res) }
    }

    # per-file statuses
    $st = $null
    while ($script:JobState.Status.TryDequeue([ref]$st)) {
        Set-UiFileStatus $st.File $st.Status $st.Detail
        if ($script:CurrentJob -and $script:TerminalStatuses -contains $st.Status) {
            $script:CurrentJob.Stats.Done++
            switch ($st.Status) {
                'Completed' { $script:CurrentJob.Stats.Ok++ }
                'Done'      { $script:CurrentJob.Stats.Ok++ }
                'Error'     { $script:CurrentJob.Stats.Err++ }
                'Warning'   { $script:CurrentJob.Stats.Warn++ }
                'Cancelled' { $script:CurrentJob.Stats.Cancelled++ }
                'Skipped'   { $script:CurrentJob.Stats.Skipped++ }
            }
            $script:UI.JobProgress.Value = [math]::Min($script:CurrentJob.Stats.Done, $script:UI.JobProgress.Maximum)
            $script:UI.ProgressText.Text = "{0} / {1}" -f $script:CurrentJob.Stats.Done, @($script:CurrentJob.Items).Count
        }
    }

    # completion
    if ($script:CurrentJob -and -not $script:JobState.Running -and
        $script:JobState.Log.IsEmpty -and $script:JobState.Status.IsEmpty -and $script:JobState.Results.IsEmpty) {
        Complete-CurrentJob
    }
}

function Complete-CurrentJob {
    $job = $script:CurrentJob
    $script:CurrentJob = $null
    try { $job.PowerShell.Dispose() } catch { }
    try { $job.Runspace.Dispose() } catch { }

    $span = (Get-Date) - $job.Started
    $elapsed = if ($span.TotalHours -ge 1) { $span.ToString('hh\:mm\:ss') } else { $span.ToString('mm\:ss') }
    $s = $job.Stats
    $summary = "{0} finished in {1} - {2} ok" -f $job.Title, $elapsed, $s.Ok
    if ($s.Warn -gt 0)      { $summary += ", $($s.Warn) warning(s)" }
    if ($s.Err -gt 0)       { $summary += ", $($s.Err) error(s)" }
    if ($s.Cancelled -gt 0) { $summary += ", $($s.Cancelled) cancelled" }
    if ($s.Skipped -gt 0)   { $summary += ", $($s.Skipped) skipped" }
    $level = if ($s.Err -gt 0) { 'Error' } elseif ($s.Warn -gt 0 -or $s.Cancelled -gt 0) { 'Warn' } else { 'Success' }
    Write-UiLog $level $summary
    Update-LogView

    # status bar back to idle
    $script:UI.StatusText.Text = 'Ready'
    $script:UI.StatusDot.Fill = $script:StyleDict[$(if ($s.Err -gt 0) { 'ErrorBrush' } else { 'SuccessBrush' })]
    $script:UI.JobProgress.Visibility = 'Collapsed'
    $script:UI.ProgressText.Text = ''
    $script:UI.CancelBtn.Visibility = 'Collapsed'

    # completion callback (chapter scans, analyze reports, ...)
    if ($job.OnComplete) {
        try { & $job.OnComplete $job.ResultList $job.Stats } catch { Write-UiLog 'Error' "UI update failed: $($_.Exception.Message)"; Update-LogView }
    }

    # toast when the app is in the background
    if ($script:Settings.notifications -and -not $script:Window.IsActive) {
        Show-Toast "BatchAV Studio" $summary
    }

    # refresh file list so new outputs / completed folders show up
    Refresh-FileList -KeepStatuses

    # next queued job
    if ($script:JobQueue.Count -gt 0 -and -not $script:JobState.Cancel) {
        $next = $script:JobQueue.Dequeue()
        Update-QueueText
        Invoke-JobStart $next
    } else {
        Update-QueueText
    }
}

function Show-Toast {
    param([string]$Title, [string]$Message)
    try {
        if (-not $script:NotifyIcon) {
            Add-Type -AssemblyName System.Windows.Forms
            Add-Type -AssemblyName System.Drawing
            $script:NotifyIcon = [System.Windows.Forms.NotifyIcon]::new()
            $script:NotifyIcon.Icon = [System.Drawing.SystemIcons]::Information
        }
        $script:NotifyIcon.Visible = $true
        $script:NotifyIcon.ShowBalloonTip(4000, $Title, $Message, [System.Windows.Forms.ToolTipIcon]::Info)
    } catch { }
}
