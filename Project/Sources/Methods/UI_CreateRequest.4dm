var $svc : Object
$svc:=cs.BillService.new()
var $r : Object
$r:=$svc.createRequest(Form.debitDate)
If ($r.ok)
	Form.status:="請求依頼を作成しました: "+String($r.count)+" 件 / ¥"+Form_Amount($r.amount)+"  (ID "+String($r.batchID)+")"
	UI_Refresh
	var $folder : Text
	$folder:=Select folder("請求依頼データの保存先を選択")
	If (OK=1)
		var $path : Text
		$path:=$folder+Folder separator+$svc.requestHistory()[0].fileName
		var $e : Object
		$e:=$svc.exportText($r.batchID; $path)
		If ($e.ok)
			Form.status:="請求依頼を出力しました: "+$path
		Else 
			Form.status:="出力に失敗しました: "+$e.error
		End if
	End if
Else 
	Form.status:="請求依頼を作成できません: "+$r.error
	BEEP
End if
