<img width="489" height="28" alt="Live Feed Hub" src="https://github.com/user-attachments/assets/36c5dc76-bfd1-477a-b825-f15eb0c6c5c1" />
<img width="963" height="880" alt="KruxOps_RGB_Booster" src="https://github.com/user-attachments/assets/833cef64-b5aa-40e7-9e8b-9ebf2c54a68a" />
# KruxOps AI RGB Suite — Ghost-Safe Edition (v25.0)

An anti-cheat safe Windows 10/11 gaming optimizer, live hardware telemetry monitor, and zero-overhead background resource manager built with PowerShell and Windows Forms.

> **⚠️ DISCLAIMER & "AS-IS" LIABILITY NOTICE**  
> **USE AT YOUR OWN RISK.** This software is provided **"AS IS"**, without warranty of any kind, express or implied. By downloading, running, compiling, or modifying any files in this repository, **you agree that the author is not responsible or liable for anything**—including system instability, BSODs, corrupted Windows settings, data loss, hardware issues, or game/account actions.  
> * Always create a **System Restore Point** (built into Tab 1) before applying system tweaks.  
> * You can revert optimizations at any time using **Toggle Boost OFF (Stock Windows)**.

---

## 🛡️ Privacy & Anti-Cheat Guarantee

* **100% Local & Offline:** Collects, logs, or transmits **zero** personal data, analytics, or hardware IDs. All settings and game lists stay locally in `%USERPROFILE%\KruxOps_Booster\`.
* **Anti-Cheat Safe Guard:** Uses native Windows registry keys (`IFEO PerfOptions`, `Win32PrioritySeparation`, and `powercfg` schemes). **Never** injects DLLs, reads game memory, or modifies protected process handles (safe alongside Vanguard, EAC, and BattlEye).
* **0.0% CPU Tray Hibernation:** Minimizing to the System Tray stops all UI and RGB timers and trims working-set RAM so KruxOps consumes virtually zero CPU/RAM while you play.

---

## 💻 How to Run

### Option 1: Launch via Executable (Recommended)
1. Download **`KruxOps_RGB_Booster.exe`** and **`KruxOps_UI.ps1`** into a dedicated folder (e.g., `C:\Users\<YourName>\KruxOps_Booster`).
2. Right-click **`KruxOps_RGB_Booster.exe`** and select **Run as administrator** (required for power plans, services, and `HKLM` registry tweaks).

### Option 2: Launch via PowerShell (Admin)
Open **PowerShell as Administrator** and run this command from inside your KruxOps folder:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; & ".\KruxOps_UI.ps1"
```

**Or use this auto-locate command** (automatically finds `KruxOps_UI.ps1` anywhere inside your Windows user folder and launches it):
```powershell

Set-ExecutionPolicy Bypass -Scope Process -Force
$found = Get-ChildItem -Path "C:\Users\skyla" -Filter "KruxOps_UI.ps1" -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.DirectoryName -ne "C:\Users\skyla\KruxOps_Booster" } | Select-Object -First 1
if ($found) {
    New-Item -ItemType Directory -Force -Path "C:\Users\skyla\KruxOps_Booster" | Out-Null
    Copy-Item "$($found.DirectoryName)\*" -Destination "C:\Users\skyla\KruxOps_Booster" -Force
    Write-Host "Restored files from: $($found.DirectoryName)" -ForegroundColor Green
}
& "C:\Users\skyla\KruxOps_Booster\KruxOps_UI.ps1"

```

---

## 📖 Complete Feature & Button Guide

### Top Header & Live Telemetry Bar
* **Hide to Tray:** Minimizes KruxOps into the Windows System Tray and pauses all UI/RGB loops for **0.0% CPU background overhead**. Double-click the tray shield icon to restore.
* **Performance Mode Selector:** Choose between *Competitive Max*, *Legacy Max FPS*, *Balanced Gaming*, and *Silent Cool*.
* **RGB Theme Selector:** Switch border lighting between *Rainbow Wave*, *Cyber Neon*, *Crimson Pulse*, *Matrix Emerald*, or *Ghost Off (0% CPU)*.
* **Live Hardware Telemetry & Gauges:** Runs on an async background thread (zero UI stutter) to display real-time **GPU** load/temp, **CPU** load, **RAM** usage/free MB, and **Live Ping** (`1.1.1.1`).
* **Toggle Live HUD:** Opens a translucent, always-on-top mini telemetry bar at the top of your screen.
* **AI 1-Click Auto-Tune:** Automatically enables all 6 core OS boosts, applies hardware profiles, and runs a SmartTrim RAM purge in one click.

---

### Tab 1: Anti-Cheat Safe FPS & Games

#### Hardware Profiles
* **GPU Profile (`Engage GPU`):** Auto-detects or applies tailored settings for NVIDIA (RTX 50/40/30, GTX 16/10/900), AMD Radeon (RX 9000/7000/6000/500), and Intel Arc/UHD GPUs.
* **CPU Profile (`Engage CPU`):** Auto-detects or applies core-unparking and scheduling tweaks for AMD Ryzen (including X3D V-Cache) and Intel Core processors.

#### 6-Point System Optimization Checkboxes
1. **` Universal Max Power Plan + CPU Priority (26h) + Unpark Cores`:** Activates the hidden Windows Ultimate/High Performance power plan, sets `Win32PrioritySeparation` to `38` (hex `26`), prioritizes multimedia gaming tasks, and unparks 100% of CPU cores.
2. **` Safe GPU Scheduling + DWM Overlay + PCIe ASPM Off`:** Enables Hardware-Accelerated GPU Scheduling (HAGS) on supported GPUs, disables DWM overlay bottlenecks (`OverlayTestMode`), and turns off PCIe link-state power saving.
3. **` 1:1 Raw Mouse + USB Selective Suspend Off`:** Removes Windows mouse pointer acceleration curves (`MouseSpeed = 0`) and prevents Windows from putting USB gaming mice/headsets to sleep.
4. **` Disable Net Throttling + Universal DNS Flush`:** Removes Windows multimedia network throttling (`NetworkThrottlingIndex = FFFFFFFF`), normalizes TCP auto-tuning, and flushes stale DNS caches.
5. **` Pause Telemetry, WerSvc, SysMain & WinUpdate`:** Temporarily stops heavy background services (`DiagTrack`, `WerSvc`, `SysMain`, `wuauserv`, `DoSvc`) during gaming sessions.
6. **` Boot Timer Res (0.5ms) + GameDVR, FSO & Transparency Off`:** Enables global high-precision timer resolution requests, turns off Xbox GameDVR background recording, and disables Windows transparency/visual animations.

#### Game Launcher & Maintenance Tools
* **Game Dropdown & Launch Flags (`-high`):** Stores your custom game list permanently and passes launch arguments when starting a title.
* **Boost, Hibernate & Launch Game:** Applies high-priority `IFEO` registry flags to your selected game, purges standby RAM, launches the `.exe`, and hibernates KruxOps to the System Tray.
* **+ Add Game .EXE / + Add Folder / Remove:** Add single game executables, scan an entire game folder for `.exe` files, or remove entries from your saved list.
* **Shader/Temp Clean:** Clears Windows `%TEMP%`, NVIDIA `DXCache`, and DirectX `D3DSCache` files to fix shader stutter.
* **SmartTrim + TRIM:** Calls Windows `EmptyWorkingSet` across background processes to free up physical RAM immediately.
* **LatencyTest/DNS:** Flushes your DNS resolver cache and checks live ping latency.
* **Startup Audit:** Lists active Windows startup programs in the console log so you can spot background hogs.
* **Disk/Driver Info:** Displays your active GPU driver version and physical drive health status.
* **Restore Point:** Creates a Windows System Restore Point (`KruxOps_Backup`) before you make changes.
* **Toggle Boost ON (Apply All):** Engages all checked optimizations and saves your profile.
* **Export PC Report:** Saves a full hardware, telemetry, and configuration snapshot `.txt` file to your Desktop.
* **Toggle Boost OFF (Stock Windows):** Reverts registry keys, power plans, visual effects, and background services back to stock Windows defaults.

---

### Tab 2: Ghost Watchdog & Process Rules
* **ProBalance Engine:** Keeps background tasks from starving game threads without touching protected game handles.
* **Ghost Auto-Hibernate:** Automatically drops KruxOps into 0% CPU tray mode whenever you launch a game.
* **Prevent Sleep:** Keeps your display and PC awake while gaming sessions are active.
* **Anti-Cheat Safe Guard:** Ensures handle/affinity modifications never touch Vanguard, EAC, or BattlEye executables.
* **Disallowed Background Apps:** Comma-separated list of background apps (e.g., `OneDrive.exe`) to close on game launch.
* **Background CPU Limiter & Keep-Running Watchdog:** Define custom rules and automatically relaunch non-anti-cheat companion apps or dedicated servers if they close unexpectedly.

---

### Tab 3: CoreDirector, SMT, IRQ & StressTest
* **CoreDirector Affinity Policies:** Choose between *All Logical Cores*, *Physical Cores Only (Disable SMT/HT)*, *P-Core / First 8 Threads*, or *64-Thread Safe Mask* for single-player/offline titles.
* **IRQControl & PCIe/USB Audit:** Checks your display adapter's registry parameters to verify whether low-latency **MSI (Message Signaled Interrupt)** mode is enabled.
* **ParkControl: 100% Unpark All Cores:** Forces `CPMINCORES = 100` on your active power scheme.
* **StressTest: 15s Multi-Core CPU Bench:** Runs a 15-second full-load benchmark across all CPU threads to verify thermal and clock stability.

