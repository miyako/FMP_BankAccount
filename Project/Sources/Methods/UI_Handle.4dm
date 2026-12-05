#DECLARE($name : Text)
Case of 
	: ($name="btnAll")
		Form.filter:="all"
		UI_Refresh
	: ($name="btnPending")
		Form.filter:="pending"
		UI_Refresh
	: ($name="btnBlank")
		Form.filter:="resultBlank"
		UI_Refresh
	: ($name="btnFailed")
		Form.filter:="failed"
		UI_Refresh
	: ($name="btnDone")
		Form.filter:="done"
		UI_Refresh
	: ($name="btnSearch")
		UI_Refresh
	: ($name="btnRefresh")
		UI_Refresh
		Form.status:="一覧を更新しました"
	: ($name="billList")
		If (Form.selected#Null)
			UI_ShowDetail(Form.selected)
		End if
	: ($name="btnCreate")
		UI_CreateRequest
	: ($name="btnImportBills")
		UI_ImportBills
	: ($name="btnImportResult")
		UI_ImportResult
	: ($name="btnBasic")
		UI_ShowBasic
	: ($name="btnHelp")
		UI_ShowHelp
	: ($name="btnReqHistory")
		UI_ShowHistory("request")
	: ($name="btnResHistory")
		UI_ShowHistory("result")
End case
