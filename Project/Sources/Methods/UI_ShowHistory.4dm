#DECLARE($kind : Text)
var $svc : Object
$svc:=cs.BillService.new()
var $rows : Collection
var $title : Text
If ($kind="request")
	$rows:=$svc.requestHistory()
	$title:="請求依頼 出力履歴"
Else 
	$rows:=$svc.resultHistory()
	$title:="振替結果 取込履歴"
End if
var $i : Integer
$i:=0
For each ($r; $rows)
	$i:=$i+1
	If ($r.batchNo=Null)
		$r.batchNo:=String($r.ID)
	End if
	If ($r.createdAt=Null)
		$r.createdAt:=$r.importedAt
	End if
	If ($r.importedAt=Null)
		$r.importedAt:=$r.createdAt
	End if
	If ($r.totalAmount#Null)
		$r.totalAmountLabel:="¥"+Form_Amount($r.totalAmount)
	End if
End for each
Open form window("History"; Plain form window; *)
SET WINDOW RECT(260; 150; 1300; 810)
SET WINDOW TITLE($title)
DIALOG("History"; {kind: $kind; title: $title; sub: String($rows.length)+" 件"; rows: $rows})
CLOSE WINDOW
