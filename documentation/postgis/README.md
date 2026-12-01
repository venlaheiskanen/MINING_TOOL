# PostGIS Database Setup

## 1. Overview

This document describes the PostGIS database environment used in the original server-based implementation of the EU-MAT urban material mining tool.

The database acts as a spatial data storage layer from which datasets are published through GeoServer and accessed by the MapLibre GL JS application.

This implementation is preserved as an alternative architecture for future development.

## 2. Requirements

The original development environment uses:

- Docker Desktop
- PostgreSQL 17.11
- PostGIS 3.6.4
- pgAdmin 4 (optional database administration tool)

## 3. Original environment configuration

| Parameter | Value |
|---|---|
| Docker image | postgis/postgis:17-3.6 |
| Container name | postgis_training |
| Database | eumat_training |
| Database user | eumat_user |
| Database schema | training |
| Host address | 127.0.0.1 |
| Host port | 55432 |
| Container port | 5432 |
| Docker volume | postgis_training_postgis_data |
| Volume destination | /var/lib/postgresql/data |
| Docker network | postgis_training_default |
| Network alias | postgis |

Database passwords are not included in this repository.

The database files are stored in a persistent Docker volume.

For connections from other containers on the same Docker network, use the container name or network alias instead of a dynamically assigned IP address.

## 4. Database reconstruction

### 4.1 Set up the database environment

Create a PostgreSQL/PostGIS environment using the Docker image specified above or another compatible installation.

When starting the Docker Compose environment with a
fresh database volume, the database `eumat_training`
and the database user `eumat_user` are created
automatically by the container initialization process.

For alternative installations, create the database
and database user manually.

Connect to the database and ensure that the PostGIS extension is enabled:

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
```

This command must be executed by a user with sufficient privileges.

### 4.2 Restore the database structure

The database structure is provided in `schema.sql`.

The SQL file contains:

- The training schema
- Three spatial tables
- Column definitions
- Primary keys
- Spatial indexes
- Identity sequence definition

Restore the schema into a database where PostGIS is enabled and the training schema does not yet exist.

From the root directory of the MINING_TOOL repository, copy the SQL file into the running PostGIS container:

```powershell
docker cp documentation/postgis/schema.sql postgis_training:/tmp/schema.sql
```

Execute the SQL file:

```powershell
docker exec postgis_training psql -X -U eumat_user -d eumat_training -v ON_ERROR_STOP=1 -f /tmp/schema.sql
```

Adjust the container name, database name and username if a different environment configuration is used.

### 4.3 Import spatial datasets

The SQL file contains the database structure only. Spatial datasets must be imported separately.

The following tables are part of the current data model:

| Target table | Dataset |
|---|---|
| training.buildings_demo | Original building dataset |
| training.material_stock_import | Building-level material stock estimates |
| training.facilities | Material receiving facilities |

The datasets are maintained separately in the EU-MAT project storage.

All three tables use 2D point geometries in EPSG:3067.

When importing data, preserve the existing table definitions, primary keys and spatial indexes. Do not overwrite the tables unless intentionally modifying the database structure.

The facilities table uses an automatically generated identity column. This must be taken into account when importing facility identifiers.

Detailed dataset descriptions and material stock estimation methods are maintained separately.

### 4.4 Verify the database structure

Check that the required tables exist:

```sql
SELECT table_name, table_type
FROM information_schema.tables
WHERE table_schema = 'training'
ORDER BY table_name;
```

Check geometry definitions:

```sql
SELECT
    f_table_name,
    f_geometry_column,
    type,
    srid
FROM geometry_columns
WHERE f_table_schema = 'training';
```

After importing the spatial datasets, verify the number of records:

```sql
SELECT COUNT(*) FROM training.buildings_demo;
SELECT COUNT(*) FROM training.material_stock_import;
SELECT COUNT(*) FROM training.facilities;
```

## 5. GeoServer integration

GeoServer connects to the PostGIS database to publish spatial datasets.

The database role used by GeoServer must have the necessary schema and table access permissions.

The schema export does not include database roles, ownership information or access privileges. These must be configured separately in the new environment.

Refer to the GeoServer documentation directory for publication settings and vector tile configuration.

## 6. GeoServer database role

The original GeoServer implementation uses a dedicated read-only database role named `geoserver_reader`.

This role is not included in the schema export and must be created separately when reconstructing the environment.

Connect to the `eumat_training` database as a user with sufficient administrative privileges.

Create the login role:

```sql
CREATE ROLE geoserver_reader WITH LOGIN;
```

Set a secure password using the psql command:

```sql
\password geoserver_reader
```

Grant the required read permissions:

```sql
GRANT CONNECT ON DATABASE eumat_training TO geoserver_reader;

GRANT USAGE ON SCHEMA training TO geoserver_reader;

GRANT SELECT ON ALL TABLES IN SCHEMA training TO geoserver_reader;
```

To provide read access to future tables created by `eumat_user`:

```sql
ALTER DEFAULT PRIVILEGES FOR ROLE eumat_user IN SCHEMA training
GRANT SELECT ON TABLES TO geoserver_reader;
```

Configure GeoServer to use this database role and its corresponding password.

The role does not require write access for the current demonstration application.

## 7. Exporting the database structure

The original schema export was generated using pg_dump directly inside the PostGIS Docker container.

From the MINING_TOOL repository root, run:

```powershell
docker exec postgis_training pg_dump -U eumat_user -d eumat_training --schema=training --schema-only --no-owner --no-privileges --file=/tmp/schema.sql
```

Copy the resulting file into the repository:

```powershell
docker cp postgis_training:/tmp/schema.sql documentation/postgis/schema.sql
```

This procedure exports database definitions without actual spatial records.

## 8. Related documentation

- DATA_MODEL.md — database structure and table descriptions
- schema.sql — exported database definitions
- ../geoserver/ — GeoServer configuration and publication settings
- MINING_METHOD repository — spatial data processing and material stock estimation methodology

## 9. Current status and limitations

The database was developed for demonstration purposes rather than production use.

The original database structure has been exported and reviewed. Reconstruction in a clean environment and the complete spatial data import workflow have not yet been verified.

Future development may retain this architecture or use an alternative approach based on project requirements and available technical resources.