// Open the 120-byte conversion preview for the selected request batch.
If (Form.kind#"request")
	Form.sub:="取込履歴では変換データを表示できません"
Else 
	If (Form.selected=Null)
		Form.sub:="変換データを見る行を選択してください"
	Else 
		UI_ShowConverted(Form.selected.ID)
	End if
End if
