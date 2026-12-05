var $svc : Object
$svc:=cs.BillService.new()
var $b : Object
$b:=$svc.basicInfo()
For each ($key; ["kindCode"; "codeType"; "consignorCode"; "consignorName"; "bankCode"; "bankName"; "branchCode"; "branchName"; "accountType"; "accountNumber"])
	Form[$key]:=$b[$key]
End for each
