-- Ejecutar en MySQL Workbench ANTES de correr el ETL
CREATE DATABASE IF NOT EXISTS housing_cdmx
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE housing_cdmx;

DROP TABLE IF EXISTS vivienda_limpia;
CREATE TABLE vivienda_limpia (
  id              BIGINT       NOT NULL,
  tipo_propiedad  VARCHAR(50),
  alcaldia        VARCHAR(100),
  colonia         VARCHAR(150),
  latitud         DOUBLE,
  longitud        DOUBLE,
  precio_usd      DOUBLE,
  superficie_m2   DOUBLE,
  habitaciones    DOUBLE,
  precio_m2_usd   DOUBLE,
  PRIMARY KEY (id),
  INDEX idx_alcaldia (alcaldia),
  INDEX idx_tipo (tipo_propiedad)
);
