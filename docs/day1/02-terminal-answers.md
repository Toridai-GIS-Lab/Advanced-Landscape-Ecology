# 2-2. 練習問題の答え

[2-2. はじめてのターミナル](02-terminal.md) の練習問題の答えです。答えは1つではありません。同じ結果が出れば正解です。

## 問題 1

```bash
wc -l practice/weather/tottori_2025-02.csv
```

```text
6 practice/weather/tottori_2025-02.csv
```

6行と表示されます。1行目は見出しなので、**5日分** です。

## 問題 2

```bash
grep 鳥取県 practice/stations.csv | wc -l
```

```text
4
```

`grep` で鳥取県の行だけを取り出し、その行数を `wc -l` で数えています。

## 問題 3

```bash
mkdir mywork/backup
cp practice/weather/*-01.csv practice/weather/*-02.csv mywork/backup/
ls mywork/backup
```

```text
tottori_2025-01.csv  tottori_2025-02.csv
```

`cp` は、コピー元を複数並べて、最後にコピー先のフォルダを書くこともできます。

## 問題 4

```bash
cat practice/weather/*.csv | grep -v date > mywork/all_rows.csv
wc -l mywork/all_rows.csv
```

```text
15 mywork/all_rows.csv
```

15行（5日 × 3か月）になれば正解です。

- `cat practice/weather/*.csv`：3つのファイルを続けて出力する
- `grep -v date`：`date` を含む行（＝見出し行）を **除く**
- `> mywork/all_rows.csv`：結果をファイルに書き出す

## 問題 5

```bash
history > mywork/my_history.txt
cat mywork/my_history.txt
```

これが、あなたが今日行った作業の **記録** です。マウス操作では、この記録は残りません。
