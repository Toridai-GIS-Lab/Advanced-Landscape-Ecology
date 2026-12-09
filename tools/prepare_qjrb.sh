#!/usr/bin/env bash
# QJRB データセット（鳥取県分）から、講義用の FlatGeobuf を作る（講師用）
#
#   入力：lrs31.sqlite（Zenodo https://doi.org/10.5281/zenodo.24711556 の lrs31.7z を展開したもの）
#   出力：data/raw/ 以下の FlatGeobuf 4 ファイル
#
#   使い方：bash tools/prepare_qjrb.sh /path/to/lrs31.sqlite /path/to/N03-xxxx_31.geojson
#   （2つ目は国土数値情報「行政区域」鳥取県分。市町村界 tottori_city.fgb の作成に使う）
set -euo pipefail

SRC="$1"
ADMIN="$2"
OUT=data/raw
CRS=EPSG:6668          # JGD2011 緯度経度（元データは JGD2000 = EPSG:4612）
mkdir -p "$OUT"

# ※ ポリゴンは 0.000001度（約0.1m）だけ外側に広げている（角の丸めは最小の1分割）。メッシュの角どうしが
#   点で接する部分をなくし、座標変換後に形が壊れる（自己交差する）のを防ぐため

# 1. 土地利用：100m メッシュを「流域 × 市町村 × 土地利用」ごとに結合する
#    （メッシュのままだと 70万地物・約180MB になるため）
gdal vector pipeline \
  read "$SRC" ! \
  sql --dialect SQLite --output-layer landuse --sql "
    SELECT m.basinid AS basin_id,
           m.city_code, m.city_name,
           m.lu AS lu_code, c.luname AS lu_name,
           COUNT(*) AS mesh_count,
           ST_Buffer(ST_Union(m.GEOMETRY), 0.000001, 1) AS geom
    FROM lumesh m LEFT JOIN lucode c ON m.lu = c.lucode
    GROUP BY m.basinid, m.city_code, m.lu" ! \
  set-geom-type --geometry-type MULTIPOLYGON ! \
  reproject -d "$CRS" ! \
  make-valid ! \
  write --overwrite "$OUT/tottori_landuse.fgb"

# 2. 流域界（同じ流域番号が複数ある場合に備えて、流域番号ごとに1つにまとめる。岡山県分では 33879 が2件あった）
gdal vector pipeline \
  read "$SRC" ! \
  sql --dialect SQLite --output-layer basin --sql "
    SELECT b.basin_id, s.n AS mesh_count, b.geom
    FROM (SELECT gid AS basin_id, ST_Buffer(ST_Union(GEOMETRY), 0.000001, 1) AS geom
          FROM basin GROUP BY gid) b
    LEFT JOIN (SELECT basinid, COUNT(*) AS n FROM lumesh GROUP BY basinid) s
      ON b.basin_id = s.basinid" ! \
  set-geom-type --geometry-type MULTIPOLYGON ! \
  reproject -d "$CRS" ! \
  make-valid ! \
  write --overwrite "$OUT/tottori_basin.fgb"

# 3. 河川（流域ごとの代表河川の線と、下流側の流域）
gdal vector pipeline \
  read "$SRC" ! \
  sql --dialect SQLite --output-layer river --sql "
    SELECT gid AS river_id, rivcode AS river_code, basinid AS basin_id,
           downstreamid AS downstream_id, GEOMETRY AS geom
    FROM network" ! \
  set-geom-type --geometry-type MULTILINESTRING ! \
  reproject -d "$CRS" ! \
  make-valid ! \
  write --overwrite "$OUT/tottori_river.fgb"

# 4. 市町村（国土数値情報「行政区域」）
bash "$(dirname "$0")/prepare_city.sh" "$ADMIN" "$OUT/tottori_city.fgb"

ls -l "$OUT"/*.fgb
