# Få tilgang til W: (QGIS server) fra WSL

## ✅ Status
- ✅ WireGuard VPN er aktiv
- ✅ Nettverksdisk W: er mappet til `\\10.0.0.1\QGIS`
- ⚠️ WSL kan ikke se W: automatisk

## 🔧 Løsning: Mount W: i WSL

**Kjør dette i WSL-terminalen:**

```bash
# Opprett mount point
sudo mkdir -p /mnt/w

# Mount W: drive
sudo mount -t drvfs W: /mnt/w

# Verifiser at det fungerer
ls -lh /mnt/w/
```

**Etter dette kan du bruke `/mnt/w/` i WSL for å få tilgang til QGIS-serveren!**

---

## 🔄 Automatisk mounting ved WSL-oppstart

For å unngå å måtte kjøre mount-kommandoen hver gang:

1. **Opprett mount-script:**
```bash
cat > ~/mount-w.sh << 'EOF'
#!/bin/bash
sudo mkdir -p /mnt/w
sudo mount -t drvfs W: /mnt/w 2>/dev/null
if [ $? -eq 0 ]; then
    echo "✅ W: drive mounted at /mnt/w"
else
    echo "⚠️ W: drive already mounted or not available"
fi
EOF

chmod +x ~/mount-w.sh
```

2. **Legg til i ~/.bashrc:**
```bash
echo "~/mount-w.sh" >> ~/.bashrc
```

3. **Eller kjør manuelt når du trenger det:**
```bash
~/mount-w.sh
```

---

## 📁 Alternativ: Bruk Windows-paths direkte

Du kan også få tilgang til W: via Windows-path fra WSL:

```bash
# Via Windows PowerShell-kommandoer
powershell.exe -Command "Get-ChildItem W:\\"

# Eller kopiere filer til WSL
powershell.exe -Command "Copy-Item W:\\minefiler\\* ~/qgis_data/ -Recurse"
```

---

## 🎯 Anbefalt arbeidsflyt

**For QGIS-arbeid:**
1. Hold data på W: drive (persistert på serveren)
2. Mount W: i WSL når du trenger det
3. Eller arbeid direkte i Windows med QGIS Desktop

**For Python-scripts som trenger serverdata:**
```bash
# Mount først
~/mount-w.sh

# Deretter kan du bruke:
cd /mnt/w
ls -lh
python3 myscript.py --input /mnt/w/data.geojson
```

---

## 🔍 Feilsøking

**Problem: "mount: /mnt/w: special device W: does not exist"**
- Løsning: Sjekk at W: er mappet i Windows først
  ```powershell
  # I PowerShell
  Get-PSDrive W
  ```

**Problem: "Permission denied"**
- Løsning: Bruk `sudo` for mount-kommandoen

**Problem: "Transport endpoint is not connected"**
- Løsning: Unmount og mount på nytt
  ```bash
  sudo umount /mnt/w
  sudo mount -t drvfs W: /mnt/w
  ```

---

*Opprettet: 2025-11-03*
