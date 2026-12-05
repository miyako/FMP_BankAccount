// Open the 120-byte conversion preview for the selected request batch.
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
		UI_ShowConverted($row.ID)
	End if
End if
