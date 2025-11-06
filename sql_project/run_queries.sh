#!/usr/bin/env bash
set -euo pipefail

DB="ad_campaigns.db"
SQL="analysis_queries.sql"

if [ ! -f "$DB" ]; then
  echo "Database $DB not found. Run setup_sqlite_from_csv.sh first."
  exit 1
fi

sqlite3 -header -csv "$DB" < "$SQL" > analysis_output.csv
echo "Wrote CSV results to analysis_output.csv"
