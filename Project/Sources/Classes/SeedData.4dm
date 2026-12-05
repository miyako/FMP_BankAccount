//%attributes = {"invisible":false,"shared":false,"published":false}
// Seed the demo database from Resources/seed/seed.json.
//
// The JSON is a faithful export of the FileMaker sample's business tables.
// It is only imported when the data file is empty, so a tester can re-run
// the test suite without duplicating records.

shared singleton Class constructor()

Function isSeeded() : Boolean
	return (ds.BasicInfo.all().length>0)

Function seedFile() : 4D.File
	var $f : 4D.File
	$f:=File("/RESOURCES/seed/seed.json")
	return $f

Function load() : Object
	var $result : Object
	$result:={imported: False; bills: 0; batches: 0; lines: 0; results: 0}

	If (This.isSeeded())
		$result.bills:=ds.Bill.all().length
		$result.batches:=ds.RequestBatch.all().length
		$result.lines:=ds.ConvertedLine.all().length
		$result.results:=ds.ResultBatch.all().length
		return $result
	End if

	var $file : 4D.File
	$file:=This.seedFile()
	If (Not($file.exists))
		$result.error:="seed.json not found: "+$file.path
		return $result
	End if

	var $seed : Object
	$seed:=JSON Parse($file.getText(); Is object)

	This._loadBasicInfo($seed.basicInfo)
	This._loadResultCodes($seed.resultCodes)
	This._loadRequestBatches($seed.requestBatches)
	This._loadConvertedLines($seed.convertedLines)
	This._loadBills($seed.bills)
	This._loadResultBatches($seed.resultBatches)

	$result.imported:=True
	$result.bills:=ds.Bill.all().length
	$result.batches:=ds.RequestBatch.all().length
	$result.lines:=ds.ConvertedLine.all().length
	$result.results:=ds.ResultBatch.all().length
	return $result

Function _loadBasicInfo($rows : Collection)
	For each ($row; $rows)
		var $e : cs.BasicInfoEntity
		$e:=ds.BasicInfo.new()
		$e.ID:=Num($row.ID)
		$e.kindCode:=This._text($row.kindCode)
		$e.codeType:=This._text($row.codeType)
		$e.consignorCode:=This._text($row.consignorCode)
		$e.consignorName:=This._text($row.consignorName)
		$e.bankCode:=This._text($row.bankCode)
		$e.bankName:=This._text($row.bankName)
		$e.branchCode:=This._text($row.branchCode)
		$e.branchName:=This._text($row.branchName)
		$e.accountType:=This._text($row.accountType)
		$e.accountNumber:=This._text($row.accountNumber)
		$e.save()
	End for each

Function _loadResultCodes($rows : Collection)
	For each ($row; $rows)
		var $e : cs.ResultCodeEntity
		$e:=ds.ResultCode.new()
		$e.ID:=Num($row.ID)
		$e.code:=This._text($row.code)
		$e.name:=This._text($row.name)
		$e.sortOrder:=Num($row.sortOrder)
		$e.save()
	End for each

Function _loadRequestBatches($rows : Collection)
	For each ($row; $rows)
		var $e : cs.RequestBatchEntity
		$e:=ds.RequestBatch.new()
		$e.ID:=Num($row.ID)
		$e.batchNo:=Num($row.batchNo)
		$e.createdDate:=This._date($row.createdDate)
		$e.createdTime:=This._time($row.createdTime)
		$e.debitDate:=This._text($row.debitDate)
		$e.totalCount:=Num($row.totalCount)
		$e.totalAmount:=Num($row.totalAmount)
		$e.fileName:=This._text($row.fileName)
		$e.textData:=This._text($row.textData)
		$e.status:=This._text($row.status)
		$e.save()
	End for each

Function _loadConvertedLines($rows : Collection)
	For each ($row; $rows)
		var $e : cs.ConvertedLineEntity
		$e:=ds.ConvertedLine.new()
		$e.ID:=Num($row.ID)
		$e.batchID:=Num($row.batchID)
		$e.seq:=Num($row.seq)
		$e.lineData:=This._text($row.lineData)
		$e.dataType:=This._text($row.dataType)
		$e.save()
	End for each

Function _loadBills($rows : Collection)
	For each ($row; $rows)
		var $e : cs.BillEntity
		$e:=ds.Bill.new()
		$e.ID:=Num($row.ID)
		$e.customerNo:=This._text($row.customerNo)
		$e.bankCode:=This._text($row.bankCode)
		$e.bankName:=This._text($row.bankName)
		$e.branchCode:=This._text($row.branchCode)
		$e.branchName:=This._text($row.branchName)
		$e.accountType:=This._text($row.accountType)
		$e.accountNumber:=This._text($row.accountNumber)
		$e.accountName:=This._text($row.accountName)
		$e.amount:=Num($row.amount)
		$e.newFlag:=This._text($row.newFlag)
		$e.exportedDate:=This._date($row.exportedDate)
		$e.exportedTime:=This._time($row.exportedTime)
		$e.resultCode:=This._text($row.resultCode)
		$e.resultName:=This._text($row.resultName)
		$e.resultDate:=This._date($row.resultDate)
		$e.resultTime:=This._time($row.resultTime)
		$e.convertedLine:=This._text($row.convertedLine)
		$e.resultImported:=Bool($row.resultImported)
		$e.save()
	End for each

Function _loadResultBatches($rows : Collection)
	For each ($row; $rows)
		var $e : cs.ResultBatchEntity
		$e:=ds.ResultBatch.new()
		$e.ID:=Num($row.ID)
		$e.importedDate:=This._date($row.importedDate)
		$e.importedTime:=This._time($row.importedTime)
		$e.debitDate:=This._text($row.debitDate)
		$e.totalCount:=Num($row.totalCount)
		$e.totalAmount:=Num($row.totalAmount)
		$e.appliedCount:=Num($row.appliedCount)
		$e.fileName:=This._text($row.fileName)
		$e.textData:=This._text($row.textData)
		$e.status:=This._text($row.status)
		$e.save()
	End for each

Function _text($value : Variant) : Text
	If (Value type($value)=Is null)
		return ""
	End if
	return String($value)

Function _date($value : Variant) : Date
	If (Value type($value)=Is null) || (String($value)="")
		return !00-00-00!
	End if
	return Date(String($value))

Function _time($value : Variant) : Time
	If (Value type($value)=Is null) || (String($value)="")
		return ?00:00:00?
	End if
	return Time(String($value))
