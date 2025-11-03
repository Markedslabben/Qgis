# Script for å dele ut QGIS-mappen på server med gammel PowerShell
# Fungerer med PowerShell 4.0+

Write-Host "Setter opp QGIS fileshare..." -ForegroundColor Cyan
Write-Host ""

# 1. Opprett QGIS-mappen hvis den ikke finnes
$QgisPath = "C:\QGIS"
if (!(Test-Path $QgisPath)) {
    Write-Host "Oppretter mappe: $QgisPath" -ForegroundColor Yellow
    New-Item -Path $QgisPath -ItemType Directory -Force | Out-Null
    Write-Host "   OK: Mappe opprettet" -ForegroundColor Green
} else {
    Write-Host "   OK: Mappe eksisterer allerede" -ForegroundColor Green
}
Write-Host ""

# 2. Del ut mappen med net share (fungerer på alle PowerShell-versjoner)
Write-Host "Deler ut mappen over nettverket..." -ForegroundColor Yellow
try {
    # Sjekk om sharingen allerede eksisterer
    $ExistingShare = net share QGIS 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   Share QGIS eksisterer allerede, sletter den først..." -ForegroundColor Yellow
        net share QGIS /delete /yes | Out-Null
    }

    # Opprett ny share
    net share QGIS=$QgisPath /GRANT:Everyone,FULL | Out-Null

    if ($LASTEXITCODE -eq 0) {
        Write-Host "   OK: Share opprettet" -ForegroundColor Green
    } else {
        throw "net share kommando feilet"
    }
} catch {
    Write-Host "   FEIL: Kunne ikke opprette share" -ForegroundColor Red
    Write-Host "   $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
Write-Host ""

# 3. Tillat File and Printer Sharing gjennom brannmur
Write-Host "Åpner brannmur for File and Printer Sharing..." -ForegroundColor Yellow
try {
    # Enable SMB firewall rules
    netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes | Out-Null

    if ($LASTEXITCODE -eq 0) {
        Write-Host "   OK: Brannmurregler aktivert" -ForegroundColor Green
    } else {
        Write-Host "   ADVARSEL: Kunne ikke endre brannmurregler (må kjøres som Administrator)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ADVARSEL: Brannmur-konfigurasjon feilet" -ForegroundColor Yellow
}
Write-Host ""

# 4. Bekreft at sharingen fungerer
Write-Host "Verifiserer oppsett..." -ForegroundColor Cyan
Write-Host ""

# List sharingen
Write-Host "Share-detaljer:" -ForegroundColor White
net share QGIS
Write-Host ""

# Test lokal tilgang
Write-Host "Tester lokal tilgang..." -ForegroundColor Yellow
if (Test-Path "\\localhost\QGIS") {
    Write-Host "   OK: Lokal tilgang fungerer" -ForegroundColor Green
} else {
    Write-Host "   ADVARSEL: Kunne ikke få tilgang lokalt" -ForegroundColor Yellow
}
Write-Host ""

Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "FULLFORT!" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "QGIS-sharingen er nå tilgjengelig fra andre maskiner som:" -ForegroundColor White
Write-Host "   \\10.0.0.1\QGIS" -ForegroundColor Cyan
Write-Host ""
Write-Host "For å teste fra klientmaskin:" -ForegroundColor Yellow
Write-Host "   Test-Path '\\10.0.0.1\QGIS'" -ForegroundColor White
Write-Host ""
