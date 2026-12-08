#!/usr/bin/env bash
# Day 1: project setup, raw landing and bronze load (run in Cloud Shell)
set -euo pipefail

export PROJECT_ID=land-registry-project-516005
export REGION=us-central1
export BUCKET=lr-ppd-raw-516005

gcloud config set project "$PROJECT_ID"
gcloud services enable storage.googleapis.com bigquery.googleapis.com

# Raw landing bucket (us-central1 = Always Free storage region)
gcloud storage buckets create "gs://$BUCKET" --location="$REGION" \
  --default-storage-class=STANDARD --uniform-bucket-level-access --public-access-prevention

# Medallion datasets
for ds in bronze silver gold; do
  bq --location="$REGION" mk --dataset "$PROJECT_ID:$ds"
done

# Download 2025 Price Paid Data and land it in GCS
mkdir -p ~/lr-data && cd ~/lr-data
curl -fL -O https://price-paid-data.publicdata.landregistry.gov.uk/pp-2025.csv
gcloud storage cp pp-2025.csv "gs://$BUCKET/raw/ppd/yearly/year=2025/"

# Bronze load: all STRING, --replace makes re-runs idempotent
bq --location="$REGION" load --source_format=CSV --replace \
  bronze.ppd_raw "gs://$BUCKET/raw/ppd/yearly/year=2025/pp-2025.csv" \
  transaction_id:STRING,price:STRING,date_of_transfer:STRING,postcode:STRING,property_type:STRING,old_new:STRING,duration:STRING,paon:STRING,saon:STRING,street:STRING,locality:STRING,town_city:STRING,district:STRING,county:STRING,ppd_category:STRING,record_status:STRING

# Reconcile: source lines vs loaded rows
wc -l pp-2025.csv
bq query --use_legacy_sql=false \
  'SELECT COUNT(*) AS row_count, COUNT(DISTINCT transaction_id) AS distinct_ids FROM bronze.ppd_raw'
