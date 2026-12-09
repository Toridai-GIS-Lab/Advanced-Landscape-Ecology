#!/usr/bin/env bash
# 国土数値情報「行政区域」の鳥取県 GeoJSON から市町村界を作る（講師用）
# 使い方：bash tools/prepare_city.sh data/raw/N03-20240101_31.geojson data/raw/tottori_city.fgb
set -euo pipefail

SRC="$1"
OUT="$2"
LAYER="$(basename "${SRC%.*}")"
TMP_DIR="$(mktemp -d "$(dirname "$OUT")/.prepare_city.XXXXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

# 市町村ごとに1つにまとめる（鳥取県には政令指定都市の区はない）
ogr2ogr -f FlatGeobuf -nln city \
  -dialect SQLite -sql "
    SELECT N03_007 AS city_code,
           N03_004 AS city_name,
           ST_Union(GEOMETRY) AS geometry
    FROM \"${LAYER//\"/\"\"}\"
    WHERE N03_007 LIKE '31%'
    GROUP BY 1, 2" \
  -nlt MULTIPOLYGON -t_srs EPSG:6668 -makevalid "$TMP_DIR/city.fgb" "$SRC"
mv -f "$TMP_DIR/city.fgb" "$OUT"
