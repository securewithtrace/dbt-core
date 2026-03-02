#!/bin/bash
# Warehouse setup script for dbt
# All credentials are loaded from environment variables

set -euo pipefail

# Verify required environment variables are set
required_vars=(
    "SNOWFLAKE_USER"
    "SNOWFLAKE_PASSWORD"
    "SNOWFLAKE_ACCOUNT"
    "SNOWFLAKE_WAREHOUSE"
    "SNOWFLAKE_DATABASE"
)

for var in "${required_vars[@]}"; do
    if [ -z "${!var:-}" ]; then
        echo "ERROR: Required environment variable $var is not set"
        exit 1
    fi
done

echo "Setting up Snowflake warehouse..."
snowsql -a "$SNOWFLAKE_ACCOUNT" -u "$SNOWFLAKE_USER" <<EOF
CREATE WAREHOUSE IF NOT EXISTS $SNOWFLAKE_WAREHOUSE
  WAREHOUSE_SIZE = 'MEDIUM'
  AUTO_SUSPEND = 300
  AUTO_RESUME = TRUE;

CREATE DATABASE IF NOT EXISTS $SNOWFLAKE_DATABASE;
CREATE SCHEMA IF NOT EXISTS $SNOWFLAKE_DATABASE.DBT_STAGING;
CREATE SCHEMA IF NOT EXISTS $SNOWFLAKE_DATABASE.DBT_PRODUCTION;

GRANT USAGE ON WAREHOUSE $SNOWFLAKE_WAREHOUSE TO ROLE TRANSFORMER;
GRANT ALL ON DATABASE $SNOWFLAKE_DATABASE TO ROLE TRANSFORMER;
EOF

echo "Warehouse setup complete!"
