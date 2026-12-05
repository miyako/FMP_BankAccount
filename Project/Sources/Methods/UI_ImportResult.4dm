var $path : Text
$path:=Select document("振替結果データを選択"; ""; "txt")
If (OK=1)
	var $file : 4D.File
	$file:=File($path)
	var $svc : Object
	$svc:=cs.BillService.new()
	var $r : Object
	$r:=$svc.applyResult($svc.readResultText($file); $file.name)
	If ($r.ok)
		Form.status:="振替結果を取り込みました: "+String($r.applied)+" 件適用 / 未照合 "+String($r.unknown)+" 件"
		UI_Refresh
	Else 
		Form.status:="取込に失敗しました: "+$r.error
		BEEP
	End if
End if
