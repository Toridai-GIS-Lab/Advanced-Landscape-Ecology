#!/usr/bin/env bash
# 元データ（data/raw）を、解析用の座標系にそろえる
set -euo pipefail

RAW=data/raw
WORK=data/work
CRS=EPSG:6673      # 平面直角座標系 第V系（鳥取県・岡山県など）
RES=30,30          # 出力解像度 [m]

mkdir -p "$WORK"

# 1. 市町村・流域・土地利用を平面直角座標系へ
for name in city basin landuse; do
  gdal vector reproject --overwrite -d "$CRS" \
    "$RAW/tottori_${name}.fgb" "$WORK/${name}_6673.fgb"
done

# 2. DEMタイルを結合（VRT）して座標変換
gdal raster mosaic --overwrite "$RAW"/dem/*.tif "$WORK/dem_mosaic.vrt"
gdal raster reproject --overwrite -d "$CRS" -r bilinear --resolution "$RES" \
  "$WORK/dem_mosaic.vrt" "$WORK/dem_6673.tif"

echo "done: $(date '+%F %T')"
