<#
.SYNOPSIS
    Local IoC Pattern Check Script for Lumma Stealer Indicators
.DESCRIPTION
    Melakukan pemindaian awal (triage) pada sistem Windows lokal untuk mendeteksi
    jejak file, proses mencurigakan, persistensi registry, dan koneksi jaringan
    yang umum dikaitkan dengan infeksi Lumma Stealer.
#>

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "   LUMMA STEALER - LOCAL IOC PATTERN CHECK (TRIAGE) " -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "[*] Memulai pemindaian sistem pada: $(Get-Date)`n" -ForegroundColor Gray

$Findings = 0

# 1. Cek Proses Mencurigakan yang Berjalan dari Direktori User/Temp
Write-Host "[1/4] Memeriksa proses aktif dari direktori AppData & Temp..." -ForegroundColor Yellow
$SuspiciousPaths = @("$env:TEMP", "$env:APPDATA", "$env:LOCALAPPDATA\Temp")
$RunningProcesses = Get-Process | Where-Object { $_.Path -ne $null }

foreach ($Proc in $RunningProcesses) {
    foreach ($Path in $SuspiciousPaths) {
        if ($Proc.Path -like "$Path*") {
            Write-Host "  [!] PERINGATAN: Proses berjalan dari lokasi tidak wajar -> $($Proc.Name) (PID: $($Proc.Id)) | Path: $($Proc.Path)" -ForegroundColor Red
            $Findings++
        }
    }
}

# 2. Cek Pola File / Folder Staging Khas Infostealer
Write-Host "`n[2/4] Memeriksa folder/file staging mencurigakan di AppData & Temp..." -ForegroundColor Yellow
$TargetDirs = @("$env:TEMP", "$env:LOCALAPPDATA", "$env:APPDATA")
$SuspiciousExtensions = @("*.exe", "*.dll", "*.ps1", "*.vbs", "*.js", "*.bat")

foreach ($Dir in $TargetDirs) {
    if (Test-Path $Dir) {
        $Files = Get-ChildItem -Path $Dir -Include $SuspiciousExtensions -Recurse -Depth 2 -ErrorAction SilentlyContinue |
                 Where-Object { $_.CreationTime -gt (Get-Date).AddDays(-7) }
        foreach ($File in $Files) {
            Write-Host "  [?] File baru (<7 hari) ditemukan: $($File.FullName) (Dibuat: $($File.CreationTime))" -ForegroundColor Magenta
        }
    }
}

# 3. Cek Persistensi pada Registry Run Keys
Write-Host "`n[3/4] Memeriksa entri autostart di Registry Run..." -ForegroundColor Yellow
$RunKeys = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run"
)

foreach ($Key in $RunKeys) {
    if (Test-Path $Key) {
        $Props = Get-ItemProperty -Path $Key
        $Props.PSObject.Properties | Where-Object { $_.Name -notmatch "^PS" } | ForEach-Object {
            if ($_.Value -match "AppData|Temp|powershell|mshta|wscript|cscript|rundll32") {
                Write-Host "  [!] PERINGATAN: Entri Registry mencurigakan di $Key -> $($_.Name) : $($_.Value)" -ForegroundColor Red
                $Findings++
            }
        }
    }
}

# 4. Cek Koneksi Jaringan Eksternal Aktif dari Proses Non-Sistem
Write-Host "`n[4/4] Memeriksa koneksi TCP keluar yang aktif..." -ForegroundColor Yellow
$Connections = Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue |
               Where-Object { $_.RemoteAddress -notmatch "^(127\.|10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[0-1])\.|::1)" }

foreach ($Conn in $Connections) {
    $ProcInfo = Get-Process -Id $Conn.OwningProcess -ErrorAction SilentlyContinue
    if ($ProcInfo -and $ProcInfo.Path -like "*Users*") {
        Write-Host "  [!] Koneksi keluar dari profil User -> Proses: $($ProcInfo.Name) | Remote IP: $($Conn.RemoteAddress):$($Conn.RemotePort)" -ForegroundColor DarkYellow
    }
}

# Ringkasan Hasil
Write-Host "`n====================================================" -ForegroundColor Cyan
if ($Findings -gt 0) {
    Write-Host "[!] SELESAI: Ditemukan $Findings indikator berisiko tinggi. Segera lakukan analisis lanjutan!" -ForegroundColor Red
} else {
    Write-Host "[+] SELESAI: Tidak ditemukan indikator berisiko tinggi secara langsung." -ForegroundColor Green
}
Write-Host "====================================================" -ForegroundColor Cyan
