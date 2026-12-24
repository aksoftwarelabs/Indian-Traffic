extends RefCounted
# Each specialization has its own deterministic work stream. Persist progress, not a growing list of generated records.
const PATHS=6
const SITES=["store","clinic","bus","rail","archive","tea","clerk","owner","camera","terminal","eastgate","westbay","depot","northtoll"]
const STOPS=["clinic","bus","rail","archive","store","eastgate","westbay","depot","northtoll"]
const PAINT=["Indigo|नीला","Ivory|सफ़ेद","Ochre|पीला","Maroon|मैरून","Silver|चाँदी","Green|हरा"]
const MARK=["Patched door|दरवाज़े पर पैबंद","Bent rack|मुड़ी रेलिंग","Split bumper|टूटा बंपर","Black mirror|काला शीशा","Spare wheel|अतिरिक्त पहिया","Taped window|शीशे पर टेप"]
const NAMES=["Tara|तारा","Parvez|परवेज़","Vijay|विजय","Seema|सीमा","Satish|सतीश","Rupa|रूपा","Sahil|साहिल","Imran|इमरान","Asha|आशा","Nirmal|निर्मल"]
const RANK_XP=[0,400,1300,3400,8300,17500]
const RANK_CASES=[0,5,15,36,90,180]
const STARS=[0,5,20,60,150,350]
var travellers=JSON.parse_string(FileAccess.get_file_as_string("res://data/travellers.json"))
var paths=JSON.parse_string(FileAccess.get_file_as_string("res://data/careers.json"))
func profile(seed_id):
	var p={"v":1,"seed":seed_id,"branch":-1,"rank":0,"xp":0,"clock":0,"trust":75,"integrity":85,"streak":0,"best":0,"history":[],"jobs":[]}
	for i in PATHS:p.jobs.append(job(0,0,0))
	return p
func job(done,stars,xp):
	return {"done":done,"stars":stars,"xp":xp,"step":0,"errors":0,"tips":0,"strikes":0,"seconds":0,"tags":[],"signal":0}
func total(p):
	var n=0
	for w in p.jobs:n+=w.done
	return n
func level(w):
	var tier=0
	while tier<5 and w.stars>=STARS[tier+1]:tier+=1
	return tier
func shuffled(a,rng):
	var b=a.duplicate()
	for i in range(b.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var tmp=b[i]
		b[i]=b[j]
		b[j]=tmp
	return b
func generate(p,b):
	var w=p.jobs[b]
	var rng=RandomNumberGenerator.new()
	rng.seed=int(p.seed)+b*32452843+w.done*49999
	var tier=level(w)
	var major=w.done%6==5
	var high=major or tier>=2
	var sites=shuffled(SITES,rng)
	var stops=shuffled(STOPS,rng)
	var q={"n":w.done+1,"b":b,"level":tier,"major":major,"light":rng.randi_range(0,2),"who":NAMES[rng.randi_range(0,9)],"title":paths[b].cases[(w.done+int(p.seed)%6+b)%6],"places":[],"notes":[],"choices":[],"solution":-1,"targets":[],"seals":[],"label":"","final":""}
	var num=rng.randi_range(120,899)
	match b:
		0:
			q.places=["cross"]
			q.first=rng.randi_range(0,1)
			q.quota=[rng.randi_range(3,5),rng.randi_range(3,5)]
			q.quota[q.first]+=int(high)
			q.label=["East / West first|पहले पूर्व / पश्चिम","North / South first|पहले उत्तर / दक्षिण"][q.first]
			q.notes=[q.label]
			q.final="The junction is clear. Signal control returned to the city team.|चौराहा खुल गया। सिग्नल नगर टीम को सौंप दिया।"
		1:
			var colors=shuffled(PAINT,rng)
			var marks=shuffled(MARK,rng)
			sites.erase("depot")
			q.places=sites.slice(0,3 if high else 2)
			q.fleet=[]
			q.has_bay=high
			q.notes=[colors[0],marks[0]]
			var rows=[[0,0,0],[0,1,0],[1,0,0]]
			if high:
				q.notes.append("Bay %d"%num+"|बे %d"%num)
				rows.append([0,0,1])
			for row in shuffled(rows,rng):
				q.fleet.append([PAINT.find(colors[row[0]]),MARK.find(marks[row[1]]),num+row[2] if high else num+q.fleet.size()])
				var label=""
				for lang in 2:
					if lang:label+="|"
					label+=colors[row[0]].split("|")[lang]+"  /  "+marks[row[1]].split("|")[lang]
					if high:label+=("  /  Bay " if not lang else "  /  बे ")+str(num+row[2])
				q.choices.append(label)
				if row==[0,0,0]:q.solution=q.choices.size()-1
			q.places.append("depot")
			q.notes.append("Inspection authorized at the depot.|डिपो में जाँच की अनुमति मिली।")
			q.label="Which vehicle warrants inspection?|किस गाड़ी की जाँच बनती है?"
			q.final="The vehicle is preserved. The inquiry into who drove it remains open.|गाड़ी सुरक्षित है। चालक की पहचान की जाँच जारी है।"
		2:
			var amount=50*rng.randi_range(8,95)
			var credit=25*rng.randi_range(1,int(amount/50.))
			var ref="TX-"+str(num)
			var wrong="TX-"+str(num+10)
			q.places=[sites[0],"terminal",sites[1]]
			if "terminal" in sites.slice(0,2):q.places=sites.slice(0,3)
			q.notes=[("One purchase • ₹%d • %s|एक खरीद • ₹%d • %s")%[amount,ref,amount,ref],("Posted twice • %s    /    Cancelled • %s|दो बार कटा • %s    /    रद्द • %s")%[ref,wrong,ref,wrong],("Returned against duplicate • ₹%d|दूसरी कटौती से वापसी • ₹%d")%[credit,credit]]
			if high:
				q.places.append(sites[3] if sites[3] not in q.places else sites[4])
				var extra=5*rng.randi_range(1,4)
				q.notes.append(("Additional return • ₹%d|अतिरिक्त वापसी • ₹%d")%[extra,extra])
				credit+=extra
			var expected=ref+"     ₹"+str(amount-credit)
			q.choices=shuffled([expected,wrong+"     ₹"+str(amount-credit),ref+"     ₹"+str(amount),ref+"     ₹"+str(2*amount-credit)],rng)
			q.solution=q.choices.find(expected)
			q.label="Which reference and net excess?|कौन सा नंबर और कितनी अतिरिक्त कटौती?"
			q.final="The duplicate and net loss are documented for restitution.|दोहरी कटौती और असली नुकसान वापसी के लिए दर्ज हैं।"
		3:
			q.places=stops.slice(0,4 if high else 3)
			q.notes.append("Call sign • S-%d|कॉल संकेत • S-%d"%[num,num])
			q.notes.append("Medic aboard. Preserve the handover code.|चिकित्सक साथ हैं। सुपुर्दगी का कोड याद रखो।")
			if high:q.notes.append("Diversion cleared. Confirm the destination.|डायवर्ज़न खुल गया। मंज़िल जाँचो।")
			q.notes.append("Recipient waiting. Confirm the original call sign.|टीम इंतज़ार कर रही है। पहला संकेत मिलाओ।")
			q.choices=shuffled(["S-"+str(num),"S-"+str(num+1),"S-"+str(num-10)],rng)
			q.solution=q.choices.find("S-"+str(num))
			q.label="Confirm the handover code|सुपुर्दगी का संकेत चुनो"
			q.final="The receiving team confirmed a safe handover.|टीम ने सुरक्षित सुपुर्दगी की पुष्टि की।"
		4:
			q.places=["archive","terminal","rail"]
			var prefix="W"+str(rng.randi_range(2,8))
			var count=5 if high else 3
			for i in count:q.targets.append(prefix+"-"+str(num+i))
			q.seals=q.targets.duplicate()
			q.seals.append(prefix+"-"+str(num-1))
			q.seals.append(prefix+"-"+str(num+count))
			while q.seals.size()<8:q.seals.append("K"+str(q.seals.size())+"-"+str(num+rng.randi_range(0,count-1)))
			q.seals=shuffled(q.seals,rng)
			q.label="%s  /  %d – %d"%[prefix,num,num+count-1]
			q.notes=["Seals %d to %d|सील %d से %d"%[num,num+count-1,num,num+count-1],"Only lot %s|केवल लॉट %s"%[prefix,prefix],q.label]
			q.final="All authorized frames were sealed and logged. Other cargo remained untouched.|सभी अधिकृत फ्रेम सीलबंद दर्ज हुए। बाकी माल सुरक्षित रहा।"
		5:
			var t=rng.randi_range(390,1300)
			var offset=rng.randi_range(3,14)*(-1 if rng.randi_range(0,1) else 1)
			var delay=0
			var x=shuffled([t-17,t,t+19],rng)
			q.places=["camera","bus","terminal"]
			q.notes=["Boarding image • %s|बस में चढ़ते हुए • %s"%[hhmm(t+offset),hhmm(t+offset)],("Camera fast by %d min|कैमरा %d मिनट आगे" if offset>0 else "Camera slow by %d min|कैमरा %d मिनट पीछे")%[abs(offset),abs(offset)],"All services departed on time.|सभी बसें समय पर चलीं।"]
			if high:
				var stall=rng.randi_range(2,6)
				delay=stall
				x=shuffled([t-stall-17,t-stall,t-stall+19],rng)
				q.notes[2]="All services ran %d min late.|सभी बसें %d मिनट देर से चलीं।"%[stall,stall]
			for j in 3:
				q.choices.append(hhmm(x[j]))
				if x[j]==t-delay:q.solution=j
			q.final_site=stops[q.solution]
			q.destinations=stops.slice(0,3)
			# Append draws only. Existing itineraries must survive a checkpoint upgrade.
			var bags=shuffled([0,1,2,3],rng)
			var counters=shuffled([0,1,2,3,4,5],rng)
			var stub=rng.randi_range(12,87)
			q.lead=[bags[0],stub,counters[0]]
			q.people=shuffled([q.lead.duplicate(),[bags[0],stub+1,counters[0]],[bags[1],stub,counters[1]]],rng)
			if high:
				# Keep exactly one complete match, now requiring a counter check.
				q.people=shuffled([q.lead.duplicate(),[bags[0],stub,counters[1]],[bags[1],stub+1,counters[0]]],rng)
			q.shirts=shuffled(["167c79","496853","e8c9a1","ac4340","476275"],rng)
			q.consent=rng.randi_range(0,2)
			q.account=paths[b].cases.find(q.title)
			q.label="Select the scheduled departure|निर्धारित प्रस्थान समय चुनो"
			q.final="The traveller was found safe. The family received a welfare update.|यात्री सुरक्षित मिला। परिवार को खबर दी गई।"
	return q
func hhmm(t):
	return "%02d:%02d"%[int(t/60.),t%60]
func limit(q):
	return q.places.size()+int(q.b==5)
func destination(q,w):
	if w.step<q.places.size():return q.places[w.step]
	if q.b==5:return q.final_site
	return ""
func valid(p):
	if typeof(p)!=TYPE_DICTIONARY:return false
	if p.is_empty():return true
	for k in ["v","seed","branch","rank","xp","clock","trust","integrity","streak","best"]:
		if not numeric(p,k,-1 if k=="branch" else 0):return false
	if p.v!=1 or p.branch>=PATHS or p.rank>5 or p.trust>100 or p.integrity>100 or p.streak>p.best:return false
	if typeof(p.get("jobs"))!=TYPE_ARRAY or p.jobs.size()!=PATHS or typeof(p.get("history"))!=TYPE_ARRAY or p.history.size()>12:return false
	var xp=0
	for b in PATHS:
		var w=p.jobs[b]
		if typeof(w)!=TYPE_DICTIONARY:return false
		for k in job(0,0,0):
			if k!="tags" and not numeric(w,k,0):return false
		if w.has("interviews") and (b!=5 or w.signal!=2 or not numeric(w,"interviews",0) or w.interviews>63):return false
		if b==5 and w.step>3:return false
		if b!=0 and w.signal and (b!=5 or w.signal!=2 or w.step!=3):return false
		if w.stars>w.done or w.tips>3 or w.signal>2 or typeof(w.get("tags"))!=TYPE_ARRAY:return false
		var q=generate(p,b)
		if w.step>limit(q) or (b in [0,4] and w.step>=q.places.size()):return false
		if (b!=4 or w.step!=2) and not w.tags.is_empty():return false
		if not w.tags.is_empty() and w.tags.size()>=q.targets.size():return false
		for key in w.tags:
			if key not in q.targets or w.tags.count(key)!=1:return false
		xp+=w.xp
	for entry in p.history:
		if typeof(entry)!=TYPE_ARRAY or entry.size()!=4:return false
		for i in 4:
			if typeof(entry[i]) not in [TYPE_FLOAT,TYPE_INT] or int(entry[i])!=entry[i] or entry[i]<0:return false
			entry[i]=int(entry[i])
		if entry[0]>=6 or entry[2]>100:return false
	return xp==p.xp and p.rank<=5 and total(p)>=RANK_CASES[p.rank] and p.xp>=RANK_XP[p.rank]
func numeric(obj,k,minimum):
	var n=obj.get(k)
	if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or int(n)!=n or n<minimum or n>9007199254740991:return false
	obj[k]=int(n)
	return true
func close_job(p,q,grade=100):
	var b=q.b
	var w=p.jobs[b]
	if p.branch!=b or w.done+1!=q.n or w.step!=limit(q):return {}
	var charge=maxi(0,w.tips-int(p.rank>0))
	var score=clampi(grade-9*w.errors-3*charge-4*w.strikes,0,100)
	var xp=maxi(15,score+5*q.level+(30 if q.major else 0))
	var prev=p.rank
	var star=score>=85
	p.streak=p.streak+1 if star else 0
	p.best=maxi(p.best,p.streak)
	p.xp+=xp
	p.trust=clampi(p.trust+(2 if star else 1 if score>=65 else -3),0,100)
	p.integrity=clampi(p.integrity+(1 if not w.errors else -mini(3,w.errors)),0,100)
	p.history.push_front([b,q.n,score,xp])
	if p.history.size()>12:p.history.pop_back()
	p.jobs[b]=job(w.done+1,w.stars+int(star),w.xp+xp)
	while p.rank<5 and total(p)>=RANK_CASES[p.rank+1] and p.xp>=RANK_XP[p.rank+1] and p.trust>=60+p.rank*3 and p.integrity>=65+p.rank*4:
		p.rank+=1
	return {"score":score,"xp":xp,"promoted":prev!=p.rank,"star":star,"mastery":level(p.jobs[b])>q.level}
