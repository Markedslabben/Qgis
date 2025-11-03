# WireGuard VPN Oppsett - Komplett Guide

**Server**: 79.143.188.90 (Windows Server)
**Klient**: Din Windows-maskin
**Formål**: Sikker tilgang til SMB-fileshare `\\79.143.188.90\QGIS`

---

## 📋 Oversikt

**Hva WireGuard gjør:**
1. Oppretter en kryptert tunnel mellom din maskin og serveren
2. Gir deg et lokalt VPN-nettverk (10.0.0.0/24)
3. Lar deg bruke SMB sikkert over internett
4. Automatisk reconnect ved nettverksbrudd

**VPN-adresser:**
- Server VPN IP: `10.0.0.1`
- Klient VPN IP: `10.0.0.2`

Etter VPN er aktiv:
- SMB path blir: `\\10.0.0.1\QGIS` (i stedet for `\\79.143.188.90\QGIS`)
- All trafikk til serveren krypteres

---

## FASE 1: Installere WireGuard på KLIENT (din maskin)

### Steg 1.1: Installer WireGuard

**Metode A - Installer fra Downloads-mappen:**

Jeg har lastet ned installeren til:
```
C:\Users\klaus\Downloads\wireguard-installer.exe
```

**Kjør installasjonen:**
1. Dobbeltklikk `wireguard-installer.exe`
2. Følg installasjonsveiviseren
3. Tillat administrator-tilgang når det spør
4. Klikk "Finish" når ferdig

**Metode B - Last ned manuelt:**
```
https://download.wireguard.com/windows-client/wireguard-installer.exe
```

### Steg 1.2: Generer nøkkelpar for KLIENT

**Åpne PowerShell som Administrator:**

```powershell
# Gå til WireGuard-mappen
cd "C:\Program Files\WireGuard"

# Generer private key for klient
.\wg.exe genkey | Tee-Object -FilePath client_private.key

# Generer public key fra private key
Get-Content client_private.key | .\wg.exe pubkey | Tee-Object -FilePath client_public.key

# Vis nøklene (lagre disse!)
Write-Host "`nCLIENT PRIVATE KEY:" -ForegroundColor Cyan
Get-Content client_private.key
Write-Host "`nCLIENT PUBLIC KEY:" -ForegroundColor Green
Get-Content client_public.key
```

**⚠️ VIKTIG: Lagre output!**
```
CLIENT PRIVATE KEY: <lagre denne>
CLIENT PUBLIC KEY: <lagre denne>
```

---

## FASE 2: Installere og konfigurere WireGuard på SERVER

### Steg 2.1: Koble til server via Remote Desktop

```bash
# Fra din maskin (WSL eller cmd)
mstsc /v:79.143.188.90
```

Eller:
1. Trykk Windows + R
2. Skriv: `mstsc /v:79.143.188.90`
3. Logg inn med dine legitimasjoner

### Steg 2.2: Last ned WireGuard på serveren

**På serveren (via RDP), åpne PowerShell som Administrator:**

```powershell
# Last ned WireGuard installer
Invoke-WebRequest -Uri "https://download.wireguard.com/windows-client/wireguard-installer.exe" -OutFile "$env:TEMP\wireguard-installer.exe"

# Installer
Start-Process "$env:TEMP\wireguard-installer.exe" -Wait
```

Eller manuelt:
1. Åpne browser på serveren
2. Gå til: https://www.wireguard.com/install/
3. Last ned Windows installer
4. Kjør installeren

### Steg 2.3: Generer nøkkelpar for SERVER

**På serveren, i PowerShell som Administrator:**

```powershell
# Gå til WireGuard-mappen
cd "C:\Program Files\WireGuard"

# Generer private key for server
.\wg.exe genkey | Tee-Object -FilePath server_private.key

# Generer public key fra private key
Get-Content server_private.key | .\wg.exe pubkey | Tee-Object -FilePath server_public.key

# Vis nøklene
Write-Host "`nSERVER PRIVATE KEY:" -ForegroundColor Cyan
Get-Content server_private.key
Write-Host "`nSERVER PUBLIC KEY:" -ForegroundColor Green
Get-Content server_public.key
```

**⚠️ VIKTIG: Lagre output!**
```
SERVER PRIVATE KEY: <lagre denne>
SERVER PUBLIC KEY: <lagre denne>
```

### Steg 2.4: Opprett server-konfigurasjon

**På serveren, opprett fil: `C:\Program Files\WireGuard\wg0.conf`**

```powershell
# Opprett konfigurasjonsfil
notepad "C:\Program Files\WireGuard\wg0.conf"
```

**Lim inn følgende (ERSTATT nøklene med dine faktiske nøkler):**

```ini
[Interface]
PrivateKey = <SERVER_PRIVATE_KEY>
Address = 10.0.0.1/24
ListenPort = 51820

# Post-up kommandoer for å tillate trafikk
PostUp = netsh advfirewall firewall add rule name="WireGuard" dir=in action=allow protocol=UDP localport=51820
PostUp = netsh interface ipv4 set subinterface "wg0" mtu=1420

[Peer]
# Klient (din maskin)
PublicKey = <CLIENT_PUBLIC_KEY>
AllowedIPs = 10.0.0.2/32
PersistentKeepalive = 25
```

**Erstatt:**
- `<SERVER_PRIVATE_KEY>` → Server private key fra steg 2.3
- `<CLIENT_PUBLIC_KEY>` → Client public key fra steg 1.2

**Eksempel:**
```ini
[Interface]
PrivateKey = QKq8hL9tPz3vJ2xN4mR5sT6uV7wX8yZ9aB0cD1eF2g=
Address = 10.0.0.1/24
ListenPort = 51820

PostUp = netsh advfirewall firewall add rule name="WireGuard" dir=in action=allow protocol=UDP localport=51820
PostUp = netsh interface ipv4 set subinterface "wg0" mtu=1420

[Peer]
PublicKey = gH3iJ4kL5mN6oP7qR8sT9uV0wX1yZ2aB3cD4eF5g6h=
AllowedIPs = 10.0.0.2/32
PersistentKeepalive = 25
```

**Lagre filen** (Ctrl+S i Notepad)

### Steg 2.5: Åpne brannmur på server

**På serveren, i PowerShell som Administrator:**

```powershell
# Tillat WireGuard port 51820 gjennom brannmur
New-NetFirewallRule -DisplayName "WireGuard VPN" -Direction Inbound -LocalPort 51820 -Protocol UDP -Action Allow

# Bekreft regel ble opprettet
Get-NetFirewallRule -DisplayName "WireGuard VPN" | Format-List Name, Enabled, Direction, Action
```

### Steg 2.6: Start WireGuard på server

**Metode A - Via GUI:**
1. Åpne WireGuard app
2. Klikk "Add Tunnel" → "Add empty tunnel..."
3. Importer `C:\Program Files\WireGuard\wg0.conf`
4. Klikk "Activate"

**Metode B - Via PowerShell:**
```powershell
# Start WireGuard tunnel
& "C:\Program Files\WireGuard\wireguard.exe" /installtunnelservice "C:\Program Files\WireGuard\wg0.conf"

# Sjekk status
& "C:\Program Files\WireGuard\wg.exe" show
```

**Forventet output:**
```
interface: wg0
  public key: <SERVER_PUBLIC_KEY>
  private key: (hidden)
  listening port: 51820
```

### Steg 2.7: Del ut QGIS-mappen over SMB

**På serveren, i PowerShell som Administrator:**

```powershell
# Del ut C:\QGIS mappen
New-SmbShare -Name "QGIS" -Path "C:\QGIS" -FullAccess "Everyone"

# Tillat SMB gjennom brannmur (KUN for lokalt nettverk/VPN)
Enable-NetFirewallRule -DisplayGroup "File and Printer Sharing"

# Bekreft share er opprettet
Get-SmbShare -Name "QGIS"
```

**Forventet output:**
```
Name  ScopeName Path     Description
----  --------- ----     -----------
QGIS  *         C:\QGIS
```

---

## FASE 3: Konfigurere WireGuard på KLIENT (din maskin)

### Steg 3.1: Opprett klient-konfigurasjon

**På din maskin, åpne PowerShell som Administrator:**

```powershell
# Opprett konfigurasjonsfil
notepad "C:\Program Files\WireGuard\MinServer.conf"
```

**Lim inn følgende (ERSTATT nøklene):**

```ini
[Interface]
PrivateKey = <CLIENT_PRIVATE_KEY>
Address = 10.0.0.2/24
DNS = 1.1.1.1

[Peer]
PublicKey = <SERVER_PUBLIC_KEY>
Endpoint = 79.143.188.90:51820
AllowedIPs = 10.0.0.0/24
PersistentKeepalive = 25
```

**Erstatt:**
- `<CLIENT_PRIVATE_KEY>` → Client private key fra steg 1.2
- `<SERVER_PUBLIC_KEY>` → Server public key fra steg 2.3

**Eksempel:**
```ini
[Interface]
PrivateKey = aB1cD2eF3gH4iJ5kL6mN7oP8qR9sT0uV1wX2yZ3a4b=
Address = 10.0.0.2/24
DNS = 1.1.1.1

[Peer]
PublicKey = QKq8hL9tPz3vJ2xN4mR5sT6uV7wX8yZ9aB0cD1eF2g=
Endpoint = 79.143.188.90:51820
AllowedIPs = 10.0.0.0/24
PersistentKeepalive = 25
```

**Lagre filen** (Ctrl+S)

### Steg 3.2: Importer og aktiver VPN-tunnel

**Metode A - Via WireGuard GUI:**
1. Åpne WireGuard app (søk i Start-menyen)
2. Klikk "Add Tunnel"
3. Velg "Add empty tunnel..." eller importer `MinServer.conf`
4. Klikk "Activate"

**Metode B - Via PowerShell:**
```powershell
# Importer tunnel
& "C:\Program Files\WireGuard\wireguard.exe" /installtunnelservice "C:\Program Files\WireGuard\MinServer.conf"

# Sjekk status
& "C:\Program Files\WireGuard\wg.exe" show
```

**Forventet output når VPN er aktiv:**
```
interface: MinServer
  public key: <CLIENT_PUBLIC_KEY>
  private key: (hidden)
  listening port: <random>

peer: <SERVER_PUBLIC_KEY>
  endpoint: 79.143.188.90:51820
  allowed ips: 10.0.0.0/24
  latest handshake: 5 seconds ago
  transfer: 1.2 KiB received, 892 B sent
  persistent keepalive: every 25 seconds
```

---

## FASE 4: Test VPN-tilkobling

### Steg 4.1: Ping serveren over VPN

**På din maskin, i PowerShell:**

```powershell
# Ping server VPN-adresse
ping 10.0.0.1

# Forventet output:
# Reply from 10.0.0.1: bytes=32 time=40ms TTL=128
```

**Hvis det fungerer**: VPN er oppe! ✅
**Hvis det IKKE fungerer**: Se feilsøking nedenfor

### Steg 4.2: Test SMB-tilgang over VPN

```powershell
# List innhold i QGIS-share over VPN
dir \\10.0.0.1\QGIS

# Hvis dette fungerer, kan vi mappe disk!
```

---

## FASE 5: Koble til nettverksdisk over VPN

### Steg 5.1: Oppdater PowerShell-scriptet

**Rediger scriptet til å bruke VPN-adressen:**

```powershell
# I map-server-drive-clean.ps1, endre:
$ServerName = "10.0.0.1"  # VPN-adresse i stedet for 79.143.188.90
$ShareName = "QGIS"
$DriveLetter = "W:"
$Username = $null
```

### Steg 5.2: Kjør scriptet

**Sørg for at WireGuard VPN er aktiv først!**

```bash
# Fra WSL
powershell.exe -ExecutionPolicy Bypass -File map-server-drive-clean.ps1
```

**Forventet output:**
```
Kobler til server...
  Server: \\10.0.0.1\QGIS
  Disk: W:

Nettverksdisk koblet til!
   W: -> \\10.0.0.1\QGIS

Du kan na fa tilgang fra:
  - Windows: W:
  - WSL: /mnt/w

Tester tilgang...
Tilgang bekreftet! Forste filer/mapper:
  - fil1.txt
  - fil2.qgs
```

---

## ⚙️ Automatisering og vedlikehold

### Auto-start VPN ved oppstart

**På klient-maskinen:**

WireGuard GUI har en innebygd "Auto-start" funksjon:
1. Åpne WireGuard
2. Høyreklikk på tunnel "MinServer"
3. Velg "Properties"
4. Huk av ☑ "Start at boot"

**Eller via PowerShell:**
```powershell
Set-Service -Name "WireGuardTunnel$MinServer" -StartupType Automatic
```

### Sjekk VPN-status

```powershell
# Sjekk om VPN er aktiv
& "C:\Program Files\WireGuard\wg.exe" show

# Sjekk hvilke tunnels som kjører
Get-Service | Where-Object { $_.Name -like "WireGuardTunnel*" }
```

### Restart VPN hvis nødvendig

```powershell
# Restart tunnel via GUI: Klikk "Deactivate" → "Activate"

# Eller via PowerShell:
Restart-Service -Name "WireGuardTunnel$MinServer"
```

---

## 🔍 Feilsøking

### Problem 1: "latest handshake: never"

**Symptom**: VPN kobler ikke til serveren
```
peer: <SERVER_PUBLIC_KEY>
  endpoint: 79.143.188.90:51820
  allowed ips: 10.0.0.0/24
  latest handshake: never
```

**Løsninger:**
1. **Sjekk at port 51820 er åpen på serveren**:
```powershell
# På serveren
Test-NetConnection -ComputerName 79.143.188.90 -Port 51820
```

2. **Sjekk brannmur på serveren**:
```powershell
# På serveren
Get-NetFirewallRule -DisplayName "WireGuard VPN"
```

3. **Dobbeltsjekk nøkler**: Public/private keys må matche

### Problem 2: "ping 10.0.0.1" timeout

**Symptom**: VPN er aktiv, men server svarer ikke

**Løsninger:**
1. **Restart WireGuard på begge sider**
2. **Sjekk at server har riktig AllowedIPs**:
```ini
# På server: wg0.conf
[Peer]
AllowedIPs = 10.0.0.2/32  # Må matche klient-IP
```

3. **Sjekk at Windows brannmur tillater SMB**:
```powershell
# På serveren
Enable-NetFirewallRule -DisplayGroup "File and Printer Sharing"
```

### Problem 3: SMB fungerer ikke over VPN

**Symptom**: Ping fungerer, men `\\10.0.0.1\QGIS` gir feil

**Løsninger:**
1. **Sjekk at share eksisterer**:
```powershell
# På serveren
Get-SmbShare -Name "QGIS"
```

2. **Sjekk tilganger på share**:
```powershell
# På serveren
Get-SmbShareAccess -Name "QGIS"

# Gi full tilgang:
Grant-SmbShareAccess -Name "QGIS" -AccountName "Everyone" -AccessRight Full -Force
```

3. **Test fra klient**:
```powershell
# På klient
Test-Path "\\10.0.0.1\QGIS"
```

### Problem 4: WireGuard installer ikke funnet

**Hvis Downloads-filen er korrupt:**

```powershell
# Last ned på nytt
Invoke-WebRequest -Uri "https://download.wireguard.com/windows-client/wireguard-installer.exe" -OutFile "$env:USERPROFILE\Downloads\wireguard-installer.exe"

# Kjør
Start-Process "$env:USERPROFILE\Downloads\wireguard-installer.exe"
```

---

## 📊 Oppsummering av IP-adresser

| Enhet | Offentlig IP | VPN IP | Rolle |
|-------|--------------|--------|-------|
| Server | 79.143.188.90 | 10.0.0.1 | WireGuard server + SMB share |
| Klient (din PC) | (din IP) | 10.0.0.2 | WireGuard klient |

**Før VPN**: `\\79.143.188.90\QGIS` (fungerer IKKE - SMB blokkert)
**Etter VPN**: `\\10.0.0.1\QGIS` (fungerer ✅ - kryptert over VPN)

---

## 🔐 Sikkerhetsnotater

✅ **Hva WireGuard beskytter mot:**
- Man-in-the-middle angrep
- Avlytting av SMB-trafikk
- Uautorisert tilgang til filserver

⚠️ **Husk:**
- **ALDRI** del private keys med andre
- **IKKE** åpne SMB port 445 direkte til internett (kun 51820 for VPN)
- Bruk sterke passord for Windows-brukere
- Revurder "Everyone" tilgang på SMB-share hvis mulig

---

## 🎯 Neste steg

1. **Installer WireGuard** på begge maskiner (FASE 1 og FASE 2)
2. **Konfigurer server** (FASE 2)
3. **Konfigurer klient** (FASE 3)
4. **Test tilkobling** (FASE 4)
5. **Koble til SMB** (FASE 5)

**Estimert tid**: 15-20 minutter

---

**Lykke til med oppsettet!** 🚀

*Hvis du møter problemer, se feilsøkingsseksjonen eller spør meg!*
