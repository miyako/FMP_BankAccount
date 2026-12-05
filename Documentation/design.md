# 設計

## 元アプリの構成（FileMaker）

| レイアウト | 役割 |
| --- | --- |
| 請求一覧 | 請求レコードの一覧・検索・絞り込み |
| 請求依頼 | 引落日を指定して請求依頼データを生成・出力 |
| 請求変換 | 生成した固定長レコードの確認 |
| 基本情報 | 委託者・金融機関の設定 |
| 振込結果 / 振替結果 | 結果ファイルの取込と結果一覧 |
| 請求履歴 / 取込履歴 | バッチ履歴 |
| 未請求検索 | 未処理の請求検索 |

FileMaker 側は「請求」「請求依頼」「請求変換」「振替結果」「基本情報」などの
テーブルと、グローバルフィールド／計算フィールド、スクリプトで構成されていた。
本ポートでは画面（レイアウト）を 4 つの 4D フォームに、スクリプトを
`BillService` のメソッドに集約した。

## 4D のデータモデル

```text
BasicInfo (1 行)
Bill (請求) ── exportBatchID ──> RequestBatch
  │                                  │
  └── customerNo ──(結果取込)──> ResultBatch
ConvertedLine ── batchID ──> RequestBatch
ResultCode (コード表)
```

| テーブル | 主なフィールド | 用途 |
| --- | --- | --- |
| `BasicInfo` | kindCode, codeType, consignorCode/Name, bankCode/Name, branchCode/Name, accountType, accountNumber | Zengin ヘッダー |
| `Bill` | customerNo, 金融機関・支店・口座, accountName, amount, newFlag, exportBatchID, exportedDate/Time, resultCode/Name/Date/Time, convertedLine, resultImported | 請求 1 件 |
| `RequestBatch` | batchNo, createdDate/Time, debitDate, totalCount, totalAmount, fileName, textData, status | 請求依頼の出力バッチ |
| `ConvertedLine` | batchID, seq, lineData, dataType | 生成した 120 バイト行の監査ログ |
| `ResultBatch` | importedDate/Time, debitDate, totalCount, totalAmount, appliedCount, fileName, textData, status | 振替結果の取込バッチ |
| `ResultCode` | code, name, sortOrder | 結果コード表（0 振替済、1 残高不足…） |

日付と時刻は FileMaker の 1 フィールドを 4D の `Date` / `Time` に分けている。
`Bill.exportedAt` / `resultAt` のような表示用文字列はサービス側で組み立てる。

## クラス

### `BillService`（shared singleton）

画面から呼ばれる唯一の業務 API。

- 一覧: `listBills($filter; $search)`, `stats()`, `getBill($id)`
- 基本情報: `basicInfo()`, `saveBasicInfo($form)`
- 取込: `importBills($file)`, `applyResult($text; $fileName)`
- 出力: `createRequest($debitDate)`, `exportText($batchID; $path)`,
  `exportResultReport($batchID; $path)`
- 履歴: `requestHistory()`, `resultHistory()`, `resultCodes()`
- 表示ヘルパ: `resultLabel`, `accountTypeLabel`, `debitLabel`, `dateTime`,
  `stamp`, `text`, `trim`, `number`, `padLeft`, `mmdd`

`createRequest()` は `ZenginFormat.buildRequest()` でテキストを作り、
`RequestBatch`（状態 `作成済`）と `ConvertedLine` を保存したうえで
`Bill.exportBatchID` を更新する。`exportText()` が実際にファイルを書いた時点で
`fileName` を実ファイル名にし、状態を `出力済` に更新する。
ファイルは `Zengin_Sanitize()` で ASCII／半角カナに正規化し、
`File.setText(..., "Windows-31J"; 0)` で書き出すため、120 バイト／レコードが
保たれる（既定の UTF-8 では半角カナが 3 バイトになり崩れる）。
`applyResult()` は顧客番号で `Bill` を引き、結果コード・日時・
`resultImported` を更新して `ResultBatch` に件数と `appliedCount` を残す。

### `ZenginFormat`（shared singleton）

固定長の生成・解析だけを担当。`buildRequest`, `buildHeader`, `buildDataLine`,
`buildTrailer`, `buildEndLine`, `parseRequest`, `parseResult` ほか。
レコード長の補正は `fixLength()` に集約し、120 文字を超えた場合は切り詰め、
不足はスペースで埋める。

### `XlsxReader` / `XlsxWriter`

外部プラグインなしで `.xlsx` を読み書きする。

- 読み: ZIP を `4D.ZipFile` で開き、`xl/worksheets/sheet1.xml` と
  `xl/sharedStrings.xml` を `DOM Parse XML variable` で解析。共有文字列の
  空要素 `<t/>` は `DOM EXPORT TO VAR` で取り出す。
- 書き: 最小限の OOXML（`[Content_Types].xml`, `_rels`, `workbook.xml`,
  `sheet1.xml`, `styles.xml`）を組み立て、`ZIP Create archive` で圧縮。

### `SeedData`

`Resources/seed/seed.json` を読み、空のデータファイルにデモデータを投入する。
初回起動時（`On Startup`）に `BasicInfo` が 0 件なら自動実行される。

## 画面

| フォーム | サイズ | 内容 |
| --- | --- | --- |
| `Main` | 1480×860 | ヘッダー、KPI 4 枚、フィルタ、13 列リストボックス、詳細ペイン |
| `BasicInfo` | 660×620 | 委託者・金融機関の入力、保存／キャンセル |
| `History` | 1040×660 | 出力／取込履歴の 7 列リストボックス |
| `Help` | 760×640 | 操作手順 |
| `Converted` | 1100×700 | 出力済み請求依頼の固定長レコードプレビュー |

`Main` のリストボックスは `Form.bills` をデータソースにし、
`currentItemSource` で `Form.selected` を受け取る。選択変更で
`UI_ShowDetail` が詳細ペインを更新する。KPI と件数ラベルは
`UI_Refresh` が `BillService.stats()` から組み立てる。`History` で行を選び
「変換データ」を押すと `UI_ShowConverted` が `Converted` を開き、
`RequestBatch.textData` を CR 改行に正規化して等幅フォントで表示する。

`DIALOG` を開く前には必ず `Open form window` + `SET WINDOW RECT` を行い、
ウィンドウが画面外に出ないようにしている（4D 21.2 / macOS の対策）。

## 処理フロー

```text
起動
 └ On Startup: データ空? → SeedData.load()
 └ Start: Main フォームを開く
    └ UI_Init → UI_Refresh（KPI・一覧・詳細）

請求取込: ファイル選択 → XlsxReader → BillService.importBills → UI_Refresh
請求依頼作成: 引落日 → BillService.createRequest → ZenginFormat.buildRequest
              → RequestBatch/ConvertedLine 保存 → Bill.exportBatchID 更新
請求依頼出力: 保存先選択 → BillService.exportText → RequestBatch.fileName/status 更新
結果取込: ファイル選択 → BillService.applyResult → Bill 更新 → UI_Refresh
結果レポート: 保存先選択 → XlsxWriter.save
```

## エラー処理

- UI: `UI_Init` で `ON ERR CALL("UI_Err")`。エラーは
  `/tmp/fmp_ba_ui_error.json` に `Last errors` と `Call chain` を保存する。
- テスト: `Test_Acceptance` の先頭で `ON ERR CALL("Test_ErrHandler")`。
  `/tmp/fmp_ba_error.json` に保存し、レポートは
  `/tmp/fmp_ba_acceptance.json` に出す。
- どちらもダイアログを出さないため、ヘッドレス実行が停止しない。
