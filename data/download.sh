#!/usr/bin/env bash
# Downloads the public IPL 2008-2024 CSVs (Cricsheet-derived, via the Kaggle IPL Complete Dataset mirror on GitHub)
mkdir -p data/raw && cd data/raw
for f in matches_2008-2024.csv deliveries_2008-2024.csv; do
  curl -L -o "$f" "https://github.com/avinashyadav16/ipl-analytics/raw/main/$f"
done
