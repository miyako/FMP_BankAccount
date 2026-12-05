#DECLARE($spec : Text)

ON ERR CALL("Test_ErrHandler")
var $s : Text
var $r : Object
$r:=cs.SeedData.new().load()
$s:="seed="+JSON Stringify($r)
$s:=$s+" | counts="+String(ds.Bill.all().length)+"/"+String(ds.ConvertedLine.all().length)+"/"+String(ds.ResultBatch.all().length)
File("/tmp/fmp_ba_probe.txt").setText($s)
QUIT 4D
