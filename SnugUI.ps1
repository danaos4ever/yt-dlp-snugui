# yt-dlp Download-GUI - PowerShell 5.1 + Windows Forms
# Start: Doppelklick auf SnugUI.bat (oder powershell.exe -STA -File SnugUI.ps1)
param([switch]$SelfTest)

$ErrorActionPreference = 'Stop'

# ---------- STA-Apartment sicherstellen (WinForms braucht STA) ----------
if (-not $SelfTest) {
    if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne [System.Threading.ApartmentState]::STA) {
        Start-Process -FilePath 'powershell.exe' -ArgumentList @(
            '-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-File', ('"{0}"' -f $PSCommandPath)
        )
        exit
    }
}

# ---------- Pfade (alles relativ zum Skriptordner -> portabel) ----------
$script:ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$script:BinDir     = Join-Path $script:ScriptDir 'bin'
$script:YtDlpExe   = Join-Path $script:BinDir 'yt-dlp.exe'
$script:DenoExe    = Join-Path $script:BinDir 'deno.exe'
$script:CookieFile = Join-Path $script:ScriptDir 'cookies.txt'
$script:ConfigPath = Join-Path $script:ScriptDir 'SnugUI.json'
$script:LogFile    = Join-Path $script:ScriptDir 'SnugUI.log'

# ---------- Globale Fehlerfalle: nichts darf spurlos verschwinden ----------
[void][System.AppDomain]::CurrentDomain.add_UnhandledException({
    param($s, $e)
    try {
        Add-Content -LiteralPath $script:LogFile -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '  KRITISCH (Process-Crash): ' + $e.ExceptionObject.ToString()) -Encoding UTF8
    } catch {}
})

# ---------- Konfiguration ----------
function Get-DefaultConfig {
    return [PSCustomObject]@{
        defaultAudioFolder = (Join-Path $script:ScriptDir 'Downloads\Musik')
        defaultVideoFolder = (Join-Path $script:ScriptDir 'Downloads\Videos')
        namingPreset       = 'kanal'
        customTemplate     = ''
        robustMode         = $true
        cookieWarnDays     = 30
        videoResolution    = 'best'
        videoCrfEnabled    = $false
        videoCrf           = 30
        recodeMp4          = $true
    }
}

function Save-Config {
    if (-not $script:Config) { $script:Config = Get-DefaultConfig }
    $script:Config | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $script:ConfigPath -Encoding UTF8
}

function Load-Config {
    $cfg = Get-DefaultConfig
    if (Test-Path -LiteralPath $script:ConfigPath) {
        try {
            $json = Get-Content -Raw -LiteralPath $script:ConfigPath | ConvertFrom-Json
            foreach ($name in $cfg.PSObject.Properties.Name) {
                if ($json.PSObject.Properties.Name -contains $name) {
                    $cfg.$name = $json.$name
                }
            }
        } catch {
            # defekte Config ignorieren -> Defaults verwenden
        }
    } else {
        Save-Config
    }
    return $cfg
}

# ---------- Kommandozeilen-Helfer (PS 5.1: kein ArgumentList -> manuelles Quoting) ----------
function ConvertTo-WinArg([string]$a) {
    if ($null -eq $a) { return '""' }
    if ($a -notmatch '[\s"]') { return $a }
    $escaped = $a -replace '(\\*)"', '$1$1\"'
    $escaped = $escaped -replace '(\\+)$', '$1$1'
    return '"' + $escaped + '"'
}

function Get-OutputTemplate([string]$preset, [string]$custom) {
    switch ($preset) {
        'einfach' { return '%(title)s.%(ext)s' }
        'kanal'   { return '%(channel)s/%(channel)s - %(title)s.%(ext)s' }
        'datum'   { return ((Get-Date -Format 'yyyyMMdd') + '/%(title)s.%(ext)s') }
        'frei'    { if ($custom) { $custom } else { '%(title)s.%(ext)s' } }
        default   { return '%(title)s.%(ext)s' }
    }
}

function New-YtDlpArguments($item) {
    $argList = @()
    $argList += '--cookies';       $argList += $script:CookieFile
    $argList += '-4'
    $argList += '--ffmpeg-location'; $argList += $script:BinDir
    $argList += '--js-runtimes';   $argList += ('deno:' + $script:DenoExe)
    $argList += '--newline'

    if ($item.Mode -eq 'audio') {
        $argList += '-x'
        $argList += '--audio-format';  $argList += 'mp3'
        $argList += '--audio-quality'; $argList += '0'
    } else {
        if ($item.RecodeMp4) {
            $argList += '--recode-video'; $argList += 'mp4'
        }
        if ($item.Resolution -and $item.Resolution -ne 'best') {
            $argList += '-S'; $argList += ('res:' + $item.Resolution)
        }
        if ($item.CrfEnabled) {
            $argList += '--postprocessor-args'
            $argList += ('VideoConvertor:-crf ' + [int]$item.Crf)
        }
    }

    if ($item.Robust) {
        # Erweiterte Client-Liste: android,web zuerst (Robust-Original aus example.txt),
        # tv/visionos/mweb als Fallback, falls YouTube fuer android/web nur SABR-Streams ausspielt (Issue #12482)
        $argList += '--extractor-args'; $argList += 'youtube:player_client=android,web,tv,visionos,mweb'
        $argList += '--retries';        $argList += '50'
    }

    $tpl = Get-OutputTemplate $item.Preset $item.CustomTemplate
    if ($tpl) {
        $argList += '-o'; $argList += $tpl
    }
    $argList += $item.Url
    return ,$argList
}

# ---------- yt-dlp Version (fuer Statusleiste, headless) ----------
function Get-YtDlpVersion {
    if (-not (Test-Path -LiteralPath $script:YtDlpExe)) { return 'bin\yt-dlp.exe nicht gefunden' }
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $script:YtDlpExe
        $psi.Arguments = '--version'
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $p = [System.Diagnostics.Process]::Start($psi)
        $out = $p.StandardOutput.ReadToEnd()
        $null = $p.StandardError.ReadToEnd()
        if (-not $p.WaitForExit(8000)) { try { $p.Kill() } catch {}; return 'Version unbekannt (Timeout)' }
        if ($out.Trim()) { return ('yt-dlp ' + $out.Trim()) }
        return 'yt-dlp'
    } catch {
        return 'yt-dlp (Version nicht ermittelbar)'
    }
}

# ---------- SelfTest: Logik headless pruefen (ohne GUI) ----------
if ($SelfTest) {
    $fail = 0
    function Assert-True($cond, [string]$msg) {
        if (-not $cond) { Write-Host ("FEHLER: " + $msg); $script:failCount++ }
    }
    $script:failCount = 0

    # Quoting
    if ((ConvertTo-WinArg 'a b') -ne '"a b"') { Write-Host 'FEHLER: quoting leerzeichen'; $fail++ }
    if ((ConvertTo-WinArg '%(title)s.%(ext)s') -ne '%(title)s.%(ext)s') { Write-Host 'FEHLER: quoting template'; $fail++ }

    # Templates
    if ((Get-OutputTemplate 'einfach' '') -ne '%(title)s.%(ext)s') { Write-Host 'FEHLER: template einfach'; $fail++ }
    if ((Get-OutputTemplate 'kanal' '') -notmatch '^%\([a-z]+\)s/') { Write-Host 'FEHLER: template kanal'; $fail++ }
    if ((Get-OutputTemplate 'datum' '') -notmatch '^\d{8}/') { Write-Host 'FEHLER: template datum'; $fail++ }
    if ((Get-OutputTemplate 'frei' 'mein/%(title)s.%(ext)s') -ne 'mein/%(title)s.%(ext)s') { Write-Host 'FEHLER: template frei'; $fail++ }

    # Argumente Audio + robust
    $itemA = [PSCustomObject]@{
        Url='https://example.com/watch?v=1'; Mode='audio'; Preset='kanal'; CustomTemplate=''
        Robust=$true; Resolution='best'; CrfEnabled=$false; Crf=30; RecodeMp4=$false
    }
    $a = New-YtDlpArguments $itemA
    foreach ($need in @('--cookies','-4','--ffmpeg-location','--js-runtimes','-x','--audio-format','mp3','--retries','50')) {
        if ($a -notcontains $need) { Write-Host ("FEHLER: audio-args fehlt " + $need); $fail++ }
    }
    if ($a[-1] -ne 'https://example.com/watch?v=1') { Write-Host 'FEHLER: url nicht letztes arg'; $fail++ }

    # Argumente Video mit allen Optionen
    $itemV = [PSCustomObject]@{
        Url='https://example.com/v2'; Mode='video'; Preset='datum'; CustomTemplate=''
        Robust=$false; Resolution='480'; CrfEnabled=$true; Crf=30; RecodeMp4=$true
    }
    $v = New-YtDlpArguments $itemV
    foreach ($need in @('--recode-video','mp4','-S','res:480','--postprocessor-args')) {
        if ($v -notcontains $need) { Write-Host ("FEHLER: video-args fehlt " + $need); $fail++ }
    }
    if ($v -notcontains 'VideoConvertor:-crf 30') { Write-Host 'FEHLER: crf-arg'; $fail++ }

    # Config-Roundtrip in temporärer Datei
    $script:ConfigPath = Join-Path $env:TEMP ('ytgui-selftest-' + [guid]::NewGuid().ToString('N') + '.json')
    $script:Config = Get-DefaultConfig
    $script:Config.cookieWarnDays = 7
    $script:Config.namingPreset = 'datum'
    Save-Config
    $loaded = Load-Config
    if ($loaded.cookieWarnDays -ne 7) { Write-Host 'FEHLER: config roundtrip days'; $fail++ }
    if ($loaded.namingPreset -ne 'datum') { Write-Host 'FEHLER: config roundtrip preset'; $fail++ }
    Remove-Item -LiteralPath $script:ConfigPath -Force -ErrorAction SilentlyContinue

    if ($fail -eq 0) { Write-Host 'SELFTEST OK'; exit 0 }
    else { Write-Host ("SELFTEST FEHLER: " + $fail); exit 1 }
}

# =====================================================================
#  GUI-Teil (PowerShell 5.1, Windows Forms)
# =====================================================================
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# UI-Thread-Fehler mitloggen (ersetzt das bisherige Stummscheiten)
[void][System.Windows.Forms.Application]::add_ThreadException({
    param($s, $e)
    try {
        Add-Content -LiteralPath $script:LogFile -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '  FEHLER (UI-Thread): ' + $e.Exception.ToString()) -Encoding UTF8
    } catch {}
})

$script:Config        = Load-Config
$script:Queue         = New-Object System.Collections.Generic.List[object]
$script:IsRunning     = $false
$script:StopRequested = $false
$script:CanceledCurrent = $false
$script:ShuttingDown  = $false
$script:CurrentProc   = $null
$script:CurrentItem   = $null
$script:Ui            = @{}

$resolutionMap = @('best', '2160', '1440', '1080', '720', '480')
$resolutionLabels = @('Beste verfügbar', '2160p', '1440p', '1080p', '720p', '480p')
$presetMap = @('einfach', 'kanal', 'datum', 'frei')

# ---------- Formular ----------
$form = New-Object System.Windows.Forms.Form
$form.Text = 'yt-dlp Download-GUI'
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$form.ClientSize = New-Object System.Drawing.Size(940, 800)
$form.MinimumSize = New-Object System.Drawing.Size(760, 620)
$form.StartPosition = 'CenterScreen'

$root = New-Object System.Windows.Forms.TableLayoutPanel
$root.Dock = 'Fill'
$root.Padding = New-Object System.Windows.Forms.Padding(8)
$root.ColumnCount = 1
$root.RowCount = 9
foreach ($i in 0..8) { [void]$root.RowStyles.Add((New-Object System.Windows.Forms.RowStyle)) }
# Zeile 5 (Queue) und 7 (Log) skalieren
$root.RowStyles[5].SizeType = [System.Windows.Forms.SizeType]::Percent; $root.RowStyles[5].Height = 42
$root.RowStyles[7].SizeType = [System.Windows.Forms.SizeType]::Percent; $root.RowStyles[7].Height = 58

# ----- Kopfzeile: Titel + Einstellungen -----
$topPanel = New-Object System.Windows.Forms.Panel
$topPanel.Dock = 'Fill'
$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = 'yt-dlp Download-GUI'
$lblTitle.Font = New-Object System.Drawing.Font('Segoe UI', 11, [System.Drawing.FontStyle]::Bold)
$lblTitle.AutoSize = $true
$lblTitle.Location = New-Object System.Drawing.Point(2, 8)
$btnSettings = New-Object System.Windows.Forms.Button
$btnSettings.Text = 'Einstellungen…'
$btnSettings.AutoSize = $true
$btnSettings.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
$btnSettings.Location = New-Object System.Drawing.Point(820, 4)
$topPanel.Controls.Add($lblTitle)
$topPanel.Controls.Add($btnSettings)
$root.Controls.Add($topPanel, 0, 0)

# ----- Gruppe: Modus + Optionen -----
$grpMode = New-Object System.Windows.Forms.GroupBox
$grpMode.Text = 'Modus und Optionen'
$grpMode.Height = 128
$grpMode.Dock = 'Fill'

$rbAudio = New-Object System.Windows.Forms.RadioButton
$rbAudio.Text = 'Audio (MP3)'
$rbAudio.AutoSize = $true
$rbAudio.Checked = $true
$rbAudio.Location = New-Object System.Drawing.Point(12, 22)

$rbVideo = New-Object System.Windows.Forms.RadioButton
$rbVideo.Text = 'Video'
$rbVideo.AutoSize = $true
$rbVideo.Location = New-Object System.Drawing.Point(120, 22)

$lblRes = New-Object System.Windows.Forms.Label
$lblRes.Text = 'Auflösung:'
$lblRes.AutoSize = $true
$lblRes.Location = New-Object System.Drawing.Point(12, 56)

$cmbResolution = New-Object System.Windows.Forms.ComboBox
$cmbResolution.DropDownStyle = 'DropDownList'
$cmbResolution.Location = New-Object System.Drawing.Point(84, 52)
$cmbResolution.Width = 130
foreach ($l in $resolutionLabels) { [void]$cmbResolution.Items.Add($l) }
$initResIdx = [array]::IndexOf($resolutionMap, [string]$script:Config.videoResolution)
if ($initResIdx -lt 0) { $initResIdx = 0 }
$cmbResolution.SelectedIndex = $initResIdx

$chkRecode = New-Object System.Windows.Forms.CheckBox
$chkRecode.Text = 'In MP4 konvertieren'
$chkRecode.AutoSize = $true
$chkRecode.Checked = [bool]$script:Config.recodeMp4
$chkRecode.Location = New-Object System.Drawing.Point(230, 54)

$chkCrf = New-Object System.Windows.Forms.CheckBox
$chkCrf.Text = 'Manuelle Kompression (CRF)'
$chkCrf.AutoSize = $true
$chkCrf.Checked = [bool]$script:Config.videoCrfEnabled
$chkCrf.Location = New-Object System.Drawing.Point(400, 54)

$numCrf = New-Object System.Windows.Forms.NumericUpDown
$numCrf.Minimum = 0; $numCrf.Maximum = 51
$numCrf.Value = [Math]::Min(51, [Math]::Max(0, [int]$script:Config.videoCrf))
$numCrf.Location = New-Object System.Drawing.Point(590, 52)
$numCrf.Width = 60

$chkRobust = New-Object System.Windows.Forms.CheckBox
$chkRobust.Text = 'Robust-Modus (mehr Retries, Android-Player)'
$chkRobust.AutoSize = $true
$chkRobust.Checked = [bool]$script:Config.robustMode
$chkRobust.Location = New-Object System.Drawing.Point(12, 90)

foreach ($c in @($rbAudio, $rbVideo, $lblRes, $cmbResolution, $chkRecode, $chkCrf, $numCrf, $chkRobust)) {
    $grpMode.Controls.Add($c)
}
$root.Controls.Add($grpMode, 0, 1)

# ----- Gruppe: Quellen -----
$grpQuelle = New-Object System.Windows.Forms.GroupBox
$grpQuelle.Text = 'Quellen (eine URL pro Zeile)'
$grpQuelle.Height = 96
$grpQuelle.Dock = 'Fill'

$txtSources = New-Object System.Windows.Forms.TextBox
$txtSources.Multiline = $true
$txtSources.ScrollBars = 'Vertical'
$txtSources.Location = New-Object System.Drawing.Point(12, 20)
$txtSources.Size = New-Object System.Drawing.Size(700, 58)
$txtSources.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

$btnLoadFile = New-Object System.Windows.Forms.Button
$btnLoadFile.Text = 'Aus Datei laden…'
$btnLoadFile.Location = New-Object System.Drawing.Point(724, 20)
$btnLoadFile.Size = New-Object System.Drawing.Size(130, 28)
$btnLoadFile.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right

$grpQuelle.Controls.Add($txtSources)
$grpQuelle.Controls.Add($btnLoadFile)
$root.Controls.Add($grpQuelle, 0, 2)

# ----- Gruppe: Ziel + Namensschema -----
$grpZiel = New-Object System.Windows.Forms.GroupBox
$grpZiel.Text = 'Ziel und Dateinamen'
$grpZiel.Height = 92
$grpZiel.Dock = 'Fill'

$lblTarget = New-Object System.Windows.Forms.Label
$lblTarget.Text = 'Zielordner:'
$lblTarget.AutoSize = $true
$lblTarget.Location = New-Object System.Drawing.Point(12, 26)

$txtTarget = New-Object System.Windows.Forms.TextBox
$txtTarget.Location = New-Object System.Drawing.Point(90, 22)
$txtTarget.Width = 640
$txtTarget.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right

$btnBrowse = New-Object System.Windows.Forms.Button
$btnBrowse.Text = 'Durchsuchen…'
$btnBrowse.Location = New-Object System.Drawing.Point(742, 20)
$btnBrowse.Size = New-Object System.Drawing.Size(110, 26)
$btnBrowse.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right

$lblNaming = New-Object System.Windows.Forms.Label
$lblNaming.Text = 'Namensschema:'
$lblNaming.AutoSize = $true
$lblNaming.Location = New-Object System.Drawing.Point(12, 58)

$cmbNaming = New-Object System.Windows.Forms.ComboBox
$cmbNaming.DropDownStyle = 'DropDownList'
$cmbNaming.Location = New-Object System.Drawing.Point(104, 54)
$cmbNaming.Width = 110
foreach ($l in @('Einfach', 'Kanal', 'Datum', 'Frei')) { [void]$cmbNaming.Items.Add($l) }
$initPresetIdx = [array]::IndexOf($presetMap, [string]$script:Config.namingPreset)
if ($initPresetIdx -lt 0) { $initPresetIdx = 1 }
$cmbNaming.SelectedIndex = $initPresetIdx

$txtTemplate = New-Object System.Windows.Forms.TextBox
$txtTemplate.Location = New-Object System.Drawing.Point(226, 54)
$txtTemplate.Width = 626
$txtTemplate.Text = [string]$script:Config.customTemplate
$txtTemplate.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$txtTemplate.Enabled = ($cmbNaming.SelectedIndex -eq 3)

$grpZiel.Controls.Add($lblTarget); $grpZiel.Controls.Add($txtTarget); $grpZiel.Controls.Add($btnBrowse)
$grpZiel.Controls.Add($lblNaming); $grpZiel.Controls.Add($cmbNaming); $grpZiel.Controls.Add($txtTemplate)
$root.Controls.Add($grpZiel, 0, 3)

# ----- Cookie-Status -----
$lcookie = New-Object System.Windows.Forms.LinkLabel
$lcookie.AutoSize = $true
$lcookie.Margin = New-Object System.Windows.Forms.Padding(4, 6, 4, 6)
$root.Controls.Add($lcookie, 0, 4)

# ----- Warteschlange -----
$queuePanel = New-Object System.Windows.Forms.TableLayoutPanel
$queuePanel.Dock = 'Fill'
$queuePanel.ColumnCount = 2
$queuePanel.RowCount = 1
[void]$queuePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 100)))
[void]$queuePanel.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::AutoSize, 0)))

$lvQueue = New-Object System.Windows.Forms.ListView
$lvQueue.View = 'Details'
$lvQueue.FullRowSelect = $true
$lvQueue.HideSelection = $false
$lvQueue.GridLines = $true
$lvQueue.Dock = 'Fill'
[void]$lvQueue.Columns.Add('#', 40)
[void]$lvQueue.Columns.Add('URL', 560)
[void]$lvQueue.Columns.Add('Status', 110)

$queueButtons = New-Object System.Windows.Forms.FlowLayoutPanel
$queueButtons.Dock = 'Fill'
$queueButtons.FlowDirection = 'TopDown'
$queueButtons.AutoSize = $true
$queueButtons.AutoSizeMode = 'GrowAndShrink'

$btnAdd = New-Object System.Windows.Forms.Button
$btnAdd.Text = 'Zur Warteschlange hinzufügen'
$btnAdd.Width = 200; $btnAdd.Height = 30
$btnRemove = New-Object System.Windows.Forms.Button
$btnRemove.Text = 'Auswahl entfernen'
$btnRemove.Width = 200; $btnRemove.Height = 30
$btnClear = New-Object System.Windows.Forms.Button
$btnClear.Text = 'Liste leeren'
$btnClear.Width = 200; $btnClear.Height = 30

foreach ($b in @($btnAdd, $btnRemove, $btnClear)) { [void]$queueButtons.Controls.Add($b) }

$queuePanel.Controls.Add($lvQueue, 0, 0)
$queuePanel.Controls.Add($queueButtons, 1, 0)
$root.Controls.Add($queuePanel, 0, 5)

# ----- Aktionen + Fortschritt -----
$actionPanel = New-Object System.Windows.Forms.FlowLayoutPanel
$actionPanel.Dock = 'Fill'
$actionPanel.WrapContents = $false

$btnStart = New-Object System.Windows.Forms.Button
$btnStart.Text = 'Download starten'
$btnStart.Width = 140; $btnStart.Height = 32
$btnStop = New-Object System.Windows.Forms.Button
$btnStop.Text = 'Stopp'
$btnStop.Width = 90; $btnStop.Height = 32
$btnStop.Enabled = $false
$btnRemoveDone = New-Object System.Windows.Forms.Button
$btnRemoveDone.Text = 'Fertige entfernen'
$btnRemoveDone.Width = 140; $btnRemoveDone.Height = 32

$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.Width = 420; $progressBar.Height = 24

foreach ($c in @($btnStart, $btnStop, $btnRemoveDone, $progressBar)) { [void]$actionPanel.Controls.Add($c) }
$root.Controls.Add($actionPanel, 0, 6)

# ----- Log -----
$grpLog = New-Object System.Windows.Forms.GroupBox
$grpLog.Text = 'Log'
$grpLog.Dock = 'Fill'

$txtLog = New-Object System.Windows.Forms.TextBox
$txtLog.Multiline = $true
$txtLog.ReadOnly = $true
$txtLog.ScrollBars = 'Vertical'
$txtLog.WordWrap = $false
$txtLog.BackColor = [System.Drawing.Color]::White
$txtLog.Dock = 'Fill'

$grpLog.Controls.Add($txtLog)
$root.Controls.Add($grpLog, 0, 7)

# ----- Statusleiste -----
$statusStrip = New-Object System.Windows.Forms.StatusStrip
$lblVersion = New-Object System.Windows.Forms.ToolStripStatusLabel
$lblVersion.Text = 'yt-dlp: …'
$lblQueueCount = New-Object System.Windows.Forms.ToolStripStatusLabel
$lblQueueCount.Spring = $true
$lblQueueCount.TextAlign = [System.Drawing.ContentAlignment]::MiddleRight
$lblQueueCount.Text = ''
[void]$statusStrip.Items.Add($lblVersion)
[void]$statusStrip.Items.Add($lblQueueCount)

$form.Controls.Add($root)
$form.Controls.Add($statusStrip)

# ---------- UI-Helfer ----------
function Write-Log([string]$text) {
    try {
        Add-Content -LiteralPath $script:LogFile -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '  ' + $text) -Encoding UTF8
    } catch {}
    $tb = $script:Ui.LogBox
    if ($null -eq $tb) { return }
    if ($tb.TextLength -gt 400000) {
        $tb.Text = $tb.Text.Substring(200000)
    }
    $tb.AppendText($text + [Environment]::NewLine)
}

function Update-QueueCountLabel {
    $total = $script:Queue.Count
    $waiting = 0; $done = 0
    foreach ($it in $script:Queue) {
        if ($it.Status -eq 'wartend') { $waiting++ }
        elseif ($it.Status -ne 'läuft') { $done++ }
    }
    $script:Ui.QueueCountLabel.Text = ('{0} wartend · {1} gesamt' -f $waiting, $total)
}

function Update-RunButtons {
    $script:Ui.StartButton.Enabled = (-not $script:IsRunning)
    $script:Ui.StopButton.Enabled = ($null -ne $script:CurrentProc)
}

function Refresh-CookieStatus {
    $ll = $script:Ui.CookieLink
    if (Test-Path -LiteralPath $script:CookieFile) {
        $days = [int](((Get-Date) - (Get-Item -LiteralPath $script:CookieFile).LastWriteTime).TotalDays)
        $warn = [int]$script:Config.cookieWarnDays
        if ($days -ge $warn) {
            $ll.Text = ('ACHTUNG: cookies.txt ist {0} Tage alt (Schwellwert {1}) – bitte neu exportieren' -f $days, $warn)
            $ll.LinkColor = [System.Drawing.Color]::Firebrick
        } else {
            $ll.Text = ('cookies.txt · zuletzt vor {0} Tag/Tagen aktualisiert (Klick öffnet den Ordner)' -f $days)
            $ll.LinkColor = [System.Drawing.Color]::Green
        }
    } else {
        $ll.Text = 'ACHTUNG: cookies.txt fehlt im Skriptordner – Downloads können scheitern'
        $ll.LinkColor = [System.Drawing.Color]::Firebrick
    }
}

function Sync-ConfigFromUi {
    $script:Config.namingPreset    = $presetMap[$script:Ui.NamingCombo.SelectedIndex]
    $script:Config.customTemplate  = $script:Ui.TemplateBox.Text
    $script:Config.robustMode      = [bool]$script:Ui.RobustCheck.Checked
    $script:Config.videoResolution = $resolutionMap[[Math]::Max(0, $script:Ui.ResolutionCombo.SelectedIndex)]
    $script:Config.videoCrfEnabled = [bool]$script:Ui.CrfCheck.Checked
    $script:Config.videoCrf        = [int]$script:Ui.CrfNumeric.Value
    $script:Config.recodeMp4       = [bool]$script:Ui.RecodeCheck.Checked
    Save-Config
}

function Update-ModeUi {
    $isVideo = $script:Ui.VideoRadio.Checked
    foreach ($c in @($script:Ui.ResolutionLabel, $script:Ui.ResolutionCombo, $script:Ui.RecodeCheck, $script:Ui.CrfCheck, $script:Ui.CrfNumeric)) {
        $c.Enabled = $isVideo
    }
    if (-not $isVideo) {
        $script:Ui.CrfNumeric.Enabled = $false
    } else {
        $script:Ui.CrfNumeric.Enabled = [bool]$script:Ui.CrfCheck.Checked
    }
}

function Get-CurrentTargetDir {
    $t = $script:Ui.TargetBox.Text.Trim()
    if (-not $t) {
        if ($script:Ui.VideoRadio.Checked) { $t = [string]$script:Config.defaultVideoFolder }
        else { $t = [string]$script:Config.defaultAudioFolder }
    }
    return $t
}

function Add-QueueRow($item) {
    $row = New-Object System.Windows.Forms.ListViewItem([string]$script:Queue.Count)
    [void]$row.SubItems.Add($item.Url)
    [void]$row.SubItems.Add($item.Status)
    $row.Tag = $item
    [void]$script:Ui.QueueList.Items.Add($row)
}

function Update-QueueRowStatus($item) {
    foreach ($row in $script:Ui.QueueList.Items) {
        if ($row.Tag -eq $item) { $row.SubItems[2].Text = $item.Status; break }
    }
}

function Renumber-QueueRows {
    $i = 0
    foreach ($row in $script:Ui.QueueList.Items) {
        $i++
        $row.SubItems[0].Text = [string]$i
    }
}

function Add-SourcesFromText([string]$text) {
    $added = 0
    foreach ($line in ($text -split "`r?`n")) {
        $t = $line.Trim()
        if (-not $t) { continue }
        if ($t.StartsWith('#')) { continue }
        $item = [PSCustomObject]@{
            Url            = $t
            Status         = 'wartend'
            Mode           = $(if ($script:Ui.VideoRadio.Checked) { 'video' } else { 'audio' })
            TargetDir      = (Get-CurrentTargetDir)
            Preset         = $presetMap[$script:Ui.NamingCombo.SelectedIndex]
            CustomTemplate = $script:Ui.TemplateBox.Text
            Robust         = [bool]$script:Ui.RobustCheck.Checked
            Resolution     = $resolutionMap[[Math]::Max(0, $script:Ui.ResolutionCombo.SelectedIndex)]
            CrfEnabled     = [bool]$script:Ui.CrfCheck.Checked
            Crf            = [int]$script:Ui.CrfNumeric.Value
            RecodeMp4      = [bool]$script:Ui.RecodeCheck.Checked
        }
        $script:Queue.Add($item)
        Add-QueueRow $item
        $added++
    }
    if ($added -gt 0) {
        Write-Log ('{0} Quelle(n) zur Warteschlange hinzugefügt.' -f $added)
        Update-QueueCountLabel
    }
    return $added
}

# ---------- Download-Ausführung ----------
function Handle-OutputLine([string]$line) {
    try {
        if ($script:ShuttingDown) { return }
        Write-Log $line
        if ($line -match '\[download\]\s+(\d+(?:[.,]\d+)?)%') {
            $pct = [double]($Matches[1] -replace ',', '.')
            $script:Ui.ProgressBar.Value = [int][Math]::Min(100, [Math]::Max(0, $pct))
        }
    } catch {
        try { Write-Log ('FEHLER bei Ausgabezeile: ' + $_.Exception.Message) } catch {}
    }
}

function Finalize-CurrentDownload([int]$exitCode) {
    $item = $script:CurrentItem
    if ($null -ne $item) {
        if ($script:CanceledCurrent) {
            $item.Status = 'abgebrochen'
            Write-Log ('Abgebrochen: ' + $item.Url)
        } elseif ($exitCode -eq 0) {
            $item.Status = 'fertig'
            Write-Log ('Fertig (Exit 0): ' + $item.Url)
        } else {
            $item.Status = 'Fehler'
            Write-Log ('FEHLER: Exit-Code ' + $exitCode + ' bei ' + $item.Url)
        }
        Update-QueueRowStatus $item
    }
    try { if ($null -ne $script:CurrentProc) { $script:CurrentProc.Dispose() } } catch {}
    $script:CurrentProc = $null
    $script:CurrentItem = $null
    $script:CanceledCurrent = $false
    Update-QueueCountLabel
    Update-RunButtons
}

function Start-DownloadItem($item) {
    if (-not (Test-Path -LiteralPath $script:YtDlpExe)) {
        Write-Log 'FEHLER: bin\yt-dlp.exe nicht gefunden – Abbruch.'
        $script:IsRunning = $false
        Update-RunButtons
        return
    }
    try {
        if (-not (Test-Path -LiteralPath $item.TargetDir)) {
            New-Item -ItemType Directory -Path $item.TargetDir -Force | Out-Null
        }
    } catch {
        Write-Log ('FEHLER: Zielordner nicht anlegbar: ' + $_.Exception.Message)
        $item.Status = 'Fehler'
        Update-QueueRowStatus $item
        return
    }

    Write-Log ('=== [{0}] {1} ===' -f (Get-Date -Format 'HH:mm:ss'), $item.Url)

    try {
        $argList = New-YtDlpArguments $item
        $cliArgs = (@($argList | ForEach-Object { ConvertTo-WinArg $_ }) -join ' ')
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $script:YtDlpExe
        $psi.Arguments = $cliArgs
        $psi.WorkingDirectory = $item.TargetDir
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
        $psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
        # bin-Ordner vor PATH: doppelte Absicherung für ffmpeg/ffprobe/deno
        $psi.EnvironmentVariables['Path'] = ($script:BinDir + ';' + $env:Path)

        $proc = New-Object System.Diagnostics.Process
        $proc.StartInfo = $psi

        $item.Status = 'läuft'
        Update-QueueRowStatus $item
        $script:ProgressBarReset = $true
        $script:Ui.ProgressBar.Value = 0
        [void]$proc.Start()
        $script:CurrentProc = $proc
        $script:CurrentItem = $item
        # Ausgabe asynchron einlesen und im UI-Timer abarbeiten (Pump-ProcessOutput):
        # keine .NET-Event-Handler, deren ScriptBlock-Aufrufe auf ThreadPool-Threads
        # in dieser PowerShell-Umgebung den Prozess beenden können
        try {
            $script:OutTask = $proc.StandardOutput.ReadLineAsync()
            $script:ErrTask = $proc.StandardError.ReadLineAsync()
        } catch {
            Write-Log ('WARNUNG: Ausgabe kann nicht asynchron gelesen werden: ' + $_.Exception.Message)
            $script:OutTask = $null
            $script:ErrTask = $null
        }
        Update-RunButtons
    } catch {
        Write-Log ('FEHLER beim Start des Downloads: ' + $_.Exception.Message)
        $item.Status = 'Fehler'
        Update-QueueRowStatus $item
        Update-QueueCountLabel
    }
}

function Pump-ProcessOutput {
    $proc = $script:CurrentProc
    if ($null -eq $proc) { return }
    while ($null -ne $script:OutTask -and $script:OutTask.IsCompleted) {
        $t = $script:OutTask
        $line = $null
        try { $line = $t.Result } catch { $script:OutTask = $null; break }
        if ($null -eq $line) { $script:OutTask = $null; break }
        Handle-OutputLine $line
        try { $script:OutTask = $proc.StandardOutput.ReadLineAsync() } catch { $script:OutTask = $null; break }
    }
    while ($null -ne $script:ErrTask -and $script:ErrTask.IsCompleted) {
        $t = $script:ErrTask
        $line = $null
        try { $line = $t.Result } catch { $script:ErrTask = $null; break }
        if ($null -eq $line) { $script:ErrTask = $null; break }
        Handle-OutputLine $line
        try { $script:ErrTask = $proc.StandardError.ReadLineAsync() } catch { $script:ErrTask = $null; break }
    }
    if ($proc.HasExited -and $null -eq $script:OutTask -and $null -eq $script:ErrTask) {
        $code = 0
        try { $code = [int]$proc.ExitCode } catch {}
        Finalize-CurrentDownload $code
    }
}

function Process-QueueTick {
    try {
        Pump-ProcessOutput
        if (-not $script:IsRunning) { return }
        if ($null -ne $script:CurrentProc) { return }
        if ($script:StopRequested) {
            $script:IsRunning = $false
            Write-Log 'Warteschlange gestoppt.'
            Update-RunButtons
            return
        }
        $next = $null
        foreach ($it in $script:Queue) {
            if ($it.Status -eq 'wartend') { $next = $it; break }
        }
        if ($null -eq $next) {
            $script:IsRunning = $false
            Write-Log 'Warteschlange abgearbeitet.'
            Update-RunButtons
            return
        }
        Start-DownloadItem $next
    } catch {
        Write-Log ('FEHLER in der Warteschlangen-Verarbeitung: ' + $_.Exception.Message)
        $script:IsRunning = $false
        Update-RunButtons
    }
}

# ---------- Event-Handler ----------
$rbAudio.add_CheckedChanged({ if (-not $rbAudio.Checked) { return }; $script:Ui.TargetBox.Text = [string]$script:Config.defaultAudioFolder; Update-ModeUi })
$rbVideo.add_CheckedChanged({ if (-not $rbVideo.Checked) { return }; $script:Ui.TargetBox.Text = [string]$script:Config.defaultVideoFolder; Update-ModeUi })

$cmbResolution.add_SelectedIndexChanged({ Sync-ConfigFromUi })
$chkRecode.add_CheckedChanged({ Sync-ConfigFromUi })
$chkCrf.add_CheckedChanged({ Update-ModeUi; Sync-ConfigFromUi })
$numCrf.add_ValueChanged({ Sync-ConfigFromUi })
$chkRobust.add_CheckedChanged({ Sync-ConfigFromUi })

$cmbNaming.add_SelectedIndexChanged({
    $script:Ui.TemplateBox.Enabled = ($cmbNaming.SelectedIndex -eq 3)
    Sync-ConfigFromUi
})
$txtTemplate.add_Leave({ Sync-ConfigFromUi })

$btnBrowse.add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.SelectedPath = (Get-CurrentTargetDir)
    if ($dlg.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
        $script:Ui.TargetBox.Text = $dlg.SelectedPath
    }
    $dlg.Dispose()
})

$btnAdd.add_Click({
    try {
        if ((Add-SourcesFromText $txtSources.Text) -gt 0) { $txtSources.Clear() }
    } catch {
        Write-Log ('FEHLER beim Hinzufügen: ' + $_.Exception.Message)
        [void][System.Windows.Forms.MessageBox]::Show($form, ('Fehler beim Hinzufügen: ' + $_.Exception.Message), 'Fehler', 'OK', 'Error')
    }
})

$btnLoadFile.add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = 'Textdateien (*.txt)|*.txt|Alle Dateien (*.*)|*.*'
    if ($dlg.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
        try {
            $content = Get-Content -Raw -LiteralPath $dlg.FileName
            Add-SourcesFromText $content
        } catch {
            [void][System.Windows.Forms.MessageBox]::Show($form, ('Datei konnte nicht gelesen werden: ' + $_.Exception.Message), 'Fehler', 'OK', 'Error')
        }
    }
    $dlg.Dispose()
})

$btnRemove.add_Click({
    $toRemove = @()
    foreach ($row in $lvQueue.SelectedItems) {
        if ($row.Tag -ne $script:CurrentItem) { $toRemove += $row }
    }
    foreach ($row in $toRemove) { [void]$lvQueue.Items.Remove($row) }
    # Queue-Liste neu aufbauen (läuft-Eintrag bleibt erhalten)
    $running = @()
    foreach ($row in $lvQueue.Items) { if ($row.Tag -eq $script:CurrentItem) { $running += $row.Tag } }
    $newQueue = New-Object System.Collections.Generic.List[object]
    foreach ($row in $lvQueue.Items) { [void]$newQueue.Add($row.Tag) }
    $script:Queue.Clear()
    foreach ($it in $newQueue) { $script:Queue.Add($it) }
    Renumber-QueueRows
    Update-QueueCountLabel
})

$btnClear.add_Click({
    if ($null -ne $script:CurrentItem) {
        [void][System.Windows.Forms.MessageBox]::Show($form, 'Während eines laufenden Downloads kann die Liste nicht geleert werden.', 'Hinweis', 'OK', 'Information')
        return
    }
    $lvQueue.Items.Clear()
    $script:Queue.Clear()
    Update-QueueCountLabel
})

$btnRemoveDone.add_Click({
    $toRemove = @()
    foreach ($row in $lvQueue.Items) { if ($row.Tag.Status -eq 'fertig') { $toRemove += $row } }
    foreach ($row in $toRemove) { [void]$lvQueue.Items.Remove($row) }
    $newQueue = New-Object System.Collections.Generic.List[object]
    foreach ($row in $lvQueue.Items) { [void]$newQueue.Add($row.Tag) }
    $script:Queue.Clear()
    foreach ($it in $newQueue) { $script:Queue.Add($it) }
    Renumber-QueueRows
    Update-QueueCountLabel
})

$btnStart.add_Click({
    try {
        if ($script:Queue.Count -eq 0) {
            [void][System.Windows.Forms.MessageBox]::Show($form, 'Die Warteschlange ist leer.', 'Hinweis', 'OK', 'Information')
            return
        }
        $hasWaiting = $false
        foreach ($it in $script:Queue) { if ($it.Status -eq 'wartend') { $hasWaiting = $true; break } }
        if (-not $hasWaiting) {
            [void][System.Windows.Forms.MessageBox]::Show($form, 'Keine Einträge mit Status "wartend".', 'Hinweis', 'OK', 'Information')
            return
        }
        $script:IsRunning = $true
        $script:StopRequested = $false
        Update-RunButtons
    } catch {
        Write-Log ('FEHLER beim Start: ' + $_.Exception.Message)
        $script:IsRunning = $false
        Update-RunButtons
        [void][System.Windows.Forms.MessageBox]::Show($form, ('Fehler beim Start: ' + $_.Exception.Message), 'Fehler', 'OK', 'Error')
    }
})

$btnStop.add_Click({
    $script:StopRequested = $true
    if ($null -ne $script:CurrentProc) {
        try {
            $script:CanceledCurrent = $true
            Write-Log ('Breche ab ab: PID ' + $script:CurrentProc.Id + ' (inkl. Kindprozesse)…')
            Start-Process -FilePath 'taskkill.exe' -ArgumentList @('/F', '/T', '/PID', [string]$script:CurrentProc.Id) -WindowStyle Hidden -Wait
        } catch {
            Write-Log ('Stopp fehlgeschlagen: ' + $_.Exception.Message)
        }
    }
})

$lcookie.add_Click({
    if (Test-Path -LiteralPath $script:CookieFile) {
        Start-Process explorer.exe -ArgumentList ('/select,"{0}"' -f $script:CookieFile)
    } else {
        Start-Process explorer.exe -ArgumentList ('"{0}"' -f $script:ScriptDir)
    }
})

$btnSettings.add_Click({
    # Einstellungs-Dialog (modal)
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = 'Einstellungen'
    $dlg.Font = $form.Font
    $dlg.ClientSize = New-Object System.Drawing.Size(560, 250)
    $dlg.FormBorderStyle = 'FixedDialog'
    $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false
    $dlg.StartPosition = 'CenterParent'

    $lblAudioFolder = New-Object System.Windows.Forms.Label
    $lblAudioFolder.Text = 'Musik-Ordner:'
    $lblAudioFolder.AutoSize = $true
    $lblAudioFolder.Location = New-Object System.Drawing.Point(12, 18)
    $txtAudioFolder = New-Object System.Windows.Forms.TextBox
    $txtAudioFolder.Text = [string]$script:Config.defaultAudioFolder
    $txtAudioFolder.Location = New-Object System.Drawing.Point(110, 14)
    $txtAudioFolder.Width = 340
    $btnAudioBrowse = New-Object System.Windows.Forms.Button
    $btnAudioBrowse.Text = '…'
    $btnAudioBrowse.Location = New-Object System.Drawing.Point(458, 13)
    $btnAudioBrowse.Size = New-Object System.Drawing.Size(30, 24)

    $lblVideoFolder = New-Object System.Windows.Forms.Label
    $lblVideoFolder.Text = 'Video-Ordner:'
    $lblVideoFolder.AutoSize = $true
    $lblVideoFolder.Location = New-Object System.Drawing.Point(12, 54)
    $txtVideoFolder = New-Object System.Windows.Forms.TextBox
    $txtVideoFolder.Text = [string]$script:Config.defaultVideoFolder
    $txtVideoFolder.Location = New-Object System.Drawing.Point(110, 50)
    $txtVideoFolder.Width = 340
    $btnVideoBrowse = New-Object System.Windows.Forms.Button
    $btnVideoBrowse.Text = '…'
    $btnVideoBrowse.Location = New-Object System.Drawing.Point(458, 49)
    $btnVideoBrowse.Size = New-Object System.Drawing.Size(30, 24)

    $lblWarnDays = New-Object System.Windows.Forms.Label
    $lblWarnDays.Text = 'Cookie-Warnschwelle (Tage):'
    $lblWarnDays.AutoSize = $true
    $lblWarnDays.Location = New-Object System.Drawing.Point(12, 90)
    $numWarnDays = New-Object System.Windows.Forms.NumericUpDown
    $numWarnDays.Minimum = 1; $numWarnDays.Maximum = 3650
    $numWarnDays.Value = [Math]::Min(3650, [Math]::Max(1, [int]$script:Config.cookieWarnDays))
    $numWarnDays.Location = New-Object System.Drawing.Point(190, 86)
    $numWarnDays.Width = 70

    $lblHint = New-Object System.Windows.Forms.Label
    $lblHint.Text = "Cookie aktualisieren: Chrome-Erweiterung 'Get cookies.txt LOCALLY' nutzen`r`n(Netscape-Format), Datei als cookies.txt (Skriptordner) ersetzen."
    $lblHint.AutoSize = $false
    $lblHint.Location = New-Object System.Drawing.Point(12, 124)
    $lblHint.Size = New-Object System.Drawing.Size(530, 40)
    $lblHint.ForeColor = [System.Drawing.Color]::DimGray

    $btnOk = New-Object System.Windows.Forms.Button
    $btnOk.Text = 'OK'
    $btnOk.DialogResult = 'OK'
    $btnOk.Location = New-Object System.Drawing.Point(360, 190)
    $btnOk.Size = New-Object System.Drawing.Size(85, 28)
    $btnCancel = New-Object System.Windows.Forms.Button
    $btnCancel.Text = 'Abbrechen'
    $btnCancel.DialogResult = 'Cancel'
    $btnCancel.Location = New-Object System.Drawing.Point(453, 190)
    $btnCancel.Size = New-Object System.Drawing.Size(85, 28)

    foreach ($c in @($lblAudioFolder, $txtAudioFolder, $btnAudioBrowse, $lblVideoFolder, $txtVideoFolder, $btnVideoBrowse, $lblWarnDays, $numWarnDays, $lblHint, $btnOk, $btnCancel)) {
        [void]$dlg.Controls.Add($c)
    }

    $btnAudioBrowse.add_Click({
        $f = New-Object System.Windows.Forms.FolderBrowserDialog
        $f.SelectedPath = $txtAudioFolder.Text
        if ($f.ShowDialog($dlg) -eq [System.Windows.Forms.DialogResult]::OK) { $txtAudioFolder.Text = $f.SelectedPath }
        $f.Dispose()
    })
    $btnVideoBrowse.add_Click({
        $f = New-Object System.Windows.Forms.FolderBrowserDialog
        $f.SelectedPath = $txtVideoFolder.Text
        if ($f.ShowDialog($dlg) -eq [System.Windows.Forms.DialogResult]::OK) { $txtVideoFolder.Text = $f.SelectedPath }
        $f.Dispose()
    })

    if ($dlg.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
        $a = $txtAudioFolder.Text.Trim(); $v = $txtVideoFolder.Text.Trim()
        if (-not $a) { $a = [string]$script:Config.defaultAudioFolder }
        if (-not $v) { $v = [string]$script:Config.defaultVideoFolder }
        $script:Config.defaultAudioFolder = $a
        $script:Config.defaultVideoFolder = $v
        $script:Config.cookieWarnDays = [int]$numWarnDays.Value
        Save-Config
        Refresh-CookieStatus
    }
    $dlg.Dispose()
})

$form.add_FormClosing({
    $script:ShuttingDown = $true
    try { Sync-ConfigFromUi } catch {}
    if ($null -ne $script:CurrentProc) {
        try { Start-Process taskkill.exe -ArgumentList @('/F', '/T', '/PID', [string]$script:CurrentProc.Id) -WindowStyle Hidden -Wait } catch {}
    }
})

# ---------- UI-Referenzen für Handler registrieren ----------
$script:Ui.Form = $form
$script:Ui.LogBox = $txtLog
$script:Ui.QueueList = $lvQueue
$script:Ui.QueueCountLabel = $lblQueueCount
$script:Ui.StartButton = $btnStart
$script:Ui.StopButton = $btnStop
$script:Ui.CookieLink = $lcookie
$script:Ui.TargetBox = $txtTarget
$script:Ui.NamingCombo = $cmbNaming
$script:Ui.TemplateBox = $txtTemplate
$script:Ui.RobustCheck = $chkRobust
$script:Ui.ResolutionCombo = $cmbResolution
$script:Ui.ResolutionLabel = $lblRes
$script:Ui.RecodeCheck = $chkRecode
$script:Ui.CrfCheck = $chkCrf
$script:Ui.CrfNumeric = $numCrf
$script:Ui.VideoRadio = $rbVideo
$script:Ui.ProgressBar = $progressBar

# ---------- Startzustand ----------
$txtTarget.Text = [string]$script:Config.defaultAudioFolder
Update-ModeUi
Refresh-CookieStatus
Update-QueueCountLabel
Write-Log ('Skriptordner: ' + $script:ScriptDir)

$lblVersion.Text = Get-YtDlpVersion

# Queue-Timer (steuert Abarbeitung ohne eigenen Thread)
$queueTimer = New-Object System.Windows.Forms.Timer
$queueTimer.Interval = 400
$queueTimer.add_Tick({ Process-QueueTick })
$queueTimer.Start()

[void]$form.ShowDialog()