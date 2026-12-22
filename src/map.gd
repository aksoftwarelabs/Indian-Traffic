extends Control
var game
var large=false
func _draw():
	var center=size/2
	var factor=size.x/120
	draw_rect(Rect2(Vector2.ZERO,size),Color("10202bee"))
	var ring=Vector2.ONE*47*factor
	draw_rect(Rect2(center-ring,ring*2),Color("3d515d"),false,11.8*factor)
	for axis in 2:
		var v=Vector2.RIGHT.rotated(axis*PI/2)
		draw_line(center-v*size.x/2,center+v*size.x/2,Color("3d515d"),factor*10.8)
		draw_dashed_line(center-v*size.x/2,center+v*size.x/2,Color("9a9d91"),1,6)
	var font=game.regular
	for region in [[-16,-16,14,10],[19,-15,20,8],[-17,16,16,8],[18,15,19,8]]:
		var d=Vector2(region[2],region[3])*factor
		draw_rect(Rect2(center+Vector2(region[0],region[1])*factor-d/2,d),Color("627881"))
	var target=game.route()
	var p=center+Vector2(game.player.position.x,game.player.position.z)*factor
	if target!="":
		var aim=game.loc(target)
		var dest=center+Vector2(aim.x,aim.z)*factor
		draw_dashed_line(p,dest,Color("ffbc66b0"),1.8,5)
		if not large:
			var delta=(dest-p).rotated(game.yaw).normalized()
			var tip=center+delta*68
			draw_colored_polygon([tip+delta*9,tip+delta.rotated(2.3)*8,tip+delta.rotated(-2.3)*8],Color("f9bd56"))
	for id in game.file.book.places:
		var entry=game.file.book.places[id]
		var main=target==id
		var pt=center+Vector2(entry[0],entry[1])*factor
		if main:draw_arc(pt,9,0,TAU,24,Color("ffbd55"),2)
		if main or (game.file.s.phase>=3 and id in ["chief","tea","clerk","owner","driver","terminal"]):
			draw_circle(pt,4 if main else 2.5,Color("ffbd55") if main else Color("fff4ce"))
		if large and id in ["chief","tea","clerk","cross"]:
			var label={"chief":"Station|थाना","tea":"Market|बाज़ार","clerk":"Yard|यार्ड","cross":"17"}[id]
			draw_string(font,pt+Vector2(-37,-18),game.t(label),HORIZONTAL_ALIGNMENT_CENTER,74,18)
	if not game.drive.riding:
		var car=game.drive.car.root.position
		var park=center+Vector2(car.x,car.z)*factor
		draw_rect(Rect2(park-Vector2(4,5),Vector2(8,10)),Color("59aaff"))
	var dir=Vector2.UP.rotated(-game.yaw)
	draw_colored_polygon([p+dir*10,p+dir.rotated(2.38)*8,p+dir.rotated(-2.38)*8],Color("7cf4ef"))
	draw_string(font,Vector2(9,19),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,15)
