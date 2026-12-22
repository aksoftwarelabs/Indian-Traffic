extends RefCounted
# The waveform and the nonverbal bell motif use the same timed envelope.
const pulses=[[0,5,21,32],[0,5,13,32],[0,5,21,32],[0,14,21,32]]
var player
func energy(i,t):
	var a=0.
	for n in pulses[i]:
		var dt=t-n/24.
		if dt>=0:a+=exp(-dt*13.)
	return a
func play(g,i):
	if not is_instance_valid(player):
		player=AudioStreamPlayer.new()
		g.sound.add_child(player)
	var w=AudioStreamWAV.new()
	w.mix_rate=22050
	w.format=AudioStreamWAV.FORMAT_16_BITS
	var buf=PackedByteArray()
	buf.resize(88200)
	for j in 44100:
		var t=j/22050.
		var value=0.
		for k in 4:
			var dt=t-pulses[i][k]/24.
			if dt<0 or dt>.54:continue
			var a=dt*TAU*[733,733,554,880][k]
			value+=(sin(a)+sin(a*2.013)*.36)*exp(-dt*13)
		buf.encode_s16(j*2,int(4410*value))
	w.data=buf
	player.stream=w
	player.play()
func stop():
	if is_instance_valid(player):player.stop()
