// Entry point used by the built application and by UI testing.
// Plain form window: no sheet/modal window type. DIALOG's * keeps every
// secondary dialog in the same process so one modal can never be launched
// behind another by accident.
var $win : Integer
$win:=Open form window("Main"; Plain form window)
SET WINDOW RECT(76; 70; 1436; 790)
DIALOG("Main"; {}; *)
