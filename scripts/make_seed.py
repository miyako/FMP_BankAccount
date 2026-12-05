#!/usr/bin/env python3
"""Convert an fmp2json dump of 口座振替.fmp12 into Resources/seed/seed.json.

Usage: python3 scripts/make_seed.py /tmp/fmp0110/out/fmp.json

The FileMaker sample stores its business data in seven tables.  Dates and
times are split into separate 4D fields; the raw fixed-length text is kept
verbatim so that the import/export history stays auditable.
"""
import json
import re
import sys
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PUA = re.compile(r"[\ue000-\uf8ff]")


def clean(value):
    if not isinstance(value, str):
        return value
    return PUA.sub("", value).lstrip("\ufeff")


def ts(value):
    value = (value or "").strip()
    if not value:
        return None, None
    for fmt in ("%Y/%m/%d %H:%M:%S", "%Y/%m/%d %H:%M", "%Y/%m/%d"):
        try:
            d = datetime.strptime(value, fmt)
            return d.strftime("%Y-%m-%d"), d.strftime("%H:%M:%S")
        except ValueError:
            pass
    raise ValueError(f"unparsed timestamp: {value!r}")


def to_int(value, default=0):
    try:
        return int(str(value).strip())
    except (TypeError, ValueError):
        return default


def mmdd(value):
    import re
    m = re.match(r"(\d{1,2})月(\d{1,2})日", str(value))
    if m:
        return f"{int(m.group(1)):02d}{int(m.group(2)):02d}"
    return str(value)


def main(dump_path):
    dump = json.loads(Path(dump_path).read_text(encoding="utf-8"))
    tables = {t["name"]: t["values"] for t in dump}
    out = {"basicInfo": [], "bills": [], "requestBatches": [], "convertedLines": [],
           "resultBatches": [], "resultCodes": []}

    for r in tables["基本情報"]:
        out["basicInfo"].append({
            "ID": to_int(r["__基本情報ID"]),
            "kindCode": clean(r["種別コード"]),
            "codeType": clean(r["コード区分"]),
            "consignorCode": clean(r["委託者コード"]),
            "consignorName": clean(r["委託者名"]),
            "bankCode": clean(r["取引金融機関番号"]),
            "bankName": clean(r["取引金融機関名"]),
            "branchCode": clean(r["取引支店番号"]),
            "branchName": clean(r["取引支店名"]),
            "accountType": clean(r["依頼人預金種目"]),
            "accountNumber": clean(r["依頼人口座番号"]),
        })

    # The FileMaker bills keep only the creation timestamp; the batch that
    # produced it is resolved through the customer number when needed.
    for i, r in enumerate(tables["請求"], start=1):
        d, t = ts(r.get("結果取込タイムスタンプ"))
        out["bills"].append({
            "ID": i,
            "customerNo": clean(r["顧客番号"]).strip(),
            "bankCode": clean(r["振替金融機関番号"]),
            "bankName": clean(r["振替金融機関名"]),
            "branchCode": clean(r["振替金融機関店舗番号"]),
            "branchName": "",
            "accountType": "1" if clean(r["預金種目"]) == "普通" else "2",
            "accountTypeLabel": clean(r["預金種目"]),
            "accountNumber": clean(r["口座番号"]),
            "accountName": clean(r["口座名義人名"]),
            "amount": to_int(r["請求金額"]),
            "newFlag": clean(r["新規コード"]),
            "exportBatchID": 0,
            "exportedDate": d,
            "exportedTime": t,
            "resultCode": "",
            "resultName": "",
            "resultDate": d,
            "resultTime": t,
            "convertedLine": clean(r["請求変換データ_111ケタ"]),
            "resultImported": False,
        })

    # Batch timestamps are the join key between 請求依頼 and 請求変換.
    batch_by_stamp = {}
    for i, r in enumerate(tables["請求依頼"], start=1):
        d, t = ts(r.get("_請求依頼タイムスタンプ"))
        batch = {
            "ID": to_int(r["__請求依頼ID"]),
            "batchNo": i,
            "createdDate": d,
            "createdTime": t,
            "debitDate": mmdd(clean(r["c_引落日"])),
            "totalCount": to_int(r["c_合計件数"]),
            "totalAmount": to_int(r["c_合計金額"]),
            "fileName": f"請求依頼_{d.replace('-', '')}_{t.replace(':', '')}.txt",
            "textData": clean(r["書き出し"]),
            "status": "出力済",
        }
        out["requestBatches"].append(batch)
        batch_by_stamp[(d, t)] = batch["ID"]

    by_batch = {}
    for line_no, r in enumerate(tables["請求変換"], start=1):
        d, t = ts(r.get("_請求依頼タイムスタンプ"))
        bid = batch_by_stamp.get((d, t), 0)
        by_batch[bid] = by_batch.get(bid, 0) + 1
        out["convertedLines"].append({
            "ID": line_no,
            "batchID": bid,
            "seq": by_batch[bid],
            "lineData": clean(r["データ全文"]),
            "dataType": clean(r["c_データ区分"]),
        })

    for r in tables["振込結果"]:
        d, t = ts(r.get("作成情報タイムスタンプ"))
        out["resultBatches"].append({
            "ID": to_int(r["__振込結果ID"]),
            "importedDate": d,
            "importedTime": t,
            "debitDate": clean(r["c_引落日"]),
            "totalCount": to_int(r["c_合計件数"]),
            "totalAmount": to_int(r["c_合計金額"]),
            "appliedCount": 0,
            "fileName": f"振替結果_{d.replace('-', '')}_{t.replace(':', '')}.txt",
            "textData": clean(r["振込結果"]),
            "status": "未処理",
        })

    for i, r in enumerate(tables["振替結果コード"], start=1):
        out["resultCodes"].append({
            "ID": i,
            "code": clean(r["振替結果コード"]),
            "name": clean(r["振替結果"]),
            "sortOrder": i,
        })

    seed = ROOT / "Resources/seed/seed.json"
    seed.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"wrote {seed} ({seed.stat().st_size:,} bytes)")

    samples = ROOT / "Resources/samples"
    samples.mkdir(parents=True, exist_ok=True)
    latest = out["resultBatches"][-1]
    (samples / "振替結果_Sample.txt").write_text(clean(latest["textData"]), encoding="utf-8")
    print("wrote result sample")

    try:
        from openpyxl import Workbook
        from openpyxl.styles import Font, PatternFill, Alignment
    except ImportError:
        print("openpyxl not available; skipping xlsx samples")
        return

    headers = ["顧客番号", "金融機関番号", "金融機関名", "店舗番号", "店舗名",
               "預金種目", "口座番号", "口座名義人名", "請求金額", "新規"]
    wb = Workbook()
    ws = wb.active
    ws.title = "請求データ"
    ws.append(headers)
    for cell in ws[1]:
        cell.font = Font(bold=True, color="FFFFFF")
        cell.fill = PatternFill("solid", fgColor="1F3864")
        cell.alignment = Alignment(horizontal="center")
    for b in out["bills"]:
        ws.append([b["customerNo"], b["bankCode"], b["bankName"], b["branchCode"],
                   b["branchName"], "普通", b["accountNumber"], b["accountName"],
                   b["amount"], b["newFlag"]])
    ws.column_dimensions["C"].width = 20
    ws.column_dimensions["H"].width = 36
    for row in ws.iter_rows(min_row=2):
        row[8].number_format = "#,##0"
    wb.save(samples / "請求データ_Sample.xlsx")

    wb = Workbook()
    ws = wb.active
    ws.title = "請求データ"
    ws.append(headers)
    for cell in ws[1]:
        cell.font = Font(bold=True, color="FFFFFF")
        cell.fill = PatternFill("solid", fgColor="1F3864")
    wb.save(samples / "請求データ_ひな形.xlsx")
    print("wrote xlsx samples")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "/tmp/fmp0110/out/fmp.json")
