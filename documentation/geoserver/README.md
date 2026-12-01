# GeoServer Configuration

## 1. Overview

GeoServer provides the spatial data publication layer in the original server-based implementation of the EU-MAT urban material mining tool.

It connects to the PostGIS database and publishes building-level spatial datasets through OGC services and vector tiles.

The MapLibre GL JS frontend uses vector tiles provided through the integrated GeoWebCache service.

This implementation is preserved as an alternative architecture for future development.

## 2. Environment

| Parameter | Value |
|---|---|
| GeoServer version | 3.0.2 |
| Docker image | docker.osgeo.org/geoserver:3.0.2 |
| Container name | geoserver_training |
| Local address | http://127.0.0.1:8080/geoserver |
| Data directory | /opt/geoserver_data |
| Docker volume | postgis_training_geoserver_data |
| Docker network | postgis_training_default |

The Docker Compose configuration specifies the installation of the following extensions:

- Vector Tiles
- OGC API Features

The Vector Tiles extension is required for the current MapLibre implementation.

## 3. Workspace

| Parameter | Value |
|---|---|
| Workspace | eumat |
| Default workspace | Yes |
| Namespace URI | https://example.org/eumat/training |
| Isolated workspace | No |

The namespace URI is an identifier used in the demonstration configuration.

## 4. PostGIS data store

| Parameter | Value |
|---|---|
| Store name | eumat_postgis |
| Store type | PostGIS |
| Enabled | Yes |
| Host | postgis |
| Port | 5432 |
| Database | eumat_training |
| Schema | training |
| User | geoserver_reader |
| Password | Configured separately |
| SSL mode | DISABLE |
| Maximum connections | 10 |
| Minimum connections | 1 |
| Fetch size | 1000 |
| Connection timeout | 20 seconds |
| Validate connections | Yes |
| Test while idle | Yes |
| Loose bounding box | Yes |
| Estimated extents | Yes |
| Expose primary keys | No |
| Geometry simplification | Enabled |
| Simplification method | FAST |

The database password has been removed from the exported configuration and replaced with a placeholder.

The database role and its permissions must be configured before establishing the connection.

Refer to the PostGIS documentation for database reconstruction and role configuration.

## 5. Published layers

### 5.1 eumat:buildings_demo

| Parameter | Value |
|---|---|
| Native table | training.buildings_demo |
| Title | EU-MAT Buildings - Joensuu |
| Geometry | Point |
| Declared CRS | EPSG:3067 |
| Projection policy | FORCE_DECLARED |
| Default style | point |
| Enabled | Yes |

This layer contains the initial building dataset used during application development.

### 5.2 eumat:material_stock_import

| Parameter | Value |
|---|---|
| Native table | training.material_stock_import |
| Title | material_stock_import |
| Geometry | Point |
| Declared CRS | EPSG:3067 |
| Projection policy | FORCE_DECLARED |
| Default style | generic |
| Enabled | Yes |

This layer contains preliminary building-level material stock estimates.

The material receiving facilities table is currently not published through GeoServer.

### 5.3 Spatial extent

Both published layers have the following configured native bounding box in EPSG:3067:

| Coordinate | Value |
|---|---:|
| Minimum X | 635259.9375 |
| Maximum X | 648094.0 |
| Minimum Y | 6938730.5 |
| Maximum Y | 6948601.0 |

Bounding boxes should be recalculated when replacing datasets or introducing additional pilot areas.

## 6. Vector tiles and GeoWebCache

Both published layers have enabled GeoWebCache tile layer configurations.

| Parameter | Value |
|---|---|
| Vector tile format | application/vnd.mapbox-vector-tile |
| Additional formats | image/png, image/jpeg |
| Gridsets | EPSG:4326, EPSG:900913 |
| Metatiling | 4 × 4 |
| Gutter | 0 |
| Cache expiration setting | 0 |
| Client expiration setting | 0 |
| WMTS | Enabled |
| TMS | Enabled |
| Direct WMS integration | Disabled |

The EPSG:900913 gridset provides Web Mercator-compatible tiles for the web map application.

No explicit layer-specific minimum or maximum zoom restrictions are defined in the exported tile layer configuration.

## 7. Available services

The following services are enabled in the exported configuration:

- WMS 1.1.1 and 1.3.0
- WFS 1.0.0, 1.1.0 and 2.0.0
- WMTS 1.0.0

### Example service endpoints

WMS GetCapabilities:

```text
http://127.0.0.1:8080/geoserver/eumat/wms?service=WMS&request=GetCapabilities
```

WFS GetCapabilities:

```text
http://127.0.0.1:8080/geoserver/eumat/wfs?service=WFS&request=GetCapabilities
```

WMTS GetCapabilities:

```text
http://127.0.0.1:8080/geoserver/gwc/service/wmts?SERVICE=WMTS&REQUEST=GetCapabilities
```

Example vector tile URL template:

```text
http://127.0.0.1:8080/geoserver/gwc/service/wmts?SERVICE=WMTS&VERSION=1.0.0&REQUEST=GetTile&LAYER=eumat:material_stock_import&STYLE=&TILEMATRIXSET=EPSG:900913&TILEMATRIX=EPSG:900913:{z}&TILEROW={y}&TILECOL={x}&FORMAT=application/vnd.mapbox-vector-tile
```

Refer to the MapLibre application source code for the actual tile URL, source-layer identifier and frontend zoom settings.

## 8. CORS configuration

The original Docker Compose configuration allows requests from:

```text
http://127.0.0.1:5500
```

Allowed HTTP methods:

- GET
- HEAD
- OPTIONS

The allowed origin must be updated if the frontend is served from a different address or port.

## 9. Exported configuration

Selected configuration files are preserved under the `config/` directory.

| File or directory | Purpose |
|---|---|
| workspaces/ | Workspace, namespace, data store and published layers |
| gwc-layers/ | Layer-specific tile caching configuration |
| gwc/geowebcache.xml | GeoWebCache configuration |
| gwc-gs.xml | GeoServer and GeoWebCache integration |
| global.xml | Global GeoServer settings |
| wms.xml | WMS configuration |
| wfs.xml | WFS configuration |
| wmts.xml | WMTS configuration |
| styles/ | GeoServer style definitions |

The export excludes cached tiles, logs, security configuration and database credentials.

Original configuration identifiers and directory structures should be preserved because configuration files reference each other.

## 10. Environment reconstruction

The recommended reconstruction workflow is:

1. Start the Docker Compose environment.
2. Reconstruct the PostGIS database schema.
3. Import the required spatial datasets.
4. Create the geoserver_reader database role and grant read permissions.
5. Create or restore the GeoServer workspace and data store.
6. Configure the database password.
7. Publish the required spatial layers.
8. Configure the default layer styles.
9. Enable vector tiles and the required gridsets.
10. Verify the service endpoints.
11. Test the MapLibre application.

The exported XML files can be used as configuration references or as the basis for restoring the original GeoServer catalog.

When restoring XML files directly, ensure that all referenced resources and style identifiers are available. Update the data store credentials and verify the resulting catalog before using it.

Direct restoration of the exported XML configuration has not yet been tested in a clean environment.

## 11. Security and limitations

The current configuration is intended for local development and demonstration.

The original services are bound to localhost through Docker Compose.

The exported GeoWebCache configuration has security integration disabled, and the WFS service is configured at the COMPLETE service level. These settings should be reviewed before any external or production deployment.

Do not expose the original demonstration environment directly to the internet.

## 12. Further development

Potential future developments include:

- Production deployment and security configuration
- Publication of additional mining methodology outputs
- Integration of additional pilot cities
- Publication of OGC API Features endpoints
- Improved tile caching strategies
- Integration of building cluster datasets
- Updated material stock datasets

The successor may retain this architecture or select a simpler alternative based on project requirements and available technical resources.