# System Architecture

## 1. Overview

This document describes the original PostGIS–GeoServer-based architecture of the EU-MAT urban material mining tool demonstration.

The architecture separates spatial data processing, data storage, data publication and frontend visualization.

This implementation is preserved in the `postgis-geoserver-demo` branch as an alternative architecture for future development.

## 2. Architecture diagram

```text
Source spatial datasets
          |
          v
    MINING_METHOD
      R processing
          |
          v
   Processed datasets
          |
          | Data import
          v
       PostGIS
    PostgreSQL 17
     PostGIS 3.6
          |
          | Database connection
          v
       GeoServer
         3.0.2
          |
          | GeoWebCache / WMTS / MVT
          v
    MapLibre GL JS
         3.5.2
          |
          v
      Web browser
```

PostGIS and GeoServer are managed using Docker Compose. The frontend is a separate browser-based application implemented using HTML, CSS and JavaScript.

## 3. System components

| Component | Responsibility |
|---|---|
| MINING_METHOD | Spatial analysis and material stock estimation |
| PostGIS | Spatial data storage |
| GeoServer | Spatial data publication |
| GeoWebCache | Vector tile generation and caching |
| MapLibre GL JS | Interactive map visualization |
| MapTiler | External basemap |
| Docker Compose | Management of backend services |

## 4. Data processing

The material stock estimation methodology is maintained separately in the MINING_METHOD repository.

Processed spatial datasets are imported into PostGIS.

The frontend does not calculate material stock estimates. It visualizes and filters previously calculated material quantities stored in the published spatial dataset.

The current data import workflow is not automated.

## 5. Database layer

The database uses PostgreSQL 17.11 and PostGIS 3.6.4.

The following tables are stored in the `training` schema:

- `buildings_demo`
- `material_stock_import`
- `facilities`

All three tables use 2D point geometries in EPSG:3067.

The primary dataset used by the frontend is `training.material_stock_import`.

Refer to:

- `postgis/README.md`
- `postgis/DATA_MODEL.md`
- `postgis/schema.sql`

## 6. Spatial data publication

GeoServer connects to PostGIS through the internal Docker network using a dedicated read-only database role.

The following layers are published in the `eumat` workspace:

- `eumat:buildings_demo`
- `eumat:material_stock_import`

GeoWebCache provides vector tiles through the WMTS service.

The frontend uses the EPSG:900913 gridset and the Mapbox Vector Tile (MVT) format.

Detailed publication settings and exported configuration files are provided in the `geoserver/` directory.

## 7. Frontend architecture

The frontend consists of the following files:

| File | Responsibility |
|---|---|
| index.html | Application structure and library loading |
| style.css | User interface and map styling |
| script.js | Map initialization, data sources and interaction logic |
| app-config.js | GeoServer connection and layer configuration |
| config.js | Local MapTiler API key configuration |

The local `config.js` file is excluded from Git.

### 7.1 Application configuration

GeoServer connection parameters are defined in `app-config.js`:

```javascript
window.APP_CONFIG = {
    geoserverWmtsUrl: 'http://localhost:8080/geoserver/gwc/service/wmts',
    buildingsLayerName: 'eumat:material_stock_import',
    buildingsSourceLayer: 'material_stock_import'
};
```

This separates environment-specific service configuration from the main application logic.

### 7.2 Vector tile requests

The WMTS request URL is constructed dynamically in `script.js`.

The resulting URL template is:

```text
http://localhost:8080/geoserver/gwc/service/wmts?SERVICE=WMTS&VERSION=1.0.0&REQUEST=GetTile&LAYER=eumat:material_stock_import&STYLE=&TILEMATRIXSET=EPSG:900913&TILEMATRIX=EPSG:900913:{z}&TILECOL={x}&TILEROW={y}&FORMAT=application/vnd.mapbox-vector-tile
```

MapLibre replaces the tile coordinate placeholders with the appropriate values when requesting tiles.

### 7.3 Map configuration

| Parameter | Value |
|---|---|
| MapLibre GL JS version | 3.5.2 |
| Basemap | MapTiler Base v4 |
| Initial center | 29.76, 62.6 |
| Initial zoom | 14 |
| Source ID | buildings-mvt |
| Source type | vector |
| Source minimum zoom | 0 |
| Source maximum zoom | 14 |
| Source layer | material_stock_import |
| Visualization layer | buildings-mvt-points |
| Visualization type | circle |

### 7.4 Material visualization

The application currently supports two material categories.

| Parameter | Concrete | Wood |
|---|---|---|
| Attribute | material_concrete_t | material_wood_t |
| Minimum quantity | 200 t | 50 t |
| Circle color | #4A90E2 | #2E8B57 |
| Legend reference quantities | 200, 500, 1600 t | 50, 200, 1000 t |

The displayed circle radius is calculated using the square root of the estimated material quantity:

```text
radius = max(1.5, min(10, 0.25 × sqrt(quantity)))
```

The radius is expressed in pixels.

Material-specific thresholds, colors and reference quantities are defined in `script.js`.

Missing or non-numeric material quantities are converted to zero for visualization purposes.

The user can switch between material categories using a dropdown menu.

The application updates the building filter, circle sizes, colors and legend according to the selected material.

Clicking a building displays its main usage category and volume in a popup.

## 8. Local deployment

The backend services are managed using Docker Compose.

| Service | Local endpoint |
|---|---|
| PostGIS | 127.0.0.1:55432 |
| GeoServer | http://127.0.0.1:8080/geoserver |
| Frontend origin | http://127.0.0.1:5500 |

The frontend must be served through a local HTTP server.

The original GeoServer CORS configuration allows requests from `http://127.0.0.1:5500`.

The frontend origin and GeoServer CORS configuration must remain compatible.

An internet connection is required to load MapLibre GL JS from the external CDN and access the MapTiler basemap.

Refer to `docker/README.md` for backend environment setup.

### 8.1 Frontend setup

Create a local `config.js` file in the repository root with the following content:

```javascript
const MAPTILER_API_KEY = 'YOUR_MAPTILER_API_KEY';
```

Replace the placeholder with your own MapTiler API key.

The `config.js` file is excluded from Git and must not be committed.

With Python installed, start a local HTTP server from the repository root:

```powershell
python -m http.server 5500 --bind 127.0.0.1
```

Open the application in a web browser:

`http://127.0.0.1:5500`

Ensure that the PostGIS and GeoServer services are running and that the required spatial datasets have been imported and published before opening the application.

## 9. Security and configuration management

The original environment is intended for local development.

- Backend ports are bound to localhost.
- Database and GeoServer administrator passwords are stored outside version control.
- GeoServer uses a dedicated read-only database role.
- The MapTiler API key is configured in a local JavaScript file.
- Exported GeoServer configuration files contain a database password placeholder.
- Docker volumes, spatial datasets, cached tiles and security configuration are not included in the repository.

A browser-based MapTiler API key is visible to frontend users at runtime. Appropriate API key restrictions should be configured when deploying the application.

The demonstration configuration must be reviewed before external or production deployment.

## 10. Current limitations

- The architecture is intended for demonstration and development.
- The material stock estimates are preliminary.
- The dataset import process is not automated.
- The frontend currently visualizes building-level material stock estimates only.
- Material quantity thresholds are defined in the JavaScript code.
- The complete environment reconstruction has not yet been verified using fresh Docker volumes.

## 11. Alternative architecture

The frontend is not inherently dependent on PostGIS or GeoServer.

An alternative implementation can use processed spatial datasets stored in GeoPackage files and exported to GeoJSON for direct visualization in MapLibre.

Such an implementation reduces infrastructure requirements and may be more suitable for initial development or demonstrations.

Future developers may select the architecture that best matches their technical expertise, dataset sizes and project requirements.

## 12. Related documentation

- `docker/README.md` — backend environment setup
- `docker/compose.yaml` — Docker Compose configuration
- `postgis/README.md` — database reconstruction
- `postgis/DATA_MODEL.md` — database structure
- `postgis/schema.sql` — SQL schema export
- `geoserver/README.md` — spatial data publication
- `geoserver/config/` — exported GeoServer configuration
- MINING_METHOD repository — analytical methods and data processing