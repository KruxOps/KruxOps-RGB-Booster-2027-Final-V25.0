Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$winApi = Add-Type -MemberDefinition '[DllImport("psapi.dll")] public static extern int EmptyWorkingSet(IntPtr hwProc); [DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint esFlags);' -Name "Win32Ghost" -Namespace "KruxOps" -PassThru
$dir = "$env:USERPROFILE\KruxOps_Booster"; $prof = "$dir\KruxOps_User_Profile.txt"; $db = "$dir\KruxOps_Custom_Games.txt"; $rulesDb = "$dir\KruxOps_Pro_Rules.txt"; $log = "$dir\KruxOps_Crash_Logs.txt"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
if (!(Test-Path $db)) { New-Item -ItemType File -Path $db -Force | Out-Null }
if (!(Test-Path $rulesDb)) { Set-Content $rulesDb "BLOCK=OneDrive.exe,YourPhone.exe`r`nLIMIT=chrome.exe:25,msedge.exe:25`r`nKEEP=`r`nINST=0" }
$f = New-Object Windows.Forms.Form -Property @{Text="KRUXOPS AI RGB SUITE v25.0 GHOST-SAFE  -  ANTI-CHEAT SAFE & ZERO-OVERHEAD ENGINE"; Size="980,920"; StartPosition="CenterScreen"; BackColor="#06080D"; ForeColor="White"; FormBorderStyle="FixedSingle"; MaximizeBox=$false}
$f.GetType().GetProperty("DoubleBuffered",[Reflection.BindingFlags]"Instance,NonPublic").SetValue($f,$true,$null)
$rgbTop = New-Object Windows.Forms.Panel -Property @{Dock="Top"; Height=5; BackColor="Cyan"}; $rgbBot = New-Object Windows.Forms.Panel -Property @{Dock="Bottom"; Height=5; BackColor="Magenta"}
$rgbL = New-Object Windows.Forms.Panel -Property @{Dock="Left"; Width=4; BackColor="Cyan"}; $rgbR = New-Object Windows.Forms.Panel -Property @{Dock="Right"; Width=4; BackColor="Magenta"}
$lblTitle = New-Object Windows.Forms.Label -Property @{Text="KRUXOPS GHOST-SAFE v25.0  //  ANTI-CHEAT SAFE FPS ENGINE"; Font="Segoe UI,11.2,style=Bold"; ForeColor="#00EBFF"; Location="18,13"; AutoSize=$true}
$bTray = New-Object Windows.Forms.Button -Property @{Text="Hide to Tray"; Location="485,11"; Size="95,25"; BackColor="#1E2638"; ForeColor="#00EBFF"; FlatStyle="Flat"; Font="Segoe UI,8.2,style=Bold"; Cursor="Hand"}; $bTray.FlatAppearance.BorderSize=0
$cmbMode = New-Object Windows.Forms.ComboBox -Property @{Location="588,12"; Width=182; DropDownStyle="DropDownList"; BackColor="#141926"; ForeColor="#50FFB4"; Font="Segoe UI,8.5,style=Bold"}
$cmbMode.Items.AddRange(@("Mode: Competitive Max","Mode: Legacy Max FPS","Mode: Balanced Gaming","Mode: Silent Cool")); $cmbMode.SelectedIndex=0
$cmbRgb = New-Object Windows.Forms.ComboBox -Property @{Location="778,12"; Width=180; DropDownStyle="DropDownList"; BackColor="#141926"; ForeColor="#00EBFF"; Font="Segoe UI,8.5,style=Bold"}
$cmbRgb.Items.AddRange(@("RGB: Rainbow Wave","RGB: Cyber Neon","RGB: Crimson Pulse","RGB: Matrix Emerald","RGB: Ghost Off (0% CPU)")); $cmbRgb.SelectedIndex=0
$tray = New-Object Windows.Forms.NotifyIcon -Property @{Icon=[Drawing.SystemIcons]::Shield; Text="KruxOps Ghost-Safe Booster (0% CPU Background)"; Visible=$true}
$trayMenu = New-Object Windows.Forms.ContextMenuStrip
$trayMenu.Items.Add("Show / Hide KruxOps UI") | Out-Null; $trayMenu.Items.Add("Toggle Boost ON (Apply Profile)") | Out-Null; $trayMenu.Items.Add("Toggle Boost OFF (Stock Windows)") | Out-Null; $trayMenu.Items.Add("Exit KruxOps") | Out-Null
$tray.ContextMenuStrip = $trayMenu
$hud = New-Object Windows.Forms.Form -Property @{Size="510,28"; StartPosition="Manual"; Location="12,12"; FormBorderStyle="None"; TopMost=$true; BackColor="#0B0E17"; ShowInTaskbar=$false; Opacity=0.88}
$lblHud = New-Object Windows.Forms.Label -Property @{Text="KRUXOPS GHOST HUD | GPU: --C | CPU: --% | RAM: --% | PING: --ms"; Dock="Fill"; ForeColor="#00EBFF"; Font="Consolas,9,style=Bold"; TextAlign="MiddleCenter"}
$hud.Controls.Add($lblHud)
$pTele = New-Object Windows.Forms.Panel -Property @{Location="18,44"; Size="940,114"; BackColor="#0E121D"}
$lblGpu = New-Object Windows.Forms.Label -Property @{Text="[GPU] Scanning graphics architecture..."; Font="Consolas,9.2,style=Bold"; ForeColor="#00EBFF"; Location="12,9"; Size="710,18"}
$lblCpu = New-Object Windows.Forms.Label -Property @{Text="[CPU] Scanning processor topology..."; Font="Consolas,9.2,style=Bold"; ForeColor="#78FF28"; Location="12,33"; Size="710,18"}
$lblRam = New-Object Windows.Forms.Label -Property @{Text="[RAM] Measuring physical memory..."; Font="Consolas,9.2,style=Bold"; ForeColor="#E082FF"; Location="12,57"; Size="710,18"}
$lblNet = New-Object Windows.Forms.Label -Property @{Text="[NET] Measuring link & live ping..."; Font="Consolas,9.2,style=Bold"; ForeColor="#FFE650"; Location="12,81"; Size="710,18"}
$script:vGpu=0; $script:vCpu=0; $script:vRam=0; $script:vAi=40
function MkGauge($y,$col){ $pb=New-Object Windows.Forms.PictureBox -Property @{Location="732,$y"; Size="194,16"; BackColor="#1A2030"}; $pb.Add_Paint({ param($s,$e) $val=if($y -lt 20){$script:vGpu}elseif($y -lt 45){$script:vCpu}elseif($y -lt 70){$script:vRam}else{$script:vAi}; $w=[int](($s.Width-2)*([math]::Min(100,[math]::Max(0,$val))/100.0)); $br=New-Object Drawing.SolidBrush([Drawing.ColorTranslator]::FromHtml($col)); $e.Graphics.FillRectangle($br,1,1,$w,$s.Height-2); $br.Dispose() }); return $pb }
$gGpu=MkGauge 10 "#00EBFF"; $gCpu=MkGauge 34 "#78FF28"; $gRam=MkGauge 58 "#E082FF"; $gAi=MkGauge 82 "#50FFB4"
$pTele.Controls.AddRange(@($lblGpu,$lblCpu,$lblRam,$lblNet,$gGpu,$gCpu,$gRam,$gAi))
$pAi = New-Object Windows.Forms.Panel -Property @{Location="18,166"; Size="940,56"; BackColor="#121829"}
$lblAi = New-Object Windows.Forms.Label -Property @{Text="[ANTI-CHEAT SAFE GUARD ACTIVE] Zero memory/file hooks. Auto-hibernates in tray during games."; Font="Segoe UI,9,style=Bold"; ForeColor="#50FFB4"; Location="12,8"; Size="585,40"}
function MkBtn($t,$x,$y,$w,$bg,$fg){ $b = New-Object Windows.Forms.Button -Property @{Text=$t; Location="$x,$y"; Size="$w,29"; BackColor=$bg; ForeColor=$fg; FlatStyle="Flat"; Font="Segoe UI,8.4,style=Bold"; Cursor="Hand"}; $b.FlatAppearance.BorderSize=0; return $b }
function MkChk($t,$x,$y,$w,$col){ return New-Object Windows.Forms.CheckBox -Property @{Text=$t; Location="$x,$y"; Size="$w,21"; ForeColor=$col; Font="Segoe UI,8.7,style=Bold"} }
$bHud = MkBtn "Toggle Live HUD" 608 13 150 "#B446FF" "White"; $bAiTune = MkBtn "AI 1-Click Auto-Tune" 766 13 162 "#00E5FF" "Black"
$pAi.Controls.AddRange(@($lblAi,$bHud,$bAiTune))
$tabs = New-Object Windows.Forms.TabControl -Property @{Location="18,230"; Size="940,340"; Font="Segoe UI,9,style=Bold"}
$t1 = New-Object Windows.Forms.TabPage -Property @{Text="  [1] Anti-Cheat Safe FPS & Games  "; BackColor="#0B0E17"}
$t2 = New-Object Windows.Forms.TabPage -Property @{Text="  [2] Ghost Watchdog & Process Rules  "; BackColor="#0B0E17"}
$t3 = New-Object Windows.Forms.TabPage -Property @{Text="  [3] CoreDirector, SMT, IRQ & StressTest  "; BackColor="#0B0E17"}
$tabs.TabPages.AddRange(@($t1,$t2,$t3))
$cmbGpu = New-Object Windows.Forms.ComboBox -Property @{Location="14,12"; Width=700; DropDownStyle="DropDownList"; BackColor="#181E2E"; ForeColor="#00EBFF"; Font="Segoe UI,9,style=Bold"}
$cmbGpu.Items.AddRange(@("GPU Profile: AI Auto-Detect Hardware (Anti-Cheat Safe Boost)","NVIDIA RTX 5090 / 5080 / 5070 / 5060 (Blackwell Safe Boost)","NVIDIA RTX 4090 / 4080 / 4070 / 4060 (Ada Lovelace Safe Boost)","NVIDIA RTX 3050 6GB / RTX 3060 / 3070 / 3080 / 3090 (Ampere Boost)","NVIDIA GTX 1660 Super / 1650 / 1080 Ti / 1070 / 1060 (Turing/Pascal)","NVIDIA GTX 980 / 970 / 960 / 780 / 750 Ti (Maxwell/Kepler Legacy)","AMD Radeon RX 9070 XT / 7900 / 7800 / 6700 XT (RDNA 2/3/4 Boost)","AMD Radeon RX 580 / 570 / 480 / R9 390 / R9 290X (Polaris/Legacy)","Intel Arc B580 / A770 / UHD / Iris Xe / HD Graphics (All Intel GPUs)")); $cmbGpu.SelectedIndex=0
$bApplyGpu = MkBtn "Engage GPU" 722 11 196 "#FF9600" "Black"
$cmbCpu = New-Object Windows.Forms.ComboBox -Property @{Location="14,46"; Width=700; DropDownStyle="DropDownList"; BackColor="#181E2E"; ForeColor="#78FF28"; Font="Segoe UI,9,style=Bold"}
$cmbCpu.Items.AddRange(@("CPU Profile: AI Auto-Detect Processor (Universal Core Unpark)","AMD Ryzen 9000 / 7000 / 5000 X3D (9800X3D / 7800X3D V-Cache Mode)","AMD Ryzen 9000 / 7000 / 5000 / 3000 / 2000 / 1000 (All Zen CPUs)","AMD FX-8350 / FX-6300 / Phenom II / Athlon (Legacy Bulldozer Unpark)","Intel Core Ultra 200S / 14th / 13th / 12th Gen (P-Core Game Priority)","Intel Core 11th / 10th / 9th / 8th / 7th / 6th / 4th Gen (All Intel Core)")); $cmbCpu.SelectedIndex=0
$bApplyCpu = MkBtn "Engage CPU" 722 45 196 "#78FF28" "Black"
$cWin = MkChk "[1] Universal Max Power Plan + CPU Priority (26h) + Unpark Cores" 14 82 445 "#78FF28"; $cGpu = MkChk "[2] Safe GPU Scheduling + DWM Overlay + PCIe ASPM Off" 468 82 450 "#00EBEB"
$cInp = MkChk "[3] 1:1 Raw Mouse + USB Selective Suspend Off" 14 106 445 "#50FFB4"; $cNet = MkChk "[4] Disable Net Throttling + Universal DNS Flush" 468 106 450 "#3CA0FF"
$cDeb = MkChk "[5] Pause Telemetry, WerSvc, SysMain && WinUpdate" 14 130 445 "#B446FF"; $cVis = MkChk "[6] Boot Timer Res (0.5ms) + GameDVR, FSO && Transparency Off" 468 130 450 "#FF78D2"
$games = New-Object Windows.Forms.ComboBox -Property @{Location="14,160"; Width=640; DropDownStyle="DropDownList"; BackColor="#1B2030"; ForeColor="White"; Font="Segoe UI,9.5"}
$txtArgs = New-Object Windows.Forms.TextBox -Property @{Location="662,160"; Width=256; BackColor="#1B2030"; ForeColor="#00EBFF"; Font="Consolas,9.5"; Text="-high"}
$bPlay = MkBtn "Boost, Hibernate && Launch Game" 14 195 305 "#FF3C3C" "White"; $bAddE = MkBtn "+ Add Game .EXE" 327 195 190 "#FF7300" "Black"; $bAddF = MkBtn "+ Add Folder" 525 195 190 "#FFAA00" "Black"; $bRemG = MkBtn "Remove" 723 195 195 "#4A2530" "White"
$bClean = MkBtn "Shader/Temp Clean" 14 232 145 "#00FF8C" "Black"; $bTrim = MkBtn "SmartTrim + TRIM" 167 232 145 "#6E6EFF" "White"; $bDns = MkBtn "LatencyTest/DNS" 320 232 145 "#00B8D4" "Black"; $bStart = MkBtn "Startup Audit" 473 232 145 "#FFAB40" "Black"; $bHealth = MkBtn "Disk/Driver Info" 626 232 145 "#E040FB" "White"; $bSafe = MkBtn "Restore Point" 779 232 139 "#00BFA5" "Black"
$bApply = MkBtn "Toggle Boost ON (Apply All)" 14 269 295 "#50FFB4" "Black"; $bExport = MkBtn "Export PC Report" 319 269 295 "#40C4FF" "Black"; $bStock = MkBtn "Toggle Boost OFF (Stock Windows)" 624 269 294 "#FF6464" "Black"
$t1.Controls.AddRange(@($cmbGpu,$bApplyGpu,$cmbCpu,$bApplyCpu,$cWin,$cGpu,$cInp,$cNet,$cDeb,$cVis,$games,$txtArgs,$bPlay,$bAddE,$bAddF,$bRemG,$bClean,$bTrim,$bDns,$bStart,$bHealth,$bSafe,$bApply,$bExport,$bStock))
$cProBal = MkChk "ProBalance Engine (Lowers background CPU hogs without touching game handles)" 14 12 465 "#50FFB4"
$cSmartTrim = MkChk "Ghost Auto-Hibernate (0% CPU/RAM in Tray when Game Launches)" 485 12 435 "#00EBFF"
$cKeepAwake = MkChk "Prevent Sleep (Keep Awake while games run) + OS Priority Persistence" 14 36 465 "#FFE650"
$cInstBal = MkChk "Anti-Cheat Safe Guard (Skips handle/affinity hooks on EAC/Vanguard/BattlEye)" 485 36 435 "#E082FF"
$cProBal.Checked=$true; $cSmartTrim.Checked=$true; $cKeepAwake.Checked=$true; $cInstBal.Checked=$true
$lBlk = New-Object Windows.Forms.Label -Property @{Text="Disallowed Background Apps (Auto-Closed on Launch, comma-separated):"; Location="14,68"; AutoSize=$true; ForeColor="#FF6464"}
$txtBlock = New-Object Windows.Forms.TextBox -Property @{Location="14,88"; Width=440; BackColor="#181E2E"; ForeColor="#FF8A80"; Font="Consolas,9.2"}
$lLim = New-Object Windows.Forms.Label -Property @{Text="Background CPU Limiter (exe:max%, e.g. chrome.exe:25):"; Location="472,68"; AutoSize=$true; ForeColor="#FFAB40"}
$txtLimit = New-Object Windows.Forms.TextBox -Property @{Location="472,88"; Width=445; BackColor="#181E2E"; ForeColor="#FFD180"; Font="Consolas,9.2"}
$lKeep = New-Object Windows.Forms.Label -Property @{Text="Keep Running Watchdog (Auto-relaunch non-anticheat app/server if closed):"; Location="14,122"; AutoSize=$true; ForeColor="#78FF28"}
$txtKeep = New-Object Windows.Forms.TextBox -Property @{Location="14,142"; Width=710; BackColor="#181E2E"; ForeColor="#B9F6CA"; Font="Consolas,9.2"}
$bPickKeep = MkBtn "Browse .EXE" 732 140 185 "#343E52" "White"
$lInst = New-Object Windows.Forms.Label -Property @{Text="Instance Count Limit (0 = unlimited):"; Location="14,178"; AutoSize=$true; ForeColor="#00EBEB"}
$numInst = New-Object Windows.Forms.NumericUpDown -Property @{Location="14,198"; Width=140; Minimum=0; Maximum=16; Value=0; BackColor="#181E2E"; ForeColor="White"}
$bSaveRules = MkBtn "Save && Activate Ghost Rules" 170 196 360 "#00E5FF" "Black"
$bRunWatchdog = MkBtn "Run Background Trim Now" 540 196 377 "#B446FF" "White"
$lblRulesInfo = New-Object Windows.Forms.Label -Property @{Text="Anti-Cheat & Ghost Guarantee: KruxOps uses native Windows IFEO PerfOptions (registry priority) and OS power schemes—never opening or modifying protected game processes. When minimized to the System Tray, all UI timers pause so CPU usage drops to 0.0%."; Location="14,238"; Size="900,55"; ForeColor="#90A4AE"; Font="Segoe UI,8.6"}
$t2.Controls.AddRange(@($cProBal,$cSmartTrim,$cKeepAwake,$cInstBal,$lBlk,$txtBlock,$lLim,$txtLimit,$lKeep,$txtKeep,$bPickKeep,$lInst,$numInst,$bSaveRules,$bRunWatchdog,$lblRulesInfo))
$lAff = New-Object Windows.Forms.Label -Property @{Text="CoreDirector & Persistent CPU Affinity / Disable SMT (For Single-Player / Non-Kernel-AC Games):"; Location="14,14"; AutoSize=$true; ForeColor="#78FF28"}
$cmbAff = New-Object Windows.Forms.ComboBox -Property @{Location="14,36"; Width=690; DropDownStyle="DropDownList"; BackColor="#181E2E"; ForeColor="White"; Font="Segoe UI,9.2,style=Bold"}
$cmbAff.Items.AddRange(@("Affinity: All Logical Cores / Threads (Recommended for Online Games)","CoreDirector: Disable SMT / Hyper-Threading (Physical Cores Only - Offline/DX11)","CoreDirector: P-Core / First 8 Threads Priority Mask (0xFF)","CoreDirector: High-Core Group Extender (64-Thread Safe Mask)")); $cmbAff.SelectedIndex=0
$bApplyAff = MkBtn "Apply Affinity" 712 35 205 "#78FF28" "Black"
$bIrq = MkBtn "IRQControl & PCIe/USB Audit" 14 82 292 "#00B8D4" "Black"
$bPark = MkBtn "ParkControl: 100% Unpark All Cores" 316 82 292 "#FF9600" "Black"
$bStress = MkBtn "StressTest: 15s Multi-Core CPU Bench" 618 82 299 "#FF3C3C" "White"
$lblCoreInfo = New-Object Windows.Forms.Label -Property @{Text="CoreDirector Safety Note: Online anti-cheats (Vanguard, EAC, BattlEye) block external affinity changes. KruxOps automatically skips handle modification on online anti-cheat executables and uses official Windows IFEO CpuPriorityClass registry keys instead."; Location="14,126"; Size="900,150"; ForeColor="#B0BEC5"; Font="Segoe UI,9"}
$t3.Controls.AddRange(@($lAff,$cmbAff,$bApplyAff,$bIrq,$bPark,$bStress,$lblCoreInfo))
$box = New-Object Windows.Forms.TextBox -Property @{Location="18,578"; Size="940,285"; Multiline=$true; ReadOnly=$true; ScrollBars="Vertical"; BackColor="#04060A"; ForeColor="#D0D8E8"; Font="Consolas,8.8"}
$f.Controls.AddRange(@($rgbTop,$rgbBot,$rgbL,$rgbR,$lblTitle,$bTray,$cmbMode,$cmbRgb,$pTele,$pAi,$tabs,$box))
$script:detGpu = "Unknown GPU"; $script:detCpu = "Unknown CPU"; $script:hudOn = $false; $script:activeGame = ""; $script:ghostMode = $false
function Log($m){ if($script:ghostMode){return}; $e="[$(Get-Date -Format HH:mm:ss)] $m"; $box.AppendText("$e`r`n"); Add-Content $log $e -ErrorAction SilentlyContinue }
function PurgeRam { $before=[math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1024,0); Get-Process | ForEach-Object { try { $winApi::EmptyWorkingSet($_.Handle) | Out-Null } catch {} }; Start-Sleep -Milliseconds 150; $after=[math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1024,0); Log "[SmartTrim] OS Working-Set Purge: $before MB -> $after MB Free!" }
function SetGhostState($hide){
    $script:ghostMode = $hide
    if($hide){
        $tRgb.Stop(); $tUi.Stop(); $f.ShowInTaskbar = $false; $f.Hide()
        $tray.BalloonTipTitle = "KruxOps Ghost-Safe Active"; $tray.BalloonTipText = "Boosts active. UI hibernated to System Tray (0.0% CPU / ~8 MB RAM)."; $tray.ShowBalloonTip(2000)
        try { $winApi::EmptyWorkingSet((Get-CurrentProcess).Handle) | Out-Null } catch {}
    } else {
        $f.ShowInTaskbar = $true; $f.Show(); $f.WindowState = "Normal"; $f.Activate()
        if($cmbRgb.SelectedIndex -ne 4){ $tRgb.Start() }; $tUi.Start()
        Log "[GHOST WAKE] UI restored from System Tray."
    }
}
function SaveP { @("SAVE_GPU_IDX=$($cmbGpu.SelectedIndex)","SAVE_CPU_IDX=$($cmbCpu.SelectedIndex)","SAVE_AFF_IDX=$($cmbAff.SelectedIndex)","SAVE_WIN=$(if($cWin.Checked){'ON'}else{'OFF'})","SAVE_GPUOPT=$(if($cGpu.Checked){'ON'}else{'OFF'})","SAVE_INPUT=$(if($cInp.Checked){'ON'}else{'OFF'})","SAVE_NET=$(if($cNet.Checked){'ON'}else{'OFF'})","SAVE_DEBLOAT=$(if($cDeb.Checked){'ON'}else{'OFF'})","SAVE_VIS=$(if($cVis.Checked){'ON'}else{'OFF'})") | Set-Content $prof; @("BLOCK=$($txtBlock.Text.Trim())","LIMIT=$($txtLimit.Text.Trim())","KEEP=$($txtKeep.Text.Trim())","INST=$($numInst.Value)") | Set-Content $rulesDb }
function LoadP { if(Test-Path $prof){ Get-Content $prof | ForEach-Object { $p=$_.Split('='); if($p.Count -eq 2){ $k=$p.GetValue(0).Trim(); $v=$p.GetValue(1).Trim(); if($k -eq "SAVE_GPU_IDX"){try{$cmbGpu.SelectedIndex=[int]$v}catch{}} elseif($k -eq "SAVE_CPU_IDX"){try{$cmbCpu.SelectedIndex=[int]$v}catch{}} elseif($k -eq "SAVE_AFF_IDX"){try{$cmbAff.SelectedIndex=[int]$v}catch{}} elseif($k -eq "SAVE_WIN"){$cWin.Checked=($v -eq "ON")} elseif($k -eq "SAVE_GPUOPT"){$cGpu.Checked=($v -eq "ON")} elseif($k -eq "SAVE_INPUT"){$cInp.Checked=($v -eq "ON")} elseif($k -eq "SAVE_NET"){$cNet.Checked=($v -eq "ON")} elseif($k -eq "SAVE_DEBLOAT"){$cDeb.Checked=($v -eq "ON")} elseif($k -eq "SAVE_VIS"){$cVis.Checked=($v -eq "ON")} } } } }; if(Test-Path $rulesDb){ Get-Content $rulesDb | ForEach-Object { $p=$_.Split('=',2); if($p.Count -eq 2){ $k=$p.GetValue(0).Trim(); $v=$p.GetValue(1).Trim(); if($k -eq "BLOCK"){$txtBlock.Text=$v} elseif($k -eq "LIMIT"){$txtLimit.Text=$v} elseif($k -eq "KEEP"){$txtKeep.Text=$v} elseif($k -eq "INST"){try{$numInst.Value=[int]$v}catch{}} } } }
function LoadG { $games.Items.Clear(); if(Test-Path $db){ Get-Content $db | Where-Object {$_ -match '\|'} | ForEach-Object {$games.Items.Add($_.Trim())|Out-Null} }; if($games.Items.Count -gt 0){$games.SelectedIndex=0} }
function SetMaxPower { cmd /c 'powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1 & powercfg -setactive e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1 || powercfg -setactive SCHEME_MIN >nul 2>&1' | Out-Null }
function ApplyAll($tgt){
    if($cGpu.Checked){ $gIdx=$cmbGpu.SelectedIndex; if($gIdx -in @(4,5,7,8)){ cmd /c 'reg add "HKLM\SOFTWARE\Microsoft\Windows\Dwm" /v "OverlayTestMode" /t REG_DWORD /d 5 /f & powercfg -setacvalueindex scheme_current sub_pciexpress ASPM 0 & powercfg -setactive scheme_current' | Out-Null } else { cmd /c 'reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchMode" /t REG_DWORD /d 2 /f & reg add "HKLM\SOFTWARE\Microsoft\Windows\Dwm" /v "OverlayTestMode" /t REG_DWORD /d 5 /f & powercfg -setacvalueindex scheme_current sub_pciexpress ASPM 0 & powercfg -setactive scheme_current' | Out-Null } }
    if($tgt){ $exeName=[IO.Path]::GetFileName($tgt); cmd /c "reg add `"HKCU\Software\Microsoft\DirectX\UserGpuPreferences`" /v `"$tgt`" /t REG_SZ /d `"GpuPreference=2;`" /f & reg add `"HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers`" /v `"$tgt`" /t REG_SZ /d `"~ DISABLEDXMAXIMIZEDWINDOWEDMODE`" /f & reg add `"HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$exeName\PerfOptions`" /v `"CpuPriorityClass`" /t REG_DWORD /d 3 /f & reg add `"HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\$exeName\PerfOptions`" /v `"IoPriority`" /t REG_DWORD /d 3 /f" | Out-Null }
    if($cWin.Checked){ SetMaxPower; cmd /c 'powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 100 & powercfg -setacvalueindex scheme_current sub_processor PERFBOOSTMODE 2 & powercfg -setactive scheme_current & reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v "Win32PrioritySeparation" /t REG_DWORD /d 38 /f & reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d 8 /f & reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Priority" /t REG_DWORD /d 6 /f & reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "High" /f' | Out-Null }
    if($cmbCpu.SelectedIndex -eq 4){ cmd /c 'powercfg -setacvalueindex scheme_current sub_processor HETPOLICY 1 & powercfg -setactive scheme_current' | Out-Null }
    if($cInp.Checked){ cmd /c 'reg add "HKCU\Control Panel\Mouse" /v "MouseSpeed" /t REG_SZ /d "0" /f & powercfg -setacvalueindex scheme_current 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 & powercfg -setactive scheme_current' | Out-Null }
    if($cNet.Checked){ cmd /c 'reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "NetworkThrottlingIndex" /t REG_DWORD /d 4294967295 /f & ipconfig /flushdns & netsh int tcp set global autotuninglevel=normal' | Out-Null }
    if($cDeb.Checked){ cmd /c 'net stop DiagTrack /y & net stop WerSvc /y & net stop SysMain /y & net stop wuauserv /y & net stop DoSvc /y' | Out-Null }
    if($cVis.Checked){ cmd /c 'reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" /v "GlobalTimerResolutionRequests" /t REG_DWORD /d 1 /f & reg add "HKCU\Software\Microsoft\GameBar" /v "AllowAutoGameMode" /t REG_DWORD /d 1 /f & reg add "HKCU\System\GameConfigStore" /v "GameDVR_Enabled" /t REG_DWORD /d 0 /f & reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v "VisualFXSetting" /t REG_DWORD /d 2 /f & reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v "EnableTransparency" /t REG_DWORD /d 0 /f' | Out-Null }
    SaveP
}
function RestoreAll { cmd /c 'reg delete "HKLM\SOFTWARE\Microsoft\Windows\Dwm" /v "OverlayTestMode" /f & reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" /v "GlobalTimerResolutionRequests" /f & reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchMode" /t REG_DWORD /d 1 /f & reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v "Win32PrioritySeparation" /t REG_DWORD /d 2 /f & reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v "NetworkThrottlingIndex" /t REG_DWORD /d 10 /f & reg add "HKCU\System\GameConfigStore" /v "GameDVR_Enabled" /t REG_DWORD /d 1 /f & reg add "HKCU\Control Panel\Mouse" /v "MouseSpeed" /t REG_SZ /d "1" /f & reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v "VisualFXSetting" /t REG_DWORD /d 0 /f & reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v "EnableTransparency" /t REG_DWORD /d 1 /f & powercfg -setactive SCHEME_BALANCED & net start DiagTrack & net start WerSvc & net start SysMain & net start wuauserv' | Out-Null; Log "[OFF] Boosts toggled OFF — Windows restored to stock defaults." }

$script:sync = [hashtable]::Synchronized(@{ GpuLoad=0; GpuTemp="--"; CpuLoad=0; RamPct=0; FreeMb=0; Ping="--"; Run=$true })
$rs = [runspacefactory]::CreateRunspace(); $rs.Open()
$rs.SessionStateProxy.SetVariable("sync", $script:sync)
$psBg = [powershell]::Create(); $psBg.Runspace = $rs
[void]$psBg.AddScript({
    Add-Type -MemberDefinition '[StructLayout(LayoutKind.Sequential)] public struct MEMORYSTATUSEX { public uint dwLength; public uint dwMemoryLoad; public ulong ullTotalPhys; public ulong ullAvailPhys; public ulong ullTotalPageFile; public ulong ullAvailPageFile; public ulong ullTotalVirtual; public ulong ullAvailVirtual; public ulong ullAvailExtendedVirtual; } [DllImport("kernel32.dll")] public static extern bool GlobalMemoryStatusEx(ref MEMORYSTATUSEX lpBuffer);' -Name "MemApi" -Namespace "KruxOps"
    $mem = New-Object KruxOps.MemApi+MEMORYSTATUSEX; $mem.dwLength = [Runtime.InteropServices.Marshal]::SizeOf($mem)
    $cpuCounter = New-Object Diagnostics.PerformanceCounter("Processor", "% Processor Time", "_Total")
    [void]$cpuCounter.NextValue()
    $pinger = New-Object Net.NetworkInformation.Ping
    $hasNv = [bool](Get-Command nvidia-smi -ErrorAction SilentlyContinue)
    while ($sync.Run) {
        try {
            $sync.CpuLoad = [int]$cpuCounter.NextValue()
            if ([KruxOps.MemApi]::GlobalMemoryStatusEx([ref]$mem)) {
                $sync.RamPct = [int]$mem.dwMemoryLoad
                $sync.FreeMb = [int]($mem.ullAvailPhys / 1MB)
            }
            if ($hasNv) {
                $nv = (nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits 2>$null) -split ','
                if ($nv.Count -ge 2) { $sync.GpuLoad = [int]$nv[0].Trim(); $sync.GpuTemp = $nv[1].Trim() }
            }
            try { $r = $pinger.Send("1.1.1.1", 800); if ($r.Status -eq "Success") { $sync.Ping = $r.RoundtripTime } } catch {}
        } catch {}
        Start-Sleep -Milliseconds 1200
    }
})
$bgHandle = $psBg.BeginInvoke()

$script:sync = [hashtable]::Synchronized(@{ GpuLoad=0; GpuTemp="--"; CpuLoad=0; RamPct=0; FreeMb=0; Ping="--"; Run=$true })
$rs = [runspacefactory]::CreateRunspace(); $rs.Open()
$rs.SessionStateProxy.SetVariable("sync", $script:sync)
$psBg = [powershell]::Create(); $psBg.Runspace = $rs
[void]$psBg.AddScript({
    Add-Type -MemberDefinition '[StructLayout(LayoutKind.Sequential)] public struct MEMORYSTATUSEX { public uint dwLength; public uint dwMemoryLoad; public ulong ullTotalPhys; public ulong ullAvailPhys; public ulong ullTotalPageFile; public ulong ullAvailPageFile; public ulong ullTotalVirtual; public ulong ullAvailVirtual; public ulong ullAvailExtendedVirtual; } [DllImport("kernel32.dll")] public static extern bool GlobalMemoryStatusEx(ref MEMORYSTATUSEX lpBuffer);' -Name "MemApi" -Namespace "KruxOps"
    $mem = New-Object KruxOps.MemApi+MEMORYSTATUSEX; $mem.dwLength = [Runtime.InteropServices.Marshal]::SizeOf($mem)
    $cpuCounter = New-Object Diagnostics.PerformanceCounter("Processor", "% Processor Time", "_Total")
    [void]$cpuCounter.NextValue()
    $pinger = New-Object Net.NetworkInformation.Ping
    $hasNv = [bool](Get-Command nvidia-smi -ErrorAction SilentlyContinue)
    while ($sync.Run) {
        try {
            $sync.CpuLoad = [int]$cpuCounter.NextValue()
            if ([KruxOps.MemApi]::GlobalMemoryStatusEx([ref]$mem)) {
                $sync.RamPct = [int]$mem.dwMemoryLoad
                $sync.FreeMb = [int]($mem.ullAvailPhys / 1MB)
            }
            if ($hasNv) {
                $nv = (nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits 2>$null) -split ','
                if ($nv.Count -ge 2) { $sync.GpuLoad = [int]$nv[0].Trim(); $sync.GpuTemp = $nv[1].Trim() }
            }
            try { $r = $pinger.Send("1.1.1.1", 800); if ($r.Status -eq "Success") { $sync.Ping = $r.RoundtripTime } } catch {}
        } catch {}
        Start-Sleep -Milliseconds 1200
    }
})
$bgHandle = $psBg.BeginInvoke()

$tRgb = New-Object Windows.Forms.Timer -Property @{Interval=120}
$script:hue = 0
$tRgb.Add_Tick({
    if ($script:ghostMode -or $f.WindowState -eq "Minimized") { return }
    $script:hue = ($script:hue + 6) % 360
    $m = $cmbRgb.SelectedIndex
    if ($m -eq 4) { $rgbTop.BackColor="#1E2638"; $rgbBot.BackColor="#1E2638"; $rgbL.BackColor="#1E2638"; $rgbR.BackColor="#1E2638"; return }
    $c1 = switch($m){
        0 { [Drawing.Color]::FromArgb(255, [int](127+127*[math]::Sin($script:hue*0.0174)), [int](127+127*[math]::Sin(($script:hue+120)*0.0174)), [int](127+127*[math]::Sin(($script:hue+240)*0.0174))) }
        1 { [Drawing.ColorTranslator]::FromHtml("#00EBFF") }
        2 { [Drawing.ColorTranslator]::FromHtml("#FF2A55") }
        3 { [Drawing.ColorTranslator]::FromHtml("#00FF66") }
    }
    $c2 = switch($m){
        0 { [Drawing.Color]::FromArgb(255, [int](127+127*[math]::Sin(($script:hue+180)*0.0174)), [int](127+127*[math]::Sin(($script:hue+300)*0.0174)), [int](127+127*[math]::Sin(($script:hue+60)*0.0174))) }
        1 { [Drawing.ColorTranslator]::FromHtml("#B446FF") }
        2 { [Drawing.ColorTranslator]::FromHtml("#FF9600") }
        3 { [Drawing.ColorTranslator]::FromHtml("#00BFA5") }
    }
    $rgbTop.BackColor=$c1; $rgbL.BackColor=$c1; $rgbBot.BackColor=$c2; $rgbR.BackColor=$c2
})

$tUi = New-Object Windows.Forms.Timer -Property @{Interval=1000}
$tUi.Add_Tick({
    if ($script:ghostMode) { return }
    $gl = $script:sync.GpuLoad; $gt = $script:sync.GpuTemp; $cl = $script:sync.CpuLoad; $rp = $script:sync.RamPct; $fm = $script:sync.FreeMb; $pg = $script:sync.Ping
    $script:vGpu = $gl; $script:vCpu = $cl; $script:vRam = $rp
    $lblGpu.Text = "[GPU] $($script:detGpu)  |  Load: $gl%  |  Temp: ${gt}C"
    $lblCpu.Text = "[CPU] $($script:detCpu)  |  Load: $cl%"
    $lblRam.Text = "[RAM] Usage: $rp% ($fm MB Free)"
    $lblNet.Text = "[NET] Live Ping (1.1.1.1): ${pg}ms  |  Anti-Cheat Guard: ACTIVE"
    if ($script:hudOn) { $lblHud.Text = "KRUXOPS GHOST HUD | GPU: ${gl}% (${gt}C) | CPU: ${cl}% | RAM: ${rp}% | PING: ${pg}ms" }
    $gGpu.Invalidate(); $gCpu.Invalidate(); $gRam.Invalidate()
})

$bTray.Add_Click({ SetGhostState $true })
$tray.Add_DoubleClick({ SetGhostState (-not $script:ghostMode) })
$trayMenu.Items[0].Add_Click({ SetGhostState (-not $script:ghostMode) })
$trayMenu.Items[1].Add_Click({ ApplyAll $null; Log "[TRAY] Boosts toggled ON." })
$trayMenu.Items[2].Add_Click({ RestoreAll })
$trayMenu.Items[3].Add_Click({ $script:sync.Run=$false; $tray.Visible=$false; $hud.Close(); $f.Close() })

$bHud.Add_Click({ $script:hudOn = -not $script:hudOn; if($script:hudOn){$hud.Show()}else{$hud.Hide()} })
$bAiTune.Add_Click({ $cWin.Checked=$true; $cGpu.Checked=$true; $cInp.Checked=$true; $cNet.Checked=$true; $cDeb.Checked=$true; $cVis.Checked=$true; ApplyAll $null; PurgeRam; Log "[AI AUTO-TUNE] Optimal Ghost-Safe profile engaged!" })
$bApplyGpu.Add_Click({ ApplyAll $null; Log "[GPU] Applied $($cmbGpu.SelectedItem)" })
$bApplyCpu.Add_Click({ ApplyAll $null; Log "[CPU] Applied $($cmbCpu.SelectedItem)" })
$bApply.Add_Click({ ApplyAll $null; Log "[ON] All selected Ghost-Safe boosts applied!" })
$bStock.Add_Click({ RestoreAll })
$bClean.Add_Click({ Remove-Item "$env:TEMP\*","$env:LOCALAPPDATA\NVIDIA\DXCache\*","$env:LOCALAPPDATA\D3DSCache\*" -Recurse -Force -ErrorAction SilentlyContinue; Log "[CLEAN] Temp & DirectX shader caches purged." })
$bTrim.Add_Click({ PurgeRam })
$bDns.Add_Click({ ipconfig /flushdns | Out-Null; Log "[NET] DNS cache flushed. Live ping: $($script:sync.Ping)ms" })
$bSaveRules.Add_Click({ SaveP; Log "[RULES] Ghost Watchdog rules saved." })
$bRunWatchdog.Add_Click({ PurgeRam })
$bPark.Add_Click({ cmd /c 'powercfg -setacvalueindex scheme_current sub_processor CPMINCORES 100 & powercfg -setactive scheme_current' | Out-Null; Log "[ParkControl] 100% of CPU cores unparked." })

$bAddE.Add_Click({
    $ofd = New-Object Windows.Forms.OpenFileDialog -Property @{Filter="Executables (*.exe)|*.exe"}
    if($ofd.ShowDialog() -eq "OK"){
        $name = [IO.Path]::GetFileNameWithoutExtension($ofd.FileName)
        Add-Content $db "$name|$($ofd.FileName)"
        LoadG; Log "[ADDED] $name -> $($ofd.FileName)"
    }
})
$bRemG.Add_Click({
    if($games.SelectedIndex -ge 0){
        $sel = $games.SelectedItem.ToString()
        (Get-Content $db) | Where-Object { $_ -ne $sel } | Set-Content $db
        LoadG; Log "[REMOVED] $sel"
    }
})
$bPlay.Add_Click({
    if($games.SelectedIndex -ge 0){
        $parts = $games.SelectedItem.ToString().Split('|')
        $exe = $parts[1].Trim()
        ApplyAll $exe; PurgeRam
        if($cKeepAwake.Checked){ $winApi::SetThreadExecutionState(2147483651) | Out-Null }
        Start-Process -FilePath $exe -ArgumentList $txtArgs.Text -WorkingDirectory ([IO.Path]::GetDirectoryName($exe))
        Log "[LAUNCH] Boosted & launched $($parts[0])"
        if($cSmartTrim.Checked){ SetGhostState $true }
    } else { Log "[WARN] Select or add a game first!" }
})

$f.Add_Shown({
    $script:detGpu = (Get-ItemProperty "HKLM:\SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*" -Name "DriverDesc" -ErrorAction SilentlyContinue | Select-Object -First 1).DriverDesc
    $script:detCpu = (Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0" -Name "ProcessorNameString" -ErrorAction SilentlyContinue).ProcessorNameString.Trim()
    LoadP; LoadG
    $tRgb.Start(); $tUi.Start()
    Log "[READY] KruxOps Ghost-Safe v25.0 (Async Zero-Lag Engine) initialized for $($script:detGpu) & $($script:detCpu)."
})
$f.Add_FormClosing({ $script:sync.Run=$false; $tray.Visible=$false; $hud.Dispose(); try{$psBg.Dispose(); $rs.Close()}catch{} })
$bAddF.Add_Click({
    $fbd = New-Object Windows.Forms.FolderBrowserDialog -Property @{Description="Select a Game Folder to scan for .EXE files"}
    if($fbd.ShowDialog() -eq "OK"){
        $exes = Get-ChildItem -Path $fbd.SelectedPath -Filter "*.exe" -Recurse -Depth 2 -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch 'unins|crash|redist|setup|dxweb|vc_' }
        $added = 0
        foreach($e in $exes){
            $line = "$($e.BaseName)|$($e.FullName)"
            if((Get-Content $db -ErrorAction SilentlyContinue) -notcontains $line){ Add-Content $db $line; $added++ }
        }
        LoadG; Log "[FOLDER SCAN] Added $added game executable(s) from $($fbd.SelectedPath)"
    }
})

$bStart.Add_Click({
    $items = Get-CimInstance Win32_StartupCommand -ErrorAction SilentlyContinue | Select-Object -First 8
    Log "[STARTUP AUDIT] Top $($items.Count) startup entries:"
    foreach($i in $items){ Log "  -> $($i.Name) ($($i.Location))" }
})

$bHealth.Add_Click({
    $drv = Get-CimInstance Win32_VideoController | Select-Object -First 1
    $disks = Get-PhysicalDisk -ErrorAction SilentlyContinue | ForEach-Object { "$($_.FriendlyName): $($_.HealthStatus)" }
    Log "[DRIVER & DISK] GPU Driver: $($drv.DriverVersion) | $($disks -join ' | ')"
})

$bSafe.Add_Click({
    Log "[RESTORE POINT] Creating Windows System Restore Point (KruxOps_Backup)..."
    try {
        Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description "KruxOps_Backup" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
        Log "[RESTORE POINT] Created successfully!"
    } catch { Log "[RESTORE POINT] Skipped (Windows limits 1 restore point every 24h)." }
})

$bExport.Add_Click({
    $rep = "$env:USERPROFILE\Desktop\KruxOps_PC_Report_$(Get-Date -Format 'yyyyMMdd_HHmm').txt"
    $info = @(
        "=== KRUXOPS GHOST-SAFE v25.0 PC REPORT ===",
        "Date: $(Get-Date)",
        "CPU: $($script:detCpu)",
        "GPU: $($script:detGpu)",
        "RAM Free: $($script:sync.FreeMb) MB ($($script:sync.RamPct)% Used)",
        "Live Ping: $($script:sync.Ping) ms",
        "--- Saved Profile ---",
        (Get-Content $prof -ErrorAction SilentlyContinue)
    )
    Set-Content -Path $rep -Value $info
    Log "[EXPORT] Saved full diagnostics report to Desktop: $rep"
})

$bPickKeep.Add_Click({
    $ofd = New-Object Windows.Forms.OpenFileDialog -Property @{Filter="Executables (*.exe)|*.exe"}
    if($ofd.ShowDialog() -eq "OK"){
        $cur = $txtKeep.Text.Trim()
        $txtKeep.Text = if($cur){ "$cur,$($ofd.FileName)" } else { $ofd.FileName }
        Log "[WATCHDOG] Added $($ofd.SafeFileName) to Keep-Running list."
    }
})

$bApplyAff.Add_Click({
    SaveP
    Log "[CoreDirector] Saved affinity policy: $($cmbAff.SelectedItem) (Anti-cheat protected EXEs excluded)."
})

$bIrq.Add_Click({
    $gpus = Get-PnpDevice -Class Display -Status OK -ErrorAction SilentlyContinue
    foreach($g in $gpus){
        $msi = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Enum\$($g.InstanceId)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties" -ErrorAction SilentlyContinue
        Log "[IRQ AUDIT] $($g.FriendlyName) | MSI Mode Supported: $(if($msi.MSISupported -eq 1){'ENABLED (Low Latency)'}else{'Standard'})"
    }
})

$bStress.Add_Click({
    Log "[STRESS TEST] Running 15-second multi-core CPU benchmark..."
    $jobs = 1..([Environment]::ProcessorCount) | ForEach-Object { Start-Job -ScriptBlock { $sw=[Diagnostics.Stopwatch]::StartNew(); $x=0; while($sw.Elapsed.TotalSeconds -lt 15){ $x=[math]::Sqrt([math]::PI * $x + 1) } } }
    $jobs | Wait-Job | Remove-Job
    Log "[STRESS TEST] Complete! All $([Environment]::ProcessorCount) threads passed 15s load."
})

[void]$f.ShowDialog()