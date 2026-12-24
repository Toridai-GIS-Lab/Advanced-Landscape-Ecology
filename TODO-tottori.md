# 鳥取県版への移行で残っている作業

岡山大学版（Advanced-Course-in-Earth-Sciences-IIa）から複製し、文章・スクリプトを鳥取県向けに書き換えた。
配布データ（`data/raw/tottori_*.fgb`）は作成済み。

## 1. 標高データの確認

`scripts/00_get_dem.sh` は、流域データの範囲（経度132.70〜134.52、緯度35.06〜35.61）に合わせて
N35E132・N35E133・N35E134 の3枚を取得するように変えた。作成環境からは Copernicus DEM（AWS）に接続できなかったため、
取得と、次の動作確認はまだしていない。

```bash
bash scripts/00_get_dem.sh
bash tools/check_commands.sh
```

`check_commands.sh` の最後に出る市町村数（19）・流域数（596）が、資料の値と一致するか照合する。

## 2. 日程

- `docs/index.md`：日程・時限・教室

## 3. スクリーンショット

- `docs/assets/screenshots/`：fork 画面などにリポジトリ名 `Advanced-Course-in-Earth-Sciences-IIa` が写っている可能性がある

## 例として使う市町村の対応

| 岡山県版 | 鳥取県版 |
|----------|----------|
| 総社市（soja） | 倉吉市（kurayoshi） |
| 倉敷市（kurashiki） | 米子市（yonago） |
| 岡山市（タイル外の例） | 鳥取市 |

この作業がすべて終わったら、このファイルは削除する。
