var $errors : Collection
$errors:=Last errors
var $chain : Collection
$chain:=Call chain
var $report : Object
$report:={errors: $errors; chain: $chain}
File("/tmp/fmp_ba_error.json").setText(JSON Stringify($report; *))
