// Headless acceptance suite. Run against an empty Data folder:
//   tool4d --project ... --data .../Data/data.4DD --create-data --startup-method Test_Acceptance
ON ERR CALL("Test_ErrHandler")
var $checks : Collection
$checks:=[]
var $c : Object
var $seed : Object
$seed:=cs.SeedData.new().load()

$c:={}
$c.name:="seed counts"
$c.ok:=($seed.bills=8) & ($seed.batches=14) & ($seed.lines=106) & ($seed.results=6)
$c.detail:=JSON Stringify($seed)
$checks.push($c)

$c:={}
$c.name:="result codes"
$c.ok:=(ds.ResultCode.all().length=10)
$c.detail:=String(ds.ResultCode.all().length)
$checks.push($c)

var $svc : Object
$svc:=cs.BillService.new()
var $basic : Object
$basic:=$svc.basicInfo()
$c:={}
$c.name:="basic info"
$c.ok:=($basic.kindCode="91") & ($basic.consignorCode="0000000000")
$c.detail:=JSON Stringify($basic)
$checks.push($c)

var $zf : Object
$zf:=cs.ZenginFormat.new()
var $bills : Collection
$bills:=$svc._billObjects()
var $req : Object
$req:=$zf.buildRequest($basic; $bills; "0824")
$c:={}
$c.name:="zengin request build"
$c.ok:=(Length($req.text)=1332) & ($req.lines.length=8) & ($req.totalCount=8) & ($req.totalAmount=108552)
$c.detail:="len="+String(Length($req.text))+" lines="+String($req.lines.length)
$checks.push($c)

var $each120 : Boolean
$each120:=True
For each ($line; $req.lines)
	If (Length($line)#120)
		$each120:=False
	End if
End for each
$c:={}
$c.name:="fixed length 120 bytes"
$c.ok:=$each120
$c.detail:="first="+String(Length($req.lines[0]))+" last="+String(Length($req.lines[$req.lines.length-1]))
$checks.push($c)

var $round : Object
$round:=$zf.parseRequest($req.text)
$c:={}
$c.name:="request round-trip"
$c.ok:=($round.lines.length=8) & ($round.header.debitDate="0824") & ($round.trailer.totalAmount=108552)
$c.detail:=JSON Stringify($round.trailer)
$checks.push($c)

var $xr : Object
$xr:=cs.XlsxReader.new()
var $xlsx : 4D.File
$xlsx:=File("/RESOURCES/samples/請求データ_Sample.xlsx")
var $read : Object
$read:=$xr.read($xlsx)
$c:={}
$c.name:="xlsx import sample"
$c.ok:=$read.ok & ($read.rows.length=8) & (String($read.rows[0]["請求金額"])="1500")
$c.detail:=JSON Stringify({ok: $read.ok; rows: $read.rows.length; error: $read.error})
$checks.push($c)

var $imp : Object
$imp:=$svc.importBills($xlsx)
$c:={}
$c.name:="importBills upsert"
$c.ok:=$imp.ok & ($imp.updated+$imp.imported=8)
$c.detail:=JSON Stringify($imp)
$checks.push($c)

var $newReq : Object
$newReq:=$svc.createRequest("0824")
$c:={}
$c.name:="createRequest"
$c.ok:=$newReq.ok & ($newReq.count=8) & ($newReq.amount=108552)
$c.detail:=JSON Stringify($newReq)
$checks.push($c)

var $createdBatch : Object
$createdBatch:=ds.RequestBatch.get($newReq.batchID)
$c:={}
$c.name:="request status before export"
$c.ok:=($createdBatch.status="作成済") & ($createdBatch.fileName# "")
$c.detail:=JSON Stringify({status: $createdBatch.status; fileName: $createdBatch.fileName})
$checks.push($c)

var $export : Object
$export:=$svc.exportText($newReq.batchID; "/tmp/fmp_ba_acceptance_request.txt")
$c:={}
$c.name:="export request text"
$c.ok:=$export.ok & ($export.size=1332) & (File("/tmp/fmp_ba_acceptance_request.txt").size=1332)
$c.detail:=JSON Stringify($export)
$checks.push($c)

var $exportedBatch : Object
$exportedBatch:=ds.RequestBatch.get($newReq.batchID)
$c:={}
$c.name:="request status after export"
$c.ok:=($exportedBatch.status="出力済") & ($exportedBatch.fileName="fmp_ba_acceptance_request.txt")
$c.detail:=JSON Stringify({status: $exportedBatch.status; fileName: $exportedBatch.fileName})
$checks.push($c)

var $decoded : Text
$decoded:=$svc.readResultText(File("/tmp/fmp_ba_acceptance_request.txt"))
$c:={}
$c.name:="Windows-31J export readback"
$c.ok:=(Position("ﾊﾝｶｸ"; $decoded; 1)>0) & (Length($decoded)=1332)
$c.detail:="len="+String(Length($decoded))+" header="+Substring($decoded; 1; 20)
$checks.push($c)

var $bad : Object
$bad:=$svc.applyResult("2 incomplete"; "bad.txt")
$c:={}
$c.name:="reject malformed result"
$c.ok:=(Not($bad.ok)) & ($bad.error="ヘッダーレコードがありません")
$c.detail:=JSON Stringify($bad)
$checks.push($c)

var $resFile : 4D.File
$resFile:=File("/RESOURCES/samples/振替結果_Sample.txt")
var $resText : Text
$resText:=Zengin_ReadText($resFile)
$c:={}
$c.name:="utf-8 result readback"
$c.ok:=($resText=$resFile.getText())
$c.detail:="len="+String(Length($resText))
$checks.push($c)

var $applied : Object
$applied:=$svc.applyResult($resText; "振替結果_Sample.txt")
$c:={}
$c.name:="applyResult"
$c.ok:=$applied.ok & ($applied.applied=8) & ($applied.unknown=0)
$c.detail:=JSON Stringify($applied)
$checks.push($c)

var $stats : Object
$stats:=$svc.stats()
$c:={}
$c.name:="stats after result"
$c.ok:=($stats.doneCount=6) & ($stats.failedCount=2) & ($stats.doneAmount=28552) & ($stats.failedAmount=80000)
$c.detail:=JSON Stringify($stats)
$checks.push($c)

var $report : Object
$report:=$svc.exportResultReport($applied.batchID; "/tmp/fmp_ba_acceptance_result.xlsx")
$c:={}
$c.name:="result report xlsx"
$c.ok:=$report.ok & (File("/tmp/fmp_ba_acceptance_result.xlsx").size>1000)
$c.detail:=JSON Stringify($report)
$checks.push($c)

var $back : Object
$back:=$xr.read(File("/tmp/fmp_ba_acceptance_result.xlsx"))
$c:={}
$c.name:="result report readback"
$c.ok:=$back.ok & ($back.rows.length=8)
$c.detail:=JSON Stringify({ok: $back.ok; rows: $back.rows.length; error: $back.error})
$checks.push($c)

var $formsOk : Boolean
$formsOk:=True
For each ($formName; ["Main"; "BasicInfo"; "Help"; "History"; "Converted"])
	Try 
		FORM LOAD($formName; *)
	Catch 
		$formsOk:=False
	End try
End for each
$c:={}
$c.name:="forms load"
$c.ok:=$formsOk
$c.detail:="Main, BasicInfo, Help, History, Converted"
$checks.push($c)

var $passed : Integer
$passed:=0
var $failed : Integer
$failed:=0
For each ($c; $checks)
	If ($c.ok)
		$passed:=$passed+1
	Else 
		$failed:=$failed+1
	End if
End for each
var $out : Object
$out:={ok: ($failed=0); passed: $passed; failed: $failed; checks: $checks}
File("/tmp/fmp_ba_acceptance.json").setText(JSON Stringify($out; *))
QUIT 4D
