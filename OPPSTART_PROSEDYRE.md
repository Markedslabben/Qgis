# 🚀 OPPSTART PROSEDYRE - QGIS Server Tilkobling

**Opprettet:** 2025-11-03
**Forfatter:** Claude Code
**Formål:** Automatisk tilkobling til QGIS-server etter maskinoppstart

---

## 📋 QUICK START (Kjør hver gang du starter maskinen)

### Windows PowerShell (Kjør først):
```powershell
cd C:\users\klaus\klauspython\Qgis
.\auto-connect-server.ps1
```

### WSL Ubuntu (Kjør deretter):
```bash
~/mount-w.sh
```

**Ferdig!** Du har nå tilgang til serveren både fra Windows (W:) og WSL (/mnt/w)

---

## 🔧 DETALJERT OPPSETT

### Steg 1: Kopiering av scripter (Gjøres én gang)

**PowerShell script:**
```powershell
# Scriptet ligger allerede her:
C:\users\klaus\klauspython\Qgis\auto-connect-server.ps1
```

**WSL mount script:**
```bash
# Scriptet ligger allerede her:
~/mount-w.sh

# Sjekk at det er executable:
ls -lh ~/mount-w.sh
# Skal vise: -rwxr-xr-x
```

### Steg 2: Kjøring ved oppstart

#### Manuell kjøring (Anbefalt):

**1. Start WireGuard VPN** (hvis ikke allerede aktiv)
- Høyreklikk på WireGuard i system tray
- Velg "MinServer" eller aktiver tunnel

**2. Kjør PowerShell script:**
```powershell
# Åpne PowerShell som Administrator
cd C:\users\klaus\klauspython\Qgis
.\auto-connect-server.ps1
```

**3. Kjør WSL mount script:**
```bash
# I WSL terminal (Ubuntu)
~/mount-w.sh
```

#### Automatisk kjøring (Avansert):

**Metode 1: Windows Task Scheduler for PowerShell**

1. Åpne Task Scheduler (Oppgaveplanlegging)
2. Create Basic Task...
3. Navn: "Connect QGIS Server"
4. Trigger: "When I log on"
5. Action: "Start a program"
   - Program: `powershell.exe`
   - Arguments: `-ExecutionPolicy Bypass -File "C:\users\klaus\klauspython\Qgis\auto-connect-server.ps1"`
6. Finish

**Metode 2: WSL .bashrc for automatisk mount**

⚠️ **IKKE ANBEFALT** - Kan forårsake oppstartsproblemer hvis W: ikke er tilgjengelig

```bash
# Legg til i ~/.bashrc (bare hvis du vil):
# ~/mount-w.sh 2>/dev/null
```

---

## 🎯 HVA SKJER NÅR DU KJØRER SCRIPTENE?

### PowerShell script (auto-connect-server.ps1):

1. ✅ Sjekker at WireGuard VPN er aktiv
2. ✅ Tester tilkobling til server (10.0.0.1)
3. ✅ Mapper nettverksdisk W: til \\10.0.0.1\QGIS
4. ✅ Verifiserer at du kan lese filer på W:

**Output:**
```
================================================================
  AUTO-CONNECT TIL QGIS SERVER
================================================================

[1/4] Sjekker WireGuard VPN...
   ✓ OK: WireGuard VPN er aktiv

[2/4] Tester tilkobling til server (10.0.0.1)...
   ✓ OK: Server er tilgjengelig

[3/4] Kobler til nettverksdisk W:...
   ✓ OK: W: koblet til

[4/4] Verifiserer tilgang...
   ✓ OK: Tilgang bekreftet!

   Første filer/mapper på W:\
   - Agder
   - matrikkelen_haegebostad.gml
   - NEDLASTINGSLENKER.html
```

### WSL mount script (mount-w.sh):

1. ✅ Sjekker at W: eksisterer i Windows
2. ✅ Oppretter mount point /mnt/w hvis nødvendig
3. ✅ Monterer W: til /mnt/w med drvfs
4. ✅ Verifiserer at du kan lese filer

**Output:**
```
================================================================
  AUTO-MOUNT W: DRIVE I WSL
================================================================

[1/3] Sjekker om W: eksisterer i Windows...
   ✓ OK: W: drive er tilgjengelig i Windows

[2/3] Oppretter mount point...
   ✓ OK: Mount point eksisterer allerede

[3/3] Monterer W: drive...
   ✓ OK: W: montert i WSL

Verifiserer tilgang...
   ✓ OK: Tilgang bekreftet!

   Første filer/mapper i /mnt/w:
   - Agder
   - matrikkelen_haegebostad.gml
```

---

## 🔍 TROUBLESHOOTING

### Problem: "WireGuard ikke funnet"

**Løsning:**
1. Start WireGuard manuelt fra Start-menyen
2. Aktiver "MinServer" tunnel
3. Kjør PowerShell scriptet på nytt

### Problem: "Kan ikke nå serveren"

**Sjekk:**
```powershell
# Test tilkobling
Test-Connection 10.0.0.1

# Sjekk WireGuard status
Get-Service -Name "WireGuardTunnel$MinServer"
```

**Løsning:**
- Restart WireGuard tunnel
- Sjekk at serveren er online (79.143.188.90 offentlig IP)

### Problem: "net use feilet" eller "Access denied"

**Løsning:**
```powershell
# Manuell tilkobling med passord
net use W: \\10.0.0.1\QGIS /user:klaus
# Skriv inn passord når du blir spurt
```

### Problem: WSL mount henger eller timeout

**Løsning 1: Remount**
```bash
sudo umount /mnt/w
sudo mount -t drvfs W: /mnt/w
```

**Løsning 2: Sjekk Windows drive først**
```bash
powershell.exe -Command "Test-Path W:\"
# Skal returnere: True
```

**Løsning 3: Restart WSL**
```powershell
# I PowerShell:
wsl --shutdown
# Vent 5 sekunder, så start WSL på nytt
```

### Problem: "Permission denied" i WSL

**Løsning:**
```bash
# Scriptet krever sudo for mount
# Kjør:
~/mount-w.sh
# Skriv inn ditt WSL passord når du blir spurt
```

### Problem: Gamle tilkoblinger forstyrrer

**Fullstendig reset:**

**Windows (PowerShell):**
```powershell
# Koble fra alt
net use W: /delete /yes
Remove-PSDrive -Name W -Force -ErrorAction SilentlyContinue

# Kjør auto-connect på nytt
.\auto-connect-server.ps1
```

**WSL (bash):**
```bash
# Unmount
sudo umount /mnt/w

# Mount på nytt
~/mount-w.sh
```

---

## 📊 KONFIGURASJON

Hvis du trenger å endre innstillinger:

### PowerShell script (auto-connect-server.ps1):

```powershell
# KONFIGURASJON (linje 12-15)
$ServerIP = "10.0.0.1"          # Endre hvis server IP endres
$ShareName = "QGIS"              # Endre hvis share navn endres
$DriveLetter = "W:"              # Endre til annen drive letter
$Username = "klaus"              # Endre til ditt brukernavn
```

### WSL mount script (mount-w.sh):

```bash
# KONFIGURASJON (linje 12-13)
MOUNT_POINT="/mnt/w"    # Endre mount point hvis ønskelig
DRIVE_LETTER="W:"       # Må matche PowerShell script
```

---

## 🎓 BRUKSMØNSTER

### Typisk arbeidsflyt:

**Morgen (Start av arbeidsdagen):**
```powershell
# 1. Start maskinen
# 2. WireGuard starter automatisk (hvis konfigurert)
# 3. Kjør PowerShell script:
cd C:\users\klaus\klauspython\Qgis
.\auto-connect-server.ps1

# 4. (Valgfritt) Hvis du skal bruke WSL:
wsl
~/mount-w.sh
```

**Under arbeid:**
- Bruk `W:\` fra Windows (File Explorer, PowerShell, QGIS Desktop)
- Bruk `/mnt/w/` fra WSL (bash, python scripts)

**Kveld (Slutt av dagen):**
- Ingen spesiell handling nødvendig
- Tilkoblingen forblir aktiv til maskin slås av

---

## 🔐 SIKKERHET

### Passord lagring:

**PowerShell script bruker `/persistent:yes`:**
- Windows husker passordet i Credential Manager
- Du trenger bare å skrive passord første gang
- Etter det: Automatisk tilkobling

**Hvis du vil fjerne lagret passord:**
```powershell
# Fjern tilkobling
net use W: /delete

# Slett credential
cmdkey /delete:10.0.0.1
```

### Beste praksis:
- ✅ Hold WireGuard konfigurasjonen sikker
- ✅ Bruk sterke passord for server-tilgang
- ✅ Ikke del auto-connect scripter med andre (de inneholder server-info)

---

## 📝 VEDLEGG: Manuelle kommandoer

Hvis scriptene ikke fungerer, her er manuelle kommandoer:

### Windows - Map W: drive:
```powershell
net use W: \\10.0.0.1\QGIS /user:klaus /persistent:yes
```

### WSL - Mount W: drive:
```bash
sudo mkdir -p /mnt/w
sudo mount -t drvfs W: /mnt/w
```

### Verifiser tilgang:
```powershell
# Windows:
dir W:\

# WSL:
ls /mnt/w/
```

---

## 🆘 SUPPORT

Hvis ingenting fungerer:

1. **Test VPN:**
   ```powershell
   Test-Connection 10.0.0.1
   ```

2. **Test SMB Share fra server:**
   - Koble til server via Remote Desktop (10.0.0.1)
   - Kjør på server:
   ```powershell
   net share QGIS
   Get-SmbShare
   ```

3. **Restart alt:**
   - Restart WireGuard
   - Restart WSL: `wsl --shutdown`
   - Restart maskinen

4. **Sjekk logger:**
   - WireGuard: Se WireGuard log i app
   - Windows Event Viewer: SMB/network feil
   - WSL: `dmesg | grep drvfs`

---

## ✅ SUKSESSKRITERIER

Du vet at alt fungerer når:

**Windows:**
- [ ] `W:\` vises i File Explorer
- [ ] Du kan åpne `W:\NEDLASTINGSLENKER.html` i nettleser
- [ ] Du kan se filer i `W:\` med `dir W:\`

**WSL:**
- [ ] `/mnt/w/` er tilgjengelig
- [ ] `ls /mnt/w/` viser filer
- [ ] `cd /mnt/w && pwd` fungerer uten feil

**QGIS:**
- [ ] Du kan åpne `C:\QGIS\matrikkelen_haegebostad.gml` på serveren
- [ ] Eller `W:\matrikkelen_haegebostad.gml` fra klienten

---

*Sist oppdatert: 2025-11-03 | Av: Claude Code*
