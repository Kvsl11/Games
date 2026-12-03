extends Node2D
## Detalhes vivos do chão: tufos de grama ao vento, poças que refletem a lua,
## folhas caídas e manchas de sangue. Desenha só o que está na tela (leve no celular).

const D = preload("res://scripts/rpg/data.gd")

var tufts: Array = []     # [pos, altura, cor, fase]
var puddles: Array = []   # [pos, raio]
var leaves: Array = []    # [pos, ângulo, cor]
var stains: Array = []    # [pos, raio]
var t := 0.0
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.seed = 4242
	var dens := {"cemiterio": 0.0006, "floresta": 0.0006, "mansao": 0.0008, "bairro": 0.00015, "praca": 0.0001, "catedral": 0.0003}
	for key in dens:
		var r: Rect2 = D.DISTRICTS[key]["rect"]
		var n := int(r.get_area() * dens[key])
		for i in n:
			var p := Vector2(rng.randf_range(r.position.x, r.end.x), rng.randf_range(r.position.y, r.end.y))
			var g := rng.randf_range(0.0, 1.0)
			var col := Color(0.16 + g * 0.08, 0.22 + g * 0.1, 0.1 + g * 0.04)
			if key == "cemiterio":
				col = Color(0.26 + g * 0.06, 0.24 + g * 0.05, 0.12)
			if _in_lake(p):
				continue
			tufts.append([p, rng.randf_range(10, 22), col, rng.randf() * TAU])
	for i in 70:
		var pp := Vector2(rng.randf_range(250, 3750), rng.randf_range(250, 3350))
		if not _in_lake(pp):
			puddles.append([pp, rng.randf_range(18, 46)])
	for i in 420:
		var r2: Rect2 = D.DISTRICTS[["floresta", "cemiterio", "mansao", "bairro"][rng.randi() % 4]]["rect"]
		var lc: Color = [Color(0.45, 0.18, 0.08), Color(0.35, 0.25, 0.1), Color(0.5, 0.1, 0.08)][rng.randi() % 3]
		var lp := Vector2(rng.randf_range(r2.position.x, r2.end.x), rng.randf_range(r2.position.y, r2.end.y))
		if not _in_lake(lp):
			leaves.append([lp, rng.randf() * TAU, lc])
	for i in 40:
		stains.append([Vector2(rng.randf_range(300, 3700), rng.randf_range(300, 3300)), rng.randf_range(8, 22)])


func _in_lake(p: Vector2) -> bool:
	for lake in D.LAKES:
		if ((p - (lake[0] as Vector2)) / Vector2(float(lake[1]), float(lake[2]))).length() < 1.15:
			return true
	return false


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _view() -> Rect2:
	var inv := get_viewport().get_canvas_transform().affine_inverse()
	# cobre a tela e a área do minimapa ao vivo
	return Rect2(inv * Vector2(-300, -500), Vector2(1880, 1720))


func _draw() -> void:
	var v := _view()
	var moon := 0.5 + 0.5 * sin(t * 0.7)
	for p in puddles:
		var c: Vector2 = p[0]
		if not v.has_point(c):
			continue
		var r: float = p[1]
		_ellipse(c, r, r * 0.42, Color(0.04, 0.05, 0.09, 0.55))
		_ellipse(c + Vector2(-r * 0.2, -r * 0.06), r * 0.55, r * 0.14, Color(0.55, 0.6, 0.8, 0.10 + 0.06 * moon))
		# anéis da chuva caindo na poça
		var k := fmod(t * 0.9 + c.x * 0.01, 1.0)
		draw_arc(c + Vector2(r * 0.2, 0), r * 0.3 * k, 0, TAU, 14, Color(0.7, 0.75, 0.9, 0.25 * (1.0 - k)), 1.0)
	for s in stains:
		var c2: Vector2 = s[0]
		if v.has_point(c2):
			_ellipse(c2, s[1], s[1] * 0.5, Color(0.25, 0.02, 0.03, 0.45))
			_ellipse(c2 + Vector2(s[1] * 0.8, 3), s[1] * 0.3, s[1] * 0.15, Color(0.25, 0.02, 0.03, 0.4))
	for l in leaves:
		var c3: Vector2 = l[0]
		if v.has_point(c3):
			var d := Vector2.from_angle(l[1]) * 4.0
			draw_line(c3 - d, c3 + d, l[2], 3.0)
	# grama: cada tufo tem 4 folhas que balançam com rajadas de vento
	var gust := 0.6 + 0.4 * sin(t * 0.35)
	for tf in tufts:
		var base: Vector2 = tf[0]
		if not v.has_point(base):
			continue
		var h: float = tf[1]
		var col: Color = tf[2]
		var sway := sin(t * 1.8 + base.x * 0.015 + base.y * 0.01) * h * 0.35 * gust
		for k2 in 4:
			var off := (k2 - 1.5) * 3.0
			var tip := base + Vector2(off * 1.6 + sway * (0.7 + k2 * 0.15), -h * (0.75 + 0.1 * k2))
			draw_line(base + Vector2(off, 0), tip, col.lightened(k2 * 0.05), 1.5, true)


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 14:
		var a := TAU * i / 14.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
