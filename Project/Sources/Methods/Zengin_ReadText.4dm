#DECLARE($file : 4D.File)
var $blob : Blob
$blob:=$file.getContent()
If (Zengin_IsWindows31J($blob))
	// Break mode 0 preserves the CRLF pairs of the 120-byte records.
	$0:=$file.getText("Windows-31J"; 0)
Else 
	$0:=$file.getText()
End if
