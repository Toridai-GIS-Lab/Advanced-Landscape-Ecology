# 5. コマンドの連結とバッチ処理

**形式：ハンズオン（約90分）**

1日目は、コマンドを1つずつ実行しました。2日目は、コマンドを **つなげる**・**繰り返す**・**ファイルに書いてまとめて実行する** ことを学びます。

!!! note "準備"
    この時間は、2日目用のスクリプトで作るファイルを使います。最初に次を実行しておいてください。

    ```bash
    bash scripts/01_prepare.sh
    ```

    市町村・流域・土地利用を平面直角座標系に変換し、標高タイルを結合したものが `data/work/` にできます（中身は 5.2 で説明します）。

## 5.1 パイプ処理（20分）

### シェルのパイプ `|`

[2-2](../day1/02-terminal.md) で学んだように、`|` は左のコマンドの出力を右のコマンドの入力に渡します。
GIS データでも同じように使えます。そのために、まず **JSON** と **jq** を知っておきましょう。

### JSON とは

`gdal ... info` に `--format json` を付けると、結果が **JSON**（ジェイソン）という形式で出てきます。

```bash
gdal vector info --format json data/work/city_6673.fgb | head -20
```

```json
{
  "description":"data/work/city_6673.fgb",
  "driverShortName":"FlatGeobuf",
  "layers":[
    {
      "name":"city",
      "featureCount":19,
      ...
```

JSON は、**「名前: 値」の組** を `{ }` で、**並び（リスト）** を `[ ]` で表す書き方です。人にもコンピュータにも読みやすく、Web の世界で広く使われています。

```text
{                         ← ひとまとまりの始まり
  "layers": [             ← "layers" という名前の並び（リスト）
    {
      "name": "city",     ← "name" の値は "city"
      "featureCount": 19  ← "featureCount" の値は 19
    }
  ]
}
```

### jq：JSON から必要な値だけ取り出す

**jq**（ジェイキュー）は、JSON から必要な部分だけを取り出すコマンドです。取り出したい場所を、**住所のように** 書きます。

```bash
# 市町村数
gdal vector info --format json data/work/city_6673.fgb | jq '.layers[0].featureCount'
```

```text
19
```

| jq の書き方 | 意味 |
|-------------|------|
| `.layers` | `"layers"` という名前の値 |
| `.layers[0]` | その並びの **0番目**（最初の1つ。数え方は0から） |
| `.layers[0].featureCount` | その中の `"featureCount"` の値 |
| <code>.bands[0] &#124; {min: .minimum}</code> | `bands` の0番目から、`minimum` を取り出して `min` という名前で並べ直す |
| `-r` | 文字列を `"` なしで出力する（raw） |

```bash
# 倉吉市の標高の統計値だけを取り出す
gdal raster clip --overwrite --like data/work/city_6673.fgb --like-where "city_name = '倉吉市'" \
  data/work/dem_6673.tif data/work/dem_kurayoshi.tif
gdal raster info --stats --format json data/work/dem_kurayoshi.tif \
  | jq '.bands[0] | {min: .minimum, max: .maximum, mean: .mean}'
```

```json
{
  "min": ...,
  "max": ...,
  "mean": ...
}
```

### SQL で集計する

`--sql` を使うと、属性表に **SQL**（データベースへの問い合わせ言語）で質問できます。

```bash
# 倉吉市の土地利用ごとの面積 [ha]
gdal vector info --features --dialect SQLite \
  --sql "SELECT lu_name, SUM(ST_Area(geometry))/10000 AS area_ha
         FROM landuse WHERE city_name = '倉吉市'
         GROUP BY lu_name ORDER BY area_ha DESC" \
  data/work/landuse_6673.fgb
```

| SQL の部分 | 意味 |
|------------|------|
| `SELECT lu_name, ...` | 取り出す列：土地利用名と、面積の合計 |
| `ST_Area(geometry)` | 図形の面積（単位は座標参照系の単位。ここでは m²） |
| `SUM(...)/10000 AS area_ha` | 合計して ha に直し、`area_ha` という名前を付ける |
| `FROM landuse` | どのレイヤから（レイヤ名は `gdal vector info` の `Layer name`） |
| `WHERE city_name = '倉吉市'` | 条件 |
| `GROUP BY lu_name` | 土地利用名ごとにまとめる |
| `ORDER BY area_ha DESC` | 面積の大きい順に並べる |

結果を CSV ファイルに保存するときは、`gdal vector sql` を使います。

```bash
mkdir -p data/output
gdal vector sql --dialect SQLite \
  --sql "SELECT lu_name, SUM(ST_Area(geometry))/10000 AS area_ha
         FROM landuse WHERE city_name = '倉吉市'
         GROUP BY lu_name ORDER BY area_ha DESC" \
  data/work/landuse_6673.fgb data/output/landuse_kurayoshi.csv
cat data/output/landuse_kurayoshi.csv
```

### GDAL のパイプライン `!`

GDAL の処理同士は、`pipeline` を使って `!` でつなげられます。

```bash
gdal raster pipeline \
  read data/work/dem_mosaic.vrt ! \
  reproject -d EPSG:6673 -r bilinear --resolution 30,30 ! \
  clip --like data/work/city_6673.fgb --like-where "city_name = '倉吉市'" ! \
  write --overwrite --of COG data/output/dem_kurayoshi.tif
```

```mermaid
flowchart LR
  R["read<br>読む"] --> P["reproject<br>座標変換"] --> C["clip<br>切り抜き"] --> W["write<br>書き出す"]
```

1つ1つ別々に実行すると、`reproject` の結果をいったんファイルに書き出し、それを `clip` で読み直す必要があります。**パイプラインでは、途中の結果をファイルにせず、そのまま次の処理に渡します**（中間ファイルが要らない）。

```bash
gdal vector pipeline \
  read data/raw/tottori_landuse.fgb ! \
  filter --where "city_name = '米子市'" ! \
  reproject -d EPSG:6673 ! \
  write --overwrite data/work/landuse_yonago.fgb
```

!!! question "考えてみよう"
    `|` と `!` は何が違うでしょうか？

    ??? note "答え"
        - `|`：**シェル** が、コマンドの出力（文字）を次のコマンドに渡す。どんなコマンドどうしでもつなげる
        - `!`：**GDAL** が、データ（図形や画素）を次の処理に渡す。GDAL の処理どうしだけをつなげる

## 5.2 シェルスクリプトの基礎（25分）

1日目の `history` や `exercise_cli.sh` のように、**コマンドを順番どおりにファイルに書いたもの** をシェルスクリプトと呼びます。準備で実行した `scripts/01_prepare.sh` の中身を見てみましょう。

```bash title="scripts/01_prepare.sh"
--8<-- "scripts/01_prepare.sh"
```

| 書き方 | 意味 |
|--------|------|
| `#!/usr/bin/env bash` | 「このファイルは bash で実行する」という宣言（1行目に書く） |
| `set -euo pipefail` | 途中でエラーが起きたら、そこで止まる |
| `CRS=EPSG:6673` | **変数** を作る（`=` の前後にスペースを入れない） |
| `"$CRS"` | 変数の中身を使う（`"` で囲むのが安全） |
| `for name in city basin landuse; do … done` | 繰り返し（5.3 で説明） |

実行するときは、`bash` の後ろにファイル名を書きます。

```bash
bash scripts/01_prepare.sh
```

!!! tip "スクリプトを書くときの3原則"
    1. **パスと定数は冒頭に変数で書く**（座標参照系を変えたくなったら1か所直すだけ）
    2. **`set -euo pipefail` を書く**（途中で失敗したのに最後まで進むのを防ぐ）
    3. **`--overwrite` を付ける**（何度実行しても同じ結果になるように）

## 5.3 繰り返し処理（20分）

同じ処理を、ファイルや市町村を変えながら何度も行うときは、**for ループ** を使います。

### for ループの形

```bash
for 変数 in 値1 値2 値3; do
  変数を使った処理
done
```

- `for 変数 in …`：`in` の後ろに並べた値を、1つずつ **変数** に入れて
- `do` 〜 `done`：その間の処理を繰り返す

```mermaid
flowchart LR
  S([開始]) --> A["name=city<br>処理"] --> B["name=basin<br>処理"] --> C["name=landuse<br>処理"] --> E([終了])
```

まず、何が起きているかを `echo` で確かめてみましょう。

```bash
for name in city basin landuse; do
  echo "今は $name を処理しています"
done
```

```text
今は city を処理しています
今は basin を処理しています
今は landuse を処理しています
```

!!! tip "複数行のコマンドの打ち方"
    `for` から `done` までの数行は、**まとめてコピーして、ターミナルに貼り付けて** `Enter` を押せば実行できます。
    手で打つ場合は、1行目を打って `Enter` を押すとプロンプトが `>` に変わり、続きの入力を待ちます。`done` まで打って `Enter` を押すと実行されます。

### ファイルを1つずつ処理する

```bash
# すべての標高タイルを COG に変換
mkdir -p data/work/cog
for f in data/raw/dem/*.tif; do
  name=$(basename "$f" .tif)
  gdal raster convert --quiet --overwrite --of COG "$f" "data/work/cog/${name}.tif"
done
ls data/work/cog
```

| 書き方 | 意味 |
|--------|------|
| `for f in data/raw/dem/*.tif` | `.tif` ファイルを1つずつ `f` に入れる |
| `$(コマンド)` | コマンドの **結果** を、その場に埋め込む |
| `basename "$f" .tif` | パスからファイル名だけを取り出し、`.tif` を取る（`data/raw/dem/dem_N35E133.tif` → `dem_N35E133`） |
| `${name}` | 変数 `name` の中身（後ろに文字が続くときは `{ }` で囲む） |

### 市町村ごとに処理する

```bash
# 市町村ごとに標高を切り出す
mkdir -p data/work/by_city
gdal vector info --format json --features \
  --sql "SELECT DISTINCT city_name FROM city" data/work/city_6673.fgb \
  | jq -r '.layers[0].features[].properties.city_name' \
  | while read -r city; do
      gdal raster clip --quiet --overwrite \
        --like data/work/city_6673.fgb --like-where "city_name = '${city}'" \
        data/work/dem_6673.tif "data/work/by_city/${city}.tif"
    done
ls data/work/by_city
```

1. `gdal vector info ... --sql "SELECT DISTINCT city_name ..."`：市町村名の一覧を JSON で出す
2. `jq -r '...city_name'`：市町村名だけを1行ずつ取り出す
3. `while read -r city; do … done`：1行ずつ `city` に入れて、切り抜きを繰り返す

## 5.4 複数データの一括処理（25分）

市町村ごとの標高統計を、1つの CSV にまとめます。

### 方法1：ループで書く

```bash
OUT=data/output/elevation_by_city_loop.csv
mkdir -p data/output
echo "city,min,max,mean,std" > "$OUT"

for f in data/work/by_city/*.tif; do
  city=$(basename "$f" .tif)
  gdal raster info --stats --format json "$f" \
    | jq -r --arg c "$city" '.bands[0] | [$c, .minimum, .maximum, .mean, .stdDev] | @csv' \
    >> "$OUT"
done
cat "$OUT"
```

### 方法2：専用のコマンドを使う

```bash title="scripts/02_stats.sh"
--8<-- "scripts/02_stats.sh"
```

```bash
bash scripts/02_stats.sh
head data/output/elevation_by_city.csv
```

`gdal raster zonal-stats` は、**ゾーン**（市町村や流域などの区域）ごとにラスタの値を集計するコマンドです。ループを書かなくても、1行で同じことができます。流域ごとの集計も、`--zones` を変えるだけです。

!!! example "自分で確かめる（倉吉市）"
    方法1と方法2で、倉吉市の平均標高を比べてみましょう。大きく違う値になったら、NoData の扱いを確認します（[3.2 の NoData](../day1/03-processing.md#nodata)）。

!!! question "考えてみよう"
    方法1と方法2で、結果はわずかに（1m未満）違います。なぜでしょうか？
    （ヒント：方法1は「切り抜いたラスタ」、方法2は「元のラスタとポリゴン」から計算している。境界のセルの扱いは？）

    道具が増えると、同じ問いに複数の解き方が生まれます。**どちらで計算したかが記録に残っていれば**、違いを後から説明できます。

??? example "発展：エラーなく動いた解析を、どう検証するか"
    NoData を設定していない標高データで同じ計算をすると、方法2と大きく食い違うことがあります。コマンドはどれもエラーなく終わります。

    1. `data/work/by_city/倉吉市.tif` と `data/work/city_6673.fgb` を QGIS で重ねて表示する
    2. 市境の **外側** の画素をクリックして、値を確かめる（NoData 設定ありなら「データなし」、設定なしなら 0）
    3. NoData の有無で、平均がどう変わるかを比べる

    「エラーが出ない」ことは「結果が正しい」ことを意味しません。**期待される値と照らし合わせる習慣** が、研究では欠かせません。

!!! example "やってみよう"
    平均標高が最も高い市町村を、CSV を目で見て探すのではなく、コマンドで出してみましょう。

    ```bash
    sort -t, -k4 -n -r data/output/elevation_by_city.csv | head -3
    ```

    （`sort -t, -k4 -n -r`：`,` 区切りの **4列目** を、**数値として**、**大きい順** に並べる）
