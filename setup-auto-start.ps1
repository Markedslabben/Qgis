# ============================================================================
# SETUP AUTO-START - QGIS SERVER TILKOBLING
# ============================================================================
# Dette scriptet oppretter en Task Scheduler task som automatisk kobler
# til QGIS-serveren når du logger inn på Windows
#
# VIKTIG: MÅ KJØRES SOM ADMINISTRATOR
#
# Forfatter: Claude Code
# Dato: 2025-11-03
# ============================================================================

# Sjekk om scriptet kjøres som Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Red
    Write-Host "  FEIL: Dette scriptet må kjøres som Administrator!" -ForegroundColor Red
    Write-Host "================================================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Hvordan kjøre som Administrator:" -ForegroundColor Yellow
    Write-Host "  1. Høyreklikk på PowerShell" -ForegroundColor White
    Write-Host "  2. Velg 'Run as Administrator'" -ForegroundColor White
    Write-Host "  3. Naviger til scriptet og kjør på nytt" -ForegroundColor White
    Write-Host ""
    Read-Host "Trykk Enter for å avslutte"
    exit 1
}

Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  SETUP AUTO-START FOR QGIS SERVER" -ForegroundColor White
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""

# KONFIGURASJON
$TaskName = "Connect QGIS Server"
$TaskDescription = "Kobler automatisk til QGIS-serveren via WireGuard VPN ved innlogging"
$ScriptPath = "C:\users\klaus\klauspython\Qgis\auto-connect-server.ps1"
$LogPath = "C:\users\klaus\qgis-connect.log"

# ============================================================================
# 1. SJEKK AT SCRIPTET EKSISTERER
# ============================================================================
Write-Host "[1/5] Sjekker at auto-connect script eksisterer..." -ForegroundColor Yellow

if (Test-Path $ScriptPath) {
    Write-Host "   OK: Script funnet på $ScriptPath" -ForegroundColor Green
} else {
    Write-Host "   FEIL: Script ikke funnet!" -ForegroundColor Red
    Write-Host "   Forventet plassering: $ScriptPath" -ForegroundColor Red
    Write-Host ""
    exit 1
}

# ============================================================================
# 2. SLETT EKSISTERENDE TASK (HVIS DEN FINNES)
# ============================================================================
Write-Host ""
Write-Host "[2/5] Sjekker eksisterende task..." -ForegroundColor Yellow

$ExistingTask = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue

if ($ExistingTask) {
    Write-Host "   Eksisterende task funnet, sletter..." -ForegroundColor Yellow
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    Write-Host "   OK: Gammel task slettet" -ForegroundColor Green
} else {
    Write-Host "   OK: Ingen eksisterende task funnet" -ForegroundColor Green
}

# ============================================================================
# 3. OPPRETT NY TASK
# ============================================================================
Write-Host ""
Write-Host "[3/5] Oppretter ny scheduled task..." -ForegroundColor Yellow

# Action: Kjør PowerShell script
$Action = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ScriptPath`" > `"$LogPath`" 2>&1"

# Trigger: Ved innlogging
$Trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME

# Settings
$Settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -RunOnlyIfNetworkAvailable `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 5)

# Principal: Kjør med høyeste rettigheter
$Principal = New-ScheduledTaskPrincipal `
    -UserId $env:USERNAME `
    -LogonType Interactive `
    -RunLevel Highest

# Opprett tasken
try {
    Register-ScheduledTask `
        -TaskName $TaskName `
        -Description $TaskDescription `
        -Action $Action `
        -Trigger $Trigger `
        -Settings $Settings `
        -Principal $Principal `
        -Force | Out-Null

    Write-Host "   OK: Task opprettet" -ForegroundColor Green
} catch {
    Write-Host "   FEIL: Kunne ikke opprette task" -ForegroundColor Red
    Write-Host "   $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# ============================================================================
# 4. VERIFISER AT TASKEN ER OPPRETTET
# ============================================================================
Write-Host ""
Write-Host "[4/5] Verifiserer task..." -ForegroundColor Yellow

$NewTask = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue

if ($NewTask) {
    Write-Host "   OK: Task er registrert i Task Scheduler" -ForegroundColor Green
    Write-Host ""
    Write-Host "   Task detaljer:" -ForegroundColor White
    Write-Host "   - Navn: $($NewTask.TaskName)" -ForegroundColor Gray
    Write-Host "   - Status: $($NewTask.State)" -ForegroundColor Gray
    Write-Host "   - Trigger: Ved innlogging ($env:USERNAME)" -ForegroundColor Gray
    Write-Host "   - Script: $ScriptPath" -ForegroundColor Gray
    Write-Host "   - Log: $LogPath" -ForegroundColor Gray
} else {
    Write-Host "   FEIL: Task ble ikke opprettet!" -ForegroundColor Red
    exit 1
}

# ============================================================================
# 5. TEST TASK (VALGFRITT)
# ============================================================================
Write-Host ""
Write-Host "[5/5] Vil du teste tasken nå?" -ForegroundColor Yellow
Write-Host "   Dette vil kjøre auto-connect scriptet" -ForegroundColor Gray
Write-Host ""
$TestNow = Read-Host "Test nå? (y/n)"

if ($TestNow -eq 'y' -or $TestNow -eq 'Y') {
    Write-Host ""
    Write-Host "Starter task..." -ForegroundColor Yellow
    Start-ScheduledTask -TaskName $TaskName

    Write-Host "Venter 5 sekunder..." -ForegroundColor Yellow
    Start-Sleep -Seconds 5

    # Sjekk status
    $TaskInfo = Get-ScheduledTaskInfo -TaskName $TaskName
    Write-Host ""
    Write-Host "Task status:" -ForegroundColor White
    Write-Host "   - Siste kjøring: $($TaskInfo.LastRunTime)" -ForegroundColor Gray
    Write-Host "   - Siste resultat: $($TaskInfo.LastTaskResult)" -ForegroundColor Gray

    # Vis log
    if (Test-Path $LogPath) {
        Write-Host ""
        Write-Host "Siste 20 linjer fra log:" -ForegroundColor White
        Write-Host "---" -ForegroundColor Gray
        Get-Content $LogPath -Tail 20 | ForEach-Object { Write-Host "   $_" -ForegroundColor Gray }
        Write-Host "---" -ForegroundColor Gray
    }
}

# ============================================================================
# FULLFØRT
# ============================================================================
Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  AUTO-START KONFIGURERT!" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Hva skjer nå:" -ForegroundColor White
Write-Host "  1. Neste gang du logger inn på Windows" -ForegroundColor Cyan
Write-Host "  2. Vil tasken automatisk kjøre auto-connect scriptet" -ForegroundColor Cyan
Write-Host "  3. W: drive vil bli mappet automatisk" -ForegroundColor Cyan
Write-Host "  4. Du kan sjekke loggen: $LogPath" -ForegroundColor Cyan
Write-Host ""
Write-Host "Administrere tasken:" -ForegroundColor Yellow
Write-Host "  - Åpne: taskschd.msc" -ForegroundColor White
Write-Host "  - Søk etter: '$TaskName'" -ForegroundColor White
Write-Host "  - Eller kjør: Get-ScheduledTask -TaskName '$TaskName'" -ForegroundColor White
Write-Host ""
Write-Host "Deaktivere auto-start:" -ForegroundColor Yellow
Write-Host "  Disable-ScheduledTask -TaskName '$TaskName'" -ForegroundColor White
Write-Host ""
Write-Host "Slette tasken:" -ForegroundColor Yellow
Write-Host "  Unregister-ScheduledTask -TaskName '$TaskName' -Confirm:`$false" -ForegroundColor White
Write-Host ""
Write-Host "For WSL auto-mount, legg til i ~/.bashrc:" -ForegroundColor Yellow
Write-Host "  ~/mount-w.sh 2>/dev/null" -ForegroundColor White
Write-Host ""

Read-Host "Trykk Enter for å avslutte"
