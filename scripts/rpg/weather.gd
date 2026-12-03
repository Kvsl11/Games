extends Node2D
## Clima e vida no cenário (em coordenadas de tela): chuva, névoa, cinzas, morcegos e corvos.

var world
var t := 0.0
var drops: Array = []     # [x, y, velocidade, comprimento]
var motes: Array = []     # cinzas/folhas: [x, y, fase, tamanho]
var flyers: Array = []    # morcegos/corvos: {pos, vel, flap, size, life}
var fogs: Array = []      # [x, y, raio, velocidade, alpha]
var rng := RandomNumberGenerator.new()
var next_flock := 3.0
var lightning := 0.0
var next_lightning := 12.0
var fog_tex: GradientTexture2D


func _ready() -> void:
	rng.randomize()
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	fog_tex = GradientTexture2D.new()
	fog_tex.gradient = g
	fog_tex.fill = GradientTexture2D.FILL_RADIAL
	fog_tex.fill_from = Vector2(0.5, 0.5)
	fog_tex.fill_to = Vector2(1.0, 0.5)
	fog_tex.width = 128
	fog_tex.height = 128
	for i in 140:
		drops.append([rng.randf_range(0, 1400), rng.randf_range(-720, 720), rng.randf_range(700, 1000), rng.randf_range(10, 22)])
	for i in 40:
		motes.append([rng.randf_range(0, 1280), rng.randf_range(0, 720), rng.randf() * TAU, rng.randf_range(1.0, 2.5)])
	for i in 7:
		fogs.append([rng.randf_range(-200, 1400), rng.randf_range(80, 680), rng.randf_range(160, 320), rng.randf_range(8, 22), rng.randf_range(0.04, 0.08)])


func _process(delta: float) -> void:
	t += delta
	var cam_shift := Vector2.ZERO
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		cam_shift = cam.get_screen_center_position()
	for d in drops:
		d[1] += d[2] * delta
		d[0] -= d[2] * 0.25 * delta
		if d[1] > 740:
			d[1] = rng.randf_range(-60, -10)
			d[0] = rng.randf_range(0, 1500)
	for m in motes:
		m[1] += 18.0 * delta
		m[0] += sin(t + m[2]) * 12.0 * delta
		if m[1] > 730:
			m[1] = -10
			m[0] = rng.randf_range(0, 1280)
	for f in fogs:
		f[0] += f[3] * delta
		if f[0] - f[2] > 1400:
			f[0] = -f[2] - 100
			f[1] = rng.randf_range(80, 680)
	next_flock -= delta
	if next_flock <= 0.0:
		next_flock = rng.randf_range(6.0, 14.0)
		var from_left := rng.randf() < 0.5
		var y := rng.randf_range(60, 300)
		var bats := rng.randf() < 0.6
		for i in rng.randi_range(4, 9):
			flyers.append({"pos": Vector2(-40 - i * 30 if from_left else 1320 + i * 30, y + rng.randf_range(-40, 40)),
				"vel": Vector2((1.0 if from_left else -1.0) * rng.randf_range(180, 260), rng.randf_range(-20, 20)),
				"flap": rng.randf() * 6.0, "size": rng.randf_range(6, 11) * (1.0 if bats else 1.3), "bat": bats, "life": 9.0})
	for f in flyers:
		f["pos"] += f["vel"] * delta + Vector2(0, sin(t * 3.0 + f["flap"]) * 0.6)
		f["flap"] += delta * (24.0 if f["bat"] else 12.0)
		f["life"] -= delta
	flyers = flyers.filter(func(f): return f["life"] > 0.0)
	next_lightning -= delta
	if next_lightning <= 0.0:
		next_lightning = rng.randf_range(14.0, 30.0)
		lightning = 1.0
		if world != null:
			world.sfx("thunder")
	lightning = maxf(0.0, lightning - delta * 2.5)
	queue_redraw()


func _draw() -> void:
	# névoa baixa atravessando a tela
	for f in fogs:
		for k in 3:
			var r: float = f[2] * (0.9 + k * 0.2)
			var c := Vector2(f[0] + k * f[2] * 0.7, f[1] + sin(t * 0.5 + k) * 12.0)
			draw_texture_rect(fog_tex, Rect2(c - Vector2(r, r * 0.4), Vector2(r * 2.0, r * 0.8)), false, Color(0.7, 0.7, 0.85, f[4]))
	# chuva
	for d in drops:
		var p = Vector2(d[0], d[1])
		draw_line(p, p + Vector2(-d[3] * 0.25, d[3]), Color(0.75, 0.8, 1.0, 0.22), 1.2)
	# cinzas
	for m in motes:
		draw_circle(Vector2(m[0], m[1]), m[3], Color(1.0, 0.55, 0.35, 0.35 + 0.2 * sin(t * 2.0 + m[2])))
	# morcegos e corvos
	for f in flyers:
		var s: float = f["size"]
		var flap: float = sin(f["flap"]) * s * 0.8
		var bp: Vector2 = f["pos"]
		var c := Color(0.05, 0.02, 0.05, 0.9)
		draw_line(bp, bp + Vector2(-s, -flap), c, 2.5)
		draw_line(bp, bp + Vector2(s, -flap), c, 2.5)
		draw_circle(bp, s * 0.28, c)
	# relâmpago
	if lightning > 0.0:
		var a := lightning * (0.35 if fmod(t * 20.0, 2.0) < 1.0 else 0.15)
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.8, 0.85, 1.0, a))
