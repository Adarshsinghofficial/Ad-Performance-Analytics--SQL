#!/usr/bin/env bash
set -euo pipefail

# 1) Ensure Python and SQLite are available
python3 --version >/dev/null 2>&1 || (echo "Python3 is required" && exit 1)
sqlite3 --version >/dev/null 2>&1 || (echo "sqlite3 CLI is required" && exit 1)

# 2) Create (or overwrite) SQLite DB from the CSV using pandas (infers schema & types)
python3 - <<'PYCODE'
import pandas as pd, sqlite3, os

csv_path = r"Data from marketing team - Raw Data.csv"
db_path  = r"ad_campaigns.db"
table    = "ad_campaign_raw"

if not os.path.exists(csv_path):
    raise FileNotFoundError(f"CSV not found: {csv_path}")

df = pd.read_csv(csv_path)
# Normalize column names: strip, replace multiple spaces with single, keep original but also make a safe alias view later
df.columns = [c.strip() for c in df.columns]

con = sqlite3.connect(db_path)
# Overwrite if exists
df.to_sql(table, con, if_exists="replace", index=False)
con.close()
print(f"Loaded {len(df)} rows into {db_path}.table {table}")
PYCODE

# 3) Show a preview of the loaded table schema
echo '.schema ad_campaign_raw' | sqlite3 ad_campaigns.db
