#!/usr/bin/env bash
# 市町村ごと・流域ごとの標高統計を CSV にする
set -euo pipefail

WORK=data/work
OUT=data/output
mkdir -p "$OUT"

# 市町村ごと
gdal raster zonal-stats --overwrite \
  --zones "$WORK/city_6673.fgb" --include-field city_name \
  --stat min --stat max --stat mean --stat stdev \
  "$WORK/dem_6673.tif" "$OUT/elevation_by_city.csv"

# 流域ごと
gdal raster zonal-stats --overwrite \
  --zones "$WORK/basin_6673.fgb" --include-field basin_id \
  --stat mean \
  "$WORK/dem_6673.tif" "$OUT/elevation_by_basin.csv"

gdal --version > "$OUT/env.txt"
echo "wrote: $OUT/elevation_by_city.csv $OUT/elevation_by_basin.csv"
