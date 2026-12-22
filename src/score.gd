extends AudioStreamPlayer
# Four bars of sustained fifths under a sparse picked motif, mixed once on first load.
const RATE=12000
const MELODY=[62,-1,69,70,-1,65,-1,64,62,-1,57,-1,60,64,65,-1,58,-1,65,-1,69,67,64,-1,57,-1,64,65,-1,61,-1,-1]
var enabled=true
func _ready():
	var track=AudioStreamWAV.new()
	track.mix_rate=RATE
	track.format=AudioStreamWAV.FORMAT_16_BITS
	var bytes=PackedByteArray()
	var length=RATE*16
	bytes.resize(length*2)
	for bar in 4:
		var base=TAU*[73.416,65.406,58.27,55.0][bar]
		for beat in 8:
			var note=MELODY[bar*8+beat]
			var tone=TAU*440*pow(2.,(note-69.)/12.)
			for j in RATE/2:
				var t=j/float(RATE)
				var local=t+beat*.5
				var pulse=base*local
				var pad=(sin(pulse)+.42*sin(pulse*1.502)+.19*sin(pulse*2.006))*sin(PI*local/4.)
				var pick=0.
				if note>0:
					var a=t*tone
					pick=(sin(a)+.38*sin(2.012*a)+.2*sin(3.01*a))*exp(-8*t)*minf(1.,t*230)*minf(1.,(.5-t)*50)
				var bass=sin(TAU*46*t+3*(1-exp(-28*t)))*exp(-12*t) if beat in [0,3,6] else 0.
				bytes.encode_s16(((bar*8+beat)*6000+j)*2,int(pad*2860+pick*4240+bass*4500))
	track.loop_mode=AudioStreamWAV.LOOP_FORWARD
	track.loop_end=length
	track.data=bytes
	stream=track
	volume_db=-9.
func set_scene(page):
	if DisplayServer.get_name()=="headless":return
	if not enabled or page not in ["menu","intro","hearing","shed","shed_zoom","recovery","van"]:
		if playing:stop()
		return
	if not playing:play()
func _exit_tree():
	stop()
