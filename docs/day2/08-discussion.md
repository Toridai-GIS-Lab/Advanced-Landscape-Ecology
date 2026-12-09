# 8. 研究接続ディスカッション

**形式：講義（約15分）＋議論（約30分）**

## 8.1 自身の研究でどう使えるか

!!! question "個人ワーク（10分）"
    自分の研究で、次に当てはまる作業を書き出してください。

    - 同じ処理を **何度も** 繰り返している作業
    - データが **増えたら** やり直しになる作業
    - **1年後の自分** が再現できなさそうな作業

## 8.2 Python / R との接続

CLIで覚えた GDAL は、そのまま Python や R から使えます。**同じエンジンを、別の入口から触っているだけ** です。

!!! note "Codespace で試せるか"
    - **Python**：この講義の Codespace には、GDAL の Python 版が入っています。ターミナルで `python3` と打てば、下の例をそのまま試せます
    - **R**：Codespace には入っていません。自分の PC の R（RStudio など）で試してください（`install.packages("terra")` で準備できます）

=== "Python"

    ```python
    from osgeo import gdal
    gdal.UseExceptions()

    # CLI の `gdal raster reproject -d EPSG:6673 -r bilinear --overwrite 入力 出力` と同じ
    # （オプション名のハイフンはアンダースコアに置き換える）
    gdal.Run("raster", "reproject",
             input="data/raw/dem/dem_N35E133.tif", output="data/work/dem_py.tif",
             output_crs="EPSG:6673", resampling="bilinear", overwrite=True)

    # 結果を辞書として受け取る
    info = gdal.Run("raster", "info", input="data/work/dem_py.tif", stats=True).Output()
    print(info["bands"][0]["mean"])
    ```

=== "R"

    ```r
    # 作業フォルダ（リポジトリの場所）に移動してから実行する
    library(terra)          # terra も内部で GDAL を使っている
    dem <- rast("data/raw/dem/dem_N35E133.tif")
    dem_6673 <- project(dem, "EPSG:6673", method = "bilinear")
    writeRaster(dem_6673, "data/work/dem_terra.tif", overwrite = TRUE)

    # gdal コマンドそのものを R から呼ぶこともできる（PC に GDAL 3.11 以上が入っている場合）
    system2("gdal", c("raster", "reproject", "--overwrite", "-d", "EPSG:6673",
                      "-r", "bilinear", "data/raw/dem/dem_N35E133.tif", "data/work/dem_cli.tif"))
    ```

使い分けの目安：

| 場面 | 向いている道具 |
|------|----------------|
| ファイル単位の変換・切り出し・結合 | CLI |
| 統計解析・モデリング・作図 | R / Python |
| 両方 | CLIで前処理 → R/Pythonで解析、を1本のスクリプトでつなぐ |

## 8.3 HPC・クラウドへの展開可能性

CLIで書いた手順は、**実行する場所を選びません**。

```mermaid
flowchart LR
  S["run_all.sh"] --> L[自分のPC]
  S --> H["計算機クラスタ（HPC）<br>ジョブスケジューラで並列実行"]
  S --> C["クラウド<br>COGを /vsicurl/ で直接読む"]
  S --> D["コンテナ（Docker）<br>環境ごと配布"]
```

- **HPC**：`for` ループをジョブ配列に置き換えるだけで、数千タイルを並列処理できる
- **クラウド**：COG なら、ダウンロードせずに必要な範囲だけ読める（`/vsicurl/`、`/vsis3/`）
- **コンテナ**：環境を丸ごと定義して渡せる（この講義の Codespaces もその一例）

```bash
# 例：クラウド上のDEMから、必要な範囲だけ切り出す（ダウンロード不要）
# （東端を 134.0 ではなく 133.9998 にしているのは、タイルの範囲が経度134度より
#   わずかに西で終わるため。詳しくは「配布データ」のページ）
gdal raster clip --bbox 133.7,35.35,133.9998,35.55 \
  /vsicurl/https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N35_00_E133_00_DEM/Copernicus_DSM_COG_10_N35_00_E133_00_DEM.tif \
  data/work/kurayoshi_area_dem.tif
```

## 議論（30分）

!!! question "グループで話し合おう"
    1. 8.1 で書き出した作業のうち、CLI化すると一番効果が大きいものは？
    2. 研究室の他のメンバーと手順を共有するには、何が必要か？
    3. CLI化 **しない方がよい** 作業はあるか？
