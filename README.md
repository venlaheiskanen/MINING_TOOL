# MINING_TOOL

**Urban Material Mining Map | EU-MAT Project**

## Overview

MINING_TOOL is a web-based GIS application developed within **EU-MAT – Effective Urban Material Mining in Cities**, an international project funded by the **Interreg Aurora**.

The project is led by **Karelia University of Applied Sciences** in collaboration with **Aalto University**, **RISE Research Institutes of Sweden**, and **UiT The Arctic University of Norway**. The project develops methods for identifying and assessing urban construction material stocks and their potential for circular use in northern cities. The pilot cities include Joensuu (Finland), Skellefteå (Sweden), and Sortland (Norway).

MINING_TOOL provides an interactive visualization of estimated material stocks in the existing building stock. The current implementation focuses on **wood and concrete in Joensuu, Finland**.

## Features

The current prototype includes:

- Interactive building-level material stock visualization
- Selection between wood and concrete
- Proportional circle symbols based on estimated material quantities (tonnes)
- Material-specific display thresholds and dynamic legends
- Interactive building information popups

The current visualization settings are:

| Parameter | Concrete | Wood |
|---|---|---|
| Minimum displayed quantity | 200 t | 50 t |
| Color | Blue | Green |
| Legend reference quantities | 200, 500, 1600 t | 50, 200, 1000 t |

These settings are defined in `script.js`.

## Technical Architecture

The main branch contains a standalone GeoJSON-based implementation.

The application uses the following geospatial workflow:

**R (spatial analysis) → GeoPackage → GeoJSON → MapLibre GL JS**

- **R:** Building-level material stock estimation and spatial analysis
- **GeoPackage:** Storage of processed spatial datasets
- **GeoJSON:** Spatial data format used by the web application
- **MapLibre GL JS:** Interactive browser-based map visualization
- **MapTiler:** External basemap
- **HTML, CSS and JavaScript:** Frontend implementation

The R-based analytical workflow is maintained separately in the [MINING_METHOD](https://github.com/venlaheiskanen/mining_method) repository.

MINING_TOOL visualizes previously calculated analytical results. It does not calculate material stock estimates itself.

## Repository Structure

```text
MINING_TOOL/
├── index.html
├── style.css
├── script.js
├── app-config.js
├── config.example.js               # API key configuration template
├── config.js                       # Local configuration (not tracked)
├── data/                           # Local spatial datasets
│   └── buildings_material_stock_joensuu.geojson
├── .gitignore
├── LICENSE
└── README.md
```

| File or directory | Purpose |
|---|---|
| `index.html` | Application structure and library loading |
| `style.css` | Map and user interface styling |
| `script.js` | Map initialization, visualization and interaction logic |
| `config.example.js` | Template for local MapTiler API key configuration |
| `config.js` | Local MapTiler API key configuration |
| `app-config.js` | Spatial data source configuration |
| `data/` | Spatial datasets used by the application |

The `config.js` file and `data/` directory are excluded from Git and must be created or obtained separately.

## Requirements

- A modern web browser
- A local HTTP server, such as Python's HTTP server or VS Code Live Server
- A MapTiler API key
- Internet connection for loading MapLibre GL JS and the MapTiler basemap
- The required GeoJSON dataset

The current implementation uses MapLibre GL JS version 3.5.2.

QGIS is recommended for preparing and inspecting spatial datasets but is not required for running the application.

## Local Development

### 1. Clone the repository

```bash
git clone https://github.com/venlaheiskanen/MINING_TOOL.git
cd MINING_TOOL
```

Use the `main` branch for the standalone GeoJSON-based implementation.

### 2. Add the spatial dataset

Create a `data/` directory in the repository root and place the following file inside it:

```text
data/buildings_material_stock_joensuu.geojson
```

The dataset must be obtained separately from the EU-MAT project or generated from the MINING_METHOD outputs.

See the Data Preparation section below for export instructions.

The dataset path is defined in `app-config.js`:

```javascript
window.APP_CONFIG = {
    buildingsGeoJsonUrl: './data/buildings_material_stock_joensuu.geojson'
};
```

### 3. Configure MapTiler

Obtain a MapTiler API key from https://www.maptiler.com/.

Copy config.example.js to a new file named config.js in the repository root.

Replace the YOUR_API_KEY placeholder with your own MapTiler API key.

The config.example.js file is included in the repository and the project handover package. The actual config.js file is excluded from Git and must not be committed or included in the shared handover package.

Browser-based API keys are visible to users at runtime. Appropriate API key restrictions should be configured when deploying the application.

### 4. Start the application

With Python installed, run the following command from the repository root:

```bash
python -m http.server 5500 --bind 127.0.0.1
```

Open the application in a web browser:

http://127.0.0.1:5500

Alternatively, open `index.html` using the Live Server extension in Visual Studio Code.

Opening `index.html` directly as a local file is not recommended because browser security restrictions may prevent the GeoJSON dataset from loading.

## Data Preparation

### Source dataset

The building-level material stock dataset is generated by `01_prepare_buildings.R` in the MINING_METHOD repository.

The resulting GeoPackage is:

```text
data/processed/buildings_material_stock_joensuu.gpkg
```

This path is relative to the MINING_METHOD R working directory.

The original processed dataset uses EPSG:3067 (ETRS-TM35FIN).

The GeoPackage is retained as the analytical dataset, while GeoJSON is used as the input format for the web application.

### Exporting GeoJSON in QGIS

1. Open `buildings_material_stock_joensuu.gpkg` in QGIS.
2. Right-click the building layer and select **Export → Save Features As**.
3. Select GeoJSON as the output format.
4. Set the output coordinate reference system to EPSG:4326 (WGS 84).
5. Enable RFC 7946 output if available.
6. Select the attributes listed below.
7. Save the output as `buildings_material_stock_joensuu.geojson`.
8. Place the exported file in the MINING_TOOL `data/` directory.

### Exported attributes

The current demonstration dataset contains the following attributes:

| Attribute | Description | Required by current frontend |
|---|---|---|
| `pysyva_rakennustunnus` | Permanent building identifier | No |
| `paaasiallinen_kayttotarkoitus` | Main building use | Yes |
| `julkisivumateriaali` | Facade material | No |
| `kantavien_rakenteiden_rakennusaine` | Structural material | No |
| `tilavuus` | Building volume (m³) | Yes |
| `kerrosluku` | Number of storeys | No |
| `kerrosala` | Gross floor area (m²) | No |
| `kokonaisala` | Total area (m²) | No |
| `building_year` | Construction year | No |
| `material_wood_t` | Estimated wood stock (t) | Yes |
| `material_concrete_t` | Estimated concrete stock (t) | Yes |

Additional attributes are retained to support potential future development of building information popups.

### Spatial requirements

| Parameter | Value |
|---|---|
| Format | GeoJSON FeatureCollection |
| Geometry type | Point |
| Coordinate reference system | EPSG:4326 |
| Coordinate order | Longitude, latitude |

Material quantities must be expressed in tonnes.

Material-specific filtering is performed by the frontend. The export should retain all buildings rather than applying the current display thresholds.

The demonstration dataset prepared in December 2026 contains 17,150 buildings and has a file size of approximately 7.38 MiB.

## Alternative Server-Based Architecture

The original PostGIS–GeoServer-based implementation is preserved in the [postgis-geoserver-demo](https://github.com/venlaheiskanen/MINING_TOOL/tree/postgis-geoserver-demo) branch.

It uses the following architecture:

**R → PostGIS → GeoServer / GeoWebCache → MapLibre GL JS**

The alternative branch contains:

- The original vector tile-based frontend
- System architecture documentation
- Docker Compose configuration
- PostGIS schema and database setup instructions
- GeoServer publication settings
- Vector tile and map style configurations

Detailed technical documentation is available in the `documentation/` directory of that branch.

The server-based architecture is preserved as an alternative for future development. Its complete reconstruction using fresh Docker volumes has not yet been verified.

Future developers may select the architecture that best matches the project requirements, dataset sizes and available technical resources.

## Data and Limitations

Building information is derived from Finland's open RYHTI building stock data.

Material quantities are estimated using preliminary material intensity (MI) coefficients. The current assumptions have not been validated across all building types and will be refined as the EU-MAT methodology develops.

The results describe **estimated material stocks**, not confirmed recoverable materials or actual demolition waste flows.

The current implementation has the following technical limitations:

- Only building-level wood and concrete stocks are visualized.
- Material-specific display thresholds are defined in the JavaScript code.
- GeoJSON datasets are prepared and updated manually.
- Spatial datasets are not included in the repository.
- Large or multiple spatial datasets may require a more scalable data delivery solution.

The application is intended for demonstration and development rather than production use.

## Development Roadmap

Further development involves two closely related components: the analytical methodology (MINING_METHOD) and the web-based map application (MINING_TOOL).

### MINING_METHOD – Analytical Development

Further development needed:

- Integration of updated material intensity coefficients
- Integration of the stock and flow model/demolition curve developed by Aalto University
- Validation and refinement of material stock estimates
- Adaptation and application of the methodology to additional pilot cities

The analytical methods and their development are maintained separately in the [MINING_METHOD](https://github.com/venlaheiskanen/mining_method) repository.

### MINING_TOOL – Application Development

Potential further development includes:

- Improved building information popups
- Visualization of spatial wood and concrete material clusters
- Visualization of transport, accessibility and temporal analysis results
- Integration and presentation of locality analysis (developed by UiT) results
- Support for datasets from additional pilot cities
- User interface development and user testing

The development of MINING_TOOL is closely linked to the availability and maturity of the analytical outputs generated by MINING_METHOD.

The final technical architecture remains open for future development.

## License

MIT License. Copyright © Karelia University of Applied Sciences.

See [LICENSE](LICENSE) for details.