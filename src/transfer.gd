extends RefCounted
# A text envelope protects against accidental truncation. Treat all pasted data as untrusted.
const PREFIX="SN-C1"
const MAX_SIZE=8192
func encode(p):
	var data=JSON.stringify(p)
	return PREFIX+"."+data.sha256_text().left(16)+"."+data
func decode(model,code):
	if code.length()>MAX_SIZE:return {}
	var parts=code.strip_edges().split(".",true,2)
	if parts.size()!=3 or parts[0]!=PREFIX or parts[1]!=parts[2].sha256_text().left(16):return {}
	var parser=JSON.new()
	if parser.parse(parts[2])!=OK or typeof(parser.data)!=TYPE_DICTIONARY:return {}
	var p=parser.data
	if p.is_empty() or not model.valid(p):return {}
	if p.branch<0 or p.seed<1 or p.seed>99999999 or p.size()!=model.profile(1).size():return {}
	for w in p.jobs:
		if w.size()!=model.job(0,0,0).size()+int(w.has("interviews")):return {}
		if w.done>10000000 or w.xp>155*w.done or w.xp<15*w.done:return {}
	if p.history.size()!=mini(12,model.total(p)):return {}
	for item in p.history:
		if item[1]<1 or item[1]>p.jobs[item[0]].done or item[3]<15 or item[3]>155:return {}
	return p
func vacant(file):
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(file+suffix):return false
	return true
func screen(g):
	var c=g.career
	var path=g.path()
	g.sheet("Career backup|करियर बैकअप","SURYANAGAR   /   "+str(g.slot),c.roster.bind(g))
	if c.p.branch>=0:
		g.label("Copy this career to your clipboard. Keep the entire text in a private note. It contains all six career tracks, pending clues and rank. Story and night patrol are saved separately.|अपने करियर का पूरा कोड कॉपी करके निजी नोट में रखो। इसमें छह शाखाएँ, सुराग और रैंक हैं। कहानी और रात की गश्त अलग रहती हैं।",127,186,1000,193,23)
		g.btn("Copy career code|करियर कोड कॉपी करें",128,527,775,76,copy_code.bind(g),true)
		g.label("To restore, open Career Mode in an unused slot and choose Backup.|वापस पाने के लिए खाली स्लॉट में करियर मोड खोलकर बैकअप चुनें।",128,381,977,108,21,g.GOLD)
	elif vacant(path):
		g.label("Copy your full SN-C1 code from your saved note first. Tap below to read the clipboard and preview the career. Nothing is written until you confirm.|पहले अपने नोट से पूरा SN-C1 कोड कॉपी करो। क्लिपबोर्ड से पढ़ने और करियर देखने के लिए नीचे दबाओ। पुष्टि पर ही सेव होगा।",127,189,1000,214,24)
		g.btn("Paste and preview|पेस्ट करके देखें",128,527,775,76,preview.bind(g),true)
	else:g.label("Choose an unused career slot.|खाली करियर स्लॉट चुनो।",129,218,939,120,25)
func copy_code(g):
	var code=encode(g.career.p)
	if decode(g.career.model,code).is_empty():
		g.message("Backup|बैकअप","Cannot verify the career data.|करियर का रिकॉर्ड जाँचा नहीं जा सका।",screen.bind(g))
		return
	DisplayServer.clipboard_set(code)
	g.message("Backup|बैकअप","Paste the full SN-C1 text into a private note now. Check that it pasted before leaving this build.|अभी पूरा SN-C1 कोड निजी नोट में पेस्ट करके जाँच लो।",screen.bind(g))
func preview(g):
	var p=decode(g.career.model,DisplayServer.clipboard_get())
	if p.is_empty():
		g.message("Backup|बैकअप","Invalid or incomplete code. Nothing was saved.|कोड अधूरा या गलत है। कुछ सेव नहीं हुआ।",screen.bind(g))
		return
	g.sheet("Confirm import|करियर लाएँ","SN-C1",screen.bind(g))
	g.label(g.t(g.file.season.RANKS[p.rank])+"    /    "+g.t(g.career.model.paths[p.branch].name),127,209,989,77,32,g.GOLD,true)
	g.label(g.t("%d duties   •   %d XP    /    Empty slot %d|%d ड्यूटी   •   %d XP    /    खाली स्लॉट %d")%[g.career.model.total(p),p.xp,g.slot],127,309,992,71,25)
	g.btn("Import this career|यह करियर लाएँ",126,516,710,82,restore.bind(g,p,g.path()),true)
func restore(g,p,path):
	if not g.career.enabled or g.path()!=path or g.career.p.branch!=-1 or not vacant(path):return false
	var f=g.Case.new()
	f.s.career=decode(g.career.model,encode(p))
	if f.s.career.is_empty() or not f.valid(f.s) or not f.save_to(path):
		g.message("Backup|बैकअप","Import failed. Keep your code.|सेव नहीं हुआ। कोड संभाल कर रखो।",g.menu)
		return false
	g.career.enter(g)
	return true
