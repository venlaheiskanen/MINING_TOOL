# Docker Environment

## Overview

The original server-based implementation of the EU-MAT urban material mining tool uses Docker Compose to manage the PostGIS and GeoServer services.

The original Docker Compose configuration is preserved in `compose.yaml`.

## Requirements

- Docker Desktop or Docker Engine with Docker Compose
- Internet connection for downloading Docker images and GeoServer extensions

## Services

| Service | Docker image | Local address |
|---|---|---|
| PostGIS | postgis/postgis:17-3.6 | 127.0.0.1:55432 |
| GeoServer | docker.osgeo.org/geoserver:3.0.2 | http://127.0.0.1:8080/geoserver |

The original environment used PostgreSQL 17.11, PostGIS 3.6.4 and Docker Compose 2.40.3.

## GeoServer extensions

The Compose configuration specifies automatic installation of the following extensions:

- Vector Tiles (`vectortiles`)
- OGC API Features (`ogcapi-features`)

The Vector Tiles extension is required for the vector tile-based implementation of the MapLibre application.

## Environment variables

Copy `.env.example` to `.env`:

```powershell
Copy-Item .env.example .env
```

Open `.env` and replace the example values with appropriate passwords.

Never commit the actual `.env` file to Git.

## Starting the environment

Open a terminal in this directory and run:

```powershell
docker compose up -d
```

Check the service status:

```powershell
docker compose ps
```

These instructions assume that the original containers are not already running and that the configured container names and ports are available.

## Persistent storage

The Compose configuration defines two persistent volumes:

| Volume | Container destination |
|---|---|
| postgis_data | /var/lib/postgresql/data |
| geoserver_data | /opt/geoserver_data |

PostGIS data and GeoServer configuration are preserved in these volumes.

The volumes are not included in the repository. Starting a new environment creates new volumes unless existing volumes are explicitly reused.

## Internal networking

Both services are connected to the same Docker Compose network.

GeoServer can access the PostGIS service using the following connection parameters:

- Host: `postgis`
- Port: `5432`
- Database: `eumat_training`
- Schema: `training`
- User: `geoserver_reader`

The GeoServer database role and its password must be configured separately. Refer to the PostGIS documentation for role creation and permissions.

## Cross-Origin Resource Sharing (CORS)

The original GeoServer configuration allows requests from the following frontend origin:

`http://127.0.0.1:5500`

Allowed HTTP methods:

- GET
- HEAD
- OPTIONS

The CORS configuration must be adjusted if the frontend is served from a different origin.

## Stopping the environment

```powershell
docker compose stop
```

Restart the services:

```powershell
docker compose start
```

Do not remove the persistent volumes unless their contents are no longer needed. Removing the volumes deletes the stored database data and GeoServer configuration.

## Database and GeoServer configuration

Starting the Docker environment does not automatically reconstruct the original datasets or published GeoServer layers.

Refer to:

- `../postgis/README.md` for database reconstruction
- `../geoserver/README.md` for GeoServer configuration

## Current status

The Compose configuration is based on the original working development environment.

A complete reconstruction using fresh Docker volumes has not yet been verified.

The configuration is intended for local development and demonstration, not production deployment.