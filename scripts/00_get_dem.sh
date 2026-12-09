#!/usr/bin/env bash
# Copernicus DEM（GLO-30）から、鳥取県周辺の標高タイルを取得する
#   クラウド上の COG を /vsicurl/ で直接読み、必要な範囲だけを切り出して保存する
#   （タイル全体はダウンロードしない）
set -euo pipefail

BASE=${DEM_BASE:-/vsicurl/https://copernicus-dem-30m.s3.amazonaws.com}
OUT=data/raw/dem
mkdir -p "$OUT"

# タイル名（北緯 東経）と、そのタイルから切り出す範囲（xmin,ymin,xmax,ymax）
# 2枚合わせると、流域データ全体（経度133.0〜134.7、緯度35.0〜35.7）を覆う
# TODO(鳥取データ): tottori_basin.fgb の範囲（gdal vector info）を確かめ、必要なら範囲・タイルを直す
# ※ Copernicus DEM のタイルは、画素の半分（0.5秒）だけ西・北にずれている。
#   境目（経度134度）は少しだけタイルの内側を指定し、
#   隣り合うタイルが隙間も重なりもなくつながるようにしている
TILES="
N35 E133 133.0,35.0002,133.9998,35.7
N35 E134 134.0001,35.0002,134.7,35.7
"

echo "$TILES" | while read -r lat lon bbox; do
  [ -z "$lat" ] && continue
  name="Copernicus_DSM_COG_10_${lat}_00_${lon}_00_DEM"
  echo "取得中: ${lat} ${lon}"
  # Copernicus DEM には NoData（データなし）の値が設定されていないため、-9999 を設定しておく
  # （座標変換や切り抜きで生じる「範囲外」を、標高 0m と区別するため）
  gdal raster pipeline \
    read "$BASE/${name}/${name}.tif" ! \
    clip --bbox "$bbox" ! \
    edit --nodata -9999 ! \
    write --quiet --overwrite --of GTiff "$OUT/dem_${lat}${lon}.tif.part"
  mv "$OUT/dem_${lat}${lon}.tif.part" "$OUT/dem_${lat}${lon}.tif"
done

ls -l "$OUT"
