#!/usr/bin/env python3
"""Generate Project/Sources/catalog.4DCatalog.

The catalog is the source of truth once 4D has opened the project; this
script only exists so the initial schema is reproducible and reviewable.
"""
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent.parent

TABLES = [
    dict(
        name="BasicInfo",
        comment="基本情報 (Zengin header defaults)",
        fields=[
            ("ID", "Longint", None, "主キー"),
            ("kindCode", "Alpha", 2, "種別コード (91)"),
            ("codeType", "Alpha", 1, "コード区分 (1)"),
            ("consignorCode", "Alpha", 10, "委託者コード"),
            ("consignorName", "Alpha", 40, "委託者名"),
            ("bankCode", "Alpha", 4, "取引金融機関番号"),
            ("bankName", "Alpha", 15, "取引金融機関名"),
            ("branchCode", "Alpha", 3, "取引支店番号"),
            ("branchName", "Alpha", 15, "取引支店名"),
            ("accountType", "Alpha", 1, "依頼人預金種目 (1=普通)"),
            ("accountNumber", "Alpha", 7, "依頼人口座番号"),
        ],
    ),
    dict(
        name="Bill",
        comment="請求 (one direct-debit instruction)",
        fields=[
            ("ID", "Longint", None, "主キー"),
            ("customerNo", "Alpha", 10, "顧客番号"),
            ("bankCode", "Alpha", 4, "振替金融機関番号"),
            ("bankName", "Alpha", 15, "振替金融機関名"),
            ("branchCode", "Alpha", 3, "振替金融機関店舗番号"),
            ("branchName", "Alpha", 15, "振替金融機関店舗名"),
            ("accountType", "Alpha", 1, "預金種目 (1=普通 2=当座)"),
            ("accountNumber", "Alpha", 7, "口座番号"),
            ("accountName", "Alpha", 30, "口座名義人名"),
            ("amount", "Longint", None, "請求金額"),
            ("newFlag", "Alpha", 1, "新規コード"),
            ("exportBatchID", "Longint", None, "請求依頼ID (relation)"),
            ("exportedDate", "Date", None, "請求データ作成日"),
            ("exportedTime", "Time", None, "請求データ作成時刻"),
            ("resultCode", "Alpha", 1, "振替結果コード"),
            ("resultName", "Alpha", 20, "振替結果"),
            ("resultDate", "Date", None, "結果データ取込日"),
            ("resultTime", "Time", None, "結果データ取込時刻"),
            ("convertedLine", "Alpha", 120, "請求変換データ (120 byte)"),
            ("resultImported", "Boolean", None, "結果取込済"),
        ],
    ),
    dict(
        name="RequestBatch",
        comment="請求依頼 (one Zengin export batch)",
        fields=[
            ("ID", "Longint", None, "主キー"),
            ("batchNo", "Longint", None, "連番"),
            ("createdDate", "Date", None, "作成日"),
            ("createdTime", "Time", None, "作成時刻"),
            ("debitDate", "Alpha", 4, "引落日 MMDD"),
            ("totalCount", "Longint", None, "合計件数"),
            ("totalAmount", "Longint", None, "合計金額"),
            ("fileName", "Alpha", 64, "ファイル名"),
            ("textData", "Text", None, "Zengin 固定長データ"),
            ("status", "Alpha", 20, "状態"),
        ],
    ),
    dict(
        name="ConvertedLine",
        comment="請求変換 (fixed-length lines of a batch)",
        fields=[
            ("ID", "Longint", None, "主キー"),
            ("batchID", "Longint", None, "請求依頼ID (relation)"),
            ("seq", "Longint", None, "行番号"),
            ("lineData", "Alpha", 120, "データ全文"),
            ("dataType", "Alpha", 1, "データ区分"),
        ],
    ),
    dict(
        name="ResultBatch",
        comment="振込結果 (imported Zengin result file)",
        fields=[
            ("ID", "Longint", None, "主キー"),
            ("importedDate", "Date", None, "取込日"),
            ("importedTime", "Time", None, "取込時刻"),
            ("debitDate", "Alpha", 4, "引落日 MMDD"),
            ("totalCount", "Longint", None, "合計件数"),
            ("totalAmount", "Longint", None, "合計金額"),
            ("appliedCount", "Longint", None, "適用件数"),
            ("fileName", "Alpha", 64, "ファイル名"),
            ("textData", "Text", None, "Zengin 固定長データ"),
            ("status", "Alpha", 20, "状態"),
        ],
    ),
    dict(
        name="ResultCode",
        comment="振替結果コード master",
        fields=[
            ("ID", "Longint", None, "主キー"),
            ("code", "Alpha", 1, "コード"),
            ("name", "Alpha", 20, "名称"),
            ("sortOrder", "Longint", None, "表示順"),
        ],
    ),
]

FIELD_TYPES = {
    "Longint": ("4", {}),
    "Alpha": ("10", None),
    "Text": ("14", {}),
    "Date": ("8", {}),
    "Time": ("9", {}),
    "Boolean": ("1", {}),
}

RELATIONS = [
    # (source table, source field, dest table, dest field, Nto1, 1toN, uuid)
    ("Bill", "exportBatchID", "RequestBatch", "ID", "requestBatch", "bills", "D001"),
    ("ConvertedLine", "batchID", "RequestBatch", "ID", "requestBatch", "convertedLines", "D002"),
]


def field_uuid(t, f):
    return f"F{t:03d}{f:04d}" + "0" * 24


def table_uuid(t):
    return f"A{t:03d}" + "0" * 28


def index_uuid(t, f):
    return f"C{t:03d}{f:04d}" + "0" * 24


def gen_catalog():
    out = []
    out.append('<?xml version="1.0" encoding="UTF-8"?>')
    out.append('<!DOCTYPE base SYSTEM "http://www.4d.com/dtd/2007/base.dtd" >')
    out.append('<base name="FMP_BankAccount" uuid="B0010000000000000000000000000000" collation_locale="ja-jp">')
    out.append('\t<schema name="DEFAULT_SCHEMA"/>')
    for t, table in enumerate(TABLES, start=1):
        out.append(f'\t<table name="{table["name"]}" uuid="{table_uuid(t)}" id="{t}">')
        for f, (fname, ftype, length, comment) in enumerate(table["fields"], start=1):
            code, extra = FIELD_TYPES[ftype]
            attrs = [f'name="{fname}"', f'uuid="{field_uuid(t, f)}"', f'type="{code}"']
            if length is not None:
                attrs.append(f'limiting_length="{length}"')
            if f == 1:
                attrs += ['unique="true"', 'autosequence="true"', 'not_null="true"']
            attrs.append(f'id="{f}"')
            out.append("\t\t<field " + " ".join(attrs) + ">")
            out.append("\t\t\t<field_extra>")
            out.append(f'\t\t\t\t<comment format="text">{escape(comment)}</comment>')
            out.append("\t\t\t</field_extra>")
            out.append("\t\t</field>")
        out.append(f'\t\t<primary_key field_name="ID" field_uuid="{field_uuid(t, 1)}"/>')
        out.append("\t\t<table_extra>")
        out.append(f'\t\t\t<comment format="text">{escape(table["comment"])}</comment>')
        out.append("\t\t</table_extra>")
        out.append("\t</table>")

    tindex = {table["name"]: i for i, table in enumerate(TABLES, start=1)}
    findex = {}
    for i, table in enumerate(TABLES, start=1):
        for j, (fname, *_rest) in enumerate(table["fields"], start=1):
            findex[(table["name"], fname)] = j

    for src_t, src_f, dst_t, dst_f, nto1, ntoN, rel in RELATIONS:
        st, dt = tindex[src_t], tindex[dst_t]
        out.append(
            f'\t<relation name_Nto1="{nto1}" name_1toN="{ntoN}" uuid="{rel}' + "0" * 29 + '" '
            'auto_load_Nto1="false" auto_load_1toN="false" integrity="none" state="1">'
        )
        out.append('\t\t<related_field kind="source">')
        out.append(f'\t\t\t<field_ref uuid="{field_uuid(st, findex[(src_t, src_f)])}" name="{src_f}">')
        out.append(f'\t\t\t\t<table_ref uuid="{table_uuid(st)}" name="{src_t}"/>')
        out.append("\t\t\t</field_ref>")
        out.append("\t\t</related_field>")
        out.append('\t\t<related_field kind="destination">')
        out.append(f'\t\t\t<field_ref uuid="{field_uuid(dt, findex[(dst_t, dst_f)])}" name="{dst_f}">')
        out.append(f'\t\t\t\t<table_ref uuid="{table_uuid(dt)}" name="{dst_t}"/>')
        out.append("\t\t\t</field_ref>")
        out.append("\t\t</related_field>")
        out.append("\t</relation>")

    for t, table in enumerate(TABLES, start=1):
        # primary key index
        out.append(f'\t<index kind="regular" unique_keys="true" uuid="{index_uuid(t, 1)}" type="7">')
        out.append(f'\t\t<field_ref uuid="{field_uuid(t, 1)}" name="ID">')
        out.append(f'\t\t\t<table_ref uuid="{table_uuid(t)}" name="{table["name"]}"/>')
        out.append("\t\t</field_ref>")
        out.append("\t</index>")

    for src_t, src_f, *_ in RELATIONS:
        t = tindex[src_t]
        f = findex[(src_t, src_f)]
        out.append(f'\t<index kind="regular" unique_keys="false" uuid="{index_uuid(t, f)}" type="3">')
        out.append(f'\t\t<field_ref uuid="{field_uuid(t, f)}" name="{src_f}">')
        out.append(f'\t\t\t<table_ref uuid="{table_uuid(t)}" name="{src_t}"/>')
        out.append("\t\t</field_ref>")
        out.append("\t</index>")

    # Customer search index
    t = tindex["Bill"]
    f = findex[("Bill", "customerNo")]
    out.append(f'\t<index kind="regular" unique_keys="false" uuid="{index_uuid(t, f)}" type="3">')
    out.append(f'\t\t<field_ref uuid="{field_uuid(t, f)}" name="customerNo">')
    out.append(f'\t\t\t<table_ref uuid="{table_uuid(t)}" name="Bill"/>')
    out.append("\t\t</field_ref>")
    out.append("\t</index>")

    out.append("\t<base_extra>")
    out.append('\t\t<journal_file journal_file_enabled="false"/>')
    out.append("\t</base_extra>")
    out.append("</base>")
    return "\n".join(out) + "\n"


if __name__ == "__main__":
    p = ROOT / "Project/Sources/catalog.4DCatalog"
    p.write_text(gen_catalog(), encoding="utf-8")
    print("wrote", p)
