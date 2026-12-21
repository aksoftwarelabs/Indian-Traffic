extends RefCounted
var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/property.json"))
func create(seed_value):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var a=rng.randi_range(0,data.contents.size()-1)
	var b=rng.randi_range(0,data.marks.size()-1)
	var answer=rng.randi_range(0,2)
	var claims=[]
	for i in 3:
		var distinct=posmod(i-answer,3)
		var x=(a+rng.randi_range(1,data.contents.size()-1))%data.contents.size() if distinct==1 else a
		var y=(b+rng.randi_range(1,data.marks.size()-1))%data.marks.size() if distinct==2 else b
		claims.append([x,y])
	return {"spot":data.spots[rng.randi_range(0,2)],"item":rng.randi_range(0,2),"proof":[a,b],"claims":claims,"seen":[],"examined":false,"done":false,"penalty":false}
func bounded(value,upper):
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and value==int(value) and value>=0 and value<upper
func valid(r):
	if r.is_empty():return true
	for key in ["spot","item","proof","claims","seen","examined","done","penalty"]:
		if not r.has(key):return false
	if r.spot not in data.spots or not bounded(r.item,3):return false
	if typeof(r.seen)!=TYPE_ARRAY or typeof(r.claims)!=TYPE_ARRAY or r.claims.size()!=3:return false
	for flag in [r.examined,r.done,r.penalty]:
		if typeof(flag)!=TYPE_BOOL:return false
	for id in r.seen:
		if id not in data.people:return false
	r.item=int(r.item)
	if typeof(r.proof)!=TYPE_ARRAY:return false
	for pair in [r.proof]+r.claims:
		if typeof(pair)!=TYPE_ARRAY or pair.size()!=2:return false
		if not bounded(pair[0],4) or not bounded(pair[1],4):return false
		pair[0]=int(pair[0])
		pair[1]=int(pair[1])
	return r.claims.count(r.proof)==1
func visit(r,id):
	if r.done:return
	if id==r.spot:r.examined=true
	elif r.examined and id in data.people and id not in r.seen:r.seen.append(id)
func resolve(s,index):
	var r=s.property
	if r.is_empty() or r.done or not r.examined or r.seen.size()!=3 or index not in range(3):return false
	if r.claims[index]!=r.proof:
		if not r.penalty:s.trust-=5
		r.penalty=true
		return false
	r.done=true
	s.xp+=10 if r.penalty else 25
	s.trust+=2 if r.penalty else 5
	return true
