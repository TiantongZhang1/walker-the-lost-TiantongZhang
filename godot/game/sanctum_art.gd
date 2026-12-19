extends Node2D
## The hall and its entrance share the same sun and the same brass inlay.
## Kept behind the controls and actors, including the rotating 3D relic.
@export var title_screen := false

const INK := Color("0b0c19")
const BRASS := Color("ad784d")
const GOLD := Color("ffe0a2")
const EMBER := Color("ff8e38")


func _ready() -> void:
	if not title_screen:
		return
	var rows := get_node(^"../Rows") as VBoxContainer
	for item in rows.get_children():
		if item is Label:
			item.add_theme_color_override("font_color", GOLD)
			item.add_theme_color_override("font_outline_color", INK)
			item.add_theme_constant_override("outline_size", 3)
		if item is Button:
			for state in ["normal","focus","hover","pressed"]:
				var style := StyleBoxFlat.new()
				style.set_border_width_all(1)
				style.set_corner_radius_all(3)
				style.border_color = BRASS if state == "normal" else GOLD
				style.bg_color = Color("101425ed") if state == "normal" else Color("663347")
				style.draw_center = state != "focus"
				style.content_margin_top = 3.0
				style.content_margin_bottom = 3.0
				item.add_theme_stylebox_override(state, style)
			item.add_theme_color_override("font_color", Color("e2c39d"))
			item.add_theme_color_override("font_focus_color", Color("fff2c4"))


func _rect(x: int, y: int, w: int, h: int, c: Color) -> void:
	draw_rect(Rect2(x,y,w,h), c)


func _gem(x: int, y: int, w: int, h: int, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x-w,y),Vector2(x,y-h),
		Vector2(x+w,y),Vector2(x,y+h)]),c)


func _glow(x: int, y: int, size: int, c: Color) -> void:
	for j in range(1,21):
		draw_circle(Vector2(x,y),size*j/20.0,Color(c,0.072*(21-j)/20.0))


func _sigil(x: int, y: int, r: int) -> void:
	var at := Vector2(x,y)
	draw_arc(at,r,0,TAU,84,BRASS,1)
	draw_arc(at,r-5,0,TAU,84,BRASS,1)
	for i in 24:
		var n := Vector2.from_angle(i*TAU/24)
		draw_line(at+n*(r-9),at+n*(r+5 if i%3 else r+14),BRASS,1)
	_gem(x,y,9,r-6,GOLD)
	_gem(x,y,r-10,7,GOLD)
	_gem(x,y,6,12,INK)
	_gem(x,y,3,6,EMBER)


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7270
	var horizon := Color("457589") if title_screen else Color("643038")
	for i in range(0,360,3):
		_rect(0,i,640,3,INK.lerp(horizon,maxf(0,1.0-absf(i-183)/168.0)))
	for i in 195:
		_rect(rng.randi_range(0,640),rng.randi_range(0,244),1,1,Color(GOLD,rng.randf_range(0.2,0.65)))
	if title_screen:
		_title(rng)
	else:
		_hall(rng)


func _title(rng: RandomNumberGenerator) -> void:
	_glow(510,111,119,Color("71b8c4"))
	draw_circle(Vector2(510,111),42,Color("c9ecdf"))
	draw_circle(Vector2(499,104),38,Color("548394"))
	for i in 2:
		for x in range(-12,650,17+i*9):
			var y := rng.randi_range(126,183)+i*48
			var c := Color("26465b") if i==0 else Color("18273d")
			_rect(x,y,19,310-y,c)
			if rng.randf()<0.6:
				_gem(x+9,y,12,rng.randi_range(22,62),c)
			else:
				for k in 4:
					_rect(x+k*5,y-5,3,6,c)
			for j in rng.randi_range(1,4):
				_rect(x+4+(j%2)*8,y+6+j*6,2,4,BRASS)
	for i in range(0,136,2):
		_rect(0,224+i,640,2,Color(INK,minf(1,i/43.0)))
	for side: int in [-1,1]:
		for x in range(320):
			var h := roundi(246-sqrt(246.0*246.0-pow(maxi(0,x-75),2)))
			_rect(320+side*x,0,1,h+8,INK)
			_rect(320+side*x,h+5,1,1,BRASS)
		for j in 3:
			var px := 320+side*(270+20*j)
			_rect(px-11,0,22,360,INK)
			_rect(px-8,0,4,360,Color("202133"))
			for y in [48,58,249,256]:
				_rect(px-13,y,27,5,Color("282334"))
				_rect(px-13,y,27,1,BRASS)
		var x := 320+side*159
		_rect(x,0,1,101,BRASS)
		_gem(x,107,6,14,INK)
		_gem(x,107,3,9,GOLD)
		_glow(x,107,36,EMBER)
		_rect(320+side*113,104,1,148,BRASS)
		for y in [100,256]:
			_gem(320+side*113,y,4,7,GOLD)
	_rect(209,83,223,193,Color("090c1ae6"))
	for i in range(0,24):
		_rect(209+i,83-i,223-2*i,1,Color("090c1ae6"))
	_glow(320,53,54,EMBER)
	_sigil(320,51,22)
	_glow(92,158,81,EMBER)
	for i in 8:
		_rect(56-i*2,229+5*i,72+4*i,6,INK)
		_rect(56-i*2,229+5*i,72+4*i,1,BRASS.darkened(i*0.1))
	for i in 50:
		_rect(rng.randi_range(70,570),rng.randi_range(278,350),1,2,BRASS)
	_rect(238,298,165,1,BRASS)
	_gem(320,298,8,4,GOLD)


func _hall(rng: RandomNumberGenerator) -> void:
	# Soft light beyond the arcade, with a quiet band behind the E prompts.
	for x in range(0,700,112):
		_rect(x-13,0,26,260,INK)
		_rect(x-9,0,16,260,Color("352031"))
		_rect(x-9,0,2,260,Color("673e39"))
		for y in [69,77,181,189,244]:
			_rect(x-17,y,34,6,INK)
			_rect(x-17,y,34,1,BRASS)
		for i in range(-56,56):
			var h := roundi(92-sqrt(3136.0-i*i))
			_rect(x+56+i,0,1,h,INK)
			_rect(x+56+i,h,1,2,BRASS)
		var dx := x+56
		_rect(dx-19,39,38,95,Color("38172a"))
		_gem(dx,134,19,17,Color("38172a"))
		_gem(dx,113,9,22,BRASS)
		_gem(dx,113,5,16,INK)
		_gem(dx,113,2,6,GOLD)
		for i in [-16,16]:
			_rect(dx+i,40,1,92,BRASS)
		_rect(x,0,1,134,BRASS)
		_gem(x,138,7,13,INK)
		_gem(x,138,4,9,GOLD)
		_glow(x,138,55,EMBER)
	_rect(262,0,149,195,Color("231623"))
	for x in [262,405]:
		_rect(x,0,5,216,INK)
		_rect(x+2,0,1,205,BRASS)
	_glow(336,116,110,EMBER)
	_sigil(336,116,49)
	_glow(336,246,98,EMBER)
	for i in range(0,68,2):
		_rect(0,192+i,640,2,Color(INK,0.56-i/140.0))
	for i in 75:
		_rect(rng.randi_range(230,440),rng.randi_range(150,254),1,1,BRASS)
	for i in range(0,98,14):
		for x in range(-34 if i%28 else 0,640,68):
			_rect(x,262+i,67,13,Color("3c2530").darkened(i/117.0))
			_rect(x,262+i,65,1,Color("61403f").darkened(i/115.0))
	_rect(0,260,640,2,GOLD)
	for x in [55,584]:
		draw_circle(Vector2(x,216),20,BRASS)
		draw_circle(Vector2(x,216),16,INK)
		_rect(x-19,216,38,44,BRASS)
		_rect(x-16,216,32,44,INK)
		_gem(x,195,4,8,GOLD)
	_rect(39,216,32,44,Color("231623"))
	_rect(39,224,32,4,BRASS)
	_rect(39,248,32,4,BRASS)

