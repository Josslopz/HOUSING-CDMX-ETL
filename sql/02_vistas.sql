-- Vistas para Cognos. Ejecutar en Workbench (puede ser antes o después del ETL)
USE housing_cdmx;

-- Resumen general por alcaldía (mapa de calor / barras)
CREATE OR REPLACE VIEW v_resumen_alcaldia AS
SELECT
  alcaldia,
  COUNT(*)                     AS num_propiedades,
  ROUND(AVG(precio_usd), 2)    AS precio_prom_usd,
  ROUND(AVG(superficie_m2), 2) AS superficie_prom_m2,
  ROUND(AVG(precio_m2_usd), 2) AS precio_m2_prom_usd
FROM vivienda_limpia
GROUP BY alcaldia;

-- Resumen por alcaldía y tipo de propiedad
CREATE OR REPLACE VIEW v_resumen_tipo_alcaldia AS
SELECT
  alcaldia,
  tipo_propiedad,
  COUNT(*)                     AS num_propiedades,
  ROUND(AVG(precio_usd), 2)    AS precio_prom_usd,
  ROUND(AVG(precio_m2_usd), 2) AS precio_m2_prom_usd
FROM vivienda_limpia
GROUP BY alcaldia, tipo_propiedad;

-- Valores atípicos: precio por m2 a más de 3 desviaciones de su alcaldía
CREATE OR REPLACE VIEW v_outliers_precio_m2 AS
SELECT v.*
FROM vivienda_limpia v
JOIN (
  SELECT alcaldia,
         AVG(precio_m2_usd)        AS media,
         STDDEV_POP(precio_m2_usd) AS desv
  FROM vivienda_limpia
  GROUP BY alcaldia
) s ON s.alcaldia = v.alcaldia
WHERE s.desv > 0
  AND ABS(v.precio_m2_usd - s.media) > 3 * s.desv;

-- Relación precio vs. variables (dispersión / correlación)
CREATE OR REPLACE VIEW v_precio_vs_variables AS
SELECT alcaldia, tipo_propiedad, precio_usd, superficie_m2,
       habitaciones, precio_m2_usd, latitud, longitud
FROM vivienda_limpia;
