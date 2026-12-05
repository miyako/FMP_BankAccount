# 移植ノート — chokepoints / fails / findings

FileMaker 19 サンプルを 4D 21.2 LTS（build 21.100695）へ移植した際に実際に
踏んだ問題と、今後同じ作業をする人向けの回避策。環境は macOS、検証は
`tool4d`（ヘッドレス）と 4D アプリ（画面）。

## 1. 4D 言語の制約

| 症状 | 原因 | 回避策 |
| --- | --- | --- |
| `[1] “(”が必要です` | `Else If` / `!=` / `<>` / `continue` は 4D にない | `Else` + `If`、`#`、ループ条件で代替 |
| `[1] “(”が必要です`（オブジェクトリテラル内） | `{errors: Last errors}` のようにコマンドを直接書いた | 先に変数へ代入する。`$e:=Last errors` → `{errors: $e}` |
| `[-10729] Unknown member method` | 文字列に `.trim()` / `.length` を付けた | `Trim($s)` / `Length($s)`。`.length` はコレクションのみ |
| `For each` がエンティティセレクションで動かない | 4D の `For each` はコレクション用 | `.toCollection()` するか `.all()` をコレクション化 |
| `REDRAW` で構文エラー | この文脈では単独コマンドとして無効 | 削除（`OBJECT SET VALUE` 後に自動再描画される） |
| 全角スペースのリテラル | `\u3000` は解釈されない | `Char(12288)` を使う |
| `String.trim()` 等のチェーン | 4D はメソッドチェーン非対応 | 1 段ずつ代入 |

## 2. フォーム JSON（.4DForm）

| 症状 | 原因 | 回避策 |
| --- | --- | --- |
| フォームがロードできない | `pages` が 1 枚、`top`/`left` 欠落、`method` のパス誤り | `pages` は 2 枚（背景＋ページ 1）。全オブジェクトに座標を与える |
| ボタンが表示されない | `style:"custom"` + `fill` の組み合わせ | `style:"none"` のボタン＋直前に同サイズの `rectangle`（背景色）を置く |
| ボタンの文字が見えない | `stroke`（文字色）が白、背景も白 | 背景矩形を先に置く。または文字色を濃くする |
| 入力欄の値が空 | オブジェクトに `name` がなく `OBJECT SET VALUE` が別対象を更新 | 生成時に全オブジェクトへ `"name"` を付与。`Form` バインドも併用 |
| リストボックスの行が見えない | 枠線・文字色が背景と同色 | リストボックスに `stroke:"#111827"` を明示 |
| 列から文字がはみ出す | `truncateMode:"none"` + 列幅不足 | 列幅を実測して広げる。必要なら `withEllipsis` |
| リストボックスが横にはみ出す | 列幅合計 + スクロールバー > リスト幅 | 合計をリスト幅 − 12px 以下にする |
| 行選択が反映されない | `selectionMode` 未指定、クリック位置が行境界 | `"selectionMode":"single"` を追加。行の中心をクリックして確認 |

## 3. DIALOG とウィンドウ

| 症状 | 原因 | 回避策 |
| --- | --- | --- |
| ダイアログが画面外（例: `40143, 600478`） | 4D 21.2 / macOS で `DIALOG` 単独だとウィンドウ位置が不正 | `Open form window` → `SET WINDOW RECT` → `DIALOG` → `CLOSE WINDOW` |
| ダイアログが 600×478 で切れる | `DIALOG` の既定ウィンドウサイズ | 上記の `Open form window` でフォームサイズを指定 |
| ウィンドウタイトルが「アプリケーション」 | 既定ウィンドウで開いている | `Open form window` を使い、必要なら `SET WINDOW TITLE` |
| 2 つ目の 4D で「データファイルがロックされています」 | 前の 4D が `Data/data.4DD` を保持 | `kill -9 $(pgrep -f "MacOS/4D")` してから起動 |
| スクリーンショットで別アプリが前面 | 4D が非アクティブ | `osascript -e 'tell application "4D" to activate'` |
| Retina で OCR の座標がずれる | `screencapture` は 2x ピクセル | 画像座標は論理座標 ×2。PIL でクロップしてから OCR |

## 4. ヘッドレス（tool4d）

| 症状 | 原因 | 回避策 |
| --- | --- | --- |
| `DIALOG` で停止／エラー | `tool4d` は画面なし | `DIALOG` を使うメソッドは実行しない。テストはサービス層＋`FORM LOAD` のみ |
| `--dataless` で `ds` が Null | データファイルなし | `--data <path> --create-data` で作成 |
| 終了コードが 1 | `QUIT 4D` 後の tool4d の仕様 | JSON レポートの `ok` を判定に使う |
| テーブルが空 | `--skip-onstartup` でシードが走らない | テスト先頭で `SeedData.load()` を呼ぶ |

## 5. 外部ファイル（xlsx / zip / xml）

| 症状 | 原因 | 回避策 |
| --- | --- | --- |
| 存在しない ZIP エントリで落ちる | `4D.ZipFile` は未存在でもオブジェクトを返す | `.exists` を確認してから `.getText()` |
| 共有文字列が空になる | `<t/>` に `DOM Get XML element` するとエラー | `DOM EXPORT TO VAR` で文字列化してから取り出す |
| ヘッダーが 1 列ずれる | 空セル／属性の数え方 | セル要素数と `r` 属性から列位置を決める |
| ZIP 削除で `[651]` | フォルダ削除は空でないと失敗 | `Delete with contents` を使う |
| xlsx が壊れる | ZIP にフォルダ自体を含めた | `ZIP Create archive($folder; $dest; ZIP Without enclosing folder)` |

## 6. 文字コード（全銀固定長）

| 症状 | 原因 | 回避策 |
| --- | --- | --- |
| 出力が 1,332 バイトにならない（例: 1,696） | `File.setText()` の既定は UTF-8。半角カナが 3 バイトになる | `File.setText($text; "Windows-31J"; 0)` を使う（BOM なし） |
| CP932 の末尾に NUL が付く／CRLF が LF になる | `TEXT TO BLOB` の終端 NUL、`File.setText` の既定改行モード | `File.setText(..., "Windows-31J"; 0)`。ブレークモード `0` は CRLF を保持する |
| `BLOB to text(...; Windows text format)` が `[59]` | この文脈では定数が数値として解決されない | 文字列 API に統一する。Blob が必要なら `$fmt:=3` |
| `Character code($text; $i)` が `[58]` | `Character code` は 1 引数のみ | `Character code(Substring($text; $i; 1))` |
| クラスの Blob 引数／戻り値で `[59]`・`[15]` | 4D 21.2 のクラス関数で Blob 型が不安定 | エンコード／デコードはプロジェクトメソッドに置く |
| CP932 の結果ファイルが文字化け | `File.getText()` の既定は UTF-8 | 先頭レコードの改行位置が 120 バイトなら Windows-31J と判定し、`getText("Windows-31J"; 0)` で読む |

4D は Shift_JIS ではなく **Windows-31J（CP932）** を推奨名として扱う。
`File.setText()` は BOM を付けず、ICU の charset 名を受け付ける。
生成側は `Zengin_Sanitize()` で ASCII と半角カナだけに正規化してから
`setText(..., "Windows-31J"; 0)`、取込側は `Zengin_IsWindows31J()` で
判定して `getText("Windows-31J"; 0)` を使う。

## 7. データモデル

| 症状 | 原因 | 回避策 |
| --- | --- | --- |
| Longint の 0 が Null になる | ORDA は 0 を未設定として返すことがある | 表示時に `Null` を `0` に正規化 |
| 日付が 4 文字で切れる | `debitDate` を Date 型にした | 元ファイル同様 `MMDD` の Alpha 4 で保持 |
| 金額が 32bit を超える | `amount` が Longint | 全銀は 10 桁。必要なら Real / 文字列へ変更（本サンプルは 70,000 円まで） |

## 8. 受け入れテスト

`Test_Acceptance` は以下を 1 回で検証する（20 項目）。

1. シード件数（8 / 14 / 106 / 6）
2. 結果コード 10 件
3. 基本情報の内容
4. Zengin 請求依頼の生成（1,332 文字・データ 8 行・合計 108,552 円）
5. 全レコード 120 バイト
6. 請求依頼のラウンドトリップ
7. xlsx サンプル取込（8 行）
8. 請求データ upsert（8 件更新）
9. `createRequest`
10. 出力前のバッチ状態（`作成済`）
11. 請求依頼テキスト出力（Windows-31J・1,332 バイト）
12. 出力後のバッチ状態（`出力済`・実ファイル名）
13. Windows-31J 出力の読み戻し
14. 不完全な振替結果の拒否
15. UTF-8 結果ファイルの読み戻し
16. 振替結果取込（8 件反映）
17. 集計（振替済 6 / 28,552、不能 2 / 80,000）
18. 結果レポート xlsx 出力
19. 結果レポート再読込（8 行）
20. 5 フォームの `FORM LOAD`

実行:

```bash
./scripts/run_tests.sh
# => 20 passed, 0 failed
```

## 9. 画面検証

- `screencapture -x` + `swift` の `CGEvent` クリックで、実際のボタン・行選択・
  検索・フィルタ・基本情報の保存まで確認した。
- OCR は macOS Vision を使う自作 CLI（`/tmp/ocrwork/ocr`）。Retina 画像は
  2 倍なので、ウィンドウ座標を 2 倍してクロップする。
- KPI カードの金額サブラベルは 12–13px と小さく、OCR では欠落しやすい。
  ピクセル値（`PIL` の最小輝度）で描画を確認した。

### ウィンドウとモーダル

- `Open form window(..., Plain form window)` を使い、`SET WINDOW RECT` で
  毎回サイズを決める。`Open form window` の `*` は「位置とサイズを記憶する」
  意味なので使わない（記憶された古い矩形が作業領域外に残ることがある）。
- `DIALOG(form; data; *)` の `*` は「同じプロセスで実行」の意味。これで
  メインのイベントサイクルと子ダイアログが同じプロセスに揃う。
- モーダルは 1 枚だけにする。履歴の「変換データ」は別フォームを重ねず、
  同じ履歴フォーム内で listbox とプレビューを切り替える。これにより
  「モーダルの背後に別のモーダルが開く」経路をなくした。
- フォームは幅固定・高さ可変。メイン `1360×720`（最小 680）、履歴
  `960×600`（最小 420）、変換データ `920×560`（最小 420）。基本情報は
  `880×430`、使い方は `760×580` の固定。listbox は `sizingY: "grow"`、
  フッターやボタンは `sizingY: "move"` で高さに追従する。
- 起動時のメインは `(76,70)`、内容 `1360×720`。タイトルバーを含めても
  1,512×982 の作業領域に収まる。

### ライト／ダークテーマ

- フォーム JSON に `fill` / `stroke` を直書きしない。配色は
  `Project/Sources/styleSheets.css` のクラス（`page` / `card` / `field` /
  `list` / `title` など）に集約し、各オブジェクトには `"class"` だけを持たせる。
- ダーク配色は `@media (prefers-color-scheme: dark)` で上書きする。
- 4D 21.2 の `style: "none"` ボタンは、背景の矩形が青でも**白いピル**を描いて
  覆い隠す。色付き帯の上のボタンは `style: "toolbar"`（背景透明）にする。
  このとき `stroke` を白にしておくと、青地に白ラベルが載る。
- 4D が CSS を評価するのは**フォームをロードした時点の 1 回だけ**。CSS の
  メディアクエリもその時に解決される。実行中に macOS の外観を切り替えても、
  すでに開いているフォームのクラス配色は変わらない。ネイティブのボタンや
  入力欄など「自動」配色の部品だけは OS の変更に追従する。
- 外観の切り替えを反映するには、そのフォームを開き直すかアプリを再起動する。
  メインフォームは起動時にしかロードしないため、実行中に切り替えた場合は
  再起動が必要。実機確認もライト／ダークそれぞれで 4D を起動し直して行う。
- `screencapture` のピクセル分布で、ページ背景に白（`#FFFFFF`）が残って
  いないことを確認する。

## 10. 今後の改善候補

- `Bill.amount` を 64bit（Real）にし、全銀 10 桁の上限まで扱う。
- 結果取込時に `ResultBatch.status` を「処理済」に更新する
  （現在は取込時に設定済みだが、再取込の扱いを決める）。
- 結果レポートの列幅・印刷設定を実運用に合わせて調整。
- Windows でのフォーム描画（フォント／半角カナ）を検証。
