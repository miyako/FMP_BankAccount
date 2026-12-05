// Seed the demo data on a brand-new data file, then open the desktop UI.
// Tests pass --skip-onstartup.
If (ds.BasicInfo.all().length=0)
	cs.SeedData.new().load()
End if
Start
