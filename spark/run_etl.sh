#!/usr/bin/env bash
# Uso (desde la raiz del repo):  bash spark/run_etl.sh
set -euo pipefail

# Cargar credenciales desde .env
set -a; source .env; set +a

CSV_PATH="${CSV_PATH:-$(pwd)/data/raw/housing_data_CDMX.csv}"
[ -f "$CSV_PATH" ] || { echo "No encuentro el CSV: $CSV_PATH"; exit 1; }

# --packages baja el driver JDBC de MySQL automaticamente (requiere Java e internet)
spark-sql \
  --packages com.mysql:mysql-connector-j:8.4.0 \
  --hivevar CSV_PATH="$CSV_PATH" \
  -f spark/etl_housing.sql
