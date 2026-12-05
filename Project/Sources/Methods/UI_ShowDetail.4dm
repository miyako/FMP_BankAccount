#DECLARE($b : Object)
Form.dCustomerNo:=$b.customerNo
Form.dBank:=$b.bankName+" ("+$b.bankCode+")"
Form.dBranch:=$b.branchName+" ("+$b.branchCode+")"
Form.dAccountType:=$b.accountTypeLabel
Form.dAccountNumber:=$b.accountNumber
Form.dAccountName:=$b.accountName
Form.dAmount:="¥"+Form_Amount($b.amount)
Form.dStatus:=$b.statusLabel
Form.dExported:=$b.exportedAt
Form.dResultAt:=$b.resultAt
If ($b.resultImported)
	Form.dResult:=$b.resultName+" ("+$b.resultCode+")"
Else 
	Form.dResult:="-"
End if

OBJECT SET VALUE("valdCustomerNo"; Form.dCustomerNo)
OBJECT SET VALUE("valdBank"; Form.dBank)
OBJECT SET VALUE("valdBranch"; Form.dBranch)
OBJECT SET VALUE("valdAccountType"; Form.dAccountType)
OBJECT SET VALUE("valdAccountNumber"; Form.dAccountNumber)
OBJECT SET VALUE("valdAccountName"; Form.dAccountName)
OBJECT SET VALUE("valdAmount"; Form.dAmount)
OBJECT SET VALUE("valdStatus"; Form.dStatus)
OBJECT SET VALUE("valdExported"; Form.dExported)
OBJECT SET VALUE("valdResultAt"; Form.dResultAt)
OBJECT SET VALUE("valdResult"; Form.dResult)
