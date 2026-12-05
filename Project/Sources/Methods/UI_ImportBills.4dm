var $path : Text
$path:=Select document("請求データ (Excel) を選択"; ""; "xlsx")
If (OK=1)
	var $svc : Object
	$svc:=cs.BillService.new()
	var $r : Object
	$r:=$svc.importBills(File($path))
	If ($r.ok)
		Form.status:="請求データを取り込みました: 新規 "+String($r.imported)+" 件 / 更新 "+String($r.updated)+" 件 / 除外 "+String($r.skipped)+" 件"
		UI_Refresh
	Else 
		Form.status:="取込に失敗しました: "+$r.error
		BEEP
	End if
End if
