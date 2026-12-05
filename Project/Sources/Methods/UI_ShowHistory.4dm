#DECLARE($kind : Text)
var $title : Text
var $rows : Collection
var $svc : Object
$svc:=cs.BillService.new()
If ($kind="request")
	$title:="出力履歴"
	$rows:=$svc.requestHistory()
Else
	$title:="取込履歴"
	$rows:=$svc.resultHistory()
End if
var $sub : Text
$sub:=String($rows.length)+" 件"
Open form window("History"; Plain form window)
SET WINDOW RECT(276; 180; 1236; 780)
DIALOG("History"; {kind: $kind; title: $title; sub: $sub; rows: $rows; preview: False; previewText: ""; previewSub: ""; selected: Null; selectedPos: 0}; *)
CLOSE WINDOW
