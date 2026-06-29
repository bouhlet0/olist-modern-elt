#!/usr/bin/env bash
set -euo pipefail

mkdir -p data/raw_csv

uvx kaggle datasets download \
  -d olistbr/brazilian-ecommerce \
  -p data/raw_csv \
  --unzip

echo "Dataset downloaded to data/raw_csv"