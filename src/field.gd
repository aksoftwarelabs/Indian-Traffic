extends RefCounted
func save_prefs(g):
	var config=ConfigFile.new()
	for key in ["side","sensitivity","hindi","quality","fps_limit","music","chase"]:config.set_value("game",key,g.get(key))
	if config.save(g.prefs_path)!=OK:push_warning("Could not save preferences")
func load_prefs(g):
	var config=ConfigFile.new()
	if config.load(g.prefs_path)!=OK:return
	var values={"side":[1,-1],"sensitivity":[.65,1.0,1.4],"hindi":[true,false],"quality":[0,1],"fps_limit":[30,60],"music":[true,false],"chase":[true,false]}
	for key in values:
		var v=config.get_value("game",key,g.get(key))
		if v in values[key]:g.set(key,v)
func speed(g):
	g.sensitivity=1.4 if g.sensitivity==1 else .65 if g.sensitivity>1 else 1.0
	save_prefs(g)
	g.pause_game()
func locations(g):
	var sites=["chief","tea","clerk","clinic","archive","bus","rail","store"]
	var names=["Station|थाना","Market|बाज़ार","Yard|यार्ड","Clinic|क्लिनिक","Land records|ज़मीन रिकॉर्ड","Bus stop|बस स्टॉप","Rail|रेल","Warehouse|गोदाम"]
	if g.night.enabled or g.career.enabled:
		sites=sites.slice(0,4)
		names=names.slice(0,4)
		for key in g.night.data.sites:
			sites.append(key)
			names.append(g.night.data.sites[key][2])
	g.label("Pin a destination. The dashed line shows the bearing. The gold arrow shows which way to turn.|मंज़िल चुनें। टूटी रेखा दिशा और सुनहरा तीर घूमने का रास्ता बताता है।",622,175,515,112,20)
	for i in sites.size():
		g.btn(names[i],622+i%2*261,301+int(i/2)*66,249,57,g.set_route.bind(sites[i]),g.marker==sites[i],19)
	g.btn("Follow current case|केस की मंज़िल",622,568,510,60,g.set_route.bind(""),g.marker=="")
func diary(g):
	var f=g.file
	var s=f.s
	g.sheet("Case diary|केस डायरी","17-A    /    "+g.t("FIELD REVIEW|जाँच समीक्षा"),g.hud)
	var rows=[
		["Complaint recorded|शिकायत दर्ज","bike" in s.cards],
		["Camera observation logged|वीडियो जाँचा","film" in s.cards],
		["Witness correction|गवाह का सुधार","amend" in s.cards],
		["Seal matched in lab • optional|लैब में मिलान • वैकल्पिक","lab" in s.cards],
		["Driver heard|चालक का पक्ष","denial" in s.cards],
		["Driver challenged • optional|दोबारा सवाल • वैकल्पिक" if s.difficulty==0 else "Driver challenged|चालक से दोबारा सवाल",s.reply!=""],
		["Order approved|अनुमति मिली",s.phase>=4],
		["Frame verified|फ्रेम जाँचा",s.recovered],
		["Slip sealed|पर्ची सीलबंद",s.bagged],
		["Findings accepted|रिपोर्ट मंज़ूर",s.phase==6]]
	for i in rows.size():
		var x=125+i%2*513
		var y=193+int(i/2)*65
		g.panel(x,y,494,56,"173833" if rows[i][1] else "172e3d")
		g.label(("✓    " if rows[i][1] else "–    ")+g.t(rows[i][0]),x+16,y,463,56,19,g.GREEN if rows[i][1] else g.FAINT)
	if s.phase>=3:g.btn("Timeline|समय क्रम",125,546,273,70,g.timeline)
	if s.reply!="":g.btn("Read reply|जवाब पढ़ें",411,546,293,70,g.message.bind("Driver’s reply|चालक का जवाब",f.book.interviews.driver.responses[s.reply],diary.bind(g)))
	if s.phase==3:g.btn("Evidence board|सबूत",718,546,414,70,g.board.bind(""),true)
	elif s.phase==6 and not g.special and not g.post_case() and not f.relief.active(s):g.btn("Story|कहानी",718,546,414,70,f.season.open.bind(g),true)
	else:g.btn("Patrol|गश्त",718,546,414,70,g.hud,true)
