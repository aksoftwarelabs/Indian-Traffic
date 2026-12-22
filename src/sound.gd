extends Node
var voices={}
func _ready():
	make("whistle",.64,1860,0.27)
	make("step",.16,93,.12)
	make("radio",.21,640,.14)
	make("click",.095,370,.125)
	make("horn",.46,395,.094)
	make("motor",1.,56,.093)
func make(key,duration,hz,gain):
	var player=AudioStreamPlayer.new()
	var wave=AudioStreamWAV.new()
	wave.mix_rate=22050
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	var bytes=PackedByteArray()
	var count=int(duration*wave.mix_rate)
	bytes.resize(count*2)
	for i in count:
		var t=float(i)/wave.mix_rate
		var f=t*hz*TAU
		var y=sin(f)+sin(f*1.013)*.48
		if key=="step":y=(randf_range(-.7,.7)+sin(f))*exp(-24*t)
		if key=="radio":y=sin(f*(1 if t<.12 else 1.4))+randf_range(-.22,.22)
		if key=="whistle":y=sin(f+sin(67*t)*2.2)*(.82+.17*sin(252*t))
		if key=="horn":y=sin(f)+.64*sin(f*1.242)
		if key=="motor":
			y=sin(f)+.58*sin(2*f+.3*sin(t*TAU*3))+.28*sin(4*f)+.12*sin(7*f)
			bytes.encode_s16(2*i,int(y*gain*32767))
			continue
		y*=gain*minf(1,t*75)*minf(1,(duration-t)*16)
		bytes.encode_s16(2*i,int(y*32767))
	if key=="motor":
		wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wave.loop_end=count
	wave.data=bytes
	player.stream=wave
	add_child(player)
	voices[key]=player
func play(key):
	voices[key].play()
func silence():
	for voice in voices.values():
		voice.stop()
func _exit_tree():
	silence()
