// Zengin data is ASCII plus half-width katakana, so a Windows-31J (CP932)
// record is exactly 120 bytes. UTF-8 records are longer and contain 0xE0-0xEF.
#DECLARE($blob : Blob) -> $isWindows31J : Boolean
$isWindows31J:=False
var $n : Integer
$n:=Blob size($blob)
If ($n=0)
	return 
End if
var $i : Integer
var $j : Integer
var $firstLF : Integer
var $byte : Integer
$i:=1
While (($i<=$n) & ($firstLF=0))
	$j:=$i-1
	$byte:=$blob{$j}
	If ($byte=10)
		$firstLF:=$i
	Else 
		If (($byte>=128) && (Not(($byte>=161) && ($byte<=223))))
			return 
		End if
	End if
	$i:=$i+1
End while
If ($firstLF=0)
	return 
End if
var $firstLength : Integer
var $crIndex : Integer
$firstLength:=$firstLF-1
If ($firstLength=121)
	$crIndex:=$firstLF-2
	If ($blob{$crIndex}=13)
		$firstLength:=120
	End if
End if
$isWindows31J:=($firstLength=120)
