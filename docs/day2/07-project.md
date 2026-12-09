# 7. 小規模プロジェクト演習

**形式：グループ演習（約100分）＋発表（約20分）**

## ルール

- **CLIのみ** で解析フローを構築する（結果の確認にQGISを使うのは可）
- `run_all.sh` を1本実行すれば、`data/raw/` から最終成果物まで再生成できること
- 他グループが **あなたたちのリポジトリをクローンして実行できる** こと
- 生成AIの利用は可。ただし、AIが書いたコマンドもスクリプトに保存し、自分たちで実行・確認すること

## 準備：グループのリポジトリを決める

各グループで、**代表者1人の fork** を、グループ共通のリポジトリとして使います。

1. 代表者は、自分の fork のページで「**Settings**」→「**Collaborators**」→「**Add people**」から、グループのメンバーを招待する
2. メンバーは、GitHub から届く招待（メール、または GitHub の通知）を承認する
3. メンバーは、**代表者の fork のページ** から Codespace を作る（[環境構築](../setup.md) の手順3と同じ。ただし自分の fork ではなく、代表者の fork から作る）
4. 各自の Codespace で、標高データを取得しておく：`bash scripts/00_get_dem.sh`

代表者の fork から作った Codespace なら、メンバー全員が `git push` で同じリポジトリに記録を送れます。

```bash
git add scripts/ README.md
git commit -m "テーマAの処理フローを追加"
git push
```

!!! warning "同時に同じファイルを直さない"
    複数人が同じファイルを書き換えて push すると、後から push した人の操作がエラーになります（「先に `git pull` してください」という意味のメッセージが出ます）。
    - 担当するファイルを分ける（例：Aさんは `scripts/10_slope.sh`、Bさんは `scripts/20_stats.sh`）
    - push する前に `git pull` して、他の人の変更を取り込む

## テーマ（1つ選ぶ）

=== "A. 地形と市町村（はじめての人におすすめ）"

    **問い：** 鳥取県の市町村のうち、急傾斜地（傾斜15度以上）の割合が高いのはどこか？

    3つの段階で進めます。

    1. **傾斜を計算する**：`gdal raster slope data/work/dem_6673.tif data/work/slope.tif`（単位は度）
    2. **0と1に分ける**：15度以上なら1、15度未満なら0のラスタを作る

        ```bash
        gdal raster reclassify -m "[0,15)=0; [15,90]=1; NO_DATA=NO_DATA" \
          data/work/slope.tif data/work/steep.tif
        ```

        （`[0,15)` は「0以上15未満」、`[15,90]` は「15以上90以下」。`NO_DATA=NO_DATA` は、データなしの画素をそのまま残す指定）

    3. **市町村ごとに平均する**：0と1の平均は、そのまま「1の割合」になる

        ```bash
        gdal raster zonal-stats --zones data/work/city_6673.fgb --include-field city_name \
          --stat mean data/work/steep.tif data/output/steep_ratio.csv
        ```

    - 成果物：市町村別の急傾斜地割合の CSV、0/1 のラスタ（COG）
    - 分母：市町村の範囲内にある、データのある画素

=== "B. 流域の土地利用と標高"

    **問い：** 流域の平均標高と、田の割合には、どんな関係があるか？

    - ヒント1：`gdal raster zonal-stats --zones data/work/basin_6673.fgb --include-field basin_id --stat mean` で、流域ごとの平均標高
    - ヒント2：`gdal vector sql` で、流域ごとの田の割合を計算する。**分母** は「その流域の全土地利用面積」、**分子** は「`lu_code = '0100'`（田）の面積」
    - ヒント3：2つの CSV を、共通の列 `basin_id`（**結合キー**）でつなぐ（`join` コマンド。事前に両方を `basin_id` で並べ替えておく）
    - 確かめること：結合前後で行数が変わっていないか（流域の数は `gdal vector info` で事前に確かめておく）
    - 成果物：流域ごとの平均標高と田の割合の CSV

=== "C. 河川沿いの土地利用"

    **問い：** 配布データが覆う鳥取県内で、河川から200m以内の土地利用の構成は、対象範囲全体と比べてどう違うか？

    - ヒント1：`gdal vector pipeline` で `read tottori_river.fgb ! reproject ! buffer --distance 200 ! write` として、河川から200mの範囲を作る
    - ヒント2：`gdal vector clip` で、土地利用をその範囲で切り抜く
    - ヒント3：`gdal vector sql` で、土地利用ごとの面積を集計する。比べる相手（対象範囲全体）も同じ方法で集計する
    - 注意：配布データには鳥取県外（隣県の一部）が含まれることがあります。**河川沿いと全体の両方** を、`WHERE city_code LIKE '31%'` で鳥取県内に絞ってください
    - 成果物：河川沿いと全体の土地利用構成（各区分の面積と割合）の CSV

=== "D. 自由テーマ"

    自分の研究に近いテーマを設定してよい（講師に相談）。

## 進め方

```mermaid
flowchart LR
  A[問いを決める<br>10分] --> B[処理フローを<br>紙に描く<br>15分] --> C[1ステップずつ<br>コマンドで試す<br>45分] --> D[run_all.sh に<br>まとめる<br>20分] --> E[消して<br>再実行<br>10分]
```

1. **処理フローを先に紙に描く**（入力 → 処理 → 出力の箱と矢印）
2. 1ステップずつ、ターミナルで試して `gdal raster info` / `gdal vector info` で確認する
3. 動いたコマンドをスクリプトに移す
4. `data/work/` と `data/output/` を消して、`run_all.sh` で再生成できるか確かめる
5. `git commit` して `git push` する

## 提出物チェックリスト

- [ ] `README.md`：問い・使用データ・実行方法・結果の要約
- [ ] `scripts/run_all.sh`：これ1本で最後まで動く
- [ ] `data/raw/README.md`：元データの出典・版・取得日
- [ ] 成果物（CSV、図）
- [ ] README に、結果の値の **分母は何か** を1文で書く（例：「市町村内の有効な画素のうち、傾斜15度以上の画素の割合」）
- [ ] Git の履歴が残っている

## 発表（1グループ3分）

- 問いと答え（1枚の図か表）
- 処理フロー図
- **一番つまずいた箇所と、どう解決したか**

## 相互検証

発表後、他グループのリポジトリを1つ選んで実行し、同じ結果が出るか確かめます。
