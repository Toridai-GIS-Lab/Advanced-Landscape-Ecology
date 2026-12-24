# 2-1. 環境構築（Codespace）

この講義では、全員が **同じ環境** で作業できることを優先し、**GitHub Codespaces** を使います。

## 最初に：ターミナルとシェル

この講義の作業は、すべて **ターミナル** で行います。ターミナルは、マウスではなく **文字で命令を打って** コンピュータを操作する画面です。打った命令を読んで実行するプログラムを **シェル** と呼び、この講義では **bash**（バッシュ）というシェルを使います。

ターミナルの使い方は、次の [2-2. はじめてのターミナル](day1/02-terminal.md) で一から説明します。ここでは「文字で命令を打つ画面がある」とだけ覚えておけば十分です。

## GitHub Codespaces とは

**GitHub Codespaces**（コードスペース）は、**インターネットの向こう側（クラウド）にある Linux のコンピュータを、ブラウザから使える** サービスです。

```mermaid
flowchart LR
  A["あなたのPC<br>（ブラウザだけ）"] -- インターネット --> B["GitHub のクラウド上の<br>Linux コンピュータ<br>（GDAL などが入っている）"]
```

- 自分のPCには、**何もインストールしなくてよい**（ブラウザだけあればよい）
- Windows でも Mac でも、全員が **まったく同じ環境** になる
- 講義に必要なソフト（GDAL、jq、Git）は、最初から入っている
- 画面は **VS Code**（プログラムを書くための定番エディタ）と同じ見た目で、下半分がターミナル

### 費用について

GitHub の個人アカウント（無料プラン）には、毎月 **120コア時間（2コアのマシンで60時間）** と **15GB のストレージ** の無料枠があります。2日間の講義で使うのは十数時間なので、**無料枠に収まります**。使った分は、起動した人自身のアカウントの無料枠から差し引かれます。

!!! tip "使い終わったら"
    ブラウザのタブを閉じれば、しばらく（初期設定では30分）操作がないと自動で停止し、無料枠の消費も止まります。
    講義が終わって不要になったら、[https://github.com/codespaces](https://github.com/codespaces) の一覧から削除しておきましょう。

## 起動の手順

事前に [GitHub](https://github.com/) のアカウントを作り、ログインしておいてください。

この講義では、講義のリポジトリを **fork（フォーク）** して、**自分用のコピー** で作業します。

!!! info "リポジトリと fork"
    - **リポジトリ**：ファイル一式と、その変更履歴をまとめて保管する場所
    - **fork**：他の人のリポジトリを、**自分のアカウントにコピー** したもの。自由に書き換えたり、記録（コミット）を送ったり（push）できる。元のリポジトリとのつながりは残るので、講師が資料を直したら、その修正を取り込める

    講義のリポジトリそのものは、受講者は書き換えられません。自分の fork を作ることで、**自分の作業を GitHub に記録として残せる** ようになります。fork した内容は公開されます。

### 1. 講義のリポジトリを開く

[https://github.com/Toridai-GIS-Lab/Advanced-Landscape-Ecology](https://github.com/Toridai-GIS-Lab/Advanced-Landscape-Ecology) を開きます。

### 2. fork する（最初の1回だけ）

右上の **「Fork」** ボタンを押します。

![Fork ボタン](assets/screenshots/fork_button.png){ loading=lazy }

「Create a new fork」の画面になります。何も変えずに、緑の **「Create fork」** を押します。

![Create a new fork の画面](assets/screenshots/fork_create.png){ loading=lazy }

数秒で、**自分のアカウントの下に** 同じ名前のリポジトリができます。画面左上が `自分のユーザー名 / Advanced-Landscape-Ecology` になっていることを確かめてください。

### 3. 自分の fork から Codespace を作る

**自分の fork のページで**、緑の **「<> Code」** ボタンを押し、**「Codespaces」** タブを選び、**「Create codespace on main」** を押します。

![Code ボタンから Codespaces タブを開いたところ](assets/screenshots/codespaces_create.png){ loading=lazy }

（上の画像は講義のリポジトリで、すでに Codespace を1つ作ってある場合の表示です。初めての場合は、緑の「Create codespace on main」ボタンが表示されます。）

!!! warning "必ず「自分の fork」から作る"
    講義のリポジトリ（`Toridai-GIS-Lab/...`）のページから Codespace を作ると、作業はできますが、**自分の記録を GitHub に送れません**。
    Codespace を作る前に、画面左上が **自分のユーザー名** になっているか確かめましょう。

### 4. 起動を待つ

新しいタブで、ブラウザ版の VS Code が開きます。初回は環境の準備に **数分** かかります。

途中で「**このフォルダー内のファイルの作成者を信頼しますか?**」と聞かれたら、**「フォルダーを信頼して続行」** を押します。講義のリポジトリは講師が作ったものなので、信頼して問題ありません。信頼しないとターミナルが使えません。

![フォルダーの信頼を確認する画面](assets/screenshots/codespace_trust.png){ loading=lazy }

### 5. ターミナルで確認する

画面下部のターミナルに `course $` と表示されたら準備完了です。次のように打って `Enter` を押します。

```bash
gdal --version
```

`GDAL 3.13.3, released ...` と表示されれば成功です。

![Codespace の画面](assets/screenshots/codespace_terminal.png){ loading=lazy }

| 画面の場所 | 名前 | 役割 |
|------------|------|------|
| 左 | エクスプローラー | ファイルとフォルダの一覧。クリックすると上のエディタで開く |
| 右上 | エディタ | ファイルの中身を見たり、書き換えたりする |
| 右下 | **ターミナル** | コマンドを打つ場所。この講義の作業の大半はここで行う |

ターミナルが見当たらないときは、`Ctrl + @`（Mac は `Ctrl + @` または `Cmd + J`）で開けます。

### 6. 標高データを取得する（最初の1回だけ）

```bash
bash scripts/00_get_dem.sh
```

詳しくは [配布データ](data.md) を参照してください。

### 7. 授業開始前の動作確認

ここまでできたら、ターミナルで次の4つを順に実行して、表示を確かめます。

```bash
pwd
gdal --version
gdal vector info --summary data/raw/tottori_city.fgb
ls data/raw/dem
```

| コマンド | 期待される表示 |
|----------|----------------|
| `pwd` | `/workspaces/Advanced-Landscape-Ecology` |
| `gdal --version` | `GDAL 3.13.3, ...` |
| `gdal vector info --summary ...` | `1: city (Multi Polygon)` |
| `ls data/raw/dem` | `dem_N35E132.tif` `dem_N35E133.tif` `dem_N35E134.tif` の3つ |

4つとも期待どおりなら **準備完了** です。どれかが違うときは、授業の前に講師に連絡してください（環境の問題か、操作の問題かを、授業前に切り分けられます）。

### Codespace と自分の PC の間でファイルをやり取りする

QGIS など自分の PC のソフトで結果を見るときは、ファイルをダウンロードします。

```mermaid
flowchart LR
  C["Codespace<br>（クラウド）"] -- "エクスプローラーで右クリック<br>→「ダウンロード」" --> P["自分の PC<br>（QGIS で開く）"]
  P -- "エクスプローラーに<br>ドラッグ＆ドロップ" --> C
```

### 2回目以降

[https://github.com/codespaces](https://github.com/codespaces) を開くと、作成済みの Codespace が一覧で表示されます。名前を押せば、前回の続きから再開できます。**毎回新しく作る必要はありません。**

![作成済みの Codespace の一覧](assets/screenshots/codespaces_list.png){ loading=lazy }

### 講師が資料を更新したとき

講義の途中で、講師が資料やスクリプトを直すことがあります。その修正は、次の2段階で自分の Codespace に取り込みます。

1. **自分の fork のページ** を開き、ファイル一覧の上にある **「Sync fork」** →「**Update branch**」を押す（講義のリポジトリの修正が、自分の fork に取り込まれる）
2. Codespace のターミナルで、次を実行する（自分の fork の内容が、Codespace に取り込まれる）

```bash
git pull
```

!!! tip "「Sync fork」で衝突と言われたら"
    講義のリポジトリと同じファイルを自分でも書き換えていると、うまく取り込めないことがあります。困ったら講師に声をかけてください。
    自分の作業は、講義のファイルを直接書き換えず、**新しいファイル**（例：`exercise_cli.sh`）に書くようにすると、衝突はほとんど起きません。

!!! note "環境そのものも、コードとして残っている"
    この Codespace の中身（GDAL のバージョン、追加のソフトなど）は、リポジトリの `.devcontainer/` フォルダにある設定ファイルで決まっています。
    **環境の作り方まで、人に渡せる形で残っている** ことも、この講義のテーマ（[過程が残る道具を使う](process.md)）の一部です。

## 講義の後に：自分のPCで使う

講義の後も自分の研究で使いたい人は、自分のPCに GDAL を入れます。conda-forge という配布元を使うのが確実です。

=== "Windows"

    1. [Miniforge](https://github.com/conda-forge/miniforge) をインストール
    2. [Git for Windows](https://gitforwindows.org/) をインストール（Git Bash という bash が付いてくる）
    3. Miniforge Prompt で以下を実行

    ```bash
    conda create -n cligis -c conda-forge "gdal>=3.13" jq
    conda activate cligis
    gdal --version
    ```

    !!! warning
        QGIS に付いてくる OSGeo4W Shell でも GDAL は動きますが、中身は Windows の `cmd` です。2日目の `for` ループやシェルスクリプトがそのまま動かないため、この講義では勧めません。
        WSL（Windows Subsystem for Linux）が使える人は、WSL 上で macOS / Linux の手順に従ってください。

=== "macOS / Linux"

    ```bash
    # Miniforge をインストールしたあと
    conda create -n cligis -c conda-forge "gdal>=3.13" jq
    conda activate cligis
    gdal --version
    ```

!!! warning "GDAL のバージョンについて"
    この講義で使う `gdal` コマンドは GDAL 3.11 で導入され、その後のバージョンで機能が次々に追加されています。資料のコマンドは **GDAL 3.13.3 で動作確認** しています。
    QGIS に同梱されている GDAL は古い場合があるので、必ず `gdal --version` で確認してください。
