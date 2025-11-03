# 🤖 TASK SCHEDULER OPPSETT - Automatisk tilkobling ved oppstart

**Opprettet:** 2025-11-03
**Formål:** Automatisk kjøring av QGIS server tilkobling ved Windows innlogging

---

## ⚡ AUTOMATISK OPPSETT (Anbefalt)

### Steg 1: Kjør setup-scriptet

**Åpne PowerShell som Administrator:**
1. Trykk `Windows` tast
2. Skriv `PowerShell`
3. **Høyreklikk** på "Windows PowerShell"
4. Velg **"Run as Administrator"**

**Kjør setup-scriptet:**
```powershell
cd C:\users\klaus\klauspython\Qgis
.\setup-auto-start.ps1
```

**Hva skjer:**
- ✅ Sjekker at auto-connect script eksisterer
- ✅ Oppretter scheduled task
- ✅ Konfigurerer trigger (ved innlogging)
- ✅ Setter riktige rettigheter
- ✅ Tester oppsettet (valgfritt)

**Ferdig!** Task Scheduler er nå konfigurert.

---

## 📋 MANUELL OPPSETT (Hvis automatisk ikke fungerer)

### Steg 1: Åpne Task Scheduler

**Metode 1:**
- Trykk `Windows + R`
- Skriv: `taskschd.msc`
- Trykk `Enter`

**Metode 2:**
- Høyreklikk på Start-menyen
- Velg "Computer Management"
- Naviger til: "System Tools" → "Task Scheduler"

### Steg 2: Opprett ny task

1. **I Task Scheduler:**
   - Klikk på "Create Task..." (ikke "Create Basic Task")

2. **General tab:**
   - **Name:** `Connect QGIS Server`
   - **Description:** `Kobler automatisk til QGIS-serveren via WireGuard VPN`
   - **Security options:**
     - ☑ Run whether user is logged on or not
     - ☑ Run with highest privileges
   - **Configure for:** Windows 10

3. **Triggers tab:**
   - Klikk "New..."
   - **Begin the task:** `At log on`
   - **Settings:**
     - ⦿ Specific user: `klaus` (eller ditt brukernavn)
   - **Advanced settings:**
     - ☑ Enabled
   - Klikk "OK"

4. **Actions tab:**
   - Klikk "New..."
   - **Action:** `Start a program`
   - **Program/script:** `powershell.exe`
   - **Add arguments:**
     ```
     -ExecutionPolicy Bypass -WindowStyle Hidden -File "C:\users\klaus\klauspython\Qgis\auto-connect-server.ps1"
     ```
   - Klikk "OK"

5. **Conditions tab:**
   - **Network:**
     - ☑ Start only if the following network connection is available: Any connection
   - **Power:**
     - ☑ Start the task only if the computer is on AC power (fjern haken hvis laptop)

6. **Settings tab:**
   - ☑ Allow task to be run on demand
   - ☑ Run task as soon as possible after a scheduled start is missed
   - ☑ If the task fails, restart every: `1 minute` (3 attempts)
   - ☐ Stop the task if it runs longer than: `3 days` (endre til 5 minutter)

7. **Klikk "OK"**
   - Skriv inn passord hvis Windows ber om det

### Steg 3: Verifiser oppsettet

**Åpne Task Scheduler Library:**
- Du skal nå se "Connect QGIS Server" i listen
- Status skal være "Ready"

**Test tasken:**
1. Høyreklikk på "Connect QGIS Server"
2. Velg "Run"
3. Vent 5-10 sekunder
4. Sjekk at W: drive er tilgjengelig:
   ```powershell
   dir W:\
   ```

---

## 🔍 VERIFISERING

### Sjekk at tasken eksisterer

**PowerShell:**
```powershell
Get-ScheduledTask -TaskName "Connect QGIS Server"
```

**Forventet output:**
```
TaskPath  TaskName              State
--------  --------              -----
\         Connect QGIS Server   Ready
```

### Sjekk siste kjøring

**PowerShell:**
```powershell
Get-ScheduledTaskInfo -TaskName "Connect QGIS Server"
```

**Forventet output:**
```
LastRunTime        : 11/3/2025 10:15:32 AM
LastTaskResult     : 0
NextRunTime        :
NumberOfMissedRuns : 0
```

**LastTaskResult koder:**
- `0` = Success ✅
- `1` = Incorrect function
- `2` = File not found
- Andre = Feil (google koden for detaljer)

### Sjekk log-filen

**PowerShell:**
```powershell
Get-Content C:\users\klaus\qgis-connect.log -Tail 30
```

**Skal vise output fra auto-connect scriptet:**
```
================================================================
  AUTO-CONNECT TIL QGIS SERVER
================================================================

[1/4] Sjekker WireGuard VPN...
   ✓ OK: WireGuard VPN er aktiv
...
```

---

## 🧪 TESTING

### Test 1: Manuell kjøring

**PowerShell:**
```powershell
Start-ScheduledTask -TaskName "Connect QGIS Server"
```

**Vent 5 sekunder, så sjekk:**
```powershell
# Sjekk W: drive
dir W:\

# Sjekk log
Get-Content C:\users\klaus\qgis-connect.log -Tail 10
```

### Test 2: Test ved innlogging

1. **Logg ut av Windows**
2. **Logg inn igjen**
3. **Vent 10-15 sekunder** (tasken trenger tid til å starte)
4. **Sjekk W: drive:**
   ```powershell
   dir W:\
   ```

**Hvis W: ikke er tilgjengelig:**
- Sjekk Task Scheduler → "Connect QGIS Server" → Last Run Time
- Sjekk log: `C:\users\klaus\qgis-connect.log`

### Test 3: Test med nettverkskontroll

**Simuler innlogging uten nettverk:**
1. Deaktiver WiFi/Ethernet
2. Kjør tasken manuelt:
   ```powershell
   Start-ScheduledTask -TaskName "Connect QGIS Server"
   ```
3. **Forventet:** Tasken skal feile (ingen tilkobling til server)

4. Aktiver WiFi/Ethernet
5. Start WireGuard
6. Kjør tasken igjen
7. **Forventet:** Tasken skal lykkes

---

## 🔧 ADMINISTRERING

### Deaktivere auto-start (midlertidig)

**PowerShell:**
```powershell
Disable-ScheduledTask -TaskName "Connect QGIS Server"
```

**Aktivere igjen:**
```powershell
Enable-ScheduledTask -TaskName "Connect QGIS Server"
```

### Endre delay etter innlogging

Hvis tasken starter for tidlig (før WireGuard), legg til delay:

1. Åpne Task Scheduler
2. Høyreklikk på "Connect QGIS Server" → Properties
3. **Triggers tab** → Edit trigger
4. **Advanced settings:**
   - ☑ Delay task for: `30 seconds` (eller 1 minute)
5. OK

### Slette tasken

**PowerShell:**
```powershell
Unregister-ScheduledTask -TaskName "Connect QGIS Server" -Confirm:$false
```

**Eller via GUI:**
1. Åpne Task Scheduler
2. Høyreklikk på "Connect QGIS Server"
3. Delete

---

## 🐛 FEILSØKING

### Problem: Task vises ikke i Task Scheduler

**Løsning:**
```powershell
# Sjekk om tasken eksisterer
Get-ScheduledTask | Where-Object {$_.TaskName -like "*QGIS*"}

# Kjør setup-scriptet på nytt som Administrator
.\setup-auto-start.ps1
```

### Problem: LastTaskResult er ikke 0

**Feilkoder:**
- `0x1` (1) = Script ikke funnet
  - **Løsning:** Sjekk at `C:\users\klaus\klauspython\Qgis\auto-connect-server.ps1` eksisterer

- `0x2` (2) = Access denied
  - **Løsning:** Kjør tasken med "highest privileges"

- `0x41301` = Task is currently running
  - **Løsning:** Vent til forrige kjøring er ferdig

**Debugging:**
```powershell
# Kjør script manuelt for å se feil
cd C:\users\klaus\klauspython\Qgis
.\auto-connect-server.ps1
```

### Problem: W: drive blir ikke mappet

**Sjekk:**
1. WireGuard VPN status
2. Nettverkstilkobling
3. Server tilgjengelighet: `Test-Connection 10.0.0.1`

**Test manuelt:**
```powershell
# Kjør auto-connect manuelt
.\auto-connect-server.ps1

# Hvis det fungerer manuelt, men ikke via task:
# → Sjekk task credentials og privileges
```

### Problem: Task starter for tidlig (før nettverk er klart)

**Løsning 1: Legg til delay**
- Triggers → Edit → Advanced → Delay task for: 30 seconds

**Løsning 2: Legg til retry i scriptet**
- auto-connect-server.ps1 har allerede retry logikk
- Task Scheduler → Settings → "If the task fails, restart every: 1 minute"

### Problem: Log-fil viser ingenting

**Sjekk output redirection:**
```powershell
# I Task Scheduler → Actions → Edit
# Arguments skal inneholde:
-ExecutionPolicy Bypass -WindowStyle Hidden -File "C:\users\klaus\klauspython\Qgis\auto-connect-server.ps1" > "C:\users\klaus\qgis-connect.log" 2>&1
```

**Test logging:**
```powershell
# Kjør med output redirect
powershell.exe -ExecutionPolicy Bypass -File "C:\users\klaus\klauspython\Qgis\auto-connect-server.ps1" > "C:\users\klaus\test.log" 2>&1

# Sjekk output
Get-Content C:\users\klaus\test.log
```

---

## 📊 AVANSERT KONFIGURASJON

### Kjør task flere ganger per dag (ikke bare ved innlogging)

**Legg til ekstra trigger:**
1. Task Scheduler → "Connect QGIS Server" → Properties
2. Triggers → New...
3. **Begin the task:** On a schedule
4. **Settings:** Daily, repeat every 4 hours
5. OK

### Kjør kun hvis spesifikt nettverk er tilgjengelig

**Conditions tab:**
- ☑ Start only if the following network connection is available
- Velg spesifikt nettverk (WiFi/Ethernet)

### Email varsling ved feil

**Legg til email action:**
⚠️ Krever SMTP konfigurering i Windows

1. Actions → New...
2. **Action:** Send an e-mail
3. Konfigurer SMTP settings
4. **Trigger:** Kun ved feil (krever ekstra script)

---

## ✅ SUKSESSKRITERIER

Task Scheduler er korrekt konfigurert når:

- [ ] Tasken vises i Task Scheduler Library
- [ ] Status er "Ready"
- [ ] LastTaskResult er `0` (success)
- [ ] W: drive er tilgjengelig etter innlogging
- [ ] Log-filen viser successful output
- [ ] Manual test (Start-ScheduledTask) fungerer
- [ ] Test med logg ut/inn fungerer

---

## 🔄 WSL AUTO-MOUNT (Bonus)

For å også auto-mount i WSL ved terminal start:

**Legg til i ~/.bashrc:**
```bash
# Auto-mount W: drive i WSL
if ! mountpoint -q /mnt/w 2>/dev/null; then
    if powershell.exe -Command "Test-Path W:\" 2>/dev/null | grep -q "True"; then
        sudo mount -t drvfs W: /mnt/w 2>/dev/null && echo "✓ W: mounted at /mnt/w"
    fi
fi
```

**Eller kjør manuelt:**
```bash
~/mount-w.sh
```

---

## 📞 SUPPORT

**Hvis ingenting fungerer:**

1. **Sjekk logs:**
   ```powershell
   Get-Content C:\users\klaus\qgis-connect.log
   ```

2. **Test manuelt:**
   ```powershell
   .\auto-connect-server.ps1
   ```

3. **Sjekk task detaljer:**
   ```powershell
   Get-ScheduledTask -TaskName "Connect QGIS Server" | Format-List *
   Get-ScheduledTaskInfo -TaskName "Connect QGIS Server" | Format-List *
   ```

4. **Event Viewer:**
   - `eventvwr.msc`
   - Naviger til: Windows Logs → Application
   - Filter på "Task Scheduler"

---

*Sist oppdatert: 2025-11-03 | Av: Claude Code*
