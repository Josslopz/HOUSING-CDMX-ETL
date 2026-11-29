# Housing CDMX – ETL

Proyecto de Analítica de Datos (IPN / UPIICSA): Análisis de precios de vivienda en la Ciudad de México.

**Flujo:** CSV → Spark SQL (limpieza) → MySQL → Cognos Analytics

## Estructura

```
├── data/raw/            # Aquí va housing_data_CDMX.csv (no se sube a Git)
├── spark/
│   ├── etl_housing.sql  # ETL en Spark SQL
│   └── run_etl.sh       # Script para ejecutarlo
├── sql/
│   ├── 01_tablas.sql    # Tablas en MySQL
│   └── 02_vistas.sql    # Vistas para Cognos
├── docs/arquitectura.md # Diagrama de arquitectura
└── .env.example         # Plantilla de credenciales
```

## Requisitos

- Java 17+ (necesario para Spark)
- Apache Spark (con `spark-sql` en el PATH)
- MySQL Server + MySQL Workbench
- IBM Cognos Analytics (para el dashboard)

## Cómo ejecutarlo

1. Copia el CSV a `data/raw/housing_data_CDMX.csv`.
2. Copia `.env.example` como `.env` y pon tus credenciales de MySQL.
3. En Workbench ejecuta `sql/01_tablas.sql`.
4. Corre el ETL:
   ```bash
   bash spark/run_etl.sh
   ```
5. En Workbench ejecuta `sql/02_vistas.sql`.
6. En Cognos conecta a la base `housing_cdmx` y usa las vistas `v_*`.

## Reglas de limpieza

- Separar `lat-lon` en latitud y longitud
- Eliminar registros sin precio en USD
- Eliminar superficie ≤ 0 o fuera de 15–1,000 m²
- Eliminar duplicados
- Calcular `precio_m2_usd`

## Equipo

Lara José
Hernández García Audrey Denisse
Meza Ortiz Higget Alejandro
Yañez Rivas Lizbeth Erandy
