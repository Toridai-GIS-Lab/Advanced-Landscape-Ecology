# 鳥取県版への移行で残っている作業

岡山大学版（Advanced-Course-in-Earth-Sciences-IIa）から複製し、文章・スクリプトを鳥取県向けに書き換えた。
配布データは、作成環境から Zenodo・国土数値情報に接続できなかったため、まだ入っていない。

## 1. 配布データを作る（講師）

1. Zenodo（https://doi.org/10.5281/zenodo.24711556）から `lrs31.7z` を取得し、`lrs31.sqlite` を展開する
2. 国土数値情報「行政区域」（N03-2024、鳥取県）を取得し、`data/raw/N03-20240101_31.geojson` に置く
3. 実行する

    ```bash
    bash tools/prepare_qjrb.sh /path/to/lrs31.sqlite data/raw/N03-20240101_31.geojson
    ```

4. `gdal vector info data/raw/tottori_basin.fgb` で範囲（Extent）を確かめ、`scripts/00_get_dem.sh` の DEM の範囲（経度133.0〜134.7、緯度35.0〜35.7 を仮定）が足りるか確認する。北緯35度より南に流域がはみ出す場合は N34 のタイルを追加し、`scripts/run_all.sh` のタイル一覧も直す
5. 流域界に同じ流域番号が複数ないか確認する（岡山県分では 33879 が2件あった）

## 2. 資料中の値を差し替える

`grep -rn 'TODO(' docs scripts` で一覧が出る。主なもの：

- `docs/data.md`：流域・河川・土地利用の地物数、属性の例（`basin_id`、`mesh_count`）、県外を含む地物の数
- `docs/day1/02-basics.md`：`gdal vector info` の出力例（Extent、1件目の地物）
- `data/raw/README.md`：地物数、県外の地物の扱い
- `docs/index.md`：日程・時限・教室

市町村数（19）は確定値として記入済み。

## 3. 図・スクリーンショット

- `docs/assets/fig/clip.png`、`merge.png`：岡山県（総社市・倉敷市）の図のまま。データ作成後に `tools/make_figs.py` で作り直す（倉吉市・米子市に変更済み）
- `docs/assets/screenshots/`：fork 画面などにリポジトリ名 `Advanced-Course-in-Earth-Sciences-IIa` が写っている可能性がある

## 4. 動作確認

```bash
bash scripts/00_get_dem.sh
bash tools/check_commands.sh
```

`check_commands.sh` の最後に出る市町村・流域の数を、資料の値と照合する。

## 5. GitHub の設定

- Settings → Pages → Source を `gh-pages` ブランチに設定する（初回の push 後）

## 例として使う市町村の対応

| 岡山県版 | 鳥取県版 |
|----------|----------|
| 総社市（soja） | 倉吉市（kurayoshi） |
| 倉敷市（kurashiki） | 米子市（yonago） |
| 岡山市（タイル外の例） | 鳥取市 |

この作業がすべて終わったら、このファイルは削除する。
