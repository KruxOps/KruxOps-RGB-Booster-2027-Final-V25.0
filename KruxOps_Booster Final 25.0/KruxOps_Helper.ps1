param([string]$Mode, [string]$Arg1, [string]$Arg2, [string]$Arg3)
$db = "$env:USERPROFILE\KruxOps_Booster\KruxOps_Custom_Games.txt"
if (!(Test-Path $db)) { New-Item -ItemType File -Path $db -Force | Out-Null }

if ($Mode -eq "telemetry") {
    $ram = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1024, 0)
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $cname = ($cpu.Name -replace '\s+', ' ').Trim()
    $cclk = "$($cpu.CurrentClockSpeed)MHz"
    $cload = "$($cpu.LoadPercentage)%"
    $ctemp = "N/A"
    try {
        $t = Get-CimInstance -Namespace root/wmi -ClassName MSAcpi_ThermalZoneTemperature -ErrorAction Stop | Select-Object -First 1
        if ($t) { $ctemp = "$([math]::Round(($t.CurrentTemperature / 10) - 273.15, 0))C" }
    } catch {}
    $gname = (Get-CimInstance Win32_VideoController | Select-Object -First 1).Name
    $gtemp = "N/A"; $gclk = "N/A"; $gload = "N/A"
    if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
        $nv = (nvidia-smi --query-gpu=name,temperature.gpu,clocks.current.graphics,utilization.gpu --format=csv,noheader,nounits 2>$null) | Select-Object -First 1
        if ($nv) {
            $p = $nv -split ','
            $gname = $p[0].Trim(); $gtemp = "$($p[1].Trim())C"; $gclk = "$($p[2].Trim())MHz"; $gload = "$($p[3].Trim())%"
        }
    }
    $net = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
    $spd = if ($net) { $net.LinkSpeed } else { "Offline" }
    $ssid = "Ethernet/Offline"; $sig = "N/A"
    $wlan = netsh wlan show interfaces 2>$null
    if ($wlan) {
        foreach ($line in $wlan) {
            if ($line -match '^\s*SSID\s*:\s*(.+)$') { $ssid = $matches[1].Trim() }
            if ($line -match '^\s*Signal\s*:\s*(.+)$') { $sig = $matches[1].Trim() }
        }
    }
    Write-Output "FREE_RAM_MB=$ram"
    Write-Output "GPU_NAME=$gname"
    Write-Output "GPU_TEMP=$gtemp"
    Write-Output "GPU_CLK=$gclk"
    Write-Output "GPU_LOAD=$gload"
    Write-Output "CPU_NAME=$cname"
    Write-Output "CPU_TEMP=$ctemp"
    Write-Output "CPU_CLK=$cclk"
    Write-Output "CPU_LOAD=$cload"
    Write-Output "NET_SPEED=$spd"
    Write-Output "WIFI_SSID=$ssid"
    Write-Output "WIFI_SIG=$sig"
}
elseif ($Mode -eq "add") {
    $raw = $Arg2.Trim().Trim('"').TrimEnd('\')
    if (!(Test-Path -LiteralPath $raw)) {
        Write-Host "  [!] Path not found: $raw" -ForegroundColor Red
        exit 1
    }
    $appid = ""
    $exePath = $raw
    if (Test-Path -LiteralPath $raw -PathType Container) {
        $folder = Get-Item -LiteralPath $raw
        $parent = $folder.Parent
        if ($parent -and $parent.Name -ieq "common" -and $parent.Parent) {
            $sapps = $parent.Parent.FullName
            Get-ChildItem -LiteralPath $sapps -Filter "appmanifest_*.acf" -ErrorAction SilentlyContinue | ForEach-Object {
                $txt = Get-Content $_.FullName -Raw
                if ($txt -match '"installdir"\s+"([^"]+)"' -and $matches[1] -ieq $folder.Name) {
                    if ($txt -match '"appid"\s+"(\d+)"') { $appid = $matches[1] }
                }
            }
        }
        $exes = Get-ChildItem -LiteralPath $raw -Filter "*.exe" -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notmatch 'Crash|Unity|unins|setup|redist|vc_|dx|helper|overlay|cleanup|report|eac|battleye' } |
            Sort-Object Length -Descending
        if (!$exes) {
            $exes = Get-ChildItem -LiteralPath $raw -Filter "*.exe" -Recurse -ErrorAction SilentlyContinue | Sort-Object Length -Descending
        }
        if ($exes) { $exePath = ($exes | Select-Object -First 1).FullName }
    }
    if (!(Test-Path -LiteralPath $exePath -PathType Leaf)) {
        Write-Host "  [!] No .EXE game file found inside: $raw" -ForegroundColor Red
        exit 1
    }
    $exeFile = [System.IO.Path]::GetFileName($exePath)
    $gname = if ([string]::IsNullOrWhiteSpace($Arg1)) { [System.IO.Path]::GetFileNameWithoutExtension($exePath) } else { $Arg1.Trim() }
    Add-Content -Path $db -Value "$gname|$exePath|$exeFile|$appid" -Encoding ASCII
    Write-Host "  [+] Saved Game : $gname" -ForegroundColor Green
    Write-Host "      Executable : $exePath" -ForegroundColor Cyan
    if ($appid) { Write-Host "      Steam AppID: $appid (Will launch via Steam)" -ForegroundColor Yellow }
}
elseif ($Mode -eq "launch") {
    $tgt = $Arg1.Trim().Trim('"')
    $appid = $Arg2.Trim()
    if (!(Test-Path -LiteralPath $tgt -PathType Leaf)) {
        Write-Host "  [!] Game executable not found: $tgt" -ForegroundColor Red
        exit 1
    }
    $wdir = [System.IO.Path]::GetDirectoryName($tgt)
    $procName = [System.IO.Path]::GetFileNameWithoutExtension($tgt)
    if ($appid -match '^\d+$') {
        Write-Host "  [+] Launching via Steam (AppID $appid)..." -ForegroundColor Green
        Start-Process "explorer.exe" -ArgumentList "steam://rungameid/$appid"
    } else {
        Write-Host "  [+] Launching $tgt directly..." -ForegroundColor Green
        Start-Process -FilePath $tgt -WorkingDirectory $wdir
    }
    Start-Sleep -Seconds 15
    Get-Process -Name $procName -ErrorAction SilentlyContinue | ForEach-Object { $_.PriorityClass = 'High' }
}
