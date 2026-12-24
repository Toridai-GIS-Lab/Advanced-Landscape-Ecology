#!/usr/bin/env bash
# これ1本で、data/raw から最終成果物まで再生成する
set -euo pipefail
cd "$(dirname "$0")/.."

# 標高データ（3枚）がそろっていて、すべて読めるかを確かめる。足りなければ取得する
# （1枚でも欠けていると、一部の市町村・流域の統計が nan や不完全な値になるため）
dem_ok=true
for t in N35E132 N35E133 N35E134; do
  if ! gdal raster info "data/raw/dem/dem_${t}.tif" >/dev/null 2>&1; then
    dem_ok=false
  fi
done
if [ "$dem_ok" != true ]; then
  bash scripts/00_get_dem.sh
fi

rm -rf data/work data/output
bash scripts/01_prepare.sh
bash scripts/02_stats.sh
