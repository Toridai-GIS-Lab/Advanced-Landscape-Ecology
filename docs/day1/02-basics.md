# 2-5. データを確かめる

**形式：ハンズオン（約60分）**

[2-2. はじめてのターミナル](02-terminal.md) で覚えた操作を使って、いよいよ GIS データを扱います。
ここでは **データを加工する前に、中身を確かめる** 方法を身につけます。

## gdal の確認（10分）

```bash
gdal --version
```

`GDAL 3.13.x, released ...` のように表示されればOKです。

!!! info "`gdal` コマンドの形"
    この講義では、GDAL の統一コマンド **`gdal`** を使います（[GDAL とは](../gdal.md)）。すべての処理が同じ形で書けます。

    ```text
    gdal  vector  info  data/raw/tottori_city.fgb
    ^^^^  ^^^^^^  ^^^^  ^^^^^^^^^^^^^^^^^^^^^^^^^
    道具   対象     操作   入力するファイル
    ```

    - **対象**：`raster`（マス目のデータ）か `vector`（点・線・面のデータ）か
    - **操作**：`info`（調べる）、`convert`（変換する）、`clip`（切り出す）など

    [2-2](02-terminal.md) で学んだ「命令・オプション・対象」と同じ形です。命令の部分が `gdal vector info` と3語になっているだけです。

## gdal のヘルプを読む（5分）

```bash
gdal --help                 # 対象（raster / vector …）の一覧
gdal vector --help          # vector でできる操作の一覧
gdal vector info --help     # info のオプション
```

ヘルプの読み方は次のとおりです。

| 表記 | 意味 |
|------|------|
| `[OPTIONS]` | 省略してよい |
| `<INPUT>` | 必ず書く |
| `[required]` | このオプションは必ず書く |
| `[may be repeated]` | 何回でも書ける |

!!! tip "`Tab` はここでも使える"
    `gdal vector i` まで打って `Tab` を2回押すと、`info` などの候補が出ます。オプションも `--` まで打って `Tab` を2回押すと一覧が出ます。

## データの確認（30分）

### ベクタ：gdal vector info

```bash
gdal vector info data/raw/tottori_city.fgb
```

<!-- TODO(鳥取データ): 実際の出力に差し替え -->
```text
Layer name: city
Geometry: Multi Polygon
Feature Count: 19
Extent: (xxx.xxxxxx, xx.xxxxxx) - (xxx.xxxxxx, xx.xxxxxx)
Layer Coordinate Reference System:
  - name: JGD2024
  - ID: EPSG:6668
  ...
city_code: String (0.0)
city_name: String (0.0)
mesh_count: Integer (0.0)
```

出力は長いですが、見るところは決まっています。

| 項目 | 意味 | この例では |
|------|------|------------|
| `Layer name` | レイヤ（データの入れ物）の名前 | `city` |
| `Geometry` | 図形の種類（Point＝点 / LineString＝線 / Polygon＝面） | 面（Multi Polygon＝複数の面の組） |
| `Feature Count` | **地物**（1つ1つの図形とその属性）の数 | 19（市町村が19） |
| `Extent` | データの範囲（左下と右上の座標） | 経度 約133.1〜134.5、緯度 約35.0〜35.6 <!-- TODO(鳥取データ): 実際の出力に差し替え --> |
| `ID: EPSG:....` | **座標参照系**（座標が何を表すか）の番号 | EPSG:6668（JGD2011 緯度経度） |
| 最後の数行 | **属性**（表の列）の名前と型 | `city_name` は文字列（String） |

中身（1件目の地物）を見るには、`--limit` で件数を指定します。

```bash
gdal vector info --limit 1 data/raw/tottori_city.fgb
```

<!-- TODO(鳥取データ): 実際の出力に差し替え -->
```text
OGRFeature(city):0
  city_code (String) = 312xx
  city_name (String) = （1件目の市町村名）
  MULTIPOLYGON (((xxx.xxxxxx xx.xxxxxx, ...
```

最後の `MULTIPOLYGON (((...)))` が図形の座標です。経度・緯度の組がずらっと並んでいます。

### ラスタ：gdal raster info

まず標高データを取得していない人は、取得しておきます（[配布データ](../data.md)）。

```bash
bash scripts/00_get_dem.sh
```

```bash
gdal raster info data/raw/dem/dem_N35E133.tif
gdal raster info --stats data/raw/dem/dem_N35E133.tif      # 最小・最大・平均・標準偏差も計算
```

| 項目 | 意味 |
|------|------|
| `Size is 列数, 行数` | マス目（**画素**、ピクセル）の数 |
| `Pixel Size` | 1画素の大きさ（**解像度**）。緯度経度のデータなら単位は「度」 |
| `Coordinate Reference System` | 座標参照系 |
| `Band 1 ... Type=Float32` | 値の型（Float32＝小数） |
| `NoData Value` | 「データなし」を表す値 |
| `STATISTICS_MINIMUM` など | 最小値・最大値・平均値・標準偏差（`--stats` を付けたとき） |

!!! example "やってみよう"
    1. `tottori_city.fgb` の座標参照系の EPSG コードと、市町村の数を答えてください。
    2. `tottori_landuse.fgb` には、どんな属性（列）がありますか？ 1件目の地物の土地利用は何ですか？
    3. `dem_N35E133.tif` の標高の最大値は何mですか？

!!! note "JGD2011 と JGD2024"
    最近の GDAL/PROJ では、`EPSG:6668` や `EPSG:6673` の名称が **JGD2024** と表示されます。
    EPSG データベース側で名称が変更されたためで、コード番号は同じです。古い資料で「JGD2011」と書かれていても、番号が同じなら GDAL 上は同じ座標参照系として扱われます。

## ファイル形式の理解（15分）

| 形式 | 種類 | 特徴 | この講義での扱い |
|------|------|------|------------------|
| **FlatGeobuf (.fgb)** | ベクタ | 1ファイル、読み書きが速い、空間索引入り、クラウドから部分読みできる | **ベクタはこれに統一** |
| GeoPackage (.gpkg) | ベクタ・ラスタ | 1ファイルに複数のレイヤを入れられる、SQLite ベース、OGC 標準 | QGIS でよく使う |
| Shapefile (.shp) | ベクタ | 古くからの標準。複数ファイルで1組、属性名10文字まで、2GB 上限 | [別のコラム](03-shapefile.md) で扱う |
| GeoJSON (.geojson) | ベクタ | テキスト、Web 向き、ファイルが大きくなりやすい | 小さなデータの受け渡し |
| CSV (.csv) | 表 | 緯度経度の列があれば点にできる | 集計結果の出力 |
| GeoTIFF (.tif) | ラスタ | ラスタの標準 | **ラスタはこれ** |
| COG (.tif) | ラスタ | クラウドから部分読みできる GeoTIFF | 配布・公開用 |
| VRT (.vrt) | ラスタ・ベクタ | 実体を持たない「参照ファイル」（中身はテキスト） | 結合・仮想処理 |

!!! info "なぜ FlatGeobuf なのか"
    - **1ファイルで完結**：Shapefile のように `.shp` `.dbf` `.shx` `.prj` … とファイルが分かれない
    - **速い**：大きなデータでも読み込みが速く、空間索引（場所で素早く探すための目次）が入っている
    - **制限が少ない**：属性名の長さや日本語の扱いで困らない

    1つのファイルに入るレイヤは1つだけ、という制限はありますが、この講義の用途では問題になりません。

使える形式の一覧は JSON という形式で出てきます（JSON と `jq` は [5. コマンドの連結](../day2/05-batch.md) で詳しく扱います）。ここでは名前だけ取り出してみましょう。

```bash
gdal vector --drivers | jq -r '.[].short_name' | head -20
gdal raster --drivers | jq -r '.[].short_name' | grep -i -E "gtiff|cog|vrt"
```
