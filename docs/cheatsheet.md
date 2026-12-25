# コマンド早見表

## シェルの基本

### キー操作

| キー | 意味 |
|------|------|
| `Tab` | ファイル名・コマンド名を **補完** する（2回押すと候補の一覧） |
| `↑` / `↓` | 前に打ったコマンドを呼び出す |
| `←` / `→` | 行の中でカーソルを動かす（打ち直さずに一部だけ直せる） |
| `Ctrl + C` | 実行中のコマンドを **中断** する |
| `Ctrl + L` | 画面をきれいにする（`clear` と同じ） |
| `q` | `less` や `--help` の画面から抜ける |

### よく使うコマンド

| コマンド | 意味 |
|----------|------|
| `pwd` | 今いる場所を表示 |
| `ls` / `ls -l` | ファイル一覧 / 詳しい一覧 |
| `cd data/raw` | 移動（`cd ..` で1つ上、`cd` だけでホームへ） |
| `mkdir -p data/work` | フォルダを作る |
| `cp 元 先` / `mv 元 先` / `rm ファイル` | コピー / 移動・名前変更 / 削除（**ゴミ箱なし**） |
| `cat` / `head` / `tail` / `less` | ファイルの中身を見る |
| `wc -l ファイル` | 行数を数える |
| `grep 文字 ファイル` | その文字を含む行を探す |
| `sort` | 並べ替える |
| `cmd > log.txt` | 出力をファイルへ（上書き） |
| `cmd >> log.txt` | 出力をファイルの末尾へ追記 |
| <code>cmd1 &#124; cmd2</code> | cmd1 の出力を cmd2 に渡す（パイプ） |
| `history` | 自分が実行したコマンドの履歴 |
| `コマンド --help` | ヘルプを見る |

### 記号

| 記号 | 意味 |
|------|------|
| `*` | 何文字でもよい（`*.tif` → `.tif` で終わるもの全部） |
| `#` | ここから行末までは **コメント**（実行されない） |
| `\`（行末） | **次の行に続く**（長いコマンドを折り返すための印） |
| `"..."` | スペースを含む文字を1つにまとめる |
| `$変数名` | 変数の中身を使う |

## GDAL：`gdal` コマンド

この講義では GDAL の統一コマンド **`gdal`** を使います（GDAL 3.13.3 で動作確認）。[GDAL とは](gdal.md) も参照してください。
右の列の **従来コマンド** は、Web の解説や QGIS のプロセシング履歴を読むときの対応表として使ってください。

### 確認する

| やりたいこと | この講義 | 従来コマンド |
|--------------|----------|--------------|
| ラスタの情報 | `gdal raster info dem.tif` | `gdalinfo dem.tif` |
| ラスタの統計 | `gdal raster info --stats dem.tif` | `gdalinfo -stats dem.tif` |
| ベクタの概要 | `gdal vector info a.fgb` | `ogrinfo -so -al a.fgb` |
| 地物の中身 | `gdal vector info --limit 3 a.fgb` | `ogrinfo -al a.fgb` |
| JSONで出力 | `gdal raster info --format json dem.tif` | `gdalinfo -json dem.tif` |
| SQLで問い合わせ | `gdal vector info --features --sql "SELECT ..." a.fgb` | `ogrinfo -sql "SELECT ..." a.fgb` |

### 変換する

| やりたいこと | この講義 | 従来コマンド |
|--------------|----------|--------------|
| ベクタ形式変換 | `gdal vector convert in.shp out.fgb` | `ogr2ogr out.fgb in.shp` |
| ラスタ形式変換 | `gdal raster convert --of COG in.tif out.tif` | `gdal_translate -of COG in.tif out.tif` |
| CSV → 点 | `gdal vector make-point --x lon --y lat --output-crs EPSG:4326 in.csv out.fgb` | `ogr2ogr -oo X_POSSIBLE_NAMES=lon ...` |
| ベクタ座標変換 | `gdal vector reproject -d EPSG:6673 in.fgb out.fgb` | `ogr2ogr -t_srs EPSG:6673 out.fgb in.fgb` |
| ラスタ座標変換 | `gdal raster reproject -d EPSG:6673 -r bilinear in.tif out.tif` | `gdalwarp -t_srs EPSG:6673 -r bilinear in.tif out.tif` |
| 座標系の付け替え | `gdal raster edit --crs EPSG:6668 a.tif` | `gdal_edit.py -a_srs EPSG:6668 a.tif` |

### 切り出す・まとめる

| やりたいこと | この講義 | 従来コマンド |
|--------------|----------|--------------|
| ラスタを範囲で切る | `gdal raster clip --bbox xmin,ymin,xmax,ymax in.tif out.tif` | `gdal_translate -projwin xmin ymax xmax ymin in.tif out.tif` |
| ラスタを形で切る | `gdal raster clip --like a.fgb in.tif out.tif` | `gdalwarp -cutline a.fgb -crop_to_cutline in.tif out.tif` |
| ベクタを形で切る | `gdal vector clip --like a.fgb in.fgb out.fgb` | `ogr2ogr -clipsrc a.fgb out.fgb in.fgb` |
| 属性で抽出 | `gdal vector filter --where "city_name = '倉吉市'" in.fgb out.fgb` | `ogr2ogr -where "..." out.fgb in.fgb` |
| ラスタの結合 | `gdal raster mosaic *.tif m.vrt` | `gdalbuildvrt m.vrt *.tif` |
| ベクタの結合 | `gdal vector concat --mode=single a.fgb b.fgb m.fgb` | `ogrmerge.py -single -o m.fgb a.fgb b.fgb` |

### 解析する

| やりたいこと | この講義 | 従来コマンド |
|--------------|----------|--------------|
| 陰影図 | `gdal raster hillshade dem.tif hs.tif` | `gdaldem hillshade dem.tif hs.tif` |
| 傾斜 | `gdal raster slope dem.tif slope.tif` | `gdaldem slope dem.tif slope.tif` |
| ラスタ演算 | `gdal raster calc -i A=slope.tif --calc "A >= 15" out.tif`（※） | `gdal_calc.py -A slope.tif --calc "A>=15" --outfile out.tif` |
| 再分類 | `gdal raster reclassify -m "[0,15)=0; [15,90]=1; NO_DATA=NO_DATA" in.tif out.tif` | （`gdal_calc.py` で式を書く） |
| ゾーン統計 | `gdal raster zonal-stats --zones a.fgb --stat mean dem.tif out.csv` | （従来コマンドには無い） |
| バッファ | `gdal vector buffer --distance 200 in.fgb out.fgb` | `ogr2ogr -dialect SQLite -sql "SELECT ST_Buffer(geom,200) ..."` |
| SQLの結果を保存 | `gdal vector sql --dialect SQLite --sql "SELECT ..." in.fgb out.csv` | `ogr2ogr -dialect SQLite -sql "..." out.csv in.fgb` |

※ `gdal raster calc` は、GDAL の作り方（ビルド）によっては使えないことがあります（「muparser」が無いというエラーになる）。値を区分するだけなら、`reclassify` で同じことができます。

### つなぐ（パイプライン）

`!` で GDAL の処理をつなぐと、中間ファイルを作らずに1本の流れで処理できます（[5. コマンドの連結](day2/05-batch.md)）。

```bash
gdal raster pipeline read in.tif ! reproject -d EPSG:6673 ! clip --like a.fgb ! write out.tif
gdal vector pipeline read in.fgb ! filter --where "..." ! reproject -d EPSG:6673 ! write out.fgb
```

### 共通オプション

| オプション | 意味 |
|-----------|------|
| `--overwrite` | 出力ファイルを上書きする（無いと、同じ名前のファイルがあればエラーで止まる） |
| `--of`, `-f` | 出力形式（`COG`, `FlatGeobuf`, `GPKG`, `CSV` など。普段は拡張子から自動で決まる） |
| `--quiet` | 進捗表示を出さない（ループの中で便利） |
| `--output-layer` | 出力レイヤ名（ベクタ） |
| `--format json` | `info` の結果を JSON で出す |
| `--help` | ヘルプ（オプション名に迷ったらまずこれ） |

## よく使う座標参照系（鳥取周辺）

| EPSG | 名称 | 用途 |
|------|------|------|
| 4326 | WGS 84（緯度経度） | GPS、Web で配布されるデータ、Copernicus DEM |
| 6668 | JGD2011（緯度経度）※ | 国土数値情報など国内データ、この講義の配布データ |
| 6673 | JGD2011 / 平面直角座標系 第V系 ※ | 鳥取・岡山・兵庫での距離・面積計算 |
| 6690 | JGD2011 / UTM 53N ※ | 県境をまたぐ広域 |
| 3857 | Web メルカトル | Web 地図タイル（面積計算には使わない） |

※ 最近の GDAL/PROJ では、名称が **JGD2024** と表示されます（コード番号は同じ）。
