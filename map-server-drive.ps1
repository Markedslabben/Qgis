# Script for å koble til Windows Server som nettverksdrev
# Tilpass verdiene nedenfor før kjøring

# KONFIGURER DISSE:
$ServerName = "79.143.188.90"      # Endre til ditt servernavn eller IP
$ShareName = "QGIS"              # Endre til mappenavnet på serveren
$DriveLetter = "W:"                   # Endre til ønsket diskbokstav
$Username = "MicrosoftAccount\klaus"                     # Sett til "DOMAIN\bruker" hvis nødvendig, ellers $null

# Konstruer UNC path
$NetworkPath = "\\$ServerName\$ShareName"

Write-Host "Kobler til server..." -ForegroundColor Cyan
Write-Host "  Server: $NetworkPath" -ForegroundColor White
Write-Host "  Disk: $DriveLetter" -ForegroundColor White
Write-Host ""

try {
    # Sjekk om disken allerede er tilkoblet
    $ExistingDrive = Get-PSDrive -Name $DriveLetter.TrimEnd(':') -ErrorAction SilentlyContinue
    if ($ExistingDrive) {
        Write-Host "⚠️  Disk $DriveLetter er allerede i bruk!" -ForegroundColor Yellow
        Write-Host "   Nåværende tilkobling: $($ExistingDrive.DisplayRoot)" -ForegroundColor Yellow
        $Overwrite = Read-Host "Vil du koble fra og koble til på nytt? (y/n)"
        if ($Overwrite -eq 'y') {
            Remove-PSDrive -Name $DriveLetter.TrimEnd(':') -Force
            Write-Host "✓ Koblet fra eksisterende disk" -ForegroundColor Green
        } else {
            Write-Host "Avbrutt." -ForegroundColor Red
            exit 1
        }
    }

    # Koble til nettverksdisken
    if ($Username) {
        # Med spesifikk bruker
        $Credential = Get-Credential -UserName $Username -Message "Skriv inn passord for $Username"
        New-PSDrive -Name $DriveLetter.TrimEnd(':') -PSProvider FileSystem -Root $NetworkPath -Persist -Credential $Credential | Out-Null
    } else {
        # Med nåværende bruker
        New-PSDrive -Name $DriveLetter.TrimEnd(':') -PSProvider FileSystem -Root $NetworkPath -Persist | Out-Null
    }

    Write-Host ""
    Write-Host "✅ Nettverksdisk koblet til!" -ForegroundColor Green
    Write-Host "   $DriveLetter -> $NetworkPath" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Du kan nå få tilgang fra:" -ForegroundColor Yellow
    Write-Host "  - Windows: $DriveLetter" -ForegroundColor White
    Write-Host "  - WSL: /mnt/$($DriveLetter.ToLower().TrimEnd(':'))" -ForegroundColor White

} catch {
    Write-Host ""
    Write-Host "❌ Feil ved tilkobling:" -ForegroundColor Red
    Write-Host "   $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Vanlige årsaker:" -ForegroundColor Yellow
    Write-Host "  1. Servernavn eller IP er feil" -ForegroundColor White
    Write-Host "  2. Mappenavnet eksisterer ikke på serveren" -ForegroundColor White
    Write-Host "  3. Du har ikke tilgang til mappen" -ForegroundColor White
    Write-Host "  4. Nettverksforbindelse til serveren er nede" -ForegroundColor White
    Write-Host "  5. Fildelings-tjeneste (SMB) er ikke aktivert" -ForegroundColor White
    exit 1
}

# Test tilgang
Write-Host ""
Write-Host "Tester tilgang..." -ForegroundColor Cyan
try {
    $TestPath = "$DriveLetter\"
    $Items = Get-ChildItem $TestPath -ErrorAction Stop | Select-Object -First 5
    Write-Host "✓ Tilgang bekreftet! Første filer/mapper:" -ForegroundColor Green
    $Items | ForEach-Object { Write-Host "  - $($_.Name)" -ForegroundColor White }
} catch {
    Write-Host "⚠️  Disk koblet til, men kunne ikke liste innhold" -ForegroundColor Yellow
}
