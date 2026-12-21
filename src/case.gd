extends RefCounted
signal changed
var book:Dictionary
var s:Dictionary
func _init(file="res://data/shift.json"):
	book=JSON.parse_string(FileAccess.get_file_as_string(file))
	reset(1)
func reset(level):
	s={"version":1,"case":book.id,"phase":0,"difficulty":level,"cards":[],"links":[],"hints":0,"trust":70,"integrity":100,"accuracy":100,"xp":0,"traffic":0,"faults":0,"choice":-1,"respect":false,"property":{}}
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
func proof_ok():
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
func submit(index):
	if s.phase!=5:return false
	if index!=book.finding:
		s.accuracy=maxi(0,s.accuracy-10)
		s.faults+=1
		changed.emit()
		return false
	s.xp+=maxi(25,s.accuracy-5*s.hints)+ (10 if "lab" in s.cards else 0)
	s.trust+=10
	advance()
	return true
func hint():
	if s.phase!=3:return ""
	s.hints=mini(3,s.hints+1)
	changed.emit()
	return book.hints[s.hints-1]
func valid(d):
	if typeof(d)!=TYPE_DICTIONARY:return false
	for k in s:
		if not d.has(k):return false
		if typeof(s[k]) in [TYPE_INT,TYPE_FLOAT]:
			if typeof(d[k]) not in [TYPE_INT,TYPE_FLOAT] or int(d[k])!=d[k]:return false
			d[k]=int(d[k])
		elif typeof(s[k])!=typeof(d[k]):return false
	if d.version!=1 or d.case!=book.id or d.phase not in range(7) or d.difficulty not in range(3) or d.hints not in range(4):return false
	if d.choice < -1 or d.choice>=book.suspects.size():return false
	for id in d.cards:
		if typeof(id)!=TYPE_STRING or id not in book.evidence:return false
	for key in d.links:
		if typeof(key)!=TYPE_STRING:return false
		var p=key.split("~")
		if p.size()!=2 or p[0] not in d.cards or p[1] not in d.cards or p[0]>=p[1]:return false
	if d.phase>=3 and "bike" not in d.cards:return false
	if not d.property.is_empty():
		if d.phase!=6 or not preload("res://src/property.gd").new().valid(d.property):return false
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
