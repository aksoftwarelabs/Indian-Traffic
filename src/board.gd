extends Control
var game
var points={}
func _draw():
	for k in game.file.s.links:
		var pair=k.split("~")
		if points.has(pair[0]) and points.has(pair[1]):
			var a=points[pair[0]]
			var b=points[pair[1]]
			var mid=(a+b)/2
			if a.y==b.y:mid.y+=24 if a.y<300 else -24
			draw_polyline([a,mid,b],Color("efab55"),3,true)
			for p in [a,mid,b]:draw_circle(p,4,Color("ffcd81"))
