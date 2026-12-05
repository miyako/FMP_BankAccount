//%attributes = {"shared":false,"static":false}
// Minimal XLSX reader built on 4D's native ZIP and XML DOM commands.
//
// Reads the first worksheet of an .xlsx package.  Both shared strings
// (written by Excel) and inline strings (written by XlsxWriter) are
// supported.  Cell types other than text and numbers are ignored.

shared singleton Class constructor()

Function read($file : 4D.File) : Object
	var $out : Object
	$out:={ok: False; headers: []; rows: []; sheetName: ""; error: ""}
	If (Not($file.exists))
		$out.error:="ファイルが見つかりません: "+$file.path
		return $out
	End if

	var $zip : 4D.ZipArchive
	$zip:=ZIP Read archive($file)
	If ($zip=Null)
		$out.error:="Excelファイルではありません"
		return $out
	End if

	var $shared : Collection
	$shared:=This._sharedStrings($zip)

	var $sheetPath : Text
	$sheetPath:=This._firstSheetPath($zip)

	var $sheet : 4D.ZipFile
	$sheet:=$zip.root.file($sheetPath)
	If (($sheet=Null) || (Not($sheet.exists)))
		$out.error:="ワークシートが見つかりません"
		return $out
	End if

	var $matrix : Collection
	$matrix:=This._matrix($sheet.getText(); $shared)
	If ($matrix.length=0)
		$out.error:="データがありません"
		return $out
	End if

	var $headers : Collection
	$headers:=$matrix[0].values
	$out.headers:=$headers

	var $rows : Collection
	$rows:=[]
	For ($r; 1; $matrix.length-1)
		var $values : Collection
		$values:=$matrix[$r].values
		var $blank : Boolean
		$blank:=True
		For each ($v; $values)
			If (String($v)#"")
				$blank:=False
			End if
		End for each
		If (Not($blank))
			var $row : Object
			$row:={}
			For ($c; 0; $headers.length-1)
				var $value : Text
				$value:=""
				If ($c<$values.length)
					$value:=String($values[$c])
				End if
				$row[$headers[$c]]:=$value
			End for
			$rows.push($row)
		End if
	End for
	$out.rows:=$rows
	$out.matrix:=$matrix
	$out.shared:=$shared
	$out.ok:=True
	return $out

Function _sharedStrings($zip : 4D.ZipArchive) : Collection
	var $shared : Collection
	$shared:=[]
	var $entry : 4D.ZipFile
	$entry:=$zip.root.file("xl/sharedStrings.xml")
	If (($entry=Null) || (Not($entry.exists)))
		return $shared
	End if
	var $xml : Text
	$xml:=$entry.getText()
	var $dom : Text
	$dom:=DOM Parse XML variable($xml)
	If ($dom="")
		return $shared
	End if
	ARRAY TEXT($items; 0)
	DOM Find XML element($dom; "//*[local-name()='si']"; $items)
	var $si : Text
	For ($i; 1; Size of array($items))
		$si:=$items{$i}
		var $text : Text
		$text:=""
		var $tChild : Text
		var $tValue : Text
		$tChild:=DOM Get XML element($si; "t"; 1; $tValue)
		If ($tChild#"")
			DOM GET XML ELEMENT VALUE($tChild; $text)
		Else 
			ARRAY TEXT($tArray; 0)
			DOM Find XML element($si; ".//*[local-name()='t']"; $tArray)
			var $tRef : Text
			For ($j; 1; Size of array($tArray))
				$tRef:=$tArray{$j}
				var $value : Text
				DOM GET XML ELEMENT VALUE($tRef; $value)
				$text:=$text+$value
			End for
		End if
		$shared.push($text)
	End for
	return $shared

Function _firstSheetPath($zip : 4D.ZipArchive) : Text
	var $fallback : Text
	$fallback:="xl/worksheets/sheet1.xml"
	var $wb : 4D.ZipFile
	$wb:=$zip.root.file("xl/workbook.xml")
	If (($wb=Null) || (Not($wb.exists)))
		return $fallback
	End if
	var $xml : Text
	$xml:=$wb.getText()
	var $dom : Text
	$dom:=DOM Parse XML variable($xml)
	If ($dom="")
		return $fallback
	End if
	var $sheet : Text
	$sheet:=DOM Find XML element($dom; "//*[local-name()='sheet']")
	If ($sheet="")
		return $fallback
	End if
	var $rid : Text
	DOM GET XML ATTRIBUTE BY NAME($sheet; "r:id"; $rid)
	If ($rid="")
		return $fallback
	End if
	var $rels : 4D.ZipFile
	$rels:=$zip.root.file("xl/_rels/workbook.xml.rels")
	If (($rels=Null) || (Not($rels.exists)))
		return $fallback
	End if
	var $relXml : Text
	$relXml:=$rels.getText()
	var $relDom : Text
	$relDom:=DOM Parse XML variable($relXml)
	If ($relDom="")
		return $fallback
	End if
	ARRAY TEXT($relRefs; 0)
	DOM Find XML element($relDom; "//*[local-name()='Relationship']"; $relRefs)
	var $rel : Text
	var $id : Text
	var $target : Text
	For ($i; 1; Size of array($relRefs))
		$rel:=$relRefs{$i}
		DOM GET XML ATTRIBUTE BY NAME($rel; "Id"; $id)
		If ($id=$rid)
			DOM GET XML ATTRIBUTE BY NAME($rel; "Target"; $target)
			If (Substring($target; 1; 1)="/")
				$target:=Substring($target; 2)
			End if
			If (Position("xl/"; $target; 1)=1)
				return $target
			End if
			return "xl/"+$target
		End if
	End for
	return $fallback

Function _matrix($xml : Text; $shared : Collection) : Collection
	var $matrix : Collection
	$matrix:=[]
	var $dom : Text
	$dom:=DOM Parse XML variable($xml)
	If ($dom="")
		return $matrix
	End if
	ARRAY TEXT($rowRefs; 0)
	DOM Find XML element($dom; "//*[local-name()='row']"; $rowRefs)
	var $rowRef : Text
	For ($r; 1; Size of array($rowRefs))
		$rowRef:=$rowRefs{$r}
		var $cells : Object
		$cells:={}
		var $maxCol : Integer
		$maxCol:=0
		var $cellCount : Integer
		$cellCount:=DOM Count XML elements($rowRef; "c")
		For ($i; 1; $cellCount)
			var $cellRef : Text
			var $cellText : Text
			$cellRef:=DOM Get XML element($rowRef; "c"; $i; $cellText)
			If ($cellRef="")
				Break
			End if
			var $attrs : Object
			$attrs:=This._attributes($cellRef)
			var $ref : Text
			$ref:=$attrs.r
			var $type : Text
			$type:=$attrs.t
			var $col : Integer
			$col:=This._columnIndex($ref)
			If ($col<1)
				$col:=$i
			End if
			If ($col>$maxCol)
				$maxCol:=$col
			End if

			var $value : Text
			$value:=""
			Case of 
				: ($type="s")
					var $v : Text
					DOM Get XML element($cellRef; "v"; 1; $v)
					var $index : Integer
					$index:=Num($v)+1
					If (($index>=1) && ($index<=$shared.length))
						$value:=$shared[$index-1]
					End if
				: ($type="inlineStr")
					var $raw : Text
					DOM EXPORT TO VAR($cellRef; $raw)
					$value:=This._tagText($raw)
				: (True)
					$value:=$cellText
					If ($value="")
						var $v2 : Text
						DOM Get XML element($cellRef; "v"; 1; $v2)
						$value:=$v2
					End if
			End case
			$cells[String($col)]:=$value
		End for

		var $values : Collection
		$values:=[]
		For ($c; 1; $maxCol)
			$values.push($cells[String($c)])
		End for
		$matrix.push({values: $values})
	End for
	return $matrix

Function _inlineText($ref : Text) : Text
	If ($ref="")
		return ""
	End if
	var $directRef : Text
	var $direct : Text
	If (String($ref)="")
		return ""
	End if
	If (DOM Count XML elements($ref; "t")=0)
		return ""
	End if
	$directRef:=DOM Get XML element($ref; "t"; 1; $direct)
	If ($directRef#"")
		return $direct
	End if
	var $out : Text
	$out:=""
	ARRAY TEXT($tRefs; 0)
	DOM Find XML element($ref; ".//*[local-name()='t']"; $tRefs)
	var $tRef : Text
	For ($i; 1; Size of array($tRefs))
		$tRef:=$tRefs{$i}
		var $value : Text
		DOM GET XML ELEMENT VALUE($tRef; $value)
		$out:=$out+$value
	End for
	return $out

Function _tagText($xml : Text) : Text
	var $tStart : Integer
	$tStart:=Position("<t"; $xml; 1)
	If ($tStart=0)
		return ""
	End if
	var $gt : Integer
	$gt:=Position(">"; $xml; $tStart)
	If ($gt=0)
		return ""
	End if
	If (Substring($xml; $gt-1; 1)="/")
		return ""
	End if
	var $end : Integer
	$end:=Position("</t>"; $xml; $gt)
	If ($end=0)
		return ""
	End if
	return Substring($xml; $gt+1; $end-$gt-1)

Function _attributes($ref : Text) : Object
	var $attrs : Object
	$attrs:={}
	If ($ref="")
		return $attrs
	End if
	var $count : Integer
	$count:=DOM Count XML attributes($ref)
	For ($i; 1; $count)
		var $name : Text
		var $value : Text
		DOM GET XML ATTRIBUTE BY INDEX($ref; $i; $name; $value)
		$attrs[$name]:=$value
	End for
	return $attrs

Function _columnIndex($cellRef : Text) : Integer
	var $letters : Text
	var $i : Integer
	$i:=1
	While ($i<=Length($cellRef))
		var $code : Integer
		$code:=Character code(Substring($cellRef; $i; 1))
		If (($code>=65) && ($code<=90)) || (($code>=97) && ($code<=122))
			$i:=$i+1
		Else 
			Break
		End if
	End while
	$letters:=Substring($cellRef; 1; $i-1)
	var $n : Integer
	$n:=0
	For ($j; 1; Length($letters))
		$n:=$n*26+(Character code(Uppercase(Substring($letters; $j; 1)))-64)
	End for
	return $n
