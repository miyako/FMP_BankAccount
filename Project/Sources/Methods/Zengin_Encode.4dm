// Encode a Zengin text as Shift-JIS (CP932). TEXT TO BLOB appends a NUL
// terminator, which is removed so every record stays exactly 120 bytes.
#DECLARE($text : Text)
var $body : Text
$body:=""
var $i : Integer
For ($i; 1; Length($text))
	var $code : Integer
	$code:=Character code(Substring($text; $i; 1))
	Case of 
		: ($code<=127)
			$body:=$body+Char($code)
		: (($code>=65377) && ($code<=65439))
			$body:=$body+Char($code)
		: ($code=12288)
			$body:=$body+" "
		Else 
			$body:=$body+"?"
	End case
End for
var $blob : Blob
TEXT TO BLOB($body; $blob; Windows text format)
var $n : Integer
$n:=Blob size($blob)
If ($n>0)
	var $last : Integer
	$last:=$n-1
	If ($blob{$last}=0)
		DELETE FROM BLOB($blob; $last; 1)
	End if
End if
$0:=$blob
