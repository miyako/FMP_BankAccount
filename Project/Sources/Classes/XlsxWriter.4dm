//%attributes = {"shared":false,"static":false}
// Minimal XLSX writer built on 4D's native ZIP command.
//
// Produces a single-sheet workbook with inline strings and a styled header
// row.  Values that are numbers are written as numeric cells so that Excel
// can sum them; everything else is written as text.

shared singleton Class constructor()

Function save($file : 4D.File; $headers : Collection; $rows : Collection; $sheetName : Text) : Object
	var $out : Object
	$out:={ok: False; error: ""; path: $file.path}

	var $tmp : Text
	$tmp:="/tmp/fmp_ba_xlsx_"+Generate UUID
	var $folder : 4D.Folder
	$folder:=Folder($tmp)
	$folder.create()
	Folder($tmp+"/_rels").create()
	Folder($tmp+"/xl").create()
	Folder($tmp+"/xl/_rels").create()
	Folder($tmp+"/xl/worksheets").create()

	File($tmp+"/[Content_Types].xml").setText(This._contentTypes())
	File($tmp+"/_rels/.rels").setText(This._rootRels())
	File($tmp+"/xl/workbook.xml").setText(This._workbook($sheetName))
	File($tmp+"/xl/_rels/workbook.xml.rels").setText(This._workbookRels())
	File($tmp+"/xl/styles.xml").setText(This._styles())
	File($tmp+"/xl/worksheets/sheet1.xml").setText(This._sheet($headers; $rows))

	If ($file.exists)
		$file.delete()
	End if
	var $status : Object
	$status:=ZIP Create archive($folder; $file; ZIP Without enclosing folder)
	If ($status.success)
		$out.ok:=True
	Else 
		$out.error:=$status.statusText
	End if
	var $cleanup : 4D.Folder
	$cleanup:=Folder($tmp)
	If ($cleanup.exists)
		$cleanup.delete(Delete with contents)
	End if
	return $out

Function _sheet($headers : Collection; $rows : Collection) : Text
	var $xml : Text
	$xml:="<?xml version='1.0' encoding='UTF-8' standalone='yes'?>"
	$xml:=$xml+"<worksheet xmlns='http://schemas.openxmlformats.org/spreadsheetml/2006/main'>"
	$xml:=$xml+"<cols>"
	For ($c; 0; $headers.length-1)
		var $width : Integer
		$width:=12
		If ($c=2) || ($c=7)
			$width:=24
		End if
		$xml:=$xml+"<col min='"+String($c+1)+"' max='"+String($c+1)+"' width='"+String($width)+"' customWidth='1'/>"
	End for
	$xml:=$xml+"</cols><sheetData>"

	$xml:=$xml+"<row r='1'>"
	For ($c; 0; $headers.length-1)
		var $cell : Text
		$cell:=This._column($c+1)+"1"
		$xml:=$xml+"<c r='"+$cell+"' s='1' t='inlineStr'><is><t>"+This._escape(String($headers[$c]))+"</t></is></c>"
	End for
	$xml:=$xml+"</row>"

	For ($r; 0; $rows.length-1)
		var $values : Collection
		$values:=$rows[$r]
		$xml:=$xml+"<row r='"+String($r+2)+"'>"
		For ($c; 0; $headers.length-1)
			var $value : Variant
			$value:=""
			If ($c<$values.length)
				$value:=$values[$c]
			End if
			$cell:=This._column($c+1)+String($r+2)
			If ((Value type($value)=Is real) || (Value type($value)=Is integer))
				$xml:=$xml+"<c r='"+$cell+"'><v>"+String($value)+"</v></c>"
			Else 
				$xml:=$xml+"<c r='"+$cell+"' t='inlineStr'><is><t>"+This._escape(String($value))+"</t></is></c>"
			End if
		End for
		$xml:=$xml+"</row>"
	End for
	$xml:=$xml+"</sheetData></worksheet>"
	return $xml

Function _column($index : Integer) : Text
	var $letters : Text
	$letters:=""
	var $n : Integer
	$n:=$index
	While ($n>0)
		var $rem : Integer
		$rem:=($n-1)%26
		$letters:=Char(65+$rem)+$letters
		$n:=Int(($n-$rem-1)/26)
	End while
	return $letters

Function _escape($text : Text) : Text
	var $out : Text
	$out:=Replace string($text; "&"; "&amp;")
	$out:=Replace string($out; "<"; "&lt;")
	$out:=Replace string($out; ">"; "&gt;")
	$out:=Replace string($out; "'"; "&apos;")
	$out:=Replace string($out; "\""; "&quot;")
	return $out

Function _contentTypes() : Text
	return "<?xml version='1.0' encoding='UTF-8' standalone='yes'?><Types xmlns='http://schemas.openxmlformats.org/package/2006/content-types'><Default Extension='rels' ContentType='application/vnd.openxmlformats-package.relationships+xml'/><Default Extension='xml' ContentType='application/xml'/><Override PartName='/xl/workbook.xml' ContentType='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml'/><Override PartName='/xl/worksheets/sheet1.xml' ContentType='application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml'/><Override PartName='/xl/styles.xml' ContentType='application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml'/></Types>"

Function _rootRels() : Text
	return "<?xml version='1.0' encoding='UTF-8' standalone='yes'?><Relationships xmlns='http://schemas.openxmlformats.org/package/2006/relationships'><Relationship Id='rId1' Type='http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument' Target='xl/workbook.xml'/></Relationships>"

Function _workbook($sheetName : Text) : Text
	var $name : Text
	$name:=This._escape($sheetName)
	If ($name="")
		$name:="Sheet1"
	End if
	return "<?xml version='1.0' encoding='UTF-8' standalone='yes'?><workbook xmlns='http://schemas.openxmlformats.org/spreadsheetml/2006/main' xmlns:r='http://schemas.openxmlformats.org/officeDocument/2006/relationships'><sheets><sheet name='"+$name+"' sheetId='1' r:id='rId1'/></sheets></workbook>"

Function _workbookRels() : Text
	return "<?xml version='1.0' encoding='UTF-8' standalone='yes'?><Relationships xmlns='http://schemas.openxmlformats.org/package/2006/relationships'><Relationship Id='rId1' Type='http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet' Target='worksheets/sheet1.xml'/><Relationship Id='rId2' Type='http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles' Target='styles.xml'/></Relationships>"

Function _styles() : Text
	return "<?xml version='1.0' encoding='UTF-8' standalone='yes'?><styleSheet xmlns='http://schemas.openxmlformats.org/spreadsheetml/2006/main'><fonts count='2'><font><sz val='11'/><name val='Hiragino Sans'/></font><font><b/><sz val='11'/><color rgb='FFFFFFFF'/><name val='Hiragino Sans'/></font></fonts><fills count='3'><fill><patternFill patternType='none'/></fill><fill><patternFill patternType='gray125'/></fill><fill><patternFill patternType='solid'><fgColor rgb='FF1F3864'/><bgColor indexed='64'/></patternFill></fill></fills><borders count='1'><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count='1'><xf numFmtId='0' fontId='0' fillId='0' borderId='0'/></cellStyleXfs><cellXfs count='2'><xf numFmtId='0' fontId='0' fillId='0' borderId='0' xfId='0'/><xf numFmtId='0' fontId='1' fillId='2' borderId='0' xfId='0' applyFont='1' applyFill='1'/></cellXfs></styleSheet>"
