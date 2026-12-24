# 3. ラスタ・ベクタ処理の基本

**形式：ハンズオン中心（約100分）**

GIS の基本となる4つの処理を、ベクタとラスタの両方で行います。

| 処理 | ひとことで言うと |
|------|------------------|
| 3.1 フォーマット変換 | ファイルの **形式** を変える（中身は同じ） |
| 3.2 座標変換 | 座標の **ものさし** を変える |
| 3.3 クリップ | 必要な **範囲だけ** を切り出す |
| 3.4 マージ | 複数のデータを **1つにまとめる** |

各処理の後に、必ず `gdal vector info` / `gdal raster info` で **結果を確かめます**。

!!! note "この時間の決まりごと"
    - 作ったファイルは、すべて `data/work/` に置きます。最初に作っておきましょう：`mkdir -p data/work`
    - どの処理も `gdal <raster|vector> <操作> [オプション] 入力 出力` の形です
    - 同じ名前の出力ファイルがあるとエラーで止まります。やり直すときは `--overwrite` を付けます

!!! info "行末の `\`（バックスラッシュ）について"
    長いコマンドは、この資料では行末に `\` を付けて **複数行に折り返して** 書いています。

    ```bash
    gdal raster reproject -d EPSG:6673 -r bilinear --resolution 30,30 \
      data/raw/dem/dem_N35E133.tif data/work/dem_N35E133_6673.tif
    ```

    `\` は「**まだ続きがあります**」という印で、上の2行は1行で書いたのと同じ意味です。

    - `\` の後ろに **スペースを入れてはいけません**（入れると、そこで命令が終わったことになります）
    - 1行で書いても構いません。その場合は `\` を消してください
    - Windows の画面やフォントによっては、`\` が **`¥`（円記号）** に見えることがあります。同じ文字です
    - 複数行をまとめてコピーして、ターミナルに貼り付けても動きます

## 3.1 フォーマット変換

形式を変えても、図形や属性の **中身は変わりません**。目的に合わせて「入れ物」を替えるだけです。

```bash
# FlatGeobuf → GeoJSON（Web 地図などで使う形式）
gdal vector convert data/raw/tottori_city.fgb data/work/tottori_city.geojson

# CSV（緯度経度の列）→ 点の FlatGeobuf
gdal vector make-point --x lon --y lat --output-crs EPSG:4326 \
  practice/stations.csv data/work/stations.fgb

# GeoTIFF → COG（クラウド向けの GeoTIFF）
gdal raster convert --of COG data/raw/dem/dem_N35E133.tif data/work/dem_N35E133_cog.tif
```

| コマンド | 説明 |
|----------|------|
| `gdal vector convert 入力 出力` | 出力ファイルの **拡張子** を見て、形式を自動で決める |
| `gdal vector make-point` | 表の `--x`（経度の列名）と `--y`（緯度の列名）から点を作る。`--output-crs` で座標参照系を指定 |
| `--of COG` | 出力形式（output format）を COG に指定する。拡張子が同じ `.tif` なので、明示が必要 |

!!! example "確かめる"
    `ls -l data/raw/tottori_city.fgb data/work/tottori_city.geojson` で、ファイルの大きさを比べてみましょう。
    中身は同じなのに、GeoJSON（テキスト形式）の方がずっと大きくなります。

## 3.2 座標変換

地図の座標には、いろいろな「ものさし」（**座標参照系**）があります。

| 座標参照系 | 座標の単位 | 向いている用途 |
|------------|------------|----------------|
| 緯度経度（EPSG:6668 など） | 度 | 広い範囲の表示、データの配布 |
| 平面直角座標系 第V系（EPSG:6673） | m | 鳥取県周辺での **距離・面積** の計算 |

配布データは緯度経度（単位が度）なので、面積や距離を計算するには、単位が m の座標参照系に **変換** します。

```bash
# ベクタ：市町村と土地利用を、平面直角座標系 第V系へ
gdal vector reproject -d EPSG:6673 data/raw/tottori_city.fgb data/work/city_6673.fgb
gdal vector reproject -d EPSG:6673 data/raw/tottori_landuse.fgb data/work/landuse_6673.fgb

# ラスタ：標高を再投影。リサンプリング方法と解像度を指定する
gdal raster reproject -d EPSG:6673 -r bilinear --resolution 30,30 \
  data/raw/dem/dem_N35E133.tif data/work/dem_N35E133_6673.tif
```

| オプション | 意味 |
|------------|------|
| `-d EPSG:6673` | 変換先（destination）の座標参照系。`--output-crs` の短縮形 |
| `-r bilinear` | リサンプリングの方法（下で説明） |
| `--resolution 30,30` | 変換後の1画素の大きさ（横,縦）。単位は変換先の座標参照系の単位（ここでは m） |

!!! example "確かめる"
    `gdal vector info data/work/city_6673.fgb` で、`ID:` が `EPSG:6673` になり、`Extent` の数字が「度」から「m」の大きさに変わったことを確かめましょう。

### リサンプリング：ラスタを変換するときの「値の決め方」

ラスタを座標変換すると、マス目の位置と向きが変わります。**新しいマス目の値を、元のマス目からどう決めるか** がリサンプリングです。

![nearest と bilinear の違い](../assets/fig/resampling.png)

| 方法 `-r` | 決め方 | 向いているデータ | 向いていないデータ |
|-----------|--------|------------------|--------------------|
| `nearest`（最近隣法） | 新しいマス目の中心に **一番近い** 元のマス目の値を、そのまま使う | 土地利用など **カテゴリ**（値が「種類」を表す） | 連続量（階段状になる） |
| `bilinear`（共一次内挿法） | まわりの **4つ** の元のマス目の値を、距離に応じて **平均** する | 標高・気温など **連続量** | カテゴリ（「田」と「森林」の平均、のような意味のない値が生まれる） |
| `cubic`（三次畳み込み内挿法） | まわりの **16個** の値から、なめらかな曲面で求める | 連続量（よりなめらかに） | カテゴリ |

### NoData（データなし）

ラスタを座標変換すると、マス目の向きが変わるため、四隅などに **元のデータが無い部分** ができます。切り抜いたときも、形の外側は「データなし」になります。
こうした部分には **NoData 値**（この講義の標高データでは `-9999`）が入り、統計や計算から **自動的に除かれます**。

```bash
gdal raster info data/work/dem_N35E133_6673.tif | grep NoData
```

```text
  NoData Value=-9999
```

!!! danger "NoData が設定されていないと、結果が静かに狂う"
    NoData が設定されていないラスタでは、「データなし」の部分が **0** などの普通の値で埋められ、平均値などの計算に混ざってしまいます。エラーは出ないので、気づきにくいのが厄介です。
    標高の 0m（海面の高さ）は本物の値なので、「データなし」とは区別しなければなりません。この講義の標高データには、取得するときに NoData（`-9999`）を設定してあります（`scripts/00_get_dem.sh`）。自分でデータを用意するときは、`gdal raster info` で `NoData Value` を必ず確かめましょう。

!!! warning "土地利用に bilinear を使うと"
    土地利用コードの 100（田）と 500（森林）の平均は 300 ですが、300 という土地利用は存在しません。
    **カテゴリのデータには、必ず `nearest` を使います。**

!!! danger "座標変換と座標の「付け替え」は別物"
    - `reproject -d`：座標を **計算し直す**（変換）
    - `edit --crs`：座標はそのままで **ラベルだけ付け替える**（割り当て）

    取り違えると、データが数百km ずれます。`edit --crs` は「座標参照系が書かれていないデータに、正しい座標参照系を書き込む」ときだけ使います。

## 3.3 クリップ（必要な範囲を切り出す）

**クリップ** は、大きなデータから **必要な範囲だけを切り出す（抽出する）** 処理です。クッキーの型で生地を抜くようなものです。

![クリップのイメージ](../assets/fig/clip.png)

ここでは、**倉吉市** の範囲で土地利用と標高を切り出します。

```bash
# 1. 倉吉市だけを取り出す（属性で抽出）
gdal vector filter --where "city_name = '倉吉市'" \
  data/work/city_6673.fgb data/work/kurayoshi.fgb

# 2. 土地利用を、倉吉市の形で切り抜く
gdal vector clip --like data/work/kurayoshi.fgb \
  data/work/landuse_6673.fgb data/work/landuse_kurayoshi.fgb

# 3. 標高を、倉吉市の形で切り抜く
gdal raster clip --like data/work/kurayoshi.fgb \
  data/work/dem_N35E133_6673.tif data/work/dem_kurayoshi.tif
```

| コマンド・オプション | 意味 |
|----------------------|------|
| `gdal vector filter --where "条件"` | 属性が条件に合う地物だけを取り出す（形は切らない） |
| `city_name = '倉吉市'` | 「`city_name` 列が `倉吉市` である」という条件。文字は `'`（シングルクォート）で囲む |
| `--like ファイル` | そのファイルの **形** で切り抜く |

!!! note "filter・clip・zonal-stats の違い"
    倉吉市を例にすると、似たように見える3つの処理は、答える問いが違います。

    | 処理 | すること | 答える問い |
    |------|----------|------------|
    | `vector filter --where` | 属性で **地物を選ぶ**（形は切らない） | 「倉吉市のポリゴンはどれ？」 |
    | `vector clip` / `raster clip` | 形で **切り抜く**（はみ出しは切り落とす） | 「倉吉市の範囲にある土地利用・標高は？」 |
    | `raster zonal-stats`（2日目） | 範囲内の画素を **集計する** | 「倉吉市の平均標高は何m？」 |

!!! note "filter と clip の違い"
    - `filter`：条件に合う地物を **丸ごと** 選ぶ（形はそのまま）
    - `clip`：形で **切る**（はみ出した部分は切り落とされる）

    上の例では、`filter` で倉吉市のポリゴンを選び、それを型にして `clip` で切り抜いています。

!!! tip "選ぶのと切るのを1回で"
    `--like-where` を使うと、市町村を選ぶ処理と切り抜きを1つのコマンドで書けます。

    ```bash
    gdal raster clip --like data/work/city_6673.fgb --like-where "city_name = '倉吉市'" \
      data/work/dem_N35E133_6673.tif data/work/dem_kurayoshi.tif --overwrite
    ```

!!! warning
    - `--like` は形で切り抜きます。範囲（外接矩形）だけで切りたいときは `--only-bbox` を付けます
    - 切り抜く範囲がラスタの外にはみ出すと、エラーで止まります。この例の標高タイル `dem_N35E133` は経度134度までなので、東に広がる鳥取市などは、次の 3.4 で結合したデータを使います
    - 出力の座標参照系は、**切られる側（入力）のまま** です

## 3.4 マージ（複数のデータを1つにまとめる）

**マージ** は、分かれている複数のデータを **1つにまとめる** 処理です。

- **ラスタ**：タイル（区画ごとに分かれたファイル）を、つなぎ合わせて1枚にする（**モザイク**）
- **ベクタ**：複数のファイルの地物を、1つのファイルに集める

![マージのイメージ](../assets/fig/merge.png)

```bash
# ラスタ：3枚の標高タイルを、仮想的に1枚にする（実体はテキスト。一瞬で終わる）
gdal raster mosaic data/raw/dem/*.tif data/work/dem_mosaic.vrt

# 実体のファイルにしたいときは、出力を .tif にする
gdal raster mosaic --of COG data/raw/dem/*.tif data/work/dem_mosaic.tif
```

```bash
# ベクタ：米子市と倉吉市の土地利用を、別々に取り出してから1つにまとめる
gdal vector filter --where "city_name = '米子市'" data/raw/tottori_landuse.fgb data/work/lu_yonago.fgb
gdal vector filter --where "city_name = '倉吉市'" data/raw/tottori_landuse.fgb data/work/lu_kurayoshi.fgb
gdal vector concat --mode=single --output-layer landuse \
  data/work/lu_yonago.fgb data/work/lu_kurayoshi.fgb data/work/lu_2cities.fgb
```

| コマンド・オプション | 意味 |
|----------------------|------|
| `gdal raster mosaic 入力… 出力` | 入力を並べてつなぐ。`*.tif` で、フォルダ内の `.tif` をまとめて指定できる |
| `gdal vector concat`（concatenate＝連結） | 複数のベクタを1つにまとめる |
| `--mode=single` | すべてを **1つのレイヤ** にまとめる |

!!! example "確かめる"
    `lu_yonago.fgb` と `lu_kurayoshi.fgb` の Feature Count を足すと、`lu_2cities.fgb` の Feature Count と一致するはずです。

!!! tip "VRT は「処理の予約票」"
    VRT はデータそのものではなく、「どのファイルをどう並べるか」を書いたテキストです。`cat data/work/dem_mosaic.vrt` で中身を読めます。**手順がファイルとして残る** 典型例です。

## 3.5 ここまでの振り返り

```bash
history | tail -30
```

ここまでに打ったコマンドが、すべて残っています。これをファイルに保存すれば、それが今日の処理の「記録」です。

```bash
history | tail -30 > day1_log.txt
```

!!! info "Shapefile を扱うには"
    Shapefile は今でも広く使われている形式です。扱い方と注意点は [コラム：Shapefile を扱う](03-shapefile.md) にまとめました。
