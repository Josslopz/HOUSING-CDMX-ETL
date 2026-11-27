-- ETL con Spark SQL: CSV -> limpieza -> MySQL (via JDBC)
-- Se ejecuta con run_etl.sh (ahi se pasan CSV_PATH y credenciales).
--
-- AJUSTA los nombres de columna del paso 2 a los de tu CSV real.
-- Se asumio un formato tipo Properati (lat-lon, price_aprox_usd, etc.).

-- 1) EXTRACT: leer el CSV
CREATE OR REPLACE TEMPORARY VIEW raw_housing
USING csv
OPTIONS (
  path '${hivevar:CSV_PATH}',
  header 'true',
  inferSchema 'true',
  multiLine 'true',
  escape '"'
);

-- 2) TRANSFORM: limpieza
CREATE OR REPLACE TEMPORARY VIEW housing_base AS
SELECT
  property_type                                         AS tipo_propiedad,
  trim(split(place_with_parent_names, '\\|')[3])        AS alcaldia,
  trim(place_name)                                      AS colonia,
  CAST(trim(split(`lat-lon`, ',')[0]) AS DOUBLE)        AS latitud,
  CAST(trim(split(`lat-lon`, ',')[1]) AS DOUBLE)        AS longitud,
  CAST(price_aprox_usd AS DOUBLE)                       AS precio_usd,
  CAST(surface_covered_in_m2 AS DOUBLE)                 AS superficie_m2,
  CAST(rooms AS DOUBLE)                                 AS habitaciones
FROM raw_housing;

CREATE OR REPLACE TEMPORARY VIEW housing_clean AS
SELECT DISTINCT *,
       ROUND(precio_usd / superficie_m2, 2) AS precio_m2_usd
FROM housing_base
WHERE precio_usd IS NOT NULL AND precio_usd > 0      -- sin precio USD
  AND superficie_m2 IS NOT NULL
  AND superficie_m2 > 0                              -- superficie invalida
  AND superficie_m2 BETWEEN 15 AND 1000              -- fuera de rango
  AND alcaldia IS NOT NULL AND alcaldia <> '';

-- 3) LOAD: escribir en MySQL (la tabla se crea antes con sql/01_tablas.sql)
CREATE OR REPLACE TEMPORARY VIEW mysql_vivienda_limpia
USING jdbc
OPTIONS (
  url 'jdbc:mysql://${env:MYSQL_HOST}:${env:MYSQL_PORT}/${env:MYSQL_DB}?useSSL=false&allowPublicKeyRetrieval=true',
  dbtable 'vivienda_limpia',
  user '${env:MYSQL_USER}',
  password '${env:MYSQL_PASSWORD}',
  driver 'com.mysql.cj.jdbc.Driver',
  truncate 'true'
);

INSERT OVERWRITE TABLE mysql_vivienda_limpia
SELECT
  CAST(ROW_NUMBER() OVER (ORDER BY alcaldia, colonia, precio_usd) AS BIGINT) AS id,
  tipo_propiedad, alcaldia, colonia, latitud, longitud,
  precio_usd, superficie_m2, habitaciones, precio_m2_usd
FROM housing_clean;
