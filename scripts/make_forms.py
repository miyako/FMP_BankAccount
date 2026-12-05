import json, os

ROOT = "Project/Sources/Forms"

def text(name, s, x, y, w, h, size=13, color="#1F2937", bold=False, align="left", valign="middle"):
    o = {"type": "text", "text": s, "left": x, "top": y, "width": w, "height": h,
         "fontFamily": "Hiragino Sans", "fontSize": size, "stroke": color,
         "textAlign": align, "verticalAlign": valign}
    if bold:
        o["fontWeight"] = "bold"
    return o

def input_(name, ds, x, y, w, h, size=13, color="#1F2937", bold=False, align="left",
           border="none", fill=None, enterable=False, multiline="no", radius=0):
    o = {"type": "input", "dataSource": ds, "dataSourceTypeHint": "text",
         "left": x, "top": y, "width": w, "height": h,
         "fontFamily": "Hiragino Sans", "fontSize": size, "stroke": color,
         "textAlign": align, "verticalAlign": "middle", "borderStyle": border,
         "enterable": enterable, "focusable": False, "multiline": multiline,
         "hideFocusRing": True}
    if bold:
        o["fontWeight"] = "bold"
    if fill:
        o["fill"] = fill
    if radius:
        o["borderRadius"] = radius
    return o

def rect(name, x, y, w, h, fill, radius=0, stroke=None, border="none"):
    o = {"type": "rectangle", "left": x, "top": y, "width": w, "height": h,
         "fill": fill, "borderStyle": border}
    if radius:
        o["borderRadius"] = radius
    if stroke:
        o["stroke"] = stroke
    return o

def button(name, label, x, y, w, h, primary=False, method="ObjectMethods/action.4dm", size=13):
    if primary:
        o = {"type": "button", "style": "none", "text": label, "left": x, "top": y,
             "width": w, "height": h, "stroke": "#FFFFFF",
             "borderStyle": "none", "borderRadius": 7, "fontFamily": "Hiragino Sans",
             "fontSize": size, "fontWeight": "bold", "textAlign": "center"}
    else:
        o = {"type": "button", "style": "flat", "text": label, "left": x, "top": y,
             "width": w, "height": h, "fill": "#FFFFFF", "stroke": "#374151",
             "borderStyle": "solid", "borderRadius": 7, "fontFamily": "Hiragino Sans",
             "fontSize": size, "fontWeight": "normal", "textAlign": "center"}
    o["method"] = method
    o["events"] = ["onClick"]
    return o

def build_main():
    objs = {}
    objs["bg"] = rect("bg", 0, 0, 1480, 860, "#F2F4F8")
    objs["headerBar"] = rect("headerBar", 0, 0, 1480, 74, "#FFFFFF")
    objs["headerLine"] = rect("headerLine", 0, 73, 1480, 1, "#E5E7EB")
    objs["title"] = text("title", "口座振替", 28, 14, 200, 34, 24, "#111827", True)
    objs["subtitle"] = text("subtitle", "銀行口座振替業務", 136, 26, 220, 20, 12, "#6B7280")
    objs["btnBasic"] = button("btnBasic", "基本情報", 968, 21, 92, 32)
    objs["btnHelp"] = button("btnHelp", "使い方", 1068, 21, 82, 32)
    objs["btnReqHistory"] = button("btnReqHistory", "出力履歴", 1158, 21, 92, 32)
    objs["btnResHistory"] = button("btnResHistory", "取込履歴", 1258, 21, 92, 32)
    objs["btnRefresh"] = button("btnRefresh", "更新", 1358, 21, 92, 32)

    cards = [
        ("card1", "請求件数", "Form.kpiCount", "Form.kpiAmount", 24),
        ("card2", "振替済", "Form.kpiDoneCount", "Form.kpiDoneAmount", 388),
        ("card3", "振替不能", "Form.kpiFailedCount", "Form.kpiFailedAmount", 752),
        ("card4", "結果待ち", "Form.kpiBlankCount", "Form.kpiBlankAmount", 1116),
    ]
    for name, label, ds1, ds2, x in cards:
        objs[name + "Rect"] = rect(name + "Rect", x, 92, 340, 102, "#FFFFFF", 12)
        objs[name + "Label"] = text(name + "Label", label, x + 20, 104, 200, 20, 13, "#6B7280")
        objs[name + "Value"] = input_(name + "Value", ds1, x + 20, 126, 300, 34, 26, "#111827", True)
        objs[name + "Sub"] = input_(name + "Sub", ds2, x + 20, 160, 300, 22, 13, "#4B5563")

    objs["toolBar"] = rect("toolBar", 24, 214, 1432, 48, "#FFFFFF", 10)
    filters = [("btnAll", "すべて", 40, 84), ("btnPending", "未請求", 132, 84),
               ("btnBlank", "結果待ち", 224, 96), ("btnFailed", "振替不能", 328, 96),
               ("btnDone", "振替済", 432, 84)]
    for name, label, x, w in filters:
        objs[name] = button(name, label, x, 224, w, 28, size=12)
    objs["searchBox"] = input_("searchBox", "Form.search", 548, 224, 220, 28, 12, "#111827",
                               border="solid", fill="#FFFFFF", enterable=True, radius=5)
    objs["btnSearch"] = button("btnSearch", "検索", 776, 224, 64, 28, size=12)
    objs["listCount"] = input_("listCount", "Form.listLabel", 858, 224, 150, 28, 12, "#6B7280")
    objs["debitLabel"] = text("debitLabel", "引落日", 1016, 224, 52, 28, 12, "#6B7280")
    objs["debitInput"] = input_("debitInput", "Form.debitDate", 1068, 224, 64, 28, 12, "#111827",
                                border="solid", fill="#FFFFFF", enterable=True, align="center", radius=5)
    objs["btnCreateBg"] = rect("btnCreateBg", 1148, 224, 128, 28, "#2563EB", 7)
    objs["btnCreate"] = button("btnCreate", "請求依頼作成", 1148, 224, 128, 28, primary=True, size=12)
    objs["btnImportBills"] = button("btnImportBills", "請求取込", 1286, 224, 92, 28, size=12)
    objs["btnImportResult"] = button("btnImportResult", "結果取込", 1386, 224, 92, 28, size=12)

    cols = [
        ("顧客番号", "customerNo", 78), ("金融機関番号", "bankCode", 68),
        ("金融機関名", "bankName", 100), ("店舗番号", "branchCode", 50),
        ("店舗名", "branchName", 70), ("預金種目", "accountTypeLabel", 52),
        ("口座番号", "accountNumber", 70), ("口座名義人名", "accountName", 200),
        ("請求金額", "amountLabel", 78), ("新規", "newFlag", 34),
        ("請求データ作成日時", "exportedAt", 100), ("結果データ取込日時", "resultAt", 100),
        ("振込結果", "statusLabel", 62),
    ]
    columns = []
    x = 0
    for header, prop, w in cols:
        columns.append({
            "name": "col_" + prop,
            "dataSource": "This." + prop,
            "width": w,
            "minWidth": w,
            "truncateMode": "none",
            "enterable": False,
            "verticalAlign": "middle",
            "header": {"name": "hdr_" + prop, "text": header, "truncateMode": "none",
                       "fontSize": 11, "fontWeight": "bold", "stroke": "#374151"},
        })
        x += w
    objs["billList"] = {
        "type": "listbox", "left": 24, "top": 276, "width": 1080, "height": 540,
        "listboxType": "collection", "dataSource": "Form.bills",
        "currentItemSource": "Form.selected",
        "currentItemPositionSource": "Form.selectedPos", "currentItemPositionSource": "Form.selectedPos",
        "rowHeight": "30px", "verticalAlign": "middle", "resizingMode": "legacy", "selectionMode": "single", "enterable": True,
        "borderStyle": "none", "fill": "#FFFFFF", "stroke": "#111827", "fontSize": 12,
        "headerHeight": 32, "scrollbarHorizontal": "hidden",
        "method": "ObjectMethods/action.4dm", "events": ["onSelectionChange"],
        "columns": columns,
    }

    px = 1120
    objs["detailRect"] = rect("detailRect", px, 276, 336, 540, "#FFFFFF", 12)
    objs["detailTitle"] = text("detailTitle", "選択中の請求", px + 20, 292, 240, 24, 15, "#111827", True)
    objs["detailLine"] = rect("detailLine", px + 20, 326, 296, 1, "#E5E7EB")
    fields = [
        ("顧客番号", "Form.dCustomerNo"),
        ("金融機関", "Form.dBank"),
        ("店舗", "Form.dBranch"),
        ("預金種目", "Form.dAccountType"),
        ("口座番号", "Form.dAccountNumber"),
        ("口座名義人名", "Form.dAccountName"),
        ("請求金額", "Form.dAmount"),
        ("ステータス", "Form.dStatus"),
        ("請求データ作成日時", "Form.dExported"),
        ("結果データ取込日時", "Form.dResultAt"),
        ("振替結果", "Form.dResult"),
    ]
    y = 340
    for label, ds in fields:
        objs["lbl" + ds.split(".")[1]] = text("lbl" + ds.split(".")[1], label, px + 20, y, 110, 18, 11, "#6B7280")
        objs["val" + ds.split(".")[1]] = input_("val" + ds.split(".")[1], ds, px + 132, y - 2, 184, 22, 12, "#111827", align="right")
        y += 34

    objs["footerLine"] = rect("footerLine", 24, 828, 1432, 1, "#E5E7EB")
    objs["statusLine"] = input_("statusLine", "Form.status", 24, 836, 1000, 18, 11, "#6B7280")
    objs["footerNote"] = text("footerNote", "FMP_BankAccount / 4D 21.2", 1180, 836, 276, 18, 10, "#9CA3AF", align="right")

    form = {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "fixed",
        "windowMinWidth": 1480, "windowMinHeight": 860,
        "windowMaxWidth": 1480, "windowMaxHeight": 860,
        "rightMargin": 0, "bottomMargin": 0,
        "events": ["onLoad"],
        "windowTitle": "口座振替 - FMP_BankAccount",
        "destination": "detailScreen",
        "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": objs}],
    }
    return form

def build_basic():
    objs = {}
    objs["bg"] = rect("bg", 0, 0, 660, 620, "#F2F4F8")
    objs["card"] = rect("card", 24, 24, 612, 572, "#FFFFFF", 12)
    objs["title"] = text("title", "基本情報", 48, 40, 300, 30, 20, "#111827", True)
    objs["sub"] = text("sub", "Zengin 請求依頼ヘッダーに使用する委託者情報", 48, 74, 480, 20, 12, "#6B7280")
    fields = [
        ("種別コード", "kindCode"), ("コード区分", "codeType"),
        ("委託者コード", "consignorCode"), ("委託者名", "consignorName"),
        ("取引金融機関番号", "bankCode"), ("取引金融機関名", "bankName"),
        ("取引支店番号", "branchCode"), ("取引支店名", "branchName"),
        ("依頼人預金種目", "accountType"), ("依頼人口座番号", "accountNumber"),
    ]
    y = 112
    for label, key in fields:
        objs["lbl_" + key] = text("lbl_" + key, label, 48, y + 8, 150, 20, 12, "#374151")
        objs["fld_" + key] = input_("fld_" + key, "Form." + key, 206, y, 400, 30, 13, "#111827",
                                    border="solid", fill="#FFFFFF", enterable=True, radius=5)
        y += 46
    objs["btnSaveBg"] = rect("btnSaveBg", 406, 560, 100, 32, "#2563EB", 7)
    objs["btnSave"] = button("btnSave", "保存", 406, 560, 100, 32, primary=True, method="ObjectMethods/save.4dm")
    objs["btnCancel"] = button("btnCancel", "キャンセル", 516, 560, 100, 32, method="ObjectMethods/cancel.4dm")
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "fixed",
        "windowMinWidth": 660, "windowMinHeight": 620,
        "windowMaxWidth": 660, "windowMaxHeight": 620,
        "events": ["onLoad"], "windowTitle": "基本情報",
        "destination": "detailScreen", "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": objs}],
    }

def build_help():
    objs = {}
    objs["bg"] = rect("bg", 0, 0, 760, 640, "#F2F4F8")
    objs["card"] = rect("card", 24, 24, 712, 592, "#FFFFFF", 12)
    objs["title"] = text("title", "使い方", 48, 40, 300, 30, 20, "#111827", True)
    body = ("1. 基本情報を登録します。委託者コード・委託者名・取引金融機関を設定してください。\n\n"
            "2. 「請求取込」で請求データ (Excel) を読み込みます。\n\n"
            "3. 引落日 (MMDD) を確認し「請求依頼作成」を押すと、Zengin 固定長の請求依頼データを作成します。\n\n"
            "4. 金融機関から返却された振替結果 (固定長テキスト) を「結果取込」で取り込みます。\n\n"
            "5. 一覧の「振込結果」列で振替済 / 振替不能を確認できます。\n\n"
            "出力履歴の「変換データ」で、作成した 120 バイト固定長レコードを確認できます。\n\n"
            "一覧のフィルタと検索で対象を絞り込めます。行を選択すると右側に詳細が表示されます。")
    objs["body"] = text("body", body, 48, 92, 656, 420, 13, "#374151", valign="top")
    objs["btnCloseBg"] = rect("btnCloseBg", 628, 560, 100, 32, "#2563EB", 7)
    objs["btnClose"] = button("btnClose", "閉じる", 628, 560, 100, 32, primary=True, method="ObjectMethods/cancel.4dm")
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "fixed",
        "windowMinWidth": 760, "windowMinHeight": 640,
        "windowMaxWidth": 760, "windowMaxHeight": 640,
        "events": ["onLoad"], "windowTitle": "使い方",
        "destination": "detailScreen", "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": objs}],
    }

def build_history():
    objs = {}
    objs["bg"] = rect("bg", 0, 0, 1040, 660, "#F2F4F8")
    objs["card"] = rect("card", 24, 24, 992, 612, "#FFFFFF", 12)
    objs["title"] = input_("title", "Form.title", 48, 40, 400, 30, 20, "#111827", True)
    objs["sub"] = input_("sub", "Form.sub", 48, 74, 600, 20, 12, "#6B7280")
    cols = [
        ("No", "batchNo", 50), ("作成日時", "createdAt", 170), ("引落日", "debitDate", 92),
        ("件数", "totalCount", 60), ("金額", "totalAmountLabel", 120), ("状態", "status", 80),
        ("ファイル名", "fileName", 300),
    ]
    columns = []
    for header, prop, w in cols:
        columns.append({"name": "h_" + prop, "dataSource": "This." + prop, "width": w,
                        "minWidth": w, "truncateMode": "none", "enterable": False,
                        "verticalAlign": "middle",
                        "header": {"name": "hh_" + prop, "text": header, "truncateMode": "none",
                                   "fontSize": 11, "fontWeight": "bold"}})
    objs["historyList"] = {
        "type": "listbox", "left": 48, "top": 108, "width": 944, "height": 460,
        "listboxType": "collection", "dataSource": "Form.rows",
        "rowHeight": "30px", "verticalAlign": "middle", "resizingMode": "legacy", "selectionMode": "single", "enterable": True,
        "borderStyle": "none", "fill": "#FFFFFF", "stroke": "#111827", "fontSize": 12,
        "headerHeight": 32, "scrollbarHorizontal": "hidden",
        "currentItemSource": "Form.selected",
        "currentItemPositionSource": "Form.selectedPos",
        "columns": columns,
    }
    objs["btnConverted"] = button("btnConverted", "変換データ", 760, 584, 120, 32, method="ObjectMethods/converted.4dm")
    objs["btnCloseBg"] = rect("btnCloseBg", 892, 584, 100, 32, "#2563EB", 7)
    objs["btnClose"] = button("btnClose", "閉じる", 892, 584, 100, 32, primary=True, method="ObjectMethods/cancel.4dm")
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "fixed",
        "windowMinWidth": 1040, "windowMinHeight": 660,
        "windowMaxWidth": 1040, "windowMaxHeight": 660,
        "events": ["onLoad"], "windowTitle": "履歴",
        "destination": "detailScreen", "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": objs}],
    }

def build_converted():
    objs = {}
    objs["bg"] = rect("bg", 0, 0, 1100, 700, "#F2F4F8")
    objs["card"] = rect("card", 24, 24, 1052, 652, "#FFFFFF", 12)
    objs["title"] = input_("title", "Form.title", 48, 40, 400, 30, 20, "#111827", True)
    objs["sub"] = input_("sub", "Form.sub", 48, 74, 900, 20, 12, "#6B7280")
    objs["body"] = input_("body", "Form.data", 48, 108, 1004, 500, 11, "#111827",
                          align="left", border="solid", fill="#F9FAFB", multiline="yes")
    objs["body"]["fontFamily"] = "Menlo"
    objs["body"]["verticalAlign"] = "top"
    objs["body"]["wordwrap"] = "none"
    objs["body"]["scrollbarHorizontal"] = "automatic"
    objs["body"]["scrollbarVertical"] = "automatic"
    objs["btnCloseBg"] = rect("btnCloseBg", 952, 620, 100, 32, "#2563EB", 7)
    objs["btnClose"] = button("btnClose", "閉じる", 952, 620, 100, 32, primary=True, method="ObjectMethods/cancel.4dm")
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "fixed",
        "windowMinWidth": 1100, "windowMinHeight": 700,
        "windowMaxWidth": 1100, "windowMaxHeight": 700,
        "events": ["onLoad"], "windowTitle": "変換データ",
        "destination": "detailScreen", "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": objs}],
    }

# Appearance classes are defined in Project/Sources/styleSheets.css.
# A colour left in the form JSON wins over CSS, so move every themed colour
# out of the generated objects and select the matching light/dark class.
FILL_CLASS = {
    "#F2F4F8": "page",
    "#FFFFFF": "card",
    "#E5E7EB": "divider",
    "#2563EB": "primary-fill",
}
STROKE_CLASS = {
    "#111827": "title",
    "#1F2937": "title",
    "#374151": "label",
    "#4B5563": "subtle",
    "#6B7280": "muted",
    "#9CA3AF": "faint",
}

def themed(form):
    for page in form["pages"]:
        for obj in page.get("objects", {}).values():
            typ = obj.get("type")
            if typ == "listbox":
                obj["class"] = "list"
                obj.pop("fill", None)
                obj.pop("stroke", None)
                for col in obj.get("columns", []):
                    header = col.get("header")
                    if header:
                        header["class"] = "list-header"
                        header.pop("stroke", None)
                continue
            if typ == "button":
                if obj.get("stroke") == "#FFFFFF":
                    # style "none" paints an opaque white pill over the blue
                    # rectangle behind it; "toolbar" is the transparent
                    # borderless style intended for text on a coloured band.
                    obj["style"] = "toolbar"
                    obj.pop("fill", None)
                    obj["stroke"] = "#FFFFFF"
                else:
                    obj["class"] = "button-secondary"
                    obj.pop("fill", None)
                    obj.pop("stroke", None)
                continue
            if typ == "rectangle":
                cls = FILL_CLASS.get(obj.get("fill"))
            elif typ == "input" and obj.get("fill") in ("#FFFFFF", "#F9FAFB"):
                cls = "field" if obj["fill"] == "#FFFFFF" else "code"
            else:
                cls = STROKE_CLASS.get(obj.get("stroke"))
            if cls:
                obj["class"] = cls
                obj.pop("fill", None)
                obj.pop("stroke", None)

def write(name, form):
    d = os.path.join(ROOT, name)
    os.makedirs(os.path.join(d, "ObjectMethods"), exist_ok=True)
    for page in form["pages"]:
        for key, obj in page.get("objects", {}).items():
            obj.setdefault("name", key)
    themed(form)
    with open(os.path.join(d, "form.4DForm"), "w") as f:
        json.dump(form, f, ensure_ascii=False, indent="\t")
        f.write("\n")

if __name__ == "__main__":
    write("Main", build_main())
    write("BasicInfo", build_basic())
    write("Help", build_help())
    write("History", build_history())
    write("Converted", build_converted())
