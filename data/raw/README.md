# data/raw（元データ）

このフォルダのファイルは **読むだけ** にしてください。書き換えたり、消したりしないこと。

## ファイル一覧

| ファイル | 内容 | 地物数 | 主な属性 |
|----------|------|--------|----------|
| `tottori_landuse.fgb` | 土地利用（100mメッシュを「流域×市町村×土地利用」ごとに結合） | 3,929 | `basin_id` `city_code` `city_name` `lu_code` `lu_name` `mesh_count` |
| `tottori_basin.fgb` | 流域界 | 596 | `basin_id` `mesh_count` |
| `tottori_river.fgb` | 河川（流域ごとの河川の線） | 596 | `river_id` `river_code` `basin_id` `downstream_id` |
| `tottori_city.fgb` | 市町村界（国土数値情報「行政区域」） | 19 | `city_code` `city_name` |
| `N03-20260101_31.geojson` | 国土数値情報「行政区域」（2026年1月1日時点、鳥取県） | 725 | `N03_004` `N03_005` `N03_007` |
| `dem/dem_*.tif` | 標高（Copernicus DEM GLO-30、約30m） | — | — |

- 形式：FlatGeobuf（`.fgb`）、座標参照系：JGD2011 緯度経度（EPSG:6668）
- `mesh_count` は含まれる土地利用細分メッシュ（いわゆる100mメッシュ）の数。1メッシュは緯度3秒×経度4.5秒で、鳥取付近では約1.05ha。正確な面積は平面直角座標系に変換してから計算する
- 土地利用と流域のポリゴンは、座標変換後に形が壊れないよう約0.1mだけ外側に広げている（詳細は加工の手順を参照）
- `tottori_city.fgb` は国土数値情報「行政区域」の市町村界です（流域データから作った近似ではありません）
- 流域は県境で切れないため、土地利用・流域・河川には島根県・岡山県・兵庫県・広島県の一部も含まれる（`city_code` が31で始まらないもの。土地利用では1,067地物、18市町村。斐伊川流域の松江市・出雲市・安来市が多い）
- 鳥取県分の流域界には、同じ流域番号の重複はなかった（流域数596）
- `dem/` はリポジトリに含めていません。`bash scripts/00_get_dem.sh` で取得します

## 出典と利用条件

### tottori_*.fgb

- 土地利用・流域・河川の出典：岩崎亘典・稲生圭哉・上田紘司「日本全国河川流域・農業的土地利用データベース（QJRBデータセット）」 https://doi.org/10.5281/zenodo.24711556 （`lrs31.sqlite`、鳥取県）
  - 元データ：国土数値情報（土地利用細分メッシュ、流域メッシュ、河川）（国土交通省）
- `tottori_city.fgb` の出典：国土数値情報「行政区域データ」（国土交通省） https://nlftp.mlit.go.jp/ksj/gml/datalist/KsjTmplt-N03-2026.html
- 加工者：岩崎亘典（講義用に必要な属性のみを抽出し、メッシュを結合、JGD2011 に変換、FlatGeobuf に変換）
- 加工の手順：[`tools/prepare_qjrb.sh`](../../tools/prepare_qjrb.sh)。市町村界のみを再作成する場合は `bash tools/prepare_city.sh data/raw/N03-20260101_31.geojson data/raw/tottori_city.fgb` を実行する
- 利用条件：国土数値情報の利用規約（**非商用**）に従います。**商用利用はできません。**
  利用・再配布する場合は、上記の出典と加工者を表示してください。
- このフォルダのデータは、講義資料の文章（CC BY 4.0）やコード（The Unlicense）とは **別の利用条件** です。

データを使った成果を発表する場合は、次の論文を引用してください。

> 岩崎亘典・稲生圭哉・上田紘司（2022）FOSS4Gを用いた河川流域・農業的土地利用データベースの構築および土地利用算定ツールの開発．GIS-理論と応用，30(1)，1-9．https://doi.org/10.5638/thagis.30.1

### dem/

- 出典：Copernicus DEM GLO-30（© DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved）
- 取得元：AWS Open Data（`copernicus-dem-30m` バケット）
- 取得の手順：[`scripts/00_get_dem.sh`](../../scripts/00_get_dem.sh)
