# Arquitectura

```mermaid
flowchart LR
  A[CSV<br/>Fuente de datos] --> B[Spark SQL<br/>Limpieza ETL]
  B --> C[(MySQL<br/>Datos limpios)]
  C --> D[Cognos<br/>Visualización]
  E[Java + JDBC<br/>Dependencias] -.-> B
  F[Workbench<br/>Tablas y vistas] -.-> C
```

| Componente | Función |
|---|---|
| CSV | Fuente de datos original de vivienda CDMX |
| Spark SQL | Limpieza: separa lat-lon, quita registros sin precio USD, superficie ≤ 0 o fuera de 15–1,000 m², y duplicados |
| MySQL | Guarda `vivienda_limpia` y las vistas para análisis |
| Java + JDBC | Java requerido por Spark; driver JDBC para escribir en MySQL |
| Workbench | Se usa para crear tablas (`01_tablas.sql`) y vistas (`02_vistas.sql`) |
| Cognos | Dashboard: heatmap por alcaldía, outliers, precio vs. variables |
