# ==============================================================================
# LUMMA STEALER - LOCAL IOC PATTERN CHECK (DEFENSIVE TRIAGE TOOL)
# ==============================================================================

# 1. Validasi Sistem Operasi (Hanya berjalan di Windows)
if ($IsLinux -or $IsMacOS -or ($env:OS -ne "Windows_NT")) {
    Write-Host "[!] ERROR: Skrip ini dirancang khusus untuk sistem operasi Windows." -ForegroundColor Red
    Write-Host "[*] Jalankan skrip ini pada perangkat Windows menggunakan PowerShell." -ForegroundColor Yellow
    exit 1
}

Clear-Host
$Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$ReportFile = "Triage-Report-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"
$Findings = @()

function Add-Finding {
    param([string]$Category, [string]$Severity, [string]$Detail)
    $script:Findings += [PSCustomObject]@{
        Kategori = $Category
        Tingkat  = $Severity
        Detail   = $Detail
    }
}

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "       LUMMA STEALER - LOCAL IOC PATTERN CHECK (TRIAGE v2.0)      " -ForegroundColor White
Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host "Waktu Pemindaian : $Timestamp" -ForegroundColor Gray
Write-Host "Nama Perangkat   : $env:COMPUTERNAME ($env:USERNAME)" -ForegroundColor Gray
Write-Host "------------------------------------------------------------------`n" -ForegroundColor DarkGray

# [1/5] Memeriksa Proses Aktif di AppData & Temp
Write-Host "[1/5] Memindai proses aktif dari direktori tidak wajar..." -ForegroundColor Cyan
$SuspiciousPaths = @("$env:TEMP", "$env:LOCALAPPDATA\Temp", "$env:APPDATA")
Get-Process | Where-Object { $_.Path } | ForEach-Object {
    foreach ($sp in $SuspiciousPaths) {
        if ($_.Path -like "$sp*") {
            $msg = "Proses: $($_.ProcessName) (PID: $($_.Id)) | Path: $($_.Path)"
            Write-Host "  [!] $msg" -ForegroundColor Red
            Add-Finding -Category "Proses Aktif" -Severity "TINGGI" -Detail $msg
        }
    }
}

# [2/5] Memeriksa Artefak Staging & Arsip Sementara
Write-Host "[2/5] Memindai file staging & arsip mencurigakan di Temp..." -ForegroundColor Cyan
$TempFiles = Get-ChildItem -Path $env:TEMP -ErrorAction SilentlyContinue | Where-Object {
    $_.Extension -in @(".zip", ".rar", ".7z", ".exe", ".dll", ".scr") -and $_.LastWriteTime -gt (Get-Date).AddDays(-3)
}
foreach ($file in $TempFiles) {
    $msg = "File baru (3 hari terakhir): $($file.Name) | Ukuran: $([math]::Round($file.Length/1KB, 2)) KB"
    Write-Host "  [!] $msg" -ForegroundColor Yellow
    Add-Finding -Category "Staging File" -Severity "SEDANG" -Detail $msg
}

# [3/5] Memeriksa Persistensi Registry Run
Write-Host "[3/5] Memeriksa entri autostart pada Registry Run..." -ForegroundColor Cyan
$RunKeys = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run"
)
foreach ($key in $RunKeys) {
    if (Test-Path $key) {
        $props = Get-ItemProperty -Path $key
        $props.PSObject.Properties | Where-Object { $_.Name -notmatch "^PS" } | ForEach-Object {
            if ($_.Value -match "Temp|AppData|powershell|cmd|wscript|mshta") {
                $msg = "Key: $key | Nama: $($_.Name) -> $($_.Value)"
                Write-Host "  [!] $msg" -ForegroundColor Red
                Add-Finding -Category "Registry Run" -Severity "TINGGI" -Detail $msg
            }
        }
    }
}

# [4/5] Memeriksa Scheduled Tasks Mencurigakan
Write-Host "[4/5] Memeriksa Scheduled Tasks yang mengarah ke AppData/Temp..." -ForegroundColor Cyan
Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.State -ne "Disabled" } | ForEach-Object {
    $actions = $_.Actions.Execute + " " + $_.Actions.Arguments
    if ($actions -match "AppData|Temp|powershell.*-enc|mshta|curl|bitsadmin") {
        $msg = "Task: $($_.TaskName) | Aksi: $actions"
        Write-Host "  [!] $msg" -ForegroundColor Red
        Add-Finding -Category "Scheduled Task" -Severity "TINGGI" -Detail $msg
    }
}

# [5/5] Memeriksa Koneksi TCP Keluar Aktif
Write-Host "[5/5] Memeriksa koneksi jaringan TCP keluar (Established)..." -ForegroundColor Cyan
$Connections = Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue | Where-Object {
    $_.RemoteAddress -notmatch "^(127\.|10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[0-1])\.|::1)"
}
foreach ($conn in $Connections) {
    $proc = (Get-Process -Id $conn.OwningProcess -ErrorAction SilentlyContinue).ProcessName
    if ($proc -in @("powershell", "cmd", "mshta", "rundll32", "regsvr32", "wscript")) {
        $msg = "Proses: $proc (PID: $($conn.OwningProcess)) -> $($conn.RemoteAddress):$($conn.RemotePort)"
        Write-Host "  [!] $msg" -ForegroundColor Red
        Add-Finding -Category "Koneksi Jaringan" -Severity "TINGGI" -Detail $msg
    }
}

# Ringkasan Hasil & Ekspor Laporan
Write-Host "`n==================================================================" -ForegroundColor Cyan
Write-Host "                        RINGKASAN HASIL TRIAGE                    " -ForegroundColor White
Write-Host "==================================================================" -ForegroundColor Cyan

if ($Findings.Count -eq 0) {
    Write-Host "[OK] Tidak ditemukan indikator kompromi lokal yang mencurigakan." -ForegroundColor Green
} else {
    Write-Host "[!] Ditemukan $($Findings.Count) indikator yang perlu ditinjau:" -ForegroundColor Red
    $Findings | Format-Table -AutoSize
    $Findings | Out-File -FilePath $ReportFile -Encoding UTF8
    Write-Host "[*] Laporan lengkap disimpan ke: $ReportFile" -ForegroundColor Yellow
}
