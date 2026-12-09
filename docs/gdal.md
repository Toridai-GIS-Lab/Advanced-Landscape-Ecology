# 2-3. GDAL とは

## 地理空間データの「翻訳機」

**GDAL**（ジーダル、Geospatial Data Abstraction Library）は、地理空間データを **読み書き・変換・加工** するための、オープンソースのソフトウェアです。

地理空間データには、Shapefile、GeoPackage、GeoTIFF、NetCDF……と、数百種類のファイル形式があります。GDAL はそれらを読み取り、共通の形に「翻訳」して扱えるようにします。

```mermaid
flowchart LR
  A[Shapefile] --> G((GDAL))
  B[GeoPackage] --> G
  C[GeoTIFF] --> G
  D[FlatGeobuf] --> G
  E[CSV] --> G
  G --> X[読む・調べる]
  G --> Y[変換する]
  G --> Z[切る・つなぐ・計算する]
```

| 扱えるもの | 例 |
|------------|-----|
| **ラスタ**（マス目のデータ） | 標高、衛星画像、土地被覆図 |
| **ベクタ**（点・線・面のデータ） | 市町村の境界、河川、観測点 |

## どこで使われているか

GDAL は単独のアプリというより、多くの GIS ソフトの **中に組み込まれたエンジン** です。

```mermaid
flowchart TB
  QGIS --> GDAL
  R["R（sf / terra）"] --> GDAL
  Py["Python（rasterio / GeoPandas）"] --> GDAL
  ArcGIS --> GDAL
  CLI["コマンドライン（この講義）"] --> GDAL
```

QGIS でファイルを開くとき、Python や R で地図データを読むとき、裏では GDAL が動いています。
GDAL 自身も、座標変換には **PROJ**、図形の計算（切り抜きやバッファなど）には **GEOS** という、別のオープンソースのライブラリを使っています。
この講義では、その GDAL を **コマンドラインから直接** 使います。ここで覚えたことは、QGIS でも Python でも R でも、そのまま役に立ちます。

GDAL は OSGeo（Open Source Geospatial Foundation）が支援するプロジェクトで、世界中の開発者によって 25年以上開発が続けられています。

## 古いコマンドと、新しい `gdal` コマンド

GDAL には、長い歴史の中で作られた **従来のコマンド** がたくさんあります。

| 従来のコマンド | 何をするか |
|----------------|------------|
| `gdalinfo` | ラスタの情報を見る |
| `gdal_translate` | ラスタの形式を変換する・切り出す |
| `gdalwarp` | ラスタの座標を変換する |
| `ogrinfo` | ベクタの情報を見る |
| `ogr2ogr` | ベクタの変換・加工（ほぼ何でも） |

これらは強力ですが、作られた時期や作った人がばらばらなため、**書き方がそろっていません**。
GDAL の開発者自身が、2025年の講演 "GDAL CLI Modernization" [^1] で、次のような不統一を挙げています。

### 入力と出力の順番がコマンドで違う

```bash
gdal_translate in.tif  out.tif    # 入力 → 出力
ogr2ogr        out.gpkg in.shp    # 出力 → 入力
gdalbuildvrt   out.vrt in1.tif in2.tif   # 出力 → 入力
```

うっかり逆に書くと、**元データを上書きして壊す** ことさえあります。

### 同じ意味のオプションが、名前も順番も違う

範囲を指定して切り出すとき、

```bash
gdal_translate -projwin ulx uly lrx lry   # 左上 → 右下
gdalwarp       -te      llx lly urx ury   # 左下 → 右上
```

### 上書きするかどうかが違う

- `gdal_translate`：同じ名前のファイルがあると、**黙って上書きする**
- `gdalwarp`：`-overwrite` を付けないと、上書きしない（既存ファイルを更新しようとする）

### 名前の付け方も違う

`gdal_translate`（アンダースコアあり）と `gdalwarp`（なし）、`gdal_merge` と `ogrmerge`……。
しかもベクタの加工は、ほとんどすべてが `ogr2ogr` という1つのコマンドに詰め込まれていて、オプションの数は膨大です。

利用者アンケートには、次のような声まで寄せられました。

> "Burn the village to the ground and build again."[^1]
> （村を焼き払って、一から建て直してくれ）

## 新しい `gdal` コマンド（GDAL 3.11 以降）

こうした声を受けて、2025年の GDAL 3.11 から、**書き方を統一した新しいコマンド `gdal`** が導入されました。この講義では、こちらを使います。

```text
gdal  raster  convert  in.tif  out.tif
^^^^  ^^^^^^  ^^^^^^^  ^^^^^^  ^^^^^^^
道具   対象     操作     入力    出力
```

| 決まりごと | 中身 |
|------------|------|
| 形がいつも同じ | `gdal <raster か vector> <操作> [オプション] 入力 出力` |
| 入力が先、出力が最後 | すべてのコマンドで共通 |
| 上書きは明示する | 同じ名前の出力があると、`--overwrite` を付けない限りエラーで止まる |
| 打ち間違いを教えてくれる | `gdal raster convret` と打つと「`convert` のことですか？」と提案される |
| 処理をつなげられる | `pipeline` で、複数の処理を1本にできる（[5. コマンドの連結](day2/05-batch.md)） |

従来のコマンドとの対応は [コマンド早見表](cheatsheet.md) にまとめています。Web で見つけた古い書き方を、新しい書き方に読み替えるときに使ってください。
GDAL 公式の [新しいコマンドへの移行ガイド](https://gdal.org/en/latest/programs/migration_guide_to_gdal_cli.html)（英語）にも、対応表があります。

## もっと知りたい人へ

- 講演 "GDAL CLI Modernization" の [スライド](https://docs.google.com/presentation/d/1lNxNJmHDI5_8hU_x9poExuoQgFMNxj2vlDJvB_8ytUk/) と [録画](https://www.youtube.com/watch?v=ZKdrYm3TiBU)（英語）：新しいコマンドが作られた理由と使い方を、開発者自身が説明しています
- [GDAL のコマンド一覧](https://gdal.org/en/latest/programs/index.html)（英語）：従来のコマンドと新しい `gdal` コマンドの説明ページ。各ページに例が豊富にあります

!!! note "新しいコマンドは、まだ「育ち盛り」"
    `gdal` コマンドは現時点で「暫定提供」の扱いで、バージョンが上がるとオプション名が変わることがあります。
    この講義の資料は GDAL 3.13.3 で動作を確認しています。迷ったら、`--help` で確かめるのが一番確実です。

[^1]: Even Rouault, Howard Butler, Daniel Baston "GDAL CLI Modernization"（OSGeo ウェビナー, 2025年6月）。[スライド](https://docs.google.com/presentation/d/1lNxNJmHDI5_8hU_x9poExuoQgFMNxj2vlDJvB_8ytUk/)、[録画（YouTube）](https://www.youtube.com/watch?v=ZKdrYm3TiBU)
