// Application service for the 口座振替 (direct debit) workflow.
//
// All UI code talks to this class instead of touching ORDA directly so the
// business rules stay testable from a headless tool4d session.

shared singleton Class constructor()

Function listBills($filter : Text; $search : Text) : Object
	var $out : Object
	$out:={bills: []; count: 0; amount: 0}
	var $all : Collection
	$all:=This._billObjects()

	var $rows : Collection
	$rows:=[]
	For each ($b; $all)
		var $keep : Boolean
		$keep:=True
		Case of 
			: ($filter="pending")
				$keep:=($b.exportBatchID=0) || ($b.exportBatchID=Null)
			: ($filter="resultBlank")
				$keep:=Not($b.resultImported)
			: ($filter="failed")
				$keep:=$b.resultImported && ($b.resultCode#"0")
			: ($filter="done")
				$keep:=$b.resultImported && ($b.resultCode="0")
		End case
		If ($keep && ($search#""))
			If ((Position($search; $b.customerNo; 1)=0) && (Position($search; $b.accountName; 1)=0) && (Position($search; $b.bankName; 1)=0))
				$keep:=False
			End if
		End if
		If ($keep)
			$rows.push($b)
		End if
	End for each
	$out.bills:=$rows
	$out.count:=$rows.length
	$out.amount:=0
	For each ($b; $rows)
		$out.amount:=$out.amount+$b.amount
	End for each
	return $out

Function stats() : Object
	var $all : Collection
	$all:=This._billObjects()
	var $out : Object
	$out:={count: $all.length; amount: 0; doneCount: 0; doneAmount: 0; failedCount: 0; failedAmount: 0; blankCount: 0; blankAmount: 0; pendingCount: 0; pendingAmount: 0}
	For each ($b; $all)
		$out.amount:=$out.amount+$b.amount
		If ($b.resultImported)
			If ($b.resultCode="0")
				$out.doneCount:=$out.doneCount+1
				$out.doneAmount:=$out.doneAmount+$b.amount
			Else 
				$out.failedCount:=$out.failedCount+1
				$out.failedAmount:=$out.failedAmount+$b.amount
			End if
		Else 
			$out.blankCount:=$out.blankCount+1
			$out.blankAmount:=$out.blankAmount+$b.amount
		End if
		If ($b.exportBatchID=0) || ($b.exportBatchID=Null)
			$out.pendingCount:=$out.pendingCount+1
			$out.pendingAmount:=$out.pendingAmount+$b.amount
		End if
	End for each
	return $out

Function getBill($id : Integer) : Object
	var $e : Object
	$e:=ds.Bill.get($id)
	If ($e=Null)
		return Null
	End if
	return This._billObject($e)

Function _billObjects() : Collection
	var $rows : Collection
	$rows:=[]
	For each ($e; ds.Bill.all().orderBy("customerNo"))
		$rows.push(This._billObject($e))
	End for each
	return $rows

Function _billObject($e : Object) : Object
	var $o : Object
	$o:={}
	$o.ID:=$e.ID
	$o.customerNo:=This.text($e.customerNo)
	$o.bankCode:=This.text($e.bankCode)
	$o.bankName:=This.text($e.bankName)
	$o.branchCode:=This.text($e.branchCode)
	$o.branchName:=This.text($e.branchName)
	$o.accountType:=This.text($e.accountType)
	$o.accountTypeLabel:=This.accountTypeLabel($e.accountType)
	$o.accountNumber:=This.text($e.accountNumber)
	$o.accountName:=This.text($e.accountName)
	$o.amount:=$e.amount
	$o.newFlag:=This.text($e.newFlag)
	$o.exportBatchID:=$e.exportBatchID
	$o.exportedAt:=""
	If (Value type($e.exportedDate)=Is date)
		$o.exportedAt:=String($e.exportedDate; "yyyy-MM-dd")
		If (Value type($e.exportedTime)=Is time)
			$o.exportedAt:=$o.exportedAt+" "+String($e.exportedTime; "HH:mm:ss")
		End if
	End if
	$o.resultCode:=This.text($e.resultCode)
	$o.resultName:=This.text($e.resultName)
	$o.resultAt:=""
	If (Value type($e.resultDate)=Is date)
		$o.resultAt:=String($e.resultDate; "yyyy-MM-dd")
	End if
	$o.resultImported:=($e.resultImported=True)
	$o.requested:=(($e.exportBatchID#0) && ($e.exportBatchID#Null))
	$o.statusLabel:="未請求"
	If ($o.resultImported)
		If ($o.resultCode="0")
			$o.statusLabel:="振替済"
		Else 
			$o.statusLabel:="振替不能"
		End if
	Else 
		If ($o.requested)
			$o.statusLabel:="結果待ち"
		End if
	End if
	return $o

Function saveBasicInfo($values : Object) : Object
	var $out : Object
	$out:={ok: False; error: ""}
	var $e : Object
	$e:=ds.BasicInfo.all().first()
	If ($e=Null)
		$e:=ds.BasicInfo.new()
	End if
	For each ($key; ["kindCode"; "codeType"; "consignorCode"; "consignorName"; "bankCode"; "bankName"; "branchCode"; "branchName"; "accountType"; "accountNumber"])
		If ($values[$key]#Null)
			$e[$key]:=String($values[$key])
		End if
	End for each
	var $status : Object
	$status:=$e.save()
	If ($status.success)
		$out.ok:=True
	Else 
		$out.error:=$status.statusText
	End if
	return $out

Function basicInfo() : Object
	var $e : Object
	$e:=ds.BasicInfo.all().first()
	If ($e=Null)
		return {}
	End if
	return {kindCode: This.text($e.kindCode); codeType: This.text($e.codeType); consignorCode: This.text($e.consignorCode); consignorName: This.text($e.consignorName); bankCode: This.text($e.bankCode); bankName: This.text($e.bankName); branchCode: This.text($e.branchCode); branchName: This.text($e.branchName); accountType: This.text($e.accountType); accountNumber: This.text($e.accountNumber)}

Function importBills($file : 4D.File) : Object
	var $out : Object
	$out:={ok: False; error: ""; imported: 0; updated: 0; skipped: 0; messages: []}
	var $reader : Object
	$reader:=cs.XlsxReader.new()
	var $book : Object
	$book:=$reader.read($file)
	If (Not($book.ok))
		$out.error:=$book.error
		return $out
	End if

	var $required : Collection
	$required:=["顧客番号"; "金融機関番号"; "金融機関名"; "店舗番号"; "店舗名"; "預金種目"; "口座番号"; "口座名義人名"; "請求金額"]
	For each ($h; $required)
		If (Not($book.headers.includes($h)))
			$out.error:="列が見つかりません: "+$h
			return $out
		End if
	End for each

	var $messages : Collection
	$messages:=[]
	For ($i; 0; $book.rows.length-1)
		var $row : Object
		$row:=$book.rows[$i]
		var $customerNo : Text
		$customerNo:=This.trim(String($row["顧客番号"]))
		If ($customerNo="")
			$out.skipped:=$out.skipped+1
			$messages.push({row: $i+2; message: "顧客番号が空です"})
		Else 
			var $amount : Integer
			$amount:=This.number($row["請求金額"])
			If ($amount<=0)
				$out.skipped:=$out.skipped+1
				$messages.push({row: $i+2; customerNo: $customerNo; message: "請求金額が不正です"})
			Else 
				var $bill : Object
				$bill:=ds.Bill.query("customerNo = :1"; $customerNo).first()
				var $isNew : Boolean
				$isNew:=($bill=Null)
				If ($isNew)
					$bill:=ds.Bill.new()
				End if
				$bill.customerNo:=$customerNo
				$bill.bankCode:=This.padLeft(This.trim(String($row["金融機関番号"])); 4)
				$bill.bankName:=This.trim(String($row["金融機関名"]))
				$bill.branchCode:=This.padLeft(This.trim(String($row["店舗番号"])); 3)
				$bill.branchName:=This.trim(String($row["店舗名"]))
				$bill.accountType:=This.accountTypeCode(String($row["預金種目"]))
				$bill.accountNumber:=This.padLeft(This.trim(String($row["口座番号"])); 7)
				$bill.accountName:=This.trim(String($row["口座名義人名"]))
				$bill.amount:=$amount
				$bill.newFlag:="1"
				$bill.exportBatchID:=0
				$bill.exportedDate:=Null
				$bill.exportedTime:=Null
				$bill.resultCode:=""
				$bill.resultName:=""
				$bill.resultDate:=Null
				$bill.resultTime:=Null
				$bill.convertedLine:=""
				$bill.resultImported:=False
				var $status : Object
				$status:=$bill.save()
				If ($status.success)
					If ($isNew)
						$out.imported:=$out.imported+1
					Else 
						$out.updated:=$out.updated+1
					End if
				Else 
					$out.skipped:=$out.skipped+1
					$messages.push({row: $i+2; customerNo: $customerNo; message: $status.statusText})
				End if
			End if
		End if
	End for
	$out.messages:=$messages
	$out.ok:=True
	return $out

Function createRequest($debitDate : Text) : Object
	var $out : Object
	$out:={ok: False; error: ""; batchID: 0; count: 0; amount: 0; text: ""}
	var $bills : Object
	$bills:=ds.Bill.query("exportBatchID = 0 OR exportBatchID = null").orderBy("customerNo")
	If ($bills.length=0)
		$out.error:="請求対象のデータがありません"
		return $out
	End if
	var $basic : Object
	$basic:=ds.BasicInfo.all().first()
	If ($basic=Null)
		$out.error:="基本情報が登録されていません"
		return $out
	End if
	var $mmdd : Text
	$mmdd:=This.mmdd($debitDate)
	If (Length($mmdd)#4)
		$out.error:="引落日の形式が不正です"
		return $out
	End if

	var $zf : Object
	$zf:=cs.ZenginFormat.new()
	var $built : Object
	$built:=$zf.buildRequest($basic; $bills.toCollection(); $mmdd)

	var $batch : Object
	$batch:=ds.RequestBatch.new()
	var $maxNo : Integer
	$maxNo:=0
	For each ($b; ds.RequestBatch.all())
		If ($b.batchNo>$maxNo)
			$maxNo:=$b.batchNo
		End if
	End for each
	$batch.batchNo:=$maxNo+1
	$batch.createdDate:=Current date
	$batch.createdTime:=Current time
	$batch.debitDate:=$mmdd
	$batch.totalCount:=$built.totalCount
	$batch.totalAmount:=$built.totalAmount
	$batch.fileName:="請求依頼_"+This.stamp()+".txt"
	$batch.textData:=$built.text
	$batch.status:="作成済"
	var $status : Object
	$status:=$batch.save()
	If (Not($status.success))
		$out.error:=$status.statusText
		return $out
	End if

	For each ($line; $built.lineObjects)
		var $cl : Object
		$cl:=ds.ConvertedLine.new()
		$cl.batchID:=$batch.ID
		$cl.seq:=$line.seq
		$cl.lineData:=$line.lineData
		$cl.dataType:=$line.dataType
		$cl.save()
	End for each

	For each ($e; $bills)
		$e.exportBatchID:=$batch.ID
		$e.exportedDate:=Current date
		$e.exportedTime:=Current time
		$e.convertedLine:=$built.lineByCustomer[$e.customerNo]
		$e.save()
	End for each

	$out.ok:=True
	$out.batchID:=$batch.ID
	$out.count:=$built.totalCount
	$out.amount:=$built.totalAmount
	$out.text:=$built.text
	return $out

Function exportText($batchID : Integer; $path : Text) : Object
	var $out : Object
	$out:={ok: False; error: ""; path: $path}
	var $batch : Object
	$batch:=ds.RequestBatch.get($batchID)
	If ($batch=Null)
		$out.error:="対象の請求依頼がありません"
		return $out
	End if
	var $file : 4D.File
	$file:=File($path)
	// File.setText accepts an ICU charset name and writes no BOM. Break mode 0
	// preserves CRLF, so every Zengin record stays exactly 120 bytes.
	$file.setText(Zengin_Sanitize($batch.textData); "Windows-31J"; 0)
	var $fullName : Text
	$fullName:=$file.name+$file.extension
	$batch.fileName:=$fullName
	$batch.status:="出力済"
	$batch.save()
	$out.ok:=True
	$out.size:=$file.size
	$out.fileName:=$fullName
	return $out

Function exportResultReport($batchID : Integer; $path : Text) : Object
	var $out : Object
	$out:={ok: False; error: ""; path: $path}
	var $batch : Object
	$batch:=ds.ResultBatch.get($batchID)
	If ($batch=Null)
		$out.error:="対象の振替結果がありません"
		return $out
	End if
	var $zf : Object
	$zf:=cs.ZenginFormat.new()
	var $parsed : Object
	$parsed:=$zf.parseResult($batch.textData)

	var $headers : Collection
	$headers:=["顧客番号"; "金融機関番号"; "金融機関名"; "店舗番号"; "店舗名"; "預金種目"; "口座番号"; "口座名義人名"; "請求金額"; "結果コード"; "振替結果"; "状態"]
	var $rows : Collection
	$rows:=[]
	For each ($line; $parsed.lines)
		var $rowsValues : Collection
		$rowsValues:=[$line.customerNo; $line.bankCode; $line.bankName; $line.branchCode; $line.branchName; This.accountTypeLabel($line.accountType); $line.accountNumber; $line.accountName; $line.amount; $line.resultCode; This.resultName($line.resultCode); This.resultLabel($line.resultCode)]
		$rows.push($rowsValues)
	End for each
	var $writer : Object
	$writer:=cs.XlsxWriter.new()
	$out:=$writer.save(File($path); $headers; $rows; "振替結果")
	return $out

Function applyResult($text : Text; $fileName : Text) : Object
	var $out : Object
	$out:={ok: False; error: ""; batchID: 0; count: 0; applied: 0; unknown: 0}
	var $zf : Object
	$zf:=cs.ZenginFormat.new()
	var $parsed : Object
	$parsed:=$zf.parseResult($text)
	If ($parsed.header=Null)
		$out.error:="ヘッダーレコードがありません"
		return $out
	End if
	If ($parsed.trailer=Null)
		$out.error:="トレーラーレコードがありません"
		return $out
	End if
	If ($parsed.lines.length=0)
		$out.error:="振替結果データがありません"
		return $out
	End if

	var $batch : Object
	$batch:=ds.ResultBatch.new()
	$batch.importedDate:=Current date
	$batch.importedTime:=Current time
	$batch.debitDate:=$parsed.header.debitDate
	$batch.totalCount:=$parsed.trailer.totalCount
	$batch.totalAmount:=$parsed.trailer.totalAmount
	$batch.appliedCount:=0
	$batch.fileName:=$fileName
	$batch.textData:=$text
	$batch.status:="処理済"
	var $status : Object
	$status:=$batch.save()
	If (Not($status.success))
		$out.error:=$status.statusText
		return $out
	End if

	var $applied : Integer
	$applied:=0
	var $unknown : Integer
	$unknown:=0
	For each ($line; $parsed.lines)
		var $customerNo : Text
		$customerNo:=This.trim($line.customerNo)
		var $bill : Object
		$bill:=ds.Bill.query("customerNo = :1"; $customerNo).first()
		If ($bill=Null)
			$unknown:=$unknown+1
		Else 
			$bill.resultCode:=$line.resultCode
			$bill.resultName:=This.resultName($line.resultCode)
			$bill.resultDate:=Current date
			$bill.resultTime:=Current time
			$bill.resultImported:=True
			$bill.save()
			$applied:=$applied+1
		End if
	End for each
	$batch.appliedCount:=$applied
	$batch.save()

	$out.ok:=True
	$out.batchID:=$batch.ID
	$out.count:=$parsed.lines.length
	$out.applied:=$applied
	$out.unknown:=$unknown
	return $out

Function requestHistory() : Collection
	var $rows : Collection
	$rows:=[]
	For each ($b; ds.RequestBatch.all().orderBy("ID desc"))
		$rows.push({ID: $b.ID; batchNo: $b.batchNo; createdAt: This.dateTime($b.createdDate; $b.createdTime); debitDate: This.debitLabel($b.debitDate); debitMMDD: This.mmdd($b.debitDate); totalCount: $b.totalCount; totalAmount: $b.totalAmount; fileName: This.text($b.fileName); status: This.text($b.status)})
	End for each
	return $rows

Function resultHistory() : Collection
	var $rows : Collection
	$rows:=[]
	For each ($b; ds.ResultBatch.all().orderBy("ID desc"))
		$rows.push({ID: $b.ID; importedAt: This.dateTime($b.importedDate; $b.importedTime); debitDate: This.debitLabel($b.debitDate); totalCount: $b.totalCount; totalAmount: $b.totalAmount; appliedCount: $b.appliedCount; fileName: This.text($b.fileName); status: This.text($b.status)})
	End for each
	return $rows

Function readResultText($file : 4D.File) : Text
	return Zengin_ReadText($file)

Function resultCodes() : Collection
	var $rows : Collection
	$rows:=[]
	For each ($c; ds.ResultCode.all().orderBy("sortOrder"))
		$rows.push({code: This.text($c.code); name: This.text($c.name)})
	End for each
	return $rows

Function resultName($code : Text) : Text
	If ($code="")
		return ""
	End if
	var $e : Object
	$e:=ds.ResultCode.query("code = :1"; $code).first()
	If ($e=Null)
		return "不明"
	End if
	return This.text($e.name)

Function resultLabel($code : Text) : Text
	If ($code="")
		return "未処理"
	End if
	If ($code="0")
		return "振替済"
	End if
	return "振替不能"

Function accountTypeLabel($code : Variant) : Text
	If (String($code)="1")
		return "普通"
	End if
	If (String($code)="2")
		return "当座"
	End if
	return String($code)

Function accountTypeCode($label : Text) : Text
	var $t : Text
	$t:=This.trim($label)
	If (($t="普通") || ($t="1") || ($t="1:普通"))
		return "1"
	End if
	If (($t="当座") || ($t="2") || ($t="2:当座"))
		return "2"
	End if
	return "1"

Function dateTime($date : Variant; $time : Variant) : Text
	var $out : Text
	$out:=""
	If (Value type($date)=Is date)
		$out:=String($date; "yyyy-MM-dd")
	End if
	If (Value type($time)=Is time)
		$out:=$out+" "+String($time; "HH:mm:ss")
	End if
	return $out

Function debitLabel($value : Variant) : Text
	var $t : Text
	$t:=This.text($value)
	If (Length($t)=4)
		var $mmdd : Text
		$mmdd:=This.mmdd($t)
		If ($mmdd#"")
			return Substring($mmdd; 1; 2)+"月"+Substring($mmdd; 3; 2)+"日"
		End if
	End if
	return $t

Function stamp() : Text
	return String(Current date; "yyyyMMdd")+"_"+Replace string(String(Current time; "HH:mm:ss"); ":"; "")

Function text($value : Variant) : Text
	If ($value=Null)
		return ""
	End if
	return String($value)

Function trim($value : Text) : Text
	return Trim(This.text($value))

Function number($value : Variant) : Integer
	var $t : Text
	$t:=This.trim(String($value))
	$t:=Replace string($t; ","; "")
	$t:=Replace string($t; "￥"; "")
	$t:=Replace string($t; "¥"; "")
	return Num($t)

Function padLeft($value : Text; $length : Integer) : Text
	var $t : Text
	$t:=$value
	While (Length($t)<$length)
		$t:="0"+$t
	End while
	return $t

Function mmdd($value : Text) : Text
	var $t : Text
	$t:=This.trim($value)
	If (Length($t)=4)
		var $digits : Boolean
		$digits:=True
		For ($i; 1; 4)
			var $c : Integer
			$c:=Character code(Substring($t; $i; 1))
			If (($c<48) || ($c>57))
				$digits:=False
			End if
		End for
		If ($digits)
			return $t
		End if
	End if
	If (Position("月"; $t; 1)>0)
		var $month : Text
		var $day : Text
		$month:=Substring($t; 1; Position("月"; $t; 1)-1)
		$day:=Substring($t; Position("月"; $t; 1)+1; Position("日"; $t; 1)-Position("月"; $t; 1)-1)
		return This.padLeft($month; 2)+This.padLeft($day; 2)
	End if
	return ""
	