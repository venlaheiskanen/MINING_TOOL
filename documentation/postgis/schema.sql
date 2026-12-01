--
-- PostgreSQL database dump
--

\restrict A8kkn9ZfHpwfplLapq7HkcrQwaL42xsm5tYANHLHQRLhGg57CcSS5EtrNdgRuTI

-- Dumped from database version 17.11 (Debian 17.11-1.pgdg13+2)
-- Dumped by pg_dump version 17.11 (Debian 17.11-1.pgdg13+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: training; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA training;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: buildings_demo; Type: TABLE; Schema: training; Owner: -
--

CREATE TABLE training.buildings_demo (
    id character varying NOT NULL,
    geom public.geometry(Point,3067),
    fid bigint,
    rakennusavain character varying,
    pysyva_rakennustunnus character varying,
    sijaintikiinteisto character varying,
    valmistumispaivamaara date,
    paaasiallinen_kayttotarkoitus character varying,
    kuntanumero character varying,
    kaytossaolo character varying,
    purkamispaivamaara character varying,
    julkisivumateriaali character varying,
    lammitystapa character varying,
    lammitysenergian_lahde character varying,
    kantavien_rakenteiden_rakennusaine character varying,
    rakentamistapa character varying,
    tilavuus integer,
    kerrosluku integer,
    kerrosala integer,
    kokonaisala integer,
    huoneistoala integer,
    esteeton character varying,
    sijaintikeskipisteen_srid integer,
    aikaleima_utc timestamp without time zone,
    aanestysaluenumero character varying,
    huoneistojen_lukumaara integer,
    suojeltu character varying,
    kulttuurihistoriallinen_merkittavyys character varying
);


--
-- Name: facilities; Type: TABLE; Schema: training; Owner: -
--

CREATE TABLE training.facilities (
    id integer NOT NULL,
    name text NOT NULL,
    material text NOT NULL,
    geom public.geometry(Point,3067)
);


--
-- Name: facilities_id_seq; Type: SEQUENCE; Schema: training; Owner: -
--

ALTER TABLE training.facilities ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME training.facilities_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: material_stock_import; Type: TABLE; Schema: training; Owner: -
--

CREATE TABLE training.material_stock_import (
    id character varying NOT NULL,
    geom public.geometry(Point,3067),
    fid bigint,
    rakennusavain character varying,
    pysyva_rakennustunnus character varying,
    sijaintikiinteisto character varying,
    valmistumispaivamaara date,
    paaasiallinen_kayttotarkoitus character varying,
    kaytossaolo character varying,
    julkisivumateriaali character varying,
    kantavien_rakenteiden_rakennusaine character varying,
    rakentamistapa character varying,
    tilavuus integer,
    kerrosluku integer,
    kerrosala integer,
    kokonaisala integer,
    huoneistoala integer,
    sijaintikeskipisteen_srid integer,
    aikaleima_utc timestamp without time zone,
    huoneistojen_lukumaara integer,
    building_decade double precision,
    building_year double precision,
    "MI_wood_kg" double precision,
    "MI_concrete_kg" double precision,
    material_wood_t double precision,
    material_concrete_t double precision
);


--
-- Name: buildings_demo buildings_demo_pkey; Type: CONSTRAINT; Schema: training; Owner: -
--

ALTER TABLE ONLY training.buildings_demo
    ADD CONSTRAINT buildings_demo_pkey PRIMARY KEY (id);


--
-- Name: facilities facilities_pkey; Type: CONSTRAINT; Schema: training; Owner: -
--

ALTER TABLE ONLY training.facilities
    ADD CONSTRAINT facilities_pkey PRIMARY KEY (id);


--
-- Name: material_stock_import material_stock_import_pkey; Type: CONSTRAINT; Schema: training; Owner: -
--

ALTER TABLE ONLY training.material_stock_import
    ADD CONSTRAINT material_stock_import_pkey PRIMARY KEY (id);


--
-- Name: sidx_buildings_demo_geom; Type: INDEX; Schema: training; Owner: -
--

CREATE INDEX sidx_buildings_demo_geom ON training.buildings_demo USING gist (geom);


--
-- Name: sidx_material_stock_import_geom; Type: INDEX; Schema: training; Owner: -
--

CREATE INDEX sidx_material_stock_import_geom ON training.material_stock_import USING gist (geom);


--
-- PostgreSQL database dump complete
--

\unrestrict A8kkn9ZfHpwfplLapq7HkcrQwaL42xsm5tYANHLHQRLhGg57CcSS5EtrNdgRuTI

