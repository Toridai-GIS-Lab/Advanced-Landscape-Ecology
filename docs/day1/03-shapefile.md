# コラム：Shapefile を扱う

**形式：自習・補足（約20分）**

**Shapefile（シェープファイル）** は、1990年代から使われているベクタの形式です。古い形式ですが、官公庁の配布データや共同研究者とのやり取りで、今でもよく出会います。
この講義では FlatGeobuf に統一していますが、Shapefile を **受け取ったとき・渡すとき** に困らないよう、扱い方と注意点を体験しておきます。

## Shapefile は「複数ファイルで1組」

```bash
mkdir -p data/work/shp
gdal vector convert --lco ENCODING=UTF-8 \
  data/raw/tottori_city.fgb data/work/shp/tottori_city.shp
ls data/work/shp
```

```text
tottori_city.cpg  tottori_city.dbf  tottori_city.prj  tottori_city.shp  tottori_city.shx
```

| 拡張子 | 中身 |
|--------|------|
| `.shp` | 図形（座標） |
| `.shx` | 図形の目次 |
| `.dbf` | 属性（表） |
| `.prj` | 座標参照系 |
| `.cpg` | 文字コード |

**1つでも欠けると、正しく読めません。** メールで送るときなどは、必ず全部をまとめて（zip などで）渡します。

## 注意1：文字コード（日本語が化ける）

`--lco ENCODING=UTF-8` を付けずに変換してみます。

```bash
gdal vector convert data/raw/tottori_city.fgb data/work/shp/city_nocode.shp
gdal vector info --limit 1 data/work/shp/city_nocode.shp
```

```text
Warning 1: One or several characters couldn't be converted correctly from UTF-8 to ISO-8859-1.
...
  city_name (String) = ????
```

日本語が `????` に化けてしまいました。Shapefile は、文字コードを指定しないと **日本語を表せない文字コード（ISO-8859-1）** で書き出されるためです。

| オプション | 意味 |
|------------|------|
| `--lco ENCODING=UTF-8` | 書き出すときの文字コードを UTF-8 にする（`--lco` は layer creation option＝レイヤ作成時の設定） |
| `--lco ENCODING=CP932` | Shift_JIS（Windows の日本語）にする。古いソフトに渡すとき |
| `--oo ENCODING=CP932` | **読み込む** ときの文字コードを指定する（`--oo` は open option）。`.cpg` が無い古い Shapefile が化けるとき |

## 注意2：属性名は10文字まで

```bash
gdal vector convert --lco ENCODING=UTF-8 \
  data/raw/tottori_river.fgb data/work/shp/tottori_river.shp
```

```text
Warning 6: Normalized/laundered field name: 'downstream_id' to 'downstream'
```

属性名 `downstream_id`（13文字）が、`downstream`（10文字）に **勝手に切り詰められました**。
長い属性名を使っているデータを Shapefile にすると、名前が変わったり、似た名前どうしが区別できなくなったりします。

## 注意3：Shapefile から戻すとき

Shapefile では「面」と「複数の面の組（Multi Polygon）」が区別されないため、FlatGeobuf に戻そうとするとエラーになることがあります。

```bash
gdal vector convert data/work/shp/tottori_city.shp data/work/city_from_shp.fgb
```

```text
ERROR 1: ICreateFeature: Mismatched geometry type. Feature geometry type is Multi Polygon, expected layer geometry type is Polygon
```

図形の種類を Multi Polygon にそろえてから書き出せば、解決します。エラーで止まったときに途中までのファイルが残っているので、`--overwrite` を付けて上書きします。

```bash
gdal vector pipeline \
  read data/work/shp/tottori_city.shp ! \
  set-geom-type --geometry-type MULTIPOLYGON ! \
  write --overwrite data/work/city_from_shp.fgb
```

`pipeline` と `!` は、2日目の [5. コマンドの連結](../day2/05-batch.md) で詳しく扱います。

## まとめ

| | Shapefile | FlatGeobuf |
|---|-----------|------------|
| ファイル数 | 3〜5個で1組 | 1個 |
| 日本語 | 文字コードの指定が必要 | そのまま使える |
| 属性名 | 10文字まで | 制限なし |
| 大きさの上限 | 2GB | 実用上なし |

受け取った Shapefile は、**最初に FlatGeobuf（または GeoPackage）に変換してから** 作業するのがおすすめです。
