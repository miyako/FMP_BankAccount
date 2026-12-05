var $svc : Object
$svc:=cs.BillService.new()
var $stats : Object
$stats:=$svc.stats()

Form.kpiCount:=String($stats.count)+" 件"
Form.kpiAmount:="¥"+Form_Amount($stats.amount)
Form.kpiDoneCount:=String($stats.doneCount)+" 件"
Form.kpiDoneAmount:="¥"+Form_Amount($stats.doneAmount)
Form.kpiFailedCount:=String($stats.failedCount)+" 件"
Form.kpiFailedAmount:="¥"+Form_Amount($stats.failedAmount)
Form.kpiBlankCount:=String($stats.blankCount)+" 件"
Form.kpiBlankAmount:="¥"+Form_Amount($stats.blankAmount)

var $result : Object
$result:=$svc.listBills(Form.filter; Form.search)
var $rows : Collection
$rows:=$result.bills
For each ($b; $rows)
	$b.amountLabel:=Form_Amount($b.amount)
End for each
Form.bills:=$rows
Form.listLabel:=String($result.count)+" 件 / ¥"+Form_Amount($result.amount)

If ($rows.length=0)
	Form.selected:=Null
	Form.selectedPos:=0
	UI_ClearDetail
Else 
	var $found : Object
	$found:=Null
	If (Form.selected#Null)
		For each ($b; $rows)
			If ($b.ID=Form.selected.ID)
				$found:=$b
			End if
		End for each
	End if
	If ($found=Null)
		$found:=$rows[0]
		Form.selectedPos:=1
	End if
	Form.selected:=$found
	UI_ShowDetail($found)
End if

OBJECT SET VALUE("card1Value"; Form.kpiCount)
OBJECT SET VALUE("card2Value"; Form.kpiDoneCount)
OBJECT SET VALUE("card3Value"; Form.kpiFailedCount)
OBJECT SET VALUE("card4Value"; Form.kpiBlankCount)
