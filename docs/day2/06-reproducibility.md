# 6. 再現可能なワークフローとは？

**形式：講義（約30分）＋議論（約30分）**

## この時間の問い

> 「これをもう一度出してください」と言われたとき、何を渡せばよいか？

[過程が残る道具を使う](../process.md) で示した判定基準を、研究の場面に当てはめます。

## 6.1 研究における再現性

| 用語 | 意味 | GISでの例 |
|------|------|-----------|
| 再現（reproducible） | **同じデータ・同じ手順** で同じ結果が出る | 自分のスクリプトを他人が実行して同じ図が出る |
| 追試（replicable） | **別のデータ** で同じ手順を試して同じ傾向が出る | 鳥取の手順を島根に適用する |

GISの研究で再現が難しくなる典型例：

- 元データの版が分からない（「国土数値情報の行政区域」の **何年版**？）
- 座標系・リサンプリングなどの設定が記録されていない
- 途中で **手作業の修正** が入っている
- ソフトのバージョンで結果が変わる

## 6.2 記録可能な処理フロー

渡すべきものは、次の4つです。

```mermaid
flowchart LR
  A["元データ<br>（どこから・いつ・どの版）"] --> B["手順<br>（スクリプト）"]
  C["環境<br>（GDALのバージョン等）"] --> B
  B --> D["結果"]
  E["履歴<br>（いつ何を変えたか）"] -.-> B
```

### 推奨するフォルダ構成

```text
my-project/
├── README.md            # 何の研究か、どう実行するか
├── data/
│   ├── raw/             # 元データ（手で触らない）
│   ├── work/            # 中間（消してよい）
│   └── output/          # 結果（消してよい）
├── scripts/
│   ├── 01_prepare.sh
│   ├── 02_stats.sh
│   └── run_all.sh       # これ1本で最初から最後まで
├── environment.yml      # 環境の定義（使ったソフトの一覧）
└── .gitignore           # data/work, data/output を除外
```

!!! danger "🔴 判定基準"
    `data/work/` と `data/output/` を **消してから** `run_all.sh` を実行して、同じ結果が出るか。
    出なければ、どこかに「渡せない手順」が混じっています。

### 元データの記録

`data/raw/README.md` に、少なくとも次を書きます。

- 名称・提供者・URL
- 取得日・版（年度）
- ライセンス

### 環境の記録

同じスクリプトでも、**使ったソフトのバージョン** が違うと結果が変わることがあります。そこで、どの環境で実行したかも記録します。

**いちばん簡単な方法**：使った GDAL のバージョンを、結果と一緒に保存する（`scripts/02_stats.sh` の最後でやっていることです）。

```bash
gdal --version > data/output/env.txt
```

**自分の PC で conda を使っている場合**：入れたソフトの一覧を `environment.yml` というファイルに書き出せます。

```bash
conda env export --from-history > environment.yml
```

`environment.yml` の中身は、次のようなテキストです。

```yaml
name: cligis            # 環境の名前
channels:
  - conda-forge         # ソフトの入手先
dependencies:           # 入れたソフトの一覧
  - gdal>=3.13
  - jq
```

このファイルを渡された人は、次の1行で **同じ環境を作れます**。

```bash
conda env create -f environment.yml
```

!!! note "この講義の Codespace の場合"
    この講義の Codespace では、`environment.yml` の代わりに `.devcontainer/` フォルダの設定ファイル（`Dockerfile` と `devcontainer.json`）が同じ役割を果たしています。
    「`ghcr.io/osgeo/gdal:ubuntu-small-3.13.3` という GDAL 入りの環境に、jq と git を追加する」と書いてあり、Codespace を作るたびに、この通りの環境が自動で組み立てられます。

## 6.3 バージョン管理の考え方

**Git**（ギット）は「ファイルの変更履歴」を残す道具です。研究では、**手順（スクリプト）の履歴** を残すために使います。

### Git の記録はどこに残るのか

Git の記録には、**手元** と **GitHub** の2つの置き場所があります。

```mermaid
flowchart LR
  W["作業中のファイル<br>（編集する）"] -- "git add<br>git commit" --> L[("手元の履歴<br>（.git フォルダ）")]
  L -- "git push" --> G[("GitHub 上の履歴<br>（他の人も見られる）")]
  G -- "git pull" --> L
```

| 操作 | 何が起きるか | 記録の置き場所 |
|------|--------------|----------------|
| `git commit` | 今のファイルの状態を、メッセージ付きで記録する | **手元** の `.git` フォルダ（まだ自分しか見られない） |
| `git push` | 手元の記録を GitHub に送る | **GitHub**（共同研究者も見られる。PC が壊れても残る） |
| `git pull` | GitHub の新しい記録を手元に取り込む | 手元 |

`git commit` しただけでは、記録は自分の PC（この講義では自分の Codespace）の中にしかありません。**`git push` して初めて、他の人と共有できる** ようになります。

### 基本の流れ

この講義の Codespace は、最初から Git で管理されています（自分の fork のコピーなので）。`git init` は不要です。

```bash
git status                                     # 何が変わったか・新しいファイルがあるかを確認
git add exercise_cli.sh                        # 記録する対象に加える
git commit -m "米子市の切り出しスクリプトを追加"  # メッセージ付きで記録する
git push                                       # 自分の fork（GitHub）に送る

# スクリプトを修正したら
git diff                                       # 何を変えたか確認
git commit -am "リサンプリングを cubic に変更"   # 変更を記録する
git log --oneline                              # 履歴を一覧する
```

`git push` すると、記録は **自分の fork**（`https://github.com/自分のユーザー名/Advanced-Landscape-Ecology`）に送られます。ブラウザで自分の fork を開くと、送ったファイルとコミットの履歴が見られます。講義のリポジトリには影響しません。

!!! note "自分の研究で、新しく Git を始めるとき"
    講義の外で、自分の研究フォルダを新しく Git で管理するときは、そのフォルダで `git init` を1回実行してから始めます。GitHub に送るには、GitHub 上に空のリポジトリを作り、`git remote add origin リポジトリのURL` で送り先を登録してから `git push` します。

GitHub では、コミットの履歴を一覧で見られます。

![GitHub のコミット履歴](../assets/screenshots/github_commits.png){ loading=lazy }

| Git に入れるもの | Git に入れないもの |
|------------------|--------------------|
| スクリプト、README、環境の設定 | 大きな元データ（入手方法を README に書く） |
| 小さな設定ファイル | 中間ファイル・結果（再生成できるから） |

Git に入れないファイルは、`.gitignore` というファイルに書いておきます。この講義のリポジトリでは、`data/work/` と `data/output/` が書かれています。

## 議論（30分）

!!! question "グループで話し合おう"
    1. 自分の卒論・修論の図表のうち、**今すぐ再現できないもの** はどれか。何が欠けているか。
    2. 研究室で引き継いだデータに、出所が分からないものはないか。
    3. 「全部を再現可能にする」のは現実的か。どこまでやれば十分か。
