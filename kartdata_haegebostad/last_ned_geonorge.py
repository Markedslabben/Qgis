#!/usr/bin/env python3
"""
Hjelpeskript for nedlasting av kartdata fra Geonorge
for Hægebostad kommune (4226)

Dette skriptet genererer URLer og kommandoer for nedlasting.
"""

import json

KOMMUNE_NR = "4226"
KOMMUNE_NAVN = "Hægebostad"
UTM_SONE = "25833"

print("="*70)
print(f"📥 KARTDATA-NEDLASTING FOR {KOMMUNE_NAVN.upper()} KOMMUNE ({KOMMUNE_NR})")
print("="*70)
print()

# =============================================================================
# 1. MATRIKKELEN
# =============================================================================
print("1️⃣  MATRIKKELEN (Eiendomsgrenser)")
print("-" * 70)
print()
print("🔗 Manuell nedlasting:")
print("   1. Gå til: https://nedlasting.geonorge.no/")
print("   2. Søk: 'Matrikkelen eiendomskart teig'")
print(f"   3. Velg kommune: {KOMMUNE_NAVN} ({KOMMUNE_NR})")
print(f"   4. Format: GML 3.2.1")
print(f"   5. Projeksjon: EPSG:{UTM_SONE}")
print()
print("💡 Alternativ: Legg til WFS direkte i QGIS")
print("   URL: https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig")
print(f"   Filter: \"kommunenummer\" = '{KOMMUNE_NR}'")
print()

# =============================================================================
# 2. AR5 AREALDEKKE
# =============================================================================
print("2️⃣  AR5 AREALDEKKE")
print("-" * 70)
print()
print("🔗 Nedlasting:")
print("   1. Gå til: https://kartkatalog.geonorge.no/")
print("   2. Søk: 'AR5 arealressurskart flater'")
print(f"   3. Velg kommune: {KOMMUNE_NAVN} ({KOMMUNE_NR})")
print(f"   4. Format: GML eller FGDB")
print(f"   5. Projeksjon: EPSG:{UTM_SONE}")
print()

# =============================================================================
# 3. NGU LØSMASSER
# =============================================================================
print("3️⃣  NGU LØSMASSER")
print("-" * 70)
print()
print("⚠️  NGU tilbyr kun WMS (kartbilder), ikke vektordata via API")
print()
print("💡 Løsning 1: Legg til WMS i QGIS")
print("   URL: https://geo.ngu.no/mapserver/LosmasserWMS2")
print("   Lag: Losmasse_flate")
print()
print("💡 Løsning 2: Last ned vektordata manuelt")
print("   1. Gå til: https://kartkatalog.geonorge.no/")
print("   2. Søk: 'løsmasser NGU'")
print("   3. Last ned for Agder fylke")
print()

# =============================================================================
# 4. KULTURMINNER
# =============================================================================
print("4️⃣  KULTURMINNER")
print("-" * 70)
print()
print("🔗 Nedlasting:")
print("   1. Gå til: https://kartkatalog.geonorge.no/")
print("   2. Søk: 'kulturminner'")
print(f"   3. Velg kommune: {KOMMUNE_NAVN} ({KOMMUNE_NR})")
print(f"   4. Format: GML eller FGDB")
print(f"   5. Projeksjon: EPSG:{UTM_SONE}")
print()

# =============================================================================
# QGIS INSTRUKSJONER
# =============================================================================
print("="*70)
print("📖 HVORDAN BRUKE I QGIS")
print("="*70)
print()
print("METODE 1: Importer nedlastede filer")
print("   - Layer → Add Layer → Add Vector Layer")
print("   - Velg .gml eller .gdb fil")
print()
print("METODE 2: Legg til WFS/WMS direkte")
print("   - Layer → Add Layer → Add WFS/WMS Layer")
print("   - Opprett ny tilkobling med URLene over")
print()
print("VIKTIG: Sett prosjektets CRS til EPSG:25833")
print("   - Project → Properties → CRS → EPSG:25833")
print()

print("="*70)
print("✅ Neste steg:")
print("   1. Følg instruksjonene over for å laste ned data")
print("   2. Les INSTRUKSJONER.md for mer detaljert informasjon")
print("   3. Åpne QGIS og importer datasettene")
print("="*70)
