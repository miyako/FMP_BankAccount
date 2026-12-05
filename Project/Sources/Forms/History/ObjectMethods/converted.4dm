// Show the 120-byte conversion preview in this window. Opening another
// DIALOG here used to leave the second modal behind this one.
If (Form.kind#"request")
	Form.sub:="取込履歴では変換データを表示できません"
Else
	var $row : Object
	$row:=Form.selected
	If ($row=Null)
		If ((Form.selectedPos#Null) && (Form.selectedPos>=1) && (Form.selectedPos<=Form.rows.length))
			$row:=Form.rows[Form.selectedPos-1]
		End if
	End if
	If ($row=Null)
		Form.sub:="変換データを見る行を選択してください"
	Else
		var $batch : Object
		$batch:=ds.RequestBatch.get($row.ID)
		If ($batch=Null)
			Form.sub:="対象の請求依頼がありません"
		Else
			var $text : Text
			$text:=$batch.textData
			If ($text="")
				$text:="(変換データがありません)"
			Else
				$text:=Replace string($text; "\r\n"; "\n")
				$text:=Replace string($text; "\n"; "\r")
			End if
			var $svc : Object
			$svc:=cs.BillService.new()
			Form.previewText:=$text
			Form.previewSub:="#"+String($batch.batchNo)+"　引落日 "+$svc.debitLabel($batch.debitDate)+"　"+String($batch.totalCount)+" 件　¥"+Form_Amount($batch.totalAmount)
			Form.preview:=True
			History_ApplyMode
		End if
	End if
End if
