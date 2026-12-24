extends RefCounted
signal changed
var relief=preload("res://src/relief.gd").new()
var career_model=preload("res://src/service.gd").new()
var season=preload("res://src/season.gd").new()
var book:Dictionary
var s:Dictionary
func _init(file="res://data/shift.json"):
	book=JSON.parse_string(FileAccess.get_file_as_string(file))
	reset(1)
func reset(level):
	s={"version":2,"video_copy":false,"case":book.id,"phase":0,"difficulty":level,"cards":[],"links":[],"hints":0,"trust":70,"integrity":100,"accuracy":100,"xp":0,"traffic":0,"faults":0,"choice":-1,"respect":false,"relief":{},"property":{},"season":{},"career":{},"night":{},"reply":"","recovered":false,"bagged":false}
func advance():
	s.phase+=1
	changed.emit()
func has_all(ids):
	for id in ids:
		if id not in s.cards:return false
	return true
func take(place,id):
	if s.phase!=3 or id in s.cards:return false
	for action in book.actions.get(place,[]):
		if action[1]==id and has_all(action[2]):
			s.cards.append(id)
			changed.emit()
			return true
	return false
func brief():
	if s.phase==0:advance()
func clear_road(points):
	if s.phase!=1:return
	s.traffic=clampi(points,0,100)
	s.xp+=int(s.traffic/2.0)
	advance()
func complaint(kind):
	if s.phase!=2:return
	s.respect=kind
	s.trust+=5 if kind else -5
	s.cards.append("bike")
	advance()
func edge(a,b):
	return a+"~"+b if a<b else b+"~"+a
func link(a,b):
	if s.phase!=3 or a==b or not has_all([a,b]):return
	var key=edge(a,b)
	if key in s.links:s.links.erase(key)
	else:s.links.append(key)
	changed.emit()
func challenge(place,id):
	if s.phase!=3 or not book.has("interviews") or not book.interviews.has(place):return false
	var q=book.interviews[place]
	return has_all([q.original,id]) and id in q.accept
func revise(id):
	if not challenge("driver",id) or s.reply!="":return false
	s.reply=id
	changed.emit()
	return true
func needs_reply():
	return book.has("interviews") and s.difficulty!=0 and s.reply==""
func proof_ok():
	if s.phase==3 and needs_reply():return false
	var pairs=book.casual if s.difficulty==0 else book.proof.duplicate()
	if s.difficulty==2:pairs+=book.expert
	if s.links.size()!=pairs.size():return false
	for p in pairs:
		if edge(p[0],p[1]) not in s.links:return false
	return has_all(book.required)
func request(who):
	if s.phase!=3 or who<0 or who>=book.suspects.size():return false
	s.choice=who
	if who!=book.answer or not proof_ok():
		s.faults+=1
		s.integrity=maxi(0,s.integrity-5)
		s.accuracy=maxi(0,s.accuracy-10)
		changed.emit()
		return false
	advance()
	return true
func serve():
	if s.phase==4 and s.choice==book.answer and proof_ok():advance()
func recover(index):
	if s.phase!=5 or s.recovered or index not in [0,1,2]:return false
	if index!=book.recovery.correct:
		s.accuracy=maxi(0,s.accuracy-4)
		s.faults+=1
		changed.emit()
		return false
	s.recovered=true
	changed.emit()
	return true
func bag():
	if s.phase!=5 or not s.recovered or s.bagged:return false
	s.bagged=true
	changed.emit()
	return true
func submit(index):
	if s.phase!=5 or (book.has("recovery") and not s.bagged):return false
	if index!=book.finding:
		s.accuracy=maxi(0,s.accuracy-10)
		s.faults+=1
		changed.emit()
		return false
	s.xp+=maxi(25,s.accuracy-5*s.hints)+ (10 if "lab" in s.cards else 0)
	s.trust+=10
	advance()
	return true
func missing():
	if not book.has("interviews") or s.phase!=3:return []
	var order=["rumour","film","amend","roster","denial"]
	if s.difficulty>0:order+=["seal","log"]
	if s.difficulty==2:order.append("alibi")
	for id in order:
		if id in s.cards:continue
		if id=="film" and s.video_copy:return ["terminal","film","Review CCTV|CCTV देखें"]
		for site in book.actions:
			for a in book.actions[site]:
				if a[1]==id and has_all(a[2]):return [site,id,a[0]]
	if needs_reply():return ["driver","reply","Challenge the claim that the truck stayed in the yard. Use a direct record of movement.|ट्रक यार्ड में रहने के दावे पर सवाल करें। आवाजाही का सीधा रिकॉर्ड दिखाएँ।"]
	return []
func hint():
	if s.phase!=3:return ""
	s.hints=mini(3,s.hints+1)
	changed.emit()
	if s.hints==1 or not book.has("interviews"):return book.hints[s.hints-1]
	var lead=missing()
	if not lead.is_empty():
		var place=book.places[lead[0]][2].split("|")
		if s.hints==2:return "Try the next lead at "+place[0]+". Check the map.|अगला सुराग यहाँ देखें • "+place[1]+"। नक्शा खोलें।"
		if lead[1]=="film":
			if not s.video_copy:return "Collect the recording at the pharmacy. Take it to the station computer.|मेडिकल स्टोर से रिकॉर्डिंग लेकर थाने के कंप्यूटर पर जाओ।"
			return "At the station computer, freeze the middle minute. What is moving the bike?|थाने के कंप्यूटर पर 06:15 का दृश्य रोको। बाइक कैसे जा रही है?"
		var a=lead[2].split("|")
		return place[0]+"   /   "+a[0]+"|"+place[1]+"   /   "+a[1]
	if proof_ok():return "Review each suspect against the board and request an order.|कड़ियों से हर संदिग्ध का मिलान करके अनुमति माँगें।"
	if s.hints==2:return "Read the times and compare the vehicle records. Which statements can you verify independently?|समय और वाहन रिकॉर्ड मिलाओ। किन बयानों की अलग से पुष्टि हो सकती है?"
	var pairs=book.casual if s.difficulty==0 else book.proof.duplicate()
	if s.difficulty==2:pairs+=book.expert
	for pair in pairs:
		if edge(pair[0],pair[1]) not in s.links:
			var a=book.evidence[pair[0]][2].split("|")
			var b=book.evidence[pair[1]][2].split("|")
			return "Compare these cards on the board • "+a[0]+" + "+b[0]+"|बोर्ड पर इन कार्डों का मिलान करो • "+a[1]+" + "+b[1]
	return "Remove extra connections. Check the link count under Request order.|अतिरिक्त कड़ियाँ हटाओ। अनुमति में ज़रूरी संख्या देखो।"
func valid(d):
	if typeof(d)!=TYPE_DICTIONARY:return false
	if not d.has("video_copy"):d.video_copy=typeof(d.get("cards"))==TYPE_ARRAY and "film" in d.cards
	if typeof(d.video_copy)!=TYPE_BOOL:return false
	if not d.has("career"):d.career={}
	if not career_model.valid(d.career):return false
	if not d.career.is_empty() and (d.get("phase",-1)!=0 or d.get("night",{})!={} or d.get("season",{})!={}):return false
	if not d.has("night"):d.night={}
	if typeof(d.night)!=TYPE_DICTIONARY:return false
	if not d.night.is_empty():
		if d.get("phase",-1)!=0 or not preload("res://src/night.gd").new().valid(d.night):return false
	if not d.has("season"):d.season={}
	if not d.has("relief"):d.relief={}
	if typeof(d.relief)!=TYPE_DICTIONARY or not relief.valid(d.relief):return false
	if not d.relief.is_empty() and d.get("phase",-1)!=6:return false
	if d.get("version",0)==1:
		d.version=2
		d.reply=""
		d.recovered=d.get("phase",0)==6
		d.bagged=d.recovered
	if typeof(d.season)!=TYPE_DICTIONARY or not season.valid(d.season):return false
	if not d.season.is_empty() and d.get("phase",-1)!=6:return false
	for k in s:
		if not d.has(k):return false
		if typeof(s[k]) in [TYPE_INT,TYPE_FLOAT]:
			if typeof(d[k]) not in [TYPE_INT,TYPE_FLOAT] or int(d[k])!=d[k]:return false
			d[k]=int(d[k])
		elif typeof(s[k])!=typeof(d[k]):return false
	if d.version!=2 or d.case!=book.id or d.phase not in range(7) or d.difficulty not in range(3) or d.hints not in range(4):return false
	if (d.recovered and d.phase<5) or (d.bagged and not d.recovered) or (book.has("recovery") and d.phase==6 and not d.bagged):return false
	if d.choice < -1 or d.choice>=book.suspects.size():return false
	var seen={}
	for id in d.cards:
		if typeof(id)!=TYPE_STRING or id not in book.evidence or seen.has(id):return false
		seen[id]=true
	if d.phase<3 and (d.video_copy or not d.cards.is_empty() or not d.links.is_empty()):return false
	if d.recovered and not book.has("recovery"):return false
	if d.reply!="" and (not book.has("interviews") or d.reply not in book.interviews.driver.accept or d.reply not in d.cards or "denial" not in d.cards):return false
	for key in d.links:
		if typeof(key)!=TYPE_STRING:return false
		var p=key.split("~")
		if p.size()!=2 or p[0] not in d.cards or p[1] not in d.cards or p[0]>=p[1]:return false
	if d.phase>=3 and "bike" not in d.cards:return false
	if not d.property.is_empty():
		if d.phase!=6 or not preload("res://src/property.gd").new().valid(d.property):return false
	if relief.active(d) and not d.property.is_empty() and not d.property.done:return false
	var old=s
	s=d
	var good=d.phase<4 or (d.choice==book.answer and proof_ok())
	s=old
	return good
func read_data(path):
	var parser=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK:return null
	return parser.data
func save_to(path):
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify(s))
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if not ok:return false
	if FileAccess.file_exists(path) and valid(read_data(path)):
		if DirAccess.rename_absolute(path,path+".bak")!=OK:return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK
func restore(path):
	for suffix in ["",".bak"]:
		if not FileAccess.file_exists(path+suffix):continue
		var d=read_data(path+suffix)
		if valid(d):
			s=d
			return true
	return false
