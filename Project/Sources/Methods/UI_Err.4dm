var $errors : Collection
$errors:=Last errors
var $chain : Collection
$chain:=Call chain
var $o : Object
$o:={errors: $errors; chain: $chain}
File("/tmp/fmp_ba_ui_error.json").setText(JSON Stringify($o; *))
