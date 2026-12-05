// Keep only characters Zengin can represent in Windows-31J (CP932):
// ASCII, half-width katakana. A full-width space becomes an ASCII space and
// anything else becomes "?" so a record can never exceed 120 bytes.
#DECLARE($text : Text) -> $out : Text
$out:=""
var $i : Integer
For ($i; 1; Length($text))
	var $code : Integer
	$code:=Character code(Substring($text; $i; 1))
	Case of
		: ($code<=127)
			$out:=$out+Char($code)
		: (($code>=65377) && ($code<=65439))
			$out:=$out+Char($code)
		: ($code=12288)
			$out:=$out+" "
		Else
			$out:=$out+"?"
	End case
End for
