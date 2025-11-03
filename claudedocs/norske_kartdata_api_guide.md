# Guide: Direkte nedlasting av norske kartdata via API/kommandolinje

Denne guiden viser hvordan du kan laste ned vektordata og høydedata fra norske kilder direkte via API og kommandolinje uten å gå gjennom web-grensesnitt.

## Oversikt over datakilder

### 1. Geonorge/Kartverket
**Hovedsider:**
- https://www.kartverket.no/api-og-data
- https://www.geonorge.no/en/for-developers/apis/
- https://kartkatalog.geonorge.no/ (søk etter datasett)

**Tilgjengelige API-typer:**
- WFS (Web Feature Service) - For vektordata
- WMS (Web Map Service) - For kartbilder
- Atom Feed - For bulk nedlasting
- REST API - For spesifikke tjenester
- Nedlastings-API - https://nedlasting.geonorge.no/api/capabilities/

---

## 2. Matrikkelen (Eiendomsdata)

### WFS-tjeneste for Eiendomskart Teig

**Endepunkt:**
```
https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig
```

**GetCapabilities (se hva som er tilgjengelig):**
```bash
curl "https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig?Service=WFS&Request=GetCapabilities"
```

**GetFeature (hent data for et avgrenset område):**
```bash
# Hent teiger innenfor et bbox (bounding box)
curl "https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig?Service=WFS&Version=2.0.0&Request=GetFeature&TypeName=app:Teig&bbox=10.0,59.0,11.0,60.0,EPSG:4326&outputFormat=application/gml+xml; version=3.2" > teiger.gml
```

**DescribeFeatureType (se datastruktur):**
```bash
curl "https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig?Service=WFS&Request=DescribeFeatureType"
```

### ATOM Feed for bulk nedlasting

**FGDB format:**
```bash
# Last ned feed XML
curl "http://nedlasting.geonorge.no/geonorge/ATOM-feeds/MatrikkelenEiendomskartTeig_AtomFeedFGDB.xml" > matrikkelen_feed.xml

# Parse XML for å finne nedlastingslenker og last ned
wget -i <lenker_fra_xml>
```

**GML format:**
```
http://nedlasting.geonorge.no/geonorge/ATOM-feeds/MatrikkelenEiendomskartTeig_AtomFeedGML.xml
```

**PostGIS format:**
```
http://nedlasting.geonorge.no/geonorge/ATOM-feeds/MatrikkelenEiendomskartTeig_AtomFeedPostGIS.xml
```

**SOSI format:**
```
http://nedlasting.geonorge.no/geonorge/ATOM-feeds/MatrikkelenEiendomskartTeig_AtomFeedSOSI.xml
```

### Geonorge nedlastings-API

**API-endepunkt:**
```
https://nedlasting.geonorge.no/api/capabilities/
```

**Eksempel - last ned matrikkelen for en kommune:**
```bash
# Finn dataset UUID fra kartkatalog
# For matrikkelen: 74340c24-1c8a-4454-b813-bfe498e80f16

# List tilgjengelige filer
curl "https://nedlasting.geonorge.no/api/capabilities/74340c24-1c8a-4454-b813-bfe498e80f16"

# Last ned fil direkte (eksempel for Oslo kommune)
wget "https://nedlasting.geonorge.no/geonorge/Matrikkelen/GML/03_Oslo_<filnavn>.zip"
```

**Tilgjengelige formater:**
- FGDB (File Geodatabase)
- GML (Geography Markup Language)
- PostGIS (SQL dump)
- SOSI (Norwegian standard)

**Geografisk inndeling:**
- Fylkesvis
- Kommunevis
- Landsfiler (hele Norge)

---

## 3. Høydedata (hoydedata.no)

### ArcGIS REST Services

**Hovedendepunkt:**
```
https://hoydedata.no/arcgis/rest/services
```

### DTM (Digital Terrain Model) - Terrengmodell

**ImageServer endepunkter:**

**DTM hoveddatasett:**
```
https://hoydedata.no/arcgis/rest/services/DTM/ImageServer
```

**DTM med lokalhøyde (farge):**
```
https://hoydedata.no/arcgis/rest/services/DTM_lokalhoyde_farge/ImageServer
```

**DTM med lokalhøyde (gråtone):**
```
https://hoydedata.no/arcgis/rest/services/DTM_lokalhoyde_graatone/ImageServer
```

**DTM punkttetthet:**
```
https://hoydedata.no/arcgis/rest/services/DTM_punkttetthet/ImageServer
```

### NHM (Nasjonal Høydemodell)

**For UTM sone 33 (dekker mesteparten av Norge):**
```
https://hoydedata.no/arcgis/rest/services/NHM_DTM_25833/ImageServer
```

**For UTM sone 32:**
```
https://hoydedata.no/arcgis/rest/services/NHM_DTM_25832/ImageServer
```

**For UTM sone 35:**
```
https://hoydedata.no/arcgis/rest/services/NHM_DTM_25835/ImageServer
```

**Topobathy (kombinert terreng og havbunn):**
```
https://hoydedata.no/arcgis/rest/services/NHM_DTM_TOPOBATHY_25833/ImageServer
```

### Eksempel på nedlasting av høydedata

**1. GetCapabilities (se metadata):**
```bash
curl "https://hoydedata.no/arcgis/rest/services/DTM/ImageServer?f=json" | jq '.'
```

**2. ExportImage (last ned et avgrenset område):**
```bash
# Definer bbox (xmin,ymin,xmax,ymax i EPSG:25833)
curl "https://hoydedata.no/arcgis/rest/services/NHM_DTM_25833/ImageServer/exportImage?bbox=263000,6650000,264000,6651000&bboxSR=25833&size=1000,1000&imageSR=25833&format=tiff&pixelType=F32&noData=0&interpolation=RSP_BilinearInterpolation&f=image" > dtm_output.tiff
```

**3. Identify (hent høyde for et punkt):**
```bash
# Hent høyde for spesifikk koordinat
curl "https://hoydedata.no/arcgis/rest/services/DTM/ImageServer/identify?geometry=263500,6650500&geometryType=esriGeometryPoint&sr=25833&f=json" | jq '.value'
```

### DOM (Digital Overflatemodell)

**DOM ImageServer:**
```
https://hoydedata.no/arcgis/rest/services/DOM/ImageServer
```

---

## 4. NGU (Norges geologiske undersøkelse)

### Løsmasser

**WMS endepunkt:**
```
https://geo.ngu.no/mapserver/LosmasserWMS2
```

**GetCapabilities:**
```bash
curl "https://geo.ngu.no/mapserver/LosmasserWMS2?SERVICE=WMS&REQUEST=GetCapabilities"
```

**GetMap (hent kartbilde):**
```bash
curl "https://geo.ngu.no/mapserver/LosmasserWMS2?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=Losmasse_flate&BBOX=6400000,0,7200000,600000&CRS=EPSG:25833&WIDTH=800&HEIGHT=600&FORMAT=image/png" > losmasser.png
```

**Metadata på Geonorge:**
```
https://kartkatalog.geonorge.no/metadata/loesmasser-wms-2/1e3fab7c-a5c3-4534-923c-b6ecace61ea8
```

### Berggrunn

**WMS endepunkt:**
```
https://geo.ngu.no/mapserver/BerggrunnWMS3
```

**GetCapabilities:**
```bash
curl "https://geo.ngu.no/mapserver/BerggrunnWMS3?SERVICE=WMS&REQUEST=GetCapabilities"
```

### Grunnundersøkelser (NADAG)

**WMS endepunkt:**
```
https://geo.ngu.no/geoserver/nadag/wms
```

**Geonorge metadata:**
```
https://kartkatalog.geonorge.no/metadata/nadag-wms/de56cd9f-10d1-4c5b-bf23-f3b0e73264cf
```

### NGU ATOM Feed for nedlasting

**Endepunkt:**
```
https://nedlasting.ngu.no/api/atomfeeds
```

```bash
curl "https://nedlasting.ngu.no/api/atomfeeds" > ngu_feeds.xml
```

---

## 5. Kulturminner (Riksantikvaren)

**Søk i Geonorge kartkatalog:**
```
https://kartkatalog.geonorge.no/metadata/kulturminner-kulturmiljoeer/17adbcac-bbb2-4efc-ab51-756573c8f178
```

**WMS/WFS tjenester:**
Kulturminnedata er tilgjengelig via WMS og WFS. Se Geonorge for oppdaterte endepunkter.

---

## 6. Arealdekke (Kartverket)

**AR5 (Arealressurskart):**
Søk i Geonorge kartkatalog etter "AR5" eller "arealdekke" for å finne aktuelle WFS/WMS tjenester.

---

## Praktiske tips for bruk i QGIS

### Legge til WFS-lag i QGIS

1. **Via GUI:**
   - Layer → Add Layer → Add WFS Layer
   - New connection
   - URL: `https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig`
   - OK → Connect → Velg lag

2. **Via Python Console i QGIS:**
```python
# Legg til WFS-lag
uri = "https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature&TYPENAME=app:Teig"
vlayer = QgsVectorLayer(uri, "Matrikkelen Teig", "WFS")
QgsProject.instance().addMapLayer(vlayer)
```

### Legge til WMS-lag i QGIS

```python
# Legg til NGU løsmasser WMS
uri = "url=https://geo.ngu.no/mapserver/LosmasserWMS2&layers=Losmasse_flate&format=image/png&crs=EPSG:25833"
rlayer = QgsRasterLayer(uri, "NGU Løsmasser", "wms")
QgsProject.instance().addMapLayer(rlayer)
```

### Legge til ArcGIS ImageServer i QGIS

```python
# Legg til høydedata DTM
uri = "url=https://hoydedata.no/arcgis/rest/services/NHM_DTM_25833/ImageServer"
rlayer = QgsRasterLayer(uri, "Høydedata DTM", "arcgismapserver")
QgsProject.instance().addMapLayer(rlayer)
```

---

## Nedlasting via kommandolinje (batch)

### Eksempel: Last ned matrikkelen for flere kommuner

```bash
#!/bin/bash

# List av kommunenummer
kommuner=("0301" "0401" "1103")  # Oslo, Hamar, Stavanger

for kommune in "${kommuner[@]}"; do
    echo "Laster ned matrikkelen for kommune $kommune"

    # Eksempel URL (må tilpasses faktisk API-struktur)
    wget "https://nedlasting.geonorge.no/geonorge/Matrikkelen/GML/${kommune}_*.zip" \
         -O "matrikkelen_${kommune}.zip"

    # Pakk ut
    unzip "matrikkelen_${kommune}.zip" -d "data/${kommune}/"
done
```

### Eksempel: Last ned høydedata for et område

```bash
#!/bin/bash

# Definer område i UTM33 koordinater
XMIN=263000
YMIN=6650000
XMAX=270000
YMAX=6660000

# Last ned DTM
curl "https://hoydedata.no/arcgis/rest/services/NHM_DTM_25833/ImageServer/exportImage?\
bbox=${XMIN},${YMIN},${XMAX},${YMAX}&\
bboxSR=25833&\
size=2000,2000&\
imageSR=25833&\
format=tiff&\
pixelType=F32&\
noData=-9999&\
interpolation=RSP_BilinearInterpolation&\
f=image" > dtm_area.tiff

echo "DTM lastet ned til dtm_area.tiff"
```

---

## Python-eksempler med OWSLib

### Installer nødvendige pakker:
```bash
conda install -c conda-forge owslib
```

### Hent features fra WFS:

```python
from owslib.wfs import WebFeatureService

# Koble til WFS
wfs = WebFeatureService(
    url='https://wfs.geonorge.no/skwms1/wfs.matrikkelen-eiendomskart-teig',
    version='2.0.0'
)

# Se tilgjengelige lag
print(list(wfs.contents))

# Hent features innenfor bbox
response = wfs.getfeature(
    typename='app:Teig',
    bbox=(10.0, 59.0, 11.0, 60.0),  # (minx, miny, maxx, maxy)
    srsname='EPSG:4326',
    outputFormat='application/gml+xml; version=3.2'
)

# Lagre til fil
with open('teiger.gml', 'wb') as f:
    f.write(response.read())
```

### Hent kartbilde fra WMS:

```python
from owslib.wms import WebMapService

# Koble til WMS
wms = WebMapService('https://geo.ngu.no/mapserver/LosmasserWMS2')

# Se tilgjengelige lag
print(list(wms.contents))

# Hent kartbilde
img = wms.getmap(
    layers=['Losmasse_flate'],
    srs='EPSG:25833',
    bbox=(0, 6400000, 600000, 7200000),
    size=(800, 600),
    format='image/png',
    transparent=True
)

# Lagre til fil
with open('losmasser.png', 'wb') as f:
    f.write(img.read())
```

### Hent høydedata fra ArcGIS ImageServer:

```python
import requests

# Definer område
bbox = "263000,6650000,264000,6651000"
url = "https://hoydedata.no/arcgis/rest/services/NHM_DTM_25833/ImageServer/exportImage"

params = {
    'bbox': bbox,
    'bboxSR': 25833,
    'size': '1000,1000',
    'imageSR': 25833,
    'format': 'tiff',
    'pixelType': 'F32',
    'noData': -9999,
    'interpolation': 'RSP_BilinearInterpolation',
    'f': 'image'
}

response = requests.get(url, params=params)

with open('dtm.tiff', 'wb') as f:
    f.write(response.content)

print("Høydedata lastet ned til dtm.tiff")
```

---

## Viktige koordinatsystemer i Norge

**EPSG-koder du vil trenge:**

- **EPSG:4326** - WGS84 (lat/lon)
- **EPSG:25832** - ETRS89 / UTM zone 32N (vest-Norge)
- **EPSG:25833** - ETRS89 / UTM zone 33N (sentral-Norge, mest brukt)
- **EPSG:25835** - ETRS89 / UTM zone 35N (øst-Norge, Finnmark)
- **EPSG:5973** - ETRS89 / UTM zone 33N + NN2000 høyde

---

## Ressurser

**Dokumentasjon:**
- Geonorge API-dokumentasjon: https://www.geonorge.no/en/for-developers/apis/
- Kartverket API-oversikt: https://www.kartverket.no/api-og-data
- NGU karttjenester: https://www.ngu.no/geologiske-kart/karttjenester
- hoydedata.no: https://hoydedata.no/

**Standarder:**
- OGC WFS standard: https://www.ogc.org/standards/wfs
- OGC WMS standard: https://www.ogc.org/standards/wms
- ArcGIS REST API: https://developers.arcgis.com/rest/

**Verktøy:**
- QGIS: https://qgis.org/
- GDAL/OGR: https://gdal.org/
- OWSLib: https://geopython.github.io/OWSLib/

---

## Lisenser

De fleste norske geodata er tilgjengelige under åpne lisenser:

- **Creative Commons BY 4.0 (CC BY 4.0)** - Matrikkelen og mye annet
- **Norsk lisens for offentlige data (NLOD)** - Mange offentlige datasett
- Sjekk alltid metadata for spesifikt datasett på Geonorge

**Viktig:** Selv om data er gratis og åpne, må du kreditere kilden i henhold til lisensvilkår.

---

*Sist oppdatert: 2025-11-01*
