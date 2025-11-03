#!/usr/bin/env python3
"""
Skript for å laste ned kartdata for Hægebostad kommune (4226)
"""

import subprocess
import os

# Hægebostad kommune
KOMMUNE_NR = "4226"
KOMMUNE_NAVN = "Haegebostad"
UTM_SONE = "25833"  # UTM33

# Output directory
OUTPUT_DIR = f"kartdata_{KOMMUNE_NAVN}"
os.makedirs(OUTPUT_DIR, exist_ok=True)

print(f"📥 Laster ned kartdata for {KOMMUNE_NAVN} kommune ({KOMMUNE_NR})...")
print(f"📁 Data lagres i: {OUTPUT_DIR}/")
print()

# =============================================================================
# 1. MATRIKKELEN (Eiendomsgrenser) via WFS
# =============================================================================
print("1️⃣  Matrikkelen - Eiendomsgrenser (Teig)")
wfs_url = "https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig"

# Hent bbox for Hægebostad
# Hægebostad: ca 7.0-8.5E, 58.0-58.5N (rough estimate)
# I UTM33: ca 367000-420000E, 6430000-6485000N

bbox_utm33 = "367000,6430000,420000,6485000"

cmd_matrikkelen = [
    "curl", "-o", f"{OUTPUT_DIR}/matrikkelen_teig.gml",
    f"{wfs_url}?Service=WFS&Version=2.0.0&Request=GetFeature&TypeName=app:Teig"
    f"&bbox={bbox_utm33},{UTM_SONE}&outputFormat=application/gml+xml"
]

print(f"   Kjører: WFS GetFeature for eiendomsgrenser...")
try:
    subprocess.run(cmd_matrikkelen, check=True, capture_output=True)
    print(f"   ✅ Lastet ned: {OUTPUT_DIR}/matrikkelen_teig.gml")
except subprocess.CalledProcessError as e:
    print(f"   ❌ Feil ved nedlasting: {e}")

print()

# =============================================================================
# 2. LØSMASSER (NGU) via WMS (kun kartbilde, ikke vektordata)
# =============================================================================
print("2️⃣  NGU Løsmasser (WMS - kartbilde)")
print("   ℹ️  NGU tilbyr ikke vektordata via API, kun WMS kartbilder")
print("   💡 For vektordata: Last ned manuelt fra geonorge.no")
print()

# =============================================================================
# 3. AR5 AREALDEKKE
# =============================================================================
print("3️⃣  AR5 Arealdekke")
print("   ℹ️  AR5 må lastes ned via Geonorge nedlastings-API")
print("   💡 Søk etter 'AR5' på kartkatalog.geonorge.no")
print()

# =============================================================================
# 4. KULTURMINNER
# =============================================================================
print("4️⃣  Kulturminner")
print("   ℹ️  Kulturminnedata må lastes ned via Riksantikvaren/Geonorge")
print("   💡 Søk etter 'kulturminner' på kartkatalog.geonorge.no")
print()

print("="*60)
print("📝 NESTE STEG:")
print("1. Sjekk filen: matrikkelen_teig.gml")
print("2. For andre datasett: Bruk Geonorge nedlastings-API eller")
print("   kartkatalog.geonorge.no for manuell nedlasting")
print("3. Åpne filene i QGIS")
print("="*60)
