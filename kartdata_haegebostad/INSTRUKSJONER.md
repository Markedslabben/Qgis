# Nedlastingsinstruksjoner for Hægebostad kommune (4226)

## Metode 1: Geonorge Nedlastings-API (Anbefalt)

### 1. Matrikkelen (Eiendomsgrenser)

**Gå til:**
https://nedlasting.geonorge.no/

**Søk etter:** "Matrikkelen eiendomskart teig"

**Velg:**
- Kommune: **Hægebostad** (4226)
- Format: **GML 3.2.1** (best for QGIS)
- Projeksjon: **EPSG:25833** (UTM sone 33)

**Direkte lenke (hvis tilgjengelig):**
```
https://nedlasting.geonorge.no/geonorge/Matrikkelen/GML/Basisdata_4226_Hægebostad_25833_MatrikkelenEiendomskartTeig_GML.zip
```

---

### 2. AR5 Arealdekke

**Gå til:**
https://kartkatalog.geonorge.no/

**Søk etter:** "AR5"

**Dataset:** "AR5 Arealressurskart - Flater"

**Nedlasting:**
1. Klikk på "Last ned eller bestill"
2. Velg kommune: **Hægebostad** (4226)
3. Format: **GML** eller **FGDB**
4. Projeksjon: **EPSG:25833**

---

### 3. NGU Løsmasser

**VIKTIG:** NGU tilbyr kun WMS (kartbilder), ikke vektordata via API.

**Alternativer:**
- **A) WMS i QGIS** (kartbilde-lag, ikke vektordata):
  - URL: `https://geo.ngu.no/mapserver/LosmasserWMS2`
  - Lag: `Losmasse_flate`

- **B) Last ned vektordata manuelt:**
  1. Gå til: https://kartkatalog.geonorge.no/
  2. Søk: "løsmasser NGU"
  3. Last ned for Agder fylke eller hele Norge

---

### 4. Kulturminner

**Gå til:**
https://kartkatalog.geonorge.no/

**Søk etter:** "kulturminner"

**Dataset:** "Kulturminner"

**Nedlasting:**
1. Velg kommune: **Hægebostad** (4226)
2. Format: **GML** eller **FGDB**
3. Projeksjon: **EPSG:25833**

---

## Metode 2: Bruk WFS direkte i QGIS

### Matrikkelen WFS

1. Åpne QGIS
2. **Layer → Add Layer → Add WFS Layer**
3. **New connection:**
   - Name: `Matrikkelen Teig`
   - URL: `https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig`
4. **Connect**
5. Velg lag: `app:Teig`
6. **Add**
7. Bruk "Filter" for å begrense til Hægebostad:
   ```
   "kommunenummer" = '4226'
   ```

### NGU Løsmasser WMS

1. **Layer → Add Layer → Add WMS/WMTS Layer**
2. **New connection:**
   - Name: `NGU Løsmasser`
   - URL: `https://geo.ngu.no/mapserver/LosmasserWMS2`
3. **Connect**
4. Velg lag: `Losmasse_flate`
5. **Add**

---

## Anbefalte filformater for QGIS

| Datatype | Format | Hvorfor |
|----------|--------|---------|
| Eiendomsgrenser | GML 3.2.1 | Standard norsk vektorformat |
| AR5 | FGDB eller GML | FGDB raskere, GML mer universell |
| Løsmasser | WMS (kartbilde) | NGU tilbyr ikke vektordata via API |
| Kulturminner | GML | Standard for norske geodata |

---

## Koordinatsystem

For Hægebostad (Agder) bruker du:
- **EPSG:25833** - ETRS89 / UTM zone 33N (anbefalt)
- Alternativt **EPSG:25832** - ETRS89 / UTM zone 32N

---

## Neste steg

1. Last ned datasettene via Geonorge (Metode 1)
2. Alternativt: Legg til WFS/WMS-lag direkte i QGIS (Metode 2)
3. Åpne QGIS og importer filene
4. Sett prosjektets CRS til EPSG:25833

---

*Opprettet: 2025-11-03*
