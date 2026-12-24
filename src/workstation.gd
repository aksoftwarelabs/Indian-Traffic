extends RefCounted
# Keep source keys stable in saved reports while directing video work to a desk.
const TITLE="Station CCTV computer|थाने का CCTV कंप्यूटर"
const CAMERA="Pharmacy • Camera 03|मेडिकल स्टोर • कैमरा 03"

func at_desk(g):
	return not g.drive.riding and g.player.position.distance_to(g.loc("terminal"))<2.15

func video_lead(g,id):
	if id=="":return false
	if g.career.enabled:
		return not g.career.q.is_empty() and g.career.q.b==5 and id=="camera"
	if g.file.relief.active(g.file.s):return id=="camera"
	if g.on_story() and not g.file.season.ops.active(g.file.s):
		return g.file.season.current(g.file.s).get("video","")==id
	return false

func pharmacy(g):
	if g.file.s.phase!=3 or g.player.position.distance_to(g.loc("camera"))>=3.18:return
	g.sheet(CAMERA,"17-A    /    DVR     •     14 MAY",g.hud)
	g.label("The pharmacist offers an export of three clips. The recorder skipped part of the morning. Preserve the original times and review a copy at the station.|मेडिकल स्टोर वाले ने तीन क्लिप दीं। बीच की कुछ रिकॉर्डिंग गायब है। मूल समय सुरक्षित रखो और कॉपी थाने के कंप्यूटर पर देखो।",125,192,992,188,26)
	g.label("CAM 03      /      06:14 – 06:16      •      USB   C-03",126,403,998,61,24,g.GOLD,true)
	g.btn("Seal copy & mark station|कॉपी सील करें और थाना दिखाएँ" if not g.file.s.video_copy else "Mark station computer|थाने का कंप्यूटर दिखाएँ",126,512,869,79,secure.bind(g),true)

func secure(g):
	if g.file.s.phase!=3 or g.player.position.distance_to(g.loc("camera"))>=3.18:return
	g.file.s.video_copy=true
	g.checkpoint()
	g.set_route("terminal")

func ready(g):
	return at_desk(g) and (g.file.s.video_copy or "film" in g.file.s.cards) and g.file.s.phase>=3

func route(g):
	g.set_route("terminal" if g.file.s.video_copy or "film" in g.file.s.cards else "camera")

func open(g,id="terminal"):
	if not at_desk(g):return
	g.clear("computer")
	g.player.velocity=Vector3.ZERO
	g.avatar.visible=false
	g.cam.fov=39
	g.cam.position=Vector3(-10.87,1.46,-14.10)
	g.cam.look_at(Vector3(-10.66,1.27,-15.43))
	g.panel(716,-480,1250,1700,"081723fa",0)
	g.label("SURYANAGAR     /     17     •     OFFLINE",758,44,485,41,21,g.GOLD,true)
	g.label("Video archive|वीडियो रिकॉर्ड",758,96,488,75,43,g.WHITE,true)
	g.btn("Leave PC|उठें",758,605,457,67,g.hud)
	if video_lead(g,id):
		var source=g.file.book.places[id][2]
		if g.career.enabled:source="Bus • Boarding image|बस • बोर्डिंग की तस्वीर"
		elif g.file.relief.active(g.file.s):source="Exit scanner • 17-C|निकास स्कैनर • 17-C"
		else:source=g.file.season.current(g.file.s).title
		g.label(source,758,196,448,82,23,g.GREEN)
		g.label("Read the archived observation. Check the source clock before using its time.|दर्ज विवरण पढ़ो। समय इस्तेमाल करने से पहले कैमरे की घड़ी जाँचो।",758,280,455,155,22)
		g.btn("Open record|रिकॉर्ड खोलें",758,461,457,76,read_record.bind(g,id),true)
		return
	g.label(CAMERA,758,194,448,57,24,g.GREEN)
	if ready(g):
		g.label("USB   C-03     /     14 MAY\n06:14 – 06:16     •     3 CLIPS",758,253,457,102,23)
		g.btn("Review CCTV|CCTV देखें",758,372,457,77,g.exhibits.footage.bind(g),true)
	else:
		g.label("Collect the export at the pharmacy first.|पहले मेडिकल स्टोर से रिकॉर्डिंग की कॉपी लाओ।",758,249,454,112,22)
		g.btn("Locate pharmacy|मेडिकल स्टोर दिखाएँ",758,372,457,77,g.set_route.bind("camera"))
	if g.file.s.phase==3:g.btn("Other records|बाकी रिकॉर्ड",758,467,457,71,g.question.bind("terminal"))

func read_record(g,id):
	if not at_desk(g) or g.page!="computer" or not video_lead(g,id):return
	if g.career.enabled:g.career.visit(g,id)
	elif g.file.relief.active(g.file.s):
		if g.file.relief.visit(g.file.s.relief,id):
			g.checkpoint()
			g.file.relief.screen(g)
	else:g.file.season.inspect(g,id)
