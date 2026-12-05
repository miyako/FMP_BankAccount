#DECLARE($blob : Blob)
var $fmt : Integer
$fmt:=3
var $text : Text
$text:=BLOB to text($blob; $fmt)
$text:=Replace string($text; Char(0); "")
$0:=$text
