# FMP_BankAccount — 口座振替 for 4D 21.2

A 4D 21.2 LTS port of the Claris FileMaker sample **「口座振替」** (app0110), a small
bank direct-debit (口座振替) back office: import billing data from Excel, produce a
Zengin fixed-length 請求依頼 file, import the bank's 振替結果 file, and review /
export the result.

![メイン画面](Documentation/images/main.png)

## 機能

| 機能 | 説明 |
| --- | --- |
| 請求データ取込 | Excel（.xlsx）の請求データを読み込み、顧客番号で upsert |
| 請求依頼作成 | 引落日を指定して全銀協固定長（120 バイト／レコード）の請求依頼テキストを生成 |
| 請求依頼出力 | 直前のバッチを `.txt` として保存し、履歴に記録 |
| 振替結果取込 | 銀行から返却された固定長テキストを取り込み、請求レコードへ結果を反映 |
| 振替結果レポート | 結果を Excel に出力（御利用明細風の一覧） |
| 基本情報 | 委託者コード・委託者名・取引金融機関／支店・口座を編集 |
| 履歴 | 請求依頼の出力履歴、振替結果の取込履歴 |
| 変換データ | 出力履歴から 120 バイト固定長レコードをプレビュー |
| 一覧 | 全件／未請求／結果待ち／振替不能／振替済の絞り込みと検索、詳細ペイン |
| 使い方 | アプリ内ヘルプ |
| ライト／ダーク | 起動時の macOS 外観に追従（`styleSheets.css`） |

### 画面

| 基本情報 | 履歴 |
| --- | --- |
| ![基本情報](Documentation/images/basic-info.png) | ![履歴](Documentation/images/history.png) |

![変換データ](Documentation/images/converted.png)

## 必要環境

- 4D 21.2 LTS（検証: build 21.100695）
- macOS（検証: macOS 15）。Windows でも動く想定だが未検証。
- 4D Developer / 4D 単体アプリのいずれでも可。

## 起動

```bash
./scripts/run_ui.sh
```

または 4D で `Project/FMP_BankAccount.4DProject` を開きます。
データファイルが空の場合は初回起動時に `Resources/seed/seed.json` から
デモデータ（8 件の請求、14 バッチ、106 明細、6 結果バッチ）を自動投入します。

> `Data/` はコミットしていません。4D がデータファイルを作成できる場所に
> プロジェクトを置いてください。

## テスト

```bash
./scripts/run_tests.sh
```

`tool4d` をヘッドレスで起動し、`Data/` を作り直して 20 項目の受け入れテストを
実行します。結果は `/tmp/fmp_ba_acceptance.json` に出力されます。

```text
20 passed, 0 failed
```

テスト内容: シード件数、基本情報、Zengin 請求依頼の生成（長さ・件数・金額）、
120 バイト固定長、ラウンドトリップ、xlsx 取込、請求データ upsert、請求依頼
作成／出力、振替結果取込、集計、結果レポート出力と再読込、5 フォームのロード、Windows-31J 出力の読み戻し、UTF-8 結果ファイルの読み戻し。

> テストは `Data/` を削除する破壊的テストです。

## プロジェクト構成

```text
Project/
  FMP_BankAccount.4DProject
  Sources/
    catalog.4DCatalog          テーブル／フィールド定義
    Classes/
      BillService.4dm          業務ロジック（一覧・取込・作成・出力・結果反映）
      ZenginFormat.4dm         全銀固定長の生成／解析
      XlsxReader.4dm           xlsx リーダ（ZIP + XML、外部プラグイン不要）
      XlsxWriter.4dm           xlsx ライタ
      SeedData.4dm             デモデータ投入
    Forms/                     Main / BasicInfo / Help / History / Converted
    Methods/                   UI_*（画面制御）、Start、Test_Acceptance ほか
Resources/
  samples/                     取込サンプル（請求データ xlsx、振替結果 txt）
  seed/seed.json               デモデータ
Documentation/                 設計・全銀フォーマット・移植ノート
scripts/
  run_ui.sh / run_tests.sh
  make_forms.py                フォーム JSON 生成スクリプト
  build_schema.py / make_seed.py
tools/4dfmp12/                 FileMaker バイナリ調査用（fmp2json / fmp2sqlite）
```

## 全銀固定長について

1 レコード 120 バイト、ヘッダー（`1`）＋データ（`2`）×件数＋トレーラー（`8`）
＋エンド（`9`）。請求依頼ファイルは最後に空行を 1 行追加します。
文字コードは **Windows-31J（CP932）**、1 レコード 120 バイトです。`File.setText`
の ICU 名として `Windows-31J` を指定し、BOM なし・CRLF で出力します。取込は
UTF-8 / Windows-31J を自動判定します。
項目のオフセットと、元サンプル固有の 20 バイト顧客番号については
[Documentation/zengin-format.md](Documentation/zengin-format.md) を参照してください。

## 元アプリとの差異

- FileMaker の計算フィールド／スクリプトを 4D のクラス＋メソッドに置き換え。
- Excel 入出力は 4D 標準の ZIP / XML で実装（プラグインなし）。
- 日付＋時刻は 4D の Date / Time フィールドに分離。
- 顧客番号は元ファイルと同じ **20 バイト**。汎用全銀フォーマットの 10 バイトでは
  ありません。詳細は上記フォーマット資料を参照。

## クレジット

- Original FileMaker sample: **口座振替** (app0110), Claris Japan /
  株式会社Pepo. 元アプリの仕様と画面構成を参考にしています。
- 本リポジトリの 4D 実装: MIT License（[LICENSE](LICENSE)）。
- サンプルデータはデモ用の合成データです。実在の人物・口座とは関係ありません。
