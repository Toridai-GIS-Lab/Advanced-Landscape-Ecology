# 2-4. 配布データ

この講義では、**鳥取県の流域・土地利用・市町村** のベクタデータと、**標高（DEM）** のラスタデータを使います。

## フォルダ構成

```text
data/
├── raw/          # 元データ（読むだけ。手で触らない）
├── work/         # 中間ファイル（消しても再生成できる）
└── output/       # 最終成果物（消しても再生成できる）
```

`work/` と `output/` は **消しても、スクリプトを実行すれば元に戻る** ことが前提です。
戻らないなら、どこかで手作業が入っています（[過程が残る道具を使う](process.md)）。

## 使用データ

| ファイル | 内容 | 種類 | 地物数 |
|----------|------|------|--------|
| `data/raw/tottori_city.fgb` | 鳥取県の市町村 | ベクタ（ポリゴン） | 19 |
| `data/raw/tottori_basin.fgb` | 流域界 | ベクタ（ポリゴン） | （確認中）<!-- TODO(鳥取データ) --> |
| `data/raw/tottori_river.fgb` | 河川 | ベクタ（ライン） | （確認中）<!-- TODO(鳥取データ) --> |
| `data/raw/tottori_landuse.fgb` | 土地利用（流域×市町村×土地利用の区分ごと） | ベクタ（ポリゴン） | （確認中）<!-- TODO(鳥取データ) --> |
| `data/raw/dem/dem_*.tif` | 標高（約30m、2枚のタイル） | ラスタ | — |

- ベクタはすべて **FlatGeobuf（.fgb）** 形式、座標参照系は **JGD2011 緯度経度（EPSG:6668）** です。
- 各ファイルの属性（列）の説明は、リポジトリの [`data/raw/README.md`](https://github.com/Toridai-GIS-Lab/Advanced-Landscape-Ecology/blob/main/data/raw/README.md) にあります。

### 属性の例：tottori_landuse.fgb

| 属性名 | 意味 | 例 |
|--------|------|-----|
| `basin_id` | 流域の番号（`tottori_basin.fgb` の `basin_id` と対応） | （確認中）<!-- TODO(鳥取データ) --> |
| `city_code` / `city_name` | 市町村コード / 市町村名 | `31203` / `倉吉市` |
| `lu_code` / `lu_name` | 土地利用の区分コード / 区分名 | `0100` / `田` |
| `mesh_count` | 含まれる100mメッシュの数 | （確認中）<!-- TODO(鳥取データ) --> |

土地利用の区分は、田・その他農用地・森林・荒地・建物用地・道路・鉄道・その他の用地・河川地及び湖沼・海水域・ゴルフ場 の11種類です。

## データの出どころ

### 流域・土地利用・市町村・河川：QJRBデータセット

全国の **河川流域ごとの農業的土地利用** をまとめたデータベースです。国土数値情報の「土地利用細分メッシュ」「流域メッシュ」「河川」を組み合わせて作られています。

- 岩崎亘典・稲生圭哉・上田紘司「日本全国河川流域・農業的土地利用データベース（QJRBデータセット）」 [https://doi.org/10.5281/zenodo.24711556](https://doi.org/10.5281/zenodo.24711556)

この講義では、鳥取県分（`lrs31.sqlite`）から必要な属性だけを取り出し、FlatGeobuf に変換して配布しています。変換の手順は [`tools/prepare_qjrb.sh`](https://github.com/Toridai-GIS-Lab/Advanced-Landscape-Ecology/blob/main/tools/prepare_qjrb.sh) にすべて書いてあります。**配布データ自体も、手順を渡せる形で作っています。**

!!! warning "土地利用・流域・河川には、鳥取県外も含まれることがあります"
    流域は県境で切れないため、`tottori_landuse.fgb` などには、鳥取県の河川の流域に含まれる **隣県（岡山県・兵庫県・島根県など）の一部** が入ることがあります。<!-- TODO(鳥取データ) -->
    鳥取県内だけを集計したいときは、市町村コードで絞り込みます：`--where "city_code LIKE '31%'"`（鳥取県の市町村コードは31で始まる）

!!! note "市町村界について"
    `tottori_city.fgb` は、国土数値情報「行政区域」の市町村界です（鳥取県には区を持つ市がないため、そのまま市町村ごとに1つの地物です）。

### 標高：Copernicus DEM

**Copernicus DEM（GLO-30）** は、欧州連合とヨーロッパ宇宙機関（ESA）のコペルニクス計画で公開されている、全世界の標高データです。

- 解像度は約30m（緯度経度で1秒）
- 衛星（TanDEM-X）のレーダ観測から作られた **DSM**（建物や樹木の高さを含む表面の高さ）
- 緯度経度1度ごとのタイルに分かれ、クラウド（Amazon Web Services）上に **COG** 形式で無償公開されている

国土地理院の基盤地図情報（数値標高モデル）の方が細かく正確ですが、配布形式が独自の XML で、使う前に変換が必要です。この講義では、**クラウド上のデータを CLI で直接読む** 体験も兼ねて、Copernicus DEM を使います。

標高データはリポジトリに含めていません。最初に一度だけ、次のコマンドで取得します。

```bash
bash scripts/00_get_dem.sh
```

このスクリプトは、クラウド上のタイルから **必要な範囲だけ** を切り出して `data/raw/dem/` に保存します（タイル全体はダウンロードしません）。中身は次のようなコマンドです。

```bash
gdal raster clip --bbox 133.0,35.0002,133.9998,35.7 \
  /vsicurl/https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N35_00_E133_00_DEM/Copernicus_DSM_COG_10_N35_00_E133_00_DEM.tif \
  data/raw/dem/dem_N35E133.tif
```

`/vsicurl/` は「この URL のファイルを、ネット越しに直接読む」という GDAL の指定です。

## 利用条件

| データ | 利用条件 |
|--------|----------|
| `tottori_*.fgb` | 国土数値情報の利用規約（**非商用**）に従います。**商用利用はできません。** 利用・再配布するときは、出典（QJRBデータセット、国土数値情報）と加工者（岩崎亘典）を表示してください |
| `dem/` | Copernicus DEM の利用条件に従います（© DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved） |

データの利用条件は、講義資料の文章（CC BY 4.0）やコード（The Unlicense）とは **別** です。
