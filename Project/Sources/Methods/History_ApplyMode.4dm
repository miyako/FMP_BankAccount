// Toggle the list and the in-place fixed-length preview without opening a
// second modal window behind the history dialog.
If (Form.preview=Null)
	Form.preview:=False
End if
OBJECT SET VISIBLE(*; "historyList"; Not(Form.preview))
OBJECT SET VISIBLE(*; "btnConverted"; Not(Form.preview))
OBJECT SET VISIBLE(*; "previewBody"; Form.preview)
OBJECT SET VISIBLE(*; "btnPreviewClose"; Form.preview)
If (Form.preview)
	Form.sub:="変換データ  "+Form.previewSub
Else
	Form.sub:=String(Form.rows.length)+" 件"
End if
