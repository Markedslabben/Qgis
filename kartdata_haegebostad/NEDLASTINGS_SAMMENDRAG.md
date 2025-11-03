# Nedlasting av kartdata for Hægebostad kommune (4226)

**Dato:** 2025-11-03
**Status:** Delvis fullført

---

## ✅ FULLFØRT

### 1. Matrikkelen - Eiendomsgrenser
- **Fil:** `matrikkelen_haegebostad.gml`
- **Størrelse:** 25 MB
- **Format:** GML 3.2.1
- **Projeksjon:** EPSG:25833 (UTM Zone 33)
- **Kilde:** WFS fra Geonorge
- **Endpoint:** `https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig`
- **Innhold:** Eiendomsgrenser (teiger) for Hægebostad kommune
- **Kvalitet:** ✅ Validert - inneholder data for kommunenr 4226

**Import til QGIS:**
```
Layer → Add Layer → Add Vector Layer
Velg fil: matrikkelen_haegebostad.gml
```

---

## ⚠️ KREVER MANUELL NEDLASTING

### 2. AR5 - Arealressurskart (Arealdekke)

**Problem:** AR5 er tilgjengelig fra NIBIO, ikke direkte via Geonorge WFS
**Løsning:** Manuell nedlasting fra NIBIO

**Nedlastingsmetoder:**

#### Metode 1: NIBIO Nedlastingsportal (Anbefalt)
1. Gå til: https://kart8.nibio.no/nedlasting/dashboard
2. Velg **FKB-AR5** fra kartlag
3. Zoom til Hægebostad kommune eller søk etter kommune 4226
4. Velg ønsket område
5. Last ned som **GML** eller **GeoPackage**
6. Projeksjon: **EPSG:25833**

#### Metode 2: WMS-tjeneste i QGIS (Kun visning)
```
Layer → Add Layer → Add WMS/WMTS Layer
URL: https://wms.nibio.no/cgi-bin/ar5?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetCapabilities
Lag: AR5
```
⚠️ WMS gir kun kartbilder, ikke vektordata

#### Metode 3: Geonorge Portal
1. Gå til: https://kartkatalog.geonorge.no/
2. Søk: "FKB-AR5" eller "arealressurskart"
3. Velg kommune: Hægebostad (4226)
4. Format: GML eller FGDB
5. Projeksjon: EPSG:25833

---

### 3. NGU Løsmassekart

**Problem:** NGU tilbyr primært WMS (kartbilder), ikke vektordata via API
**Løsning:** Bruk WMS eller last ned manuelt

#### Metode 1: WMS-tjeneste i QGIS
```
Layer → Add Layer → Add WMS/WMTS Layer
URL: https://geo.ngu.no/mapserver/LosmasserWMS2
Lag: Losmasse_flate
```
⚠️ WMS gir kun kartbilder, ikke vektordata

#### Metode 2: Manuell nedlasting av vektordata
1. Gå til: https://kartkatalog.geonorge.no/
2. Søk: "løsmasser NGU"
3. Velg Agder fylke (Hægebostad ligger i Agder)
4. Last ned komplett datasett for fylket
5. Klipp ut Hægebostad-området i QGIS

**NGU Nedlastingsside:**
- https://www.ngu.no/emne/kartdata

---

### 4. Kulturminner

**Nedlasting fra Geonorge:**

#### Metode 1: Geonorge Portal
1. Gå til: https://kartkatalog.geonorge.no/
2. Søk: "kulturminner" eller "kulturminnevern"
3. Velg kommune: Hægebostad (4226)
4. Format: GML eller FGDB
5. Projeksjon: EPSG:25833

#### Metode 2: Kulturminnesøk (Riksantikvaren)
1. Gå til: https://kulturminnesok.no/
2. Søk på Hægebostad
3. Eksporter data som GeoJSON eller KML
4. Importer til QGIS og konverter til EPSG:25833

---

## 📋 QGIS OPPSETT

### Sett prosjektets CRS
```
Project → Properties → CRS
Velg: EPSG:25833 - ETRS89 / UTM zone 33N
```

### Import av nedlastede data
```
Layer → Add Layer → Add Vector Layer
Velg filer:
  - matrikkelen_haegebostad.gml
  - ar5_haegebostad.[gml/gpkg] (etter nedlasting)
  - losmasser_agder.[format] (etter nedlasting)
  - kulturminner_haegebostad.[format] (etter nedlasting)
```

---

## 🔧 TEKNISK INFORMASJON

### Koordinatsystem
- **EPSG:25833** - ETRS89 / UTM zone 33N
- Dette er standard for Norge sør for 66°N

### WFS Query brukt for Matrikkelen
```bash
curl -G "https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig" \
  --data-urlencode "service=WFS" \
  --data-urlencode "version=2.0.0" \
  --data-urlencode "request=GetFeature" \
  --data-urlencode "typename=app:Teig" \
  --data-urlencode "srsName=EPSG:25833" \
  --data-urlencode "outputFormat=application/gml+xml; version=3.2" \
  --data-urlencode "filter=<Filter xmlns='http://www.opengis.net/fes/2.0'><PropertyIsEqualTo><ValueReference>kommunenummer</ValueReference><Literal>4226</Literal></PropertyIsEqualTo></Filter>" \
  -o matrikkelen_haegebostad.gml
```

---

## 📂 FILSTRUKTUR

```
kartdata_haegebostad/
├── NEDLASTINGS_SAMMENDRAG.md          (Dette dokumentet)
├── INSTRUKSJONER.md                    (Detaljerte instruksjoner)
├── last_ned_geonorge.py               (Hjelpeskript)
├── matrikkelen_haegebostad.gml        (✅ Ferdig - 25 MB)
├── ar5_haegebostad.[gml/gpkg]         (⏳ Manuell nedlasting)
├── losmasser_agder.[format]           (⏳ Manuell nedlasting)
└── kulturminner_haegebostad.[format]  (⏳ Manuell nedlasting)
```

---

## 🎯 NESTE STEG

1. ✅ Matrikkelen er klar til bruk
2. ⏳ Følg instruksjonene over for å laste ned AR5, løsmasser og kulturminner
3. 📥 Kopier ferdig nedlastede filer til server `/mnt/w/` når du ønsker
4. 🗺️ Åpne QGIS og importer datasettene

---

## 📞 SUPPORT

**Geonorge support:** post@geonorge.no
**NIBIO support:** gisdrift@nibio.no
**NGU support:** ngu@ngu.no

---

*Generert: 2025-11-03 via Claude Code*
