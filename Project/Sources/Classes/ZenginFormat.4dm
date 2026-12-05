//%attributes = {"shared":false,"static":false}
// 全銀協 口座振替 fixed-length format used by the FileMaker sample.
//
// The sample uses a 120-byte record with these deviations from the
// "textbook" Zengin layout, all verified against 請求依頼/振込結果:
//   * 種別コード is 2 bytes ("91")
//   * 顧客番号 is 20 bytes (91..110), not 10
//   * 振替結果コード therefore sits at byte 112 (offset 111)
// 請求変換データ_111ケタ = the record through the 20-byte customer number.

shared singleton Class constructor()

Function buildRequest($basic : Object; $bills : Collection; $debitDate : Text) : Object
	var $text : Text
	var $data : Collection
	$data:=[]

	var $header : Text
	$header:=This.buildHeader($basic; $debitDate)
	$text:=$header+"\n"

	var $total : Integer
	$total:=0
	var $lineObjects : Collection
	$lineObjects:=[]
	var $lineByCustomer : Object
	$lineByCustomer:={}
	For each ($bill; $bills)
		var $one : Text
		$one:=This.buildDataLine($bill)
		$text:=$text+$one+"\n"
		$data.push($one)
		$lineObjects.push({seq: $lineObjects.length+1; lineData: $one; dataType: "2"})
		$lineByCustomer[This.text($bill.customerNo)]:=$one
		$total:=$total+Num($bill.amount)
	End for each

	var $trailer : Text
	$trailer:=This.buildTrailer($bills.length; $total; 0; 0; 0; 0)
	$text:=$text+$trailer+"\n"
	$text:=$text+This.buildEndLine()+"\n\n"

	return {header: $header; lines: $data; lineObjects: $lineObjects; lineByCustomer: $lineByCustomer; trailer: $trailer; text: $text; totalCount: $bills.length; totalAmount: $total}

Function buildHeader($basic : Object; $debitDate : Text) : Text
	var $line : Text
	$line:="1"
	$line:=$line+This.padRight(This.text($basic.kindCode); 2)
	$line:=$line+This.padRight(This.text($basic.codeType); 1)
	$line:=$line+This.padRight(This.text($basic.consignorCode); 10)
	$line:=$line+This.padRight(This.toHalfWidth(This.text($basic.consignorName)); 40)
	$line:=$line+This.padRight(This.text($debitDate); 4)
	$line:=$line+This.padRight(This.text($basic.bankCode); 4)
	$line:=$line+This.padRight(This.toHalfWidth(This.text($basic.bankName)); 15)
	$line:=$line+This.padRight(This.text($basic.branchCode); 3)
	$line:=$line+This.padRight(This.toHalfWidth(This.text($basic.branchName)); 15)
	$line:=$line+This.padRight(This.text($basic.accountType); 1)
	$line:=$line+This.padLeft(This.text($basic.accountNumber); 7)
	$line:=$line+This.spaces(17)
	return This.fixLength($line)

Function buildDataLine($bill : Object) : Text
	var $line : Text
	$line:="2"
	$line:=$line+This.padRight(This.text($bill.bankCode); 4)
	$line:=$line+This.padRight(This.toHalfWidth(This.text($bill.bankName)); 15)
	$line:=$line+This.padRight(This.text($bill.branchCode); 3)
	$line:=$line+This.padRight(This.toHalfWidth(This.text($bill.branchName)); 15)
	$line:=$line+This.spaces(4)
	$line:=$line+This.padRight(This.text($bill.accountType); 1)
	$line:=$line+This.padLeft(This.text($bill.accountNumber); 7)
	$line:=$line+This.padRight(This.toHalfWidth(This.text($bill.accountName)); 30)
	$line:=$line+This.padLeft(String(Num($bill.amount)); 10)
	$line:=$line+This.padRight(This.text($bill.newFlag); 1)
	$line:=$line+This.padRight(This.text($bill.customerNo); 20)
	$line:=$line+This.padRight(This.text($bill.resultCode); 1)
	$line:=$line+This.spaces(8)
	return This.fixLength($line)

Function buildTrailer($count : Integer; $amount : Integer; $okCount : Integer; $okAmount : Integer; $ngCount : Integer; $ngAmount : Integer) : Text
	var $line : Text
	$line:="8"
	$line:=$line+This.padLeft(String($count); 6)
	$line:=$line+This.padLeft(String($amount); 12)
	$line:=$line+This.padLeft(String($okCount); 6)
	$line:=$line+This.padLeft(String($okAmount); 12)
	$line:=$line+This.padLeft(String($ngCount); 6)
	$line:=$line+This.padLeft(String($ngAmount); 12)
	$line:=$line+This.spaces(65)
	return This.fixLength($line)

Function buildEndLine() : Text
	return This.fixLength("9"+This.spaces(119))

Function parseRequest($source : Text) : Object
	var $text : Text
	$text:=This.normalize($source)
	var $header : Object
	var $trailer : Object
	var $endLine : Text
	var $data : Collection
	$data:=[]
	var $type : Text
	For each ($line; Split string($text; "\n"))
		If (Length($line)>0)
			$type:=Substring($line; 1; 1)
			Case of 
				: ($type="1")
					$header:=This.parseHeader($line)
				: ($type="2")
					$data.push(This.parseDataLine($line))
				: ($type="8")
					$trailer:=This.parseTrailer($line)
				: ($type="9")
					$endLine:=$line
			End case
		End if
	End for each
	return {header: $header; lines: $data; trailer: $trailer; endLine: $endLine; length: Length($text); valid: (Length($text)>0)}

Function parseHeader($line : Text) : Object
	return {dataType: Substring($line; 1; 1); kindCode: This.trim(Substring($line; 2; 2)); codeType: This.trim(Substring($line; 4; 1)); consignorCode: This.trim(Substring($line; 5; 10)); consignorName: This.trim(Substring($line; 15; 40)); debitDate: This.trim(Substring($line; 55; 4)); bankCode: This.trim(Substring($line; 59; 4)); bankName: This.trim(Substring($line; 63; 15)); branchCode: This.trim(Substring($line; 78; 3)); branchName: This.trim(Substring($line; 81; 15)); accountType: This.trim(Substring($line; 96; 1)); accountNumber: This.trim(Substring($line; 97; 7))}

Function parseDataLine($line : Text) : Object
	return {dataType: Substring($line; 1; 1); bankCode: This.trim(Substring($line; 2; 4)); bankName: This.trim(Substring($line; 6; 15)); branchCode: This.trim(Substring($line; 21; 3)); branchName: This.trim(Substring($line; 24; 15)); accountType: This.trim(Substring($line; 43; 1)); accountNumber: This.trim(Substring($line; 44; 7)); accountName: This.trim(Substring($line; 51; 30)); amount: Num(This.trim(Substring($line; 81; 10))); newFlag: This.trim(Substring($line; 91; 1)); customerNo: This.trim(Substring($line; 92; 20)); resultCode: This.trim(Substring($line; 112; 1))}

Function parseTrailer($line : Text) : Object
	return {dataType: Substring($line; 1; 1); totalCount: Num(This.trim(Substring($line; 2; 6))); totalAmount: Num(This.trim(Substring($line; 8; 12))); okCount: Num(This.trim(Substring($line; 20; 6))); okAmount: Num(This.trim(Substring($line; 26; 12))); ngCount: Num(This.trim(Substring($line; 38; 6))); ngAmount: Num(This.trim(Substring($line; 44; 12)))}

Function parseResult($source : Text) : Object
	var $text : Text
	$text:=This.normalize($source)
	var $header : Object
	var $trailer : Object
	var $data : Collection
	$data:=[]
	var $type : Text
	For each ($line; Split string($text; "\n"))
		If (Length($line)>0)
			$type:=Substring($line; 1; 1)
			Case of 
				: ($type="1")
					$header:=This.parseHeader($line)
				: ($type="2")
					$data.push(This.parseDataLine($line))
				: ($type="8")
					$trailer:=This.parseTrailer($line)
			End case
		End if
	End for each
	return {header: $header; lines: $data; trailer: $trailer; length: Length($text); valid: (Length($text)>0)}

Function normalize($source : Text) : Text
	var $text : Text
	$text:=$source
	If (Length($text)>0)
		If (Character code(Substring($text; 1; 1))=65279)
			$text:=Substring($text; 2)
		End if
	End if
	$text:=Replace string($text; "\r\n"; "\n")
	$text:=Replace string($text; "\r"; "\n")
	$text:=Replace string($text; Char(12288); " ")
	return $text

Function toHalfWidth($source : Text) : Text
	var $text : Text
	$text:=This.normalize($source)
	var $out : Text
	var $c : Text
	var $code; $pos; $i : Integer
	var $fullKana; $halfKana : Text
	$fullKana:="ァアィイゥウェエォオカキクケコサシスセソタチッツテトナニヌネノハヒフヘホマミムメモャヤュユョヨラリルレロワヲンヵヶヮー・、。「」（）"
	$halfKana:="ｧｱｨｲｩｳｪｴｫｵｶｷｸｹｺｻｼｽｾｿﾀﾁｯﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓｬﾔｭﾕｮﾖﾗﾘﾙﾚﾛﾜｦﾝｶｹﾜｰ･､｡｢｣()"
	For ($i; 1; Length($text))
		$c:=Substring($text; $i; 1)
		$code:=Character code($c)
		Case of 
			: ($c="ガ")
				$out:=$out+"ｶﾞ"
			: ($c="ギ")
				$out:=$out+"ｷﾞ"
			: ($c="グ")
				$out:=$out+"ｸﾞ"
			: ($c="ゲ")
				$out:=$out+"ｹﾞ"
			: ($c="ゴ")
				$out:=$out+"ｺﾞ"
			: ($c="ザ")
				$out:=$out+"ｻﾞ"
			: ($c="ジ")
				$out:=$out+"ｼﾞ"
			: ($c="ズ")
				$out:=$out+"ｽﾞ"
			: ($c="ゼ")
				$out:=$out+"ｾﾞ"
			: ($c="ゾ")
				$out:=$out+"ｿﾞ"
			: ($c="ダ")
				$out:=$out+"ﾀﾞ"
			: ($c="ヂ")
				$out:=$out+"ﾁﾞ"
			: ($c="ヅ")
				$out:=$out+"ﾂﾞ"
			: ($c="デ")
				$out:=$out+"ﾃﾞ"
			: ($c="ド")
				$out:=$out+"ﾄﾞ"
			: ($c="バ")
				$out:=$out+"ﾊﾞ"
			: ($c="ビ")
				$out:=$out+"ﾋﾞ"
			: ($c="ブ")
				$out:=$out+"ﾌﾞ"
			: ($c="ベ")
				$out:=$out+"ﾍﾞ"
			: ($c="ボ")
				$out:=$out+"ﾎﾞ"
			: ($c="パ")
				$out:=$out+"ﾊﾟ"
			: ($c="ピ")
				$out:=$out+"ﾋﾟ"
			: ($c="プ")
				$out:=$out+"ﾌﾟ"
			: ($c="ペ")
				$out:=$out+"ﾍﾟ"
			: ($c="ポ")
				$out:=$out+"ﾎﾟ"
			: ($c="ヴ")
				$out:=$out+"ｳﾞ"
			: (($code>=65281) && ($code<=65374))
				$out:=$out+Char($code-65248)
			: (True)
				$pos:=This._kanaIndex($c; $fullKana)
				If ($pos>0)
					$out:=$out+Substring($halfKana; $pos; 1)
				Else 
					$out:=$out+$c
				End if
		End case
	End for
	return Uppercase($out)

Function _kanaIndex($c : Text; $full : Text) : Integer
	var $pos : Integer
	$pos:=0
	While (True)
		$pos:=Position($c; $full; $pos+1)
		If ($pos=0)
			return 0
		End if
		If (Character code(Substring($full; $pos; 1))=Character code($c))
			return $pos
		End if
	End while

Function spaces($count : Integer) : Text
	return Substring("                                                                                                                                                                "; 1; $count)

Function padRight($value : Text; $length : Integer) : Text
	var $text : Text
	$text:=Substring($value; 1; $length)
	If (Length($text)<$length)
		$text:=$text+This.spaces($length-Length($text))
	End if
	return $text

Function padLeft($value : Text; $length : Integer) : Text
	var $text : Text
	$text:=$value
	If (Length($text)<$length)
		$text:=Substring("0000000000000000000000000000000000000000"; 1; $length-Length($text))+$text
	End if
	If (Length($text)>$length)
		$text:=Substring($text; Length($text)-$length+1)
	End if
	return $text

Function fixLength($line : Text) : Text
	return This.padRight($line; 120)

Function text($value : Variant) : Text
	If (Value type($value)=Is null)
		return ""
	End if
	return String($value)

Function trim($value : Text) : Text
	return Trim($value)
