#DECLARE($batchID : Integer)
var $batch : Object
$batch:=ds.RequestBatch.get($batchID)
If ($batch=Null)
	return 
End if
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
var $sub : Text
$sub:="#"+String($batch.batchNo)+"　引落日 "+$svc.debitLabel($batch.debitDate)+"　"+String($batch.totalCount)+" 件　¥"+Form_Amount($batch.totalAmount)
Open form window("Converted"; Plain form window)
SET WINDOW RECT(296; 190; 1216; 750)
SET WINDOW TITLE("変換データ")
DIALOG("Converted"; {title: "変換データ"; sub: $sub; data: $text}; *)
CLOSE WINDOW
