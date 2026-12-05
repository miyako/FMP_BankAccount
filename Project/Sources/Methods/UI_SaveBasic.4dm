var $svc : Object
$svc:=cs.BillService.new()
var $r : Object
$r:=$svc.saveBasicInfo(Form)
If ($r.ok)
	ACCEPT
Else 
	ALERT("保存に失敗しました: "+$r.error)
End if
