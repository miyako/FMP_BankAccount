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

def sizing(obj, x=None, y=None):
    if x:
        obj["sizingX"] = x
    if y:
        obj["sizingY"] = y
    return obj

def build_main():
    W, H = 1360, 720
    objs = {}
    objs["bg"] = sizing(rect("bg", 0, 0, W, H, "#F2F4F8"), "grow", "grow")
    objs["headerBar"] = sizing(rect("headerBar", 0, 0, W, 64, "#FFFFFF"), "grow")
    objs["headerLine"] = sizing(rect("headerLine", 0, 63, W, 1, "#E5E7EB"), "grow")
    objs["title"] = text("title", "口座振替", 28, 10, 200, 34, 24, "#111827", True)
    objs["subtitle"] = text("subtitle", "銀行口座振替業務", 136, 22, 220, 20, 12, "#6B7280")

    top = [("btnBasic", "基本情報", 84), ("btnHelp", "使い方", 72),
           ("btnReqHistory", "出力履歴", 84), ("btnResHistory", "取込履歴", 84),
           ("btnRefresh", "更新", 72)]
    x = W - 24 - sum(w for _, _, w in top) - 8 * (len(top) - 1)
    for name, label, w in top:
        objs[name] = button(name, label, x, 14, w, 32, size=12)
        x += w + 8

    cards = [
        ("card1", "請求件数", "Form.kpiCount", "Form.kpiAmount", 24),
        ("card2", "振替済", "Form.kpiDoneCount", "Form.kpiDoneAmount", 356),
        ("card3", "振替不能", "Form.kpiFailedCount", "Form.kpiFailedAmount", 688),
        ("card4", "結果待ち", "Form.kpiBlankCount", "Form.kpiBlankAmount", 1020),
    ]
    for name, label, ds1, ds2, x in cards:
        objs[name + "Rect"] = rect(name + "Rect", x, 80, 320, 88, "#FFFFFF", 12)
        objs[name + "Label"] = text(name + "Label", label, x + 18, 88, 200, 18, 12, "#6B7280")
        objs[name + "Value"] = input_(name + "Value", ds1, x + 18, 108, 284, 30, 23, "#111827", True)
        objs[name + "Sub"] = input_(name + "Sub", ds2, x + 18, 142, 284, 18, 12, "#4B5563")

    objs["toolBar"] = sizing(rect("toolBar", 24, 180, W - 48, 44, "#FFFFFF", 10), "grow")
    filters = [("btnAll", "すべて", 36, 76), ("btnPending", "未請求", 120, 76),
               ("btnBlank", "結果待ち", 204, 88), ("btnFailed", "振替不能", 300, 88),
               ("btnDone", "振替済", 396, 76)]
    for name, label, x, w in filters:
        objs[name] = button(name, label, x, 188, w, 28, size=12)
    objs["searchBox"] = input_("searchBox", "Form.search", 484, 188, 150, 28, 12, "#111827",
                               border="solid", fill="#FFFFFF", enterable=True, radius=5)
    objs["btnSearch"] = button("btnSearch", "検索", 642, 188, 56, 28, size=12)
    objs["listCount"] = input_("listCount", "Form.listLabel", 708, 188, 120, 28, 11, "#6B7280")
    objs["debitLabel"] = text("debitLabel", "引落日", 840, 188, 44, 28, 11, "#6B7280")
    objs["debitInput"] = input_("debitInput", "Form.debitDate", 888, 188, 56, 28, 12, "#111827",
                                border="solid", fill="#FFFFFF", enterable=True, align="center", radius=5)
    objs["btnCreateBg"] = rect("btnCreateBg", 1024, 188, 120, 28, "#2563EB", 7)
    objs["btnCreate"] = button("btnCreate", "請求依頼作成", 1024, 188, 120, 28, primary=True, size=12)
    objs["btnImportBills"] = button("btnImportBills", "請求取込", 1152, 188, 88, 28, size=12)
    objs["btnImportResult"] = button("btnImportResult", "結果取込", 1248, 188, 88, 28, size=12)

    cols = [
        ("顧客番号", "customerNo", 70), ("金融機関番号", "bankCode", 60),
        ("金融機関名", "bankName", 90), ("店舗番号", "branchCode", 44),
        ("店舗名", "branchName", 60), ("預金種目", "accountTypeLabel", 46),
        ("口座番号", "accountNumber", 64), ("口座名義人名", "accountName", 170),
        ("請求金額", "amountLabel", 70), ("新規", "newFlag", 30),
        ("請求データ作成日時", "exportedAt", 88), ("結果データ取込日時", "resultAt", 88),
        ("振込結果", "statusLabel", 56),
    ]
    columns = []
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
                       "fontSize": 10, "fontWeight": "bold", "stroke": "#374151"},
        })
    objs["billList"] = sizing({
        "type": "listbox", "left": 24, "top": 232, "width": 996, "height": H - 288,
        "listboxType": "collection", "dataSource": "Form.bills",
        "currentItemSource": "Form.selected",
        "currentItemPositionSource": "Form.selectedPos",
        "rowHeight": "28px", "verticalAlign": "middle", "resizingMode": "legacy", "selectionMode": "single", "enterable": True,
        "borderStyle": "none", "fill": "#FFFFFF", "stroke": "#111827", "fontSize": 11,
        "headerHeight": 28, "scrollbarHorizontal": "hidden",
        "method": "ObjectMethods/action.4dm", "events": ["onSelectionChange"],
        "columns": columns,
    }, None, "grow")

    px = 1036
    objs["detailRect"] = sizing(rect("detailRect", px, 232, 300, H - 288, "#FFFFFF", 12), None, "grow")
    objs["detailTitle"] = text("detailTitle", "選択中の請求", px + 16, 244, 240, 24, 14, "#111827", True)
    objs["detailLine"] = rect("detailLine", px + 16, 274, 268, 1, "#E5E7EB")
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
    y = 288
    for label, ds in fields:
        key = ds.split(".")[1]
        objs["lbl" + key] = text("lbl" + key, label, px + 16, y + 1, 102, 16, 10, "#6B7280")
        objs["val" + key] = input_("val" + key, ds, px + 120, y - 1, 164, 19, 11, "#111827", align="right")
        y += 30

    objs["footerLine"] = sizing(rect("footerLine", 24, H - 40, W - 48, 1, "#E5E7EB"), "grow", "move")
    objs["statusLine"] = sizing(input_("statusLine", "Form.status", 24, H - 32, 1000, 18, 11, "#6B7280"), "grow", "move")
    objs["footerNote"] = sizing(text("footerNote", "FMP_BankAccount / 4D 21.2", 1060, H - 32, 276, 18, 10, "#9CA3AF", align="right"), "move", "move")

    form = {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "variable",
        "windowMinWidth": W, "windowMinHeight": 680,
        "windowMaxWidth": W, "windowMaxHeight": 32767,
        "rightMargin": 0, "bottomMargin": 0,
        "events": ["onLoad"],
        "windowTitle": "口座振替 - FMP_BankAccount",
        "destination": "detailScreen",
        "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": objs}],
    }
    return form

def build_basic():
    W, H = 880, 430
    objs = {}
    objs["bg"] = rect("bg", 0, 0, W, H, "#F2F4F8")
    objs["card"] = rect("card", 24, 24, W - 48, H - 48, "#FFFFFF", 12)
    objs["title"] = text("title", "基本情報", 48, 32, 300, 28, 19, "#111827", True)
    objs["sub"] = text("sub", "Zengin 請求依頼ヘッダーに使用する委託者情報", 48, 62, 700, 18, 11, "#6B7280")
    left = [
        ("種別コード", "kindCode"), ("コード区分", "codeType"),
        ("委託者コード", "consignorCode"), ("委託者名", "consignorName"),
        ("取引金融機関番号", "bankCode"),
    ]
    right = [
        ("取引金融機関名", "bankName"), ("取引支店番号", "branchCode"),
        ("取引支店名", "branchName"), ("依頼人預金種目", "accountType"),
        ("依頼人口座番号", "accountNumber"),
    ]
    for col, fields in ((0, left), (1, right)):
        lx = 48 + col * 404
        fx = 172 + col * 404
        y = 96
        for label, key in fields:
            objs["lbl_" + key] = text("lbl_" + key, label, lx, y + 7, 120, 18, 11, "#374151")
            objs["fld_" + key] = input_("fld_" + key, "Form." + key, fx, y, 236, 30, 12, "#111827",
                                        border="solid", fill="#FFFFFF", enterable=True, radius=5)
            y += 40
    objs["btnSaveBg"] = rect("btnSaveBg", 622, 352, 100, 32, "#2563EB", 7)
    objs["btnSave"] = button("btnSave", "保存", 622, 352, 100, 32, primary=True, method="ObjectMethods/save.4dm")
    objs["btnCancel"] = button("btnCancel", "キャンセル", 732, 352, 100, 32, method="ObjectMethods/cancel.4dm")
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "fixed",
        "windowMinWidth": W, "windowMinHeight": H,
        "windowMaxWidth": W, "windowMaxHeight": H,
        "events": ["onLoad"], "windowTitle": "基本情報",
        "destination": "detailScreen", "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": objs}],
    }

def build_help():
    W, H = 760, 580
    objs = {}
    objs["bg"] = rect("bg", 0, 0, W, H, "#F2F4F8")
    objs["card"] = rect("card", 24, 24, W - 48, H - 48, "#FFFFFF", 12)
    objs["title"] = text("title", "使い方", 48, 38, 300, 30, 19, "#111827", True)
    body = ("1. 基本情報を登録します。委託者コード・委託者名・取引金融機関を設定してください。\n\n"
            "2. 「請求取込」で請求データ (Excel) を読み込みます。\n\n"
            "3. 引落日 (MMDD) を確認し「請求依頼作成」を押すと、Zengin 固定長の請求依頼データを作成します。\n\n"
            "4. 金融機関から返却された振替結果 (固定長テキスト) を「結果取込」で取り込みます。\n\n"
            "5. 一覧の「振込結果」列で振替済 / 振替不能を確認できます。\n\n"
            "出力履歴の「変換データ」で、作成した 120 バイト固定長レコードを確認できます。\n\n"
            "一覧のフィルタと検索で対象を絞り込めます。行を選択すると右側に詳細が表示されます。")
    objs["body"] = text("body", body, 48, 88, W - 96, 404, 12, "#374151", valign="top")
    objs["btnCloseBg"] = rect("btnCloseBg", W - 148, H - 68, 100, 32, "#2563EB", 7)
    objs["btnClose"] = button("btnClose", "閉じる", W - 148, H - 68, 100, 32, primary=True, method="ObjectMethods/cancel.4dm")
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "fixed",
        "windowMinWidth": W, "windowMinHeight": H,
        "windowMaxWidth": W, "windowMaxHeight": H,
        "events": ["onLoad"], "windowTitle": "使い方",
        "destination": "detailScreen", "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": objs}],
    }

def build_history():
    W, H = 960, 600
    objs = {}
    objs["bg"] = sizing(rect("bg", 0, 0, W, H, "#F2F4F8"), "grow", "grow")
    objs["card"] = sizing(rect("card", 24, 24, W - 48, H - 48, "#FFFFFF", 12), "grow", "grow")
    objs["title"] = input_("title", "Form.title", 48, 36, 400, 30, 19, "#111827", True)
    objs["sub"] = input_("sub", "Form.sub", 48, 68, 700, 20, 11, "#6B7280")
    cols = [
        ("No", "batchNo", 50), ("作成日時", "createdAt", 160), ("引落日", "debitDate", 80),
        ("件数", "totalCount", 50), ("金額", "totalAmountLabel", 110), ("状態", "status", 70),
        ("ファイル名", "fileName", 280),
    ]
    columns = []
    for header, prop, w in cols:
        columns.append({"name": "h_" + prop, "dataSource": "This." + prop, "width": w,
                        "minWidth": w, "truncateMode": "none", "enterable": False,
                        "verticalAlign": "middle",
                        "header": {"name": "hh_" + prop, "text": header, "truncateMode": "none",
                                   "fontSize": 10, "fontWeight": "bold"}})
    objs["historyList"] = sizing({
        "type": "listbox", "left": 48, "top": 100, "width": 864, "height": H - 188,
        "listboxType": "collection", "dataSource": "Form.rows",
        "rowHeight": "28px", "verticalAlign": "middle", "resizingMode": "legacy", "selectionMode": "single", "enterable": True,
        "borderStyle": "none", "fill": "#FFFFFF", "stroke": "#111827", "fontSize": 11,
        "headerHeight": 28, "scrollbarHorizontal": "hidden",
        "currentItemSource": "Form.selected",
        "currentItemPositionSource": "Form.selectedPos",
        "columns": columns,
    }, None, "grow")
    objs["previewBody"] = sizing(input_("previewBody", "Form.previewText", 48, 100, 864, H - 188, 10, "#111827",
                                        align="left", border="solid", fill="#F9FAFB", multiline="yes"), None, "grow")
    objs["previewBody"]["fontFamily"] = "Menlo"
    objs["previewBody"]["verticalAlign"] = "top"
    objs["previewBody"]["wordwrap"] = "none"
    objs["previewBody"]["scrollbarHorizontal"] = "automatic"
    objs["previewBody"]["scrollbarVertical"] = "automatic"
    objs["previewBody"]["visibility"] = "hidden"
    objs["btnConverted"] = sizing(button("btnConverted", "変換データ", 684, H - 68, 120, 32, method="ObjectMethods/converted.4dm", size=12), None, "move")
    objs["btnConverted"]["visibility"] = "hidden"
    objs["btnPreviewClose"] = sizing(button("btnPreviewClose", "一覧に戻る", 684, H - 68, 120, 32, method="ObjectMethods/previewClose.4dm", size=12), None, "move")
    objs["btnPreviewClose"]["visibility"] = "hidden"
    objs["btnCloseBg"] = sizing(rect("btnCloseBg", 812, H - 68, 100, 32, "#2563EB", 7), None, "move")
    objs["btnClose"] = sizing(button("btnClose", "閉じる", 812, H - 68, 100, 32, primary=True, method="ObjectMethods/cancel.4dm", size=12), None, "move")
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "variable",
        "windowMinWidth": W, "windowMinHeight": 420,
        "windowMaxWidth": W, "windowMaxHeight": 32767,
        "rightMargin": 0, "bottomMargin": 0,
        "events": ["onLoad"], "windowTitle": "履歴",
        "destination": "detailScreen", "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": objs}],
    }

def build_converted():
    W, H = 920, 560
    objs = {}
    objs["bg"] = sizing(rect("bg", 0, 0, W, H, "#F2F4F8"), "grow", "grow")
    objs["card"] = sizing(rect("card", 24, 24, W - 48, H - 48, "#FFFFFF", 12), "grow", "grow")
    objs["title"] = input_("title", "Form.title", 48, 36, 400, 30, 19, "#111827", True)
    objs["sub"] = input_("sub", "Form.sub", 48, 68, 800, 20, 11, "#6B7280")
    objs["body"] = sizing(input_("body", "Form.data", 48, 96, W - 96, H - 184, 10, "#111827",
                                align="left", border="solid", fill="#F9FAFB", multiline="yes"), None, "grow")
    objs["body"]["fontFamily"] = "Menlo"
    objs["body"]["verticalAlign"] = "top"
    objs["body"]["wordwrap"] = "none"
    objs["body"]["scrollbarHorizontal"] = "automatic"
    objs["body"]["scrollbarVertical"] = "automatic"
    objs["btnCloseBg"] = sizing(rect("btnCloseBg", W - 148, H - 68, 100, 32, "#2563EB", 7), None, "move")
    objs["btnClose"] = sizing(button("btnClose", "閉じる", W - 148, H - 68, 100, 32, primary=True, method="ObjectMethods/cancel.4dm"), None, "move")
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed", "windowSizingY": "variable",
        "windowMinWidth": W, "windowMinHeight": 420,
        "windowMaxWidth": W, "windowMaxHeight": 32767,
        "rightMargin": 0, "bottomMargin": 0,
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
