#DECLARE($file : 4D.File)
var $blob : Blob
$blob:=$file.getContent()
If (Zengin_IsShiftJIS($blob))
	$0:=Zengin_Decode($blob)
Else 
	$0:=$file.getText()
End if
