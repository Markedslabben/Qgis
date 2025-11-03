# ============================================================================
# AUTO-CONNECT TIL QGIS SERVER
# ============================================================================
# Dette scriptet kobler automatisk til QGIS-serveren via WireGuard VPN
# og mapper nettverksdisken W:
#
# Forfatter: Claude Code
# Dato: 2025-11-03
# ============================================================================

Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  AUTO-CONNECT TIL QGIS SERVER" -ForegroundColor White
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""

# KONFIGURASJON
$ServerIP = "10.0.0.1"          # VPN-adresse (krever aktiv WireGuard)
$ShareName = "QGIS"
$DriveLetter = "W:"
$Username = "klaus"              # Endre hvis du bruker annen bruker

# ============================================================================
# 1. SJEKK WIREGUARD VPN
# ============================================================================
Write-Host "[1/4] Sjekker WireGuard VPN..." -ForegroundColor Yellow

try {
    $WGService = Get-Service -Name "WireGuardTunnel`$MinServer" -ErrorAction Stop

    if ($WGService.Status -eq "Running") {
        Write-Host "   OK: WireGuard VPN er aktiv" -ForegroundColor Green
    } else {
        Write-Host "   ADVARSEL: WireGuard er installert men ikke aktiv" -ForegroundColor Yellow
        Write-Host "   Starter WireGuard..." -ForegroundColor Yellow
        Start-Service -Name "WireGuardTunnel`$MinServer"
        Start-Sleep -Seconds 3
        Write-Host "   OK: WireGuard startet" -ForegroundColor Green
    }
} catch {
    Write-Host "   FEIL: WireGuard ikke funnet!" -ForegroundColor Red
    Write-Host "   Du må starte WireGuard manuelt før du kjører dette scriptet" -ForegroundColor Red
    Write-Host ""
    exit 1
}

# ============================================================================
# 2. TEST TILKOBLING TIL SERVER
# ============================================================================
Write-Host ""
Write-Host "[2/4] Tester tilkobling til server ($ServerIP)..." -ForegroundColor Yellow

if (Test-Connection -ComputerName $ServerIP -Count 2 -Quiet) {
    Write-Host "   OK: Server er tilgjengelig" -ForegroundColor Green
} else {
    Write-Host "   FEIL: Kan ikke nå serveren" -ForegroundColor Red
    Write-Host "   Sjekk at WireGuard VPN er koblet til" -ForegroundColor Red
    Write-Host ""
    exit 1
}

# ============================================================================
# 3. KOBLE TIL NETTVERKSDISK W:
# ============================================================================
Write-Host ""
Write-Host "[3/4] Kobler til nettverksdisk W:..." -ForegroundColor Yellow

$NetworkPath = "\\$ServerIP\$ShareName"

# Sjekk om W: allerede er koblet til
$ExistingDrive = Get-PSDrive -Name $DriveLetter.TrimEnd(':') -ErrorAction SilentlyContinue

if ($ExistingDrive) {
    if ($ExistingDrive.DisplayRoot -eq $NetworkPath) {
        Write-Host "   OK: W: er allerede koblet til riktig server" -ForegroundColor Green
    } else {
        Write-Host "   ADVARSEL: W: er koblet til feil lokasjon" -ForegroundColor Yellow
        Write-Host "   Kobler fra gammel tilkobling..." -ForegroundColor Yellow
        Remove-PSDrive -Name $DriveLetter.TrimEnd(':') -Force -ErrorAction SilentlyContinue
        net use W: /delete /yes 2>$null
        Start-Sleep -Seconds 1

        Write-Host "   Kobler til på nytt..." -ForegroundColor Yellow
        try {
            net use W: $NetworkPath /user:$Username /persistent:yes
            if ($LASTEXITCODE -eq 0) {
                Write-Host "   OK: W: koblet til" -ForegroundColor Green
            } else {
                throw "net use feilet"
            }
        } catch {
            Write-Host "   FEIL: Kunne ikke koble til W:" -ForegroundColor Red
            Write-Host "   Prøv å kjøre: net use W: $NetworkPath /user:$Username" -ForegroundColor Yellow
            Write-Host ""
            exit 1
        }
    }
} else {
    # W: er ikke koblet til - opprett ny tilkobling
    try {
        net use W: $NetworkPath /user:$Username /persistent:yes
        if ($LASTEXITCODE -eq 0) {
            Write-Host "   OK: W: koblet til" -ForegroundColor Green
        } else {
            throw "net use feilet"
        }
    } catch {
        Write-Host "   FEIL: Kunne ikke koble til W:" -ForegroundColor Red
        Write-Host "   Prøv å kjøre: net use W: $NetworkPath /user:$Username" -ForegroundColor Yellow
        Write-Host ""
        exit 1
    }
}

# ============================================================================
# 4. VERIFISER TILGANG
# ============================================================================
Write-Host ""
Write-Host "[4/4] Verifiserer tilgang..." -ForegroundColor Yellow

if (Test-Path "W:\") {
    $Items = Get-ChildItem W:\ -ErrorAction Stop | Select-Object -First 5
    Write-Host "   OK: Tilgang bekreftet!" -ForegroundColor Green
    Write-Host ""
    Write-Host "   Første filer/mapper på W:\" -ForegroundColor White
    $Items | ForEach-Object { Write-Host "   - $($_.Name)" -ForegroundColor Gray }
} else {
    Write-Host "   ADVARSEL: W: er koblet til, men kan ikke lese innhold" -ForegroundColor Yellow
}

# ============================================================================
# FULLFØRT
# ============================================================================
Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  TILKOBLING FULLFØRT!" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Nettverksdisk W: er nå tilgjengelig:" -ForegroundColor White
Write-Host "  - Windows: W:\" -ForegroundColor Cyan
Write-Host "  - UNC: \\$ServerIP\$ShareName" -ForegroundColor Cyan
Write-Host ""
Write-Host "For å montere i WSL, kjør:" -ForegroundColor Yellow
Write-Host "  wsl ~/mount-w.sh" -ForegroundColor White
Write-Host ""
