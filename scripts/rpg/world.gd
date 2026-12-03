extends Node2D
## O mundo aberto de Velmora: monta o mapa, inimigos, luzes, missões e o ciclo de morte/descanso.

const D = preload("res://scripts/rpg/data.gd")
const P = preload("res://scripts/rpg/props.gd")
const PlayerScript = preload("res://scripts/rpg/player.gd")
const EnemyScript = preload("res://scripts/rpg/enemy.gd")
const FxScript = preload("res://scripts/rpg/fx.gd")
const HudScript = preload("res://scripts/rpg/hud.gd")
const WeatherScript = preload("res://scripts/rpg/weather.gd")
const NIGHT = preload("res://shaders/night.gdshader")
const SceneryScript = preload("res://scripts/rpg/scenery.gd")
const WATER = preload("res://shaders/water.gdshader")
const GROUND = preload("res://shaders/ground.gdshader")
const ROAD = preload("res://shaders/road.gdshader")

var main  # main.gd
var player
var fx
var hud
var weather
var ents: Node2D
var night_rect: ColorRect
var night_mat: ShaderMaterial
var static_lights: Array = []   # [pos, raio, intensidade, fase]
var lamp_nodes := {}
var npc: Node2D
var lost_pickup: Node2D
var boss
var district := ""
var district_t := 0.0
var shake_amt := 0.0
var death_t := -1.0
var rng := RandomNumberGenerator.new()
var _enemy_cache: Array = []
var map_tex: Texture2D
var mini_cam: Camera2D
const MINI_VIEW := 1000.0
const MINI_PX := 360


func _ready() -> void:
	rng.seed = 1337
	_build_ground()
	_build_water()
	add_child(SceneryScript.new())
	ents = Node2D.new()
	ents.y_sort_enabled = true
	add_child(ents)
	_build_bounds()
	_build_map()
	fx = FxScript.new()
	fx.world = self
	add_child(fx)

	player = PlayerScript.new()
	player.world = self
	ents.add_child(player)
	player.setup()
	player.global_position = D.LAMPS[G.last_lamp]["pos"] + Vector2(0, 60)

	_build_npc()
	if not ResourceLoader.exists("res://assets/ui/map/world_map.jpg"):
		_make_minimap()
	spawn_enemies()
	if G.lost_echoes > 0:
		_make_lost_pickup(G.lost_pos)

	var night_layer := CanvasLayer.new()
	night_layer.layer = 1
	add_child(night_layer)
	night_rect = ColorRect.new()
	night_rect.size = Vector2(1280, 720)
	night_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	night_mat = ShaderMaterial.new()
	night_mat.shader = NIGHT
	night_rect.material = night_mat
	night_layer.add_child(night_rect)
	weather = WeatherScript.new()
	weather.world = self
	night_layer.add_child(weather)

	var hud_layer := CanvasLayer.new()
	hud_layer.layer = 3
	hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud_layer)
	hud = HudScript.new()
	hud.world = self
	hud_layer.add_child(hud)
	hud.banner(D.LAMPS[G.last_lamp]["name"], "Velmora — Noite da Lua Escarlate")
	if main != null:
		main.sfx.set_ambience(true)


# ------------------------------------------------------------------ construção do mapa

func _ground_tex(name: String) -> Texture2D:
	var path = "res://assets/ground/%s.jpg" % name
	if ResourceLoader.exists(path):
		return load(path)
	return null


func _tiled(name: String, rect: Rect2, fallback: Color) -> void:
	var tex := _ground_tex(name)
	if tex != null:
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		sp.region_enabled = true
		sp.region_rect = Rect2(Vector2.ZERO, rect.size)
		sp.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		sp.position = rect.position
		var m := ShaderMaterial.new()
		m.shader = GROUND
		m.set_shader_parameter("size", rect.size)
		m.set_shader_parameter("tile", float(tex.get_width()))
		m.set_shader_parameter("edges", rect.size.x < D.WORLD_SIZE.x)
		sp.material = m
		add_child(sp)
	else:
		var poly := Polygon2D.new()
		poly.polygon = PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
		poly.color = fallback
		add_child(poly)


func _road(points: PackedVector2Array, width: float) -> void:
	var line := Line2D.new()
	line.points = points
	line.width = width
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	var tex := _ground_tex("cobble")
	if tex != null:
		line.texture = tex
		line.texture_mode = Line2D.LINE_TEXTURE_TILE
		line.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		line.default_color = Color(0.85, 0.82, 0.85)
		var rm := ShaderMaterial.new()
		rm.shader = ROAD
		line.material = rm
	else:
		line.default_color = Color(0.22, 0.2, 0.24)
	add_child(line)


func _build_ground() -> void:
	_tiled("forest_floor", Rect2(Vector2.ZERO, D.WORLD_SIZE), Color(0.08, 0.1, 0.08))
	var fallback := {"cobble": Color(0.2, 0.19, 0.22), "cobble_dark": Color(0.16, 0.15, 0.18), "grave_soil": Color(0.13, 0.12, 0.1),
		"cathedral_floor": Color(0.2, 0.2, 0.23), "manor_garden": Color(0.1, 0.14, 0.1), "forest_floor": Color(0.07, 0.1, 0.07)}
	for key in ["floresta", "bairro", "cemiterio", "catedral", "mansao", "praca"]:
		var d: Dictionary = D.DISTRICTS[key]
		_tiled(d["ground"], d["rect"], fallback.get(d["ground"], Color(0.15, 0.15, 0.15)))
	var plaza = D.LAMPS["praca"]["pos"] as Vector2
	_road(PackedVector2Array([plaza, Vector2(1300, 1750), Vector2(700, 1800)]), 170.0)
	_road(PackedVector2Array([plaza, Vector2(1900, 1100), Vector2(2050, 750)]), 170.0)
	_road(PackedVector2Array([Vector2(1500, 1300), Vector2(1200, 900), Vector2(850, 600)]), 140.0)
	_road(PackedVector2Array([plaza, Vector2(2500, 1750), Vector2(3100, 1700), Vector2(3280, 1450)]), 170.0)
	_road(PackedVector2Array([plaza, Vector2(2000, 2400), Vector2(2100, 2900)]), 150.0)


func _build_water() -> void:
	var tex: Texture2D = null
	for ext in ["jpg", "png"]:
		if ResourceLoader.exists("res://assets/ground/water." + ext):
			tex = load("res://assets/ground/water." + ext)
	for lake in D.LAKES:
		var c: Vector2 = lake[0]
		var rx: float = lake[1]
		var ry: float = lake[2]
		var pts := PackedVector2Array()
		var shore := PackedVector2Array()
		for i in 40:
			var a := TAU * i / 40.0
			var wob := 1.0 + 0.08 * sin(a * 3.0 + c.x) + 0.05 * sin(a * 7.0)
			pts.append(c + Vector2(cos(a) * rx, sin(a) * ry) * wob)
			shore.append(c + Vector2(cos(a) * rx, sin(a) * ry) * (wob + 0.07))
		var bank := Polygon2D.new()
		bank.polygon = shore
		bank.color = Color(0.1, 0.09, 0.07)
		add_child(bank)
		var water := Polygon2D.new()
		water.polygon = pts
		var m := ShaderMaterial.new()
		m.shader = WATER
		m.set_shader_parameter("has_tex", tex != null)
		if tex != null:
			water.texture = tex
			water.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		water.material = m
		water.visibility_layer = 2  # fora do minimapa ao vivo (desenhado à parte no HUD)
		add_child(water)
		# o luar refletido na água ilumina um pouco a margem
		static_lights.append([c, maxf(rx, ry) * 1.1, 0.35, 0.0])
		# colisão: ninguém anda sobre a água
		var body := StaticBody2D.new()
		body.collision_layer = 1
		var cs := CollisionPolygon2D.new()
		var inner := PackedVector2Array()
		for p in pts:
			inner.append(c + (p - c) * 0.9)
		cs.polygon = inner
		body.add_child(cs)
		add_child(body)


## Minimapa ao vivo: uma segunda câmera, vista de cima, que segue o jogador e mostra o ambiente real.
func _make_minimap() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(MINI_PX, MINI_PX)
	vp.world_2d = get_world_2d()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.canvas_cull_mask = 1
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	mini_cam = Camera2D.new()
	mini_cam.zoom = Vector2.ONE * (MINI_PX / MINI_VIEW)
	mini_cam.limit_left = 0
	mini_cam.limit_top = 0
	mini_cam.limit_right = int(D.WORLD_SIZE.x)
	mini_cam.limit_bottom = int(D.WORLD_SIZE.y)
	vp.add_child(mini_cam)
	add_child(vp)
	mini_cam.make_current()
	map_tex = vp.get_texture()


func _build_bounds() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	var t := 200.0
	var w := D.WORLD_SIZE.x
	var h := D.WORLD_SIZE.y
	for r in [Rect2(-t, -t, w + 2 * t, t), Rect2(-t, h, w + 2 * t, t), Rect2(-t, 0, t, h), Rect2(w, 0, t, h)]:
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		cs.shape = shape
		cs.position = r.get_center()
		body.add_child(cs)
	add_child(body)


func _in_lake(pos: Vector2, margin: float = 1.2) -> bool:
	for lake in D.LAKES:
		var d: Vector2 = (pos - (lake[0] as Vector2)) / Vector2(float(lake[1]), float(lake[2]))
		if d.length() < margin:
			return true
	return false


func _prop(name: String, pos: Vector2, flip: bool = false, scale_mult: float = 1.0) -> Node2D:
	if name != "checkpoint" and _in_lake(pos):
		return null
	var n := P.make(name, pos, flip, scale_mult)
	ents.add_child(n)
	var l := P.light_of(name)
	if not l.is_empty():
		static_lights.append([pos + Vector2(0, l[1] * scale_mult), l[0] * scale_mult, 0.9, rng.randf() * 10.0])
	return n


func _free_spot(pos: Vector2, r: float, taken: Array) -> bool:
	for t in taken:
		if (t[0] as Vector2).distance_to(pos) < r + float(t[1]):
			return false
	return true


func _build_map() -> void:
	var taken = []   # [pos, raio] para não sobrepor objetos
	# lamparinas (pontos de descanso)
	for id in D.LAMPS:
		var p: Vector2 = D.LAMPS[id]["pos"]
		lamp_nodes[id] = _prop("checkpoint", p)
		taken.append([p, 90.0])
	# praça central
	var pc := Vector2(2000, 1880)
	_prop("fountain", pc)
	taken.append([pc, 140.0])
	for i in 8:
		var a := TAU * i / 8.0 + 0.4
		var lp := pc + Vector2(cos(a) * 330, sin(a) * 250)
		_prop("lamp_post", lp)
		taken.append([lp, 40.0])
	for p in [Vector2(1720, 1560), Vector2(2290, 2140), Vector2(1700, 2150)]:
		_prop("bench", p)
	_prop("statue", Vector2(2320, 1560))
	_prop("carriage", Vector2(1640, 1980), true)
	_prop("barrels", Vector2(2380, 1980))
	# Bairro Velho: quarteirões de casas com ruas entre eles
	var houses = ["house_a", "house_b", "house_c"]
	for gx in range(5):
		for gy in range(5):
			var hp := Vector2(330 + gx * 250, 1150 + gy * 320)
			if (gx == 2 and gy == 2) or rng.randf() < 0.18:
				continue
			_prop(houses[rng.randi() % 3], hp, rng.randf() < 0.5, rng.randf_range(0.95, 1.05))
			taken.append([hp, 140.0])
			if rng.randf() < 0.5:
				_prop("lamp_post", hp + Vector2(120, 60))
			if rng.randf() < 0.35:
				_prop("barrels", hp + Vector2(-100, 50))
	# Cemitério
	_prop("crypt", Vector2(480, 330))
	taken.append([Vector2(480, 330), 140.0])
	for gx in range(11):
		for gy in range(6):
			var gp := Vector2(300 + gx * 105 + rng.randf_range(-15, 15), 280 + gy * 105 + rng.randf_range(-15, 15))
			if gp.distance_to(Vector2(480, 330)) < 170 or rng.randf() < 0.25:
				continue
			_prop(["grave_a", "grave_b", "grave_c"][rng.randi() % 3], gp, rng.randf() < 0.5)
			if rng.randf() < 0.12:
				_prop("candles", gp + Vector2(22, 14))
	for i in 9:
		_prop("tree_dead", Vector2(rng.randf_range(260, 1450), rng.randf_range(180, 950)), rng.randf() < 0.5, rng.randf_range(0.8, 1.15))
	for x in range(260, 1460, 130):
		_prop("fence", Vector2(x, 1000))
	# Catedral
	_prop("cathedral", Vector2(2050, 620))
	taken.append([Vector2(2050, 620), 330.0])
	for p in [Vector2(1720, 820), Vector2(2380, 820), Vector2(1760, 1150), Vector2(2340, 1150)]:
		_prop("statue", p)
		_prop("candles", p + Vector2(40, 20))
	for i in 14:
		_prop(["grave_a", "grave_b"][i % 2], Vector2(1620 + (i % 7) * 70, 260 + int(i / 7) * 80), i % 3 == 0)
	_prop("lamp_post", Vector2(1880, 1000))
	_prop("lamp_post", Vector2(2220, 1000))
	# Mansão Escarlate
	_prop("manor", Vector2(3300, 1000))
	taken.append([Vector2(3300, 1000), 350.0])
	_prop("fountain", Vector2(3300, 1560), false, 0.85)
	for i in 6:
		_prop("hedge", Vector2(2900 + i * 160, 1350), false)
		_prop("hedge", Vector2(2900 + i * 160, 2250), false)
	for p in [Vector2(2980, 1700), Vector2(3620, 1700), Vector2(2980, 2000), Vector2(3620, 2000)]:
		_prop("statue", p)
		_prop("lamp_post", p + Vector2(60, 40))
	for y in range(560, 2500, 130):
		_prop("fence", Vector2(2540, y), false)
	# Floresta Uivante (com uma clareira para o chefe)
	for i in 150:
		var tp := Vector2(rng.randf_range(1000, 3400), rng.randf_range(2300, 3480))
		if tp.distance_to(D.BOSS_ALPHA_POS) < 330 or absf(tp.x - 2050) < 110 and tp.y < 2950:
			continue
		if not _free_spot(tp, 60, taken):
			continue
		_prop(["tree_pine", "tree_oak", "tree_dead", "tree_pine"][rng.randi() % 4], tp, rng.randf() < 0.5, rng.randf_range(0.85, 1.2))
		taken.append([tp, 60.0])
	for i in 30:
		_prop(["rock", "bush", "bush"][rng.randi() % 3], Vector2(rng.randf_range(1000, 3400), rng.randf_range(2300, 3480)), rng.randf() < 0.5)
	# bordas do mapa: árvores densas
	for i in 90:
		var side := rng.randi() % 4
		var bp := Vector2.ZERO
		match side:
			0: bp = Vector2(rng.randf_range(0, D.WORLD_SIZE.x), rng.randf_range(30, 120))
			1: bp = Vector2(rng.randf_range(0, D.WORLD_SIZE.x), rng.randf_range(D.WORLD_SIZE.y - 60, D.WORLD_SIZE.y))
			2: bp = Vector2(rng.randf_range(20, 140), rng.randf_range(0, D.WORLD_SIZE.y))
			_: bp = Vector2(rng.randf_range(D.WORLD_SIZE.x - 140, D.WORLD_SIZE.x - 20), rng.randf_range(0, D.WORLD_SIZE.y))
		_prop(["tree_dead", "tree_pine"][rng.randi() % 2], bp, rng.randf() < 0.5, rng.randf_range(0.9, 1.3))
	# arbustos e pedras soltos pela cidade
	for i in 40:
		var sp := Vector2(rng.randf_range(200, 3800), rng.randf_range(200, 2300))
		if _free_spot(sp, 50, taken):
			_prop(["bush", "rock"][rng.randi() % 2], sp, rng.randf() < 0.5)


func _build_npc() -> void:
	npc = Npc.new()
	npc.position = D.NPC_POS
	ents.add_child(npc)
	static_lights.append([D.NPC_POS + Vector2(0, -60), 150.0, 0.6, 1.0])


func _make_lost_pickup(pos: Vector2) -> void:
	if lost_pickup != null:
		lost_pickup.queue_free()
	lost_pickup = LostEchoes.new()
	lost_pickup.position = pos
	ents.add_child(lost_pickup)


# ------------------------------------------------------------------ inimigos

func spawn_enemies() -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	boss = null
	var space := get_world_2d().direct_space_state
	for group in D.SPAWNS:
		var kind: String = group[0]
		var center: Vector2 = group[1]
		for i in int(group[2]):
			var pos := center
			for attempt in 8:
				pos = center + Vector2.from_angle(rng.randf() * TAU) * rng.randf() * float(group[3])
				var q := PhysicsPointQueryParameters2D.new()
				q.position = pos
				q.collision_mask = 1
				if space.intersect_point(q, 1).is_empty():
					break
			_spawn(kind, pos)
	if not "boss_alpha" in G.bosses_dead:
		_spawn("boss_alpha", D.BOSS_ALPHA_POS)
	if not "boss_countess" in G.bosses_dead:
		_spawn("boss_countess", D.BOSS_COUNTESS_POS)


func _spawn(kind: String, pos: Vector2):
	var e = EnemyScript.new()
	e.world = self
	ents.add_child(e)
	e.setup(kind, pos)
	return e


func nearby_enemies(pos: Vector2, r: float) -> Array:
	var out = []
	for e in _enemy_cache:
		if is_instance_valid(e) and (e.global_position - pos).length() < r + 120.0:
			out.append(e)
	return out


func boss_summon(b, kind: String, n: int) -> void:
	for i in n:
		var e = _spawn(kind, b.global_position + Vector2.from_angle(TAU * i / n) * 140.0)
		e.aggro = true
		e.state = "chase"
		fx.bat_swarm(e.global_position + Vector2(0, -40))


func boss_engaged(b) -> void:
	if boss != b:
		boss = b
		hud.show_boss(b)
		sfx("boss")


# ------------------------------------------------------------------ eventos

func on_enemy_killed(e) -> void:
	var gain = int(e.def["echoes"])
	G.echoes += gain
	fx.sparkle(e.global_position + Vector2(0, -40), Color(0.85, 0.15, 0.2), 14)
	hud.echo_gain(gain)
	sfx("death")
	if rng.randf() < 0.15 and player.vials < D.VIALS:
		player.vials += 1
		hud.toast("+1 Frasco de Sangue")
	if e.is_boss:
		G.bosses_dead.append(e.kind)
		hud.hide_boss()
		hud.banner("CAÇADA CONCLUÍDA", e.def["name"] + " foi abatido")
		sfx("victory")
		G.save_game()
	var q := G.current_quest()
	if G.quest_state == 1 and not q.is_empty() and e.kind in q["targets"]:
		G.quest_progress += 1
		hud.toast("%s: %d/%d" % [q["title"], mini(G.quest_progress, int(q["count"])), int(q["count"])])
		if G.quest_progress >= int(q["count"]):
			G.quest_state = 2
			hud.banner("Missão cumprida", "Volte à Sacerdotisa na Praça da Lamparina")
			sfx("quest")


func on_player_died() -> void:
	death_t = 0.0
	hud.show_death()
	sfx("player_death")


func _respawn_after_death() -> void:
	# os ecos ficam caídos onde você morreu; morrer de novo antes de pegá-los os perde
	if G.echoes > 0:
		G.lost_echoes = G.echoes
		G.lost_pos = player.global_position
		_make_lost_pickup(G.lost_pos)
	elif lost_pickup != null:
		lost_pickup.queue_free()
		lost_pickup = null
		G.lost_echoes = 0
	G.echoes = 0
	player.revive_at(D.LAMPS[G.last_lamp]["pos"] + Vector2(0, 60))
	spawn_enemies()
	hud.hide_boss()
	hud.hide_death()
	G.save_game()


func player_interact() -> void:
	var it := current_interactable()
	match it.get("type", ""):
		"lamp":
			if not it["id"] in G.lamps_found:
				G.lamps_found.append(it["id"])
			G.last_lamp = it["id"]
			hud.open_lamp(it["id"])
			sfx("lamp")
		"npc":
			hud.open_dialog()
		"echoes":
			G.echoes += G.lost_echoes
			hud.echo_gain(G.lost_echoes)
			G.lost_echoes = 0
			lost_pickup.queue_free()
			lost_pickup = null
			sfx("echoes")


func current_interactable() -> Dictionary:
	if player == null or player.dead:
		return {}
	var pp: Vector2 = player.global_position
	for id in D.LAMPS:
		if pp.distance_to(D.LAMPS[id]["pos"]) < 90.0:
			return {"type": "lamp", "id": id, "label": "Lamparina"}
	if pp.distance_to(D.NPC_POS) < 90.0:
		return {"type": "npc", "label": "Falar"}
	if lost_pickup != null and pp.distance_to(lost_pickup.position) < 70.0:
		return {"type": "echoes", "label": "Recuperar ecos"}
	return {}


func rest() -> void:
	player.revive_at(player.global_position)
	spawn_enemies()
	G.save_game()
	fx.sparkle(player.global_position + Vector2(0, -40), Color(1.0, 0.8, 0.4), 24, 90.0)


func travel(id: String) -> void:
	G.last_lamp = id
	player.global_position = D.LAMPS[id]["pos"] + Vector2(0, 60)
	rest()
	hud.banner(D.LAMPS[id]["name"], "")


# ------------------------------------------------------------------ efeitos (repassados ao fx)

func spawn_slash(pos: Vector2, dir: Vector2, reach: float, side: float, enemy: bool = false) -> void:
	fx.slash(pos, dir, reach, side, enemy)


func spawn_projectile(kind: String, pos: Vector2, dir: Vector2, dmg: float, from_player: bool) -> void:
	fx.projectile(kind, pos, dir, dmg, from_player)


func spawn_blood(pos: Vector2, dir: Vector2, n: int) -> void:
	fx.blood(pos, dir, n)


func spawn_damage_number(pos: Vector2, amount: float) -> void:
	fx.number(pos, amount)


func spawn_bats(pos: Vector2) -> void:
	fx.bat_swarm(pos)


func spawn_warning(_enemy) -> void:
	pass


func spawn_afterimage(actor) -> void:
	fx.ghost(actor)


func spawn_heal_fx(actor) -> void:
	fx.sparkle(actor.global_position + Vector2(0, -30), Color(1.0, 0.3, 0.35), 18)


func flash_light(pos: Vector2) -> void:
	fx.muzzle(pos + Vector2(0, -36))


func sfx(name: String) -> void:
	if main != null:
		main.sfx.play(name)


func shake(amount: float) -> void:
	shake_amt = maxf(shake_amt, amount)


func hitstop(t: float) -> void:
	Engine.time_scale = 0.08
	await get_tree().create_timer(t, true, false, true).timeout
	Engine.time_scale = 1.0


# ------------------------------------------------------------------ ciclo

func _process(delta: float) -> void:
	_enemy_cache = get_tree().get_nodes_in_group("enemies")
	if mini_cam != null:
		mini_cam.global_position = player.global_position
	# tremor de câmera
	var cam: Camera2D = player.get_viewport().get_camera_2d()
	if cam != null:
		shake_amt = maxf(0.0, shake_amt - delta * 30.0)
		cam.offset = Vector2(0, -30) + Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * shake_amt
	# morte e renascimento
	if death_t >= 0.0:
		death_t += delta
		if death_t > 3.6:
			death_t = -1.0
			_respawn_after_death()
	# bairro atual (título ao entrar numa nova área)
	district_t -= delta
	if district_t <= 0.0:
		district_t = 0.5
		var now := ""
		for key in ["praca", "catedral", "cemiterio", "bairro", "mansao", "floresta"]:
			if (D.DISTRICTS[key]["rect"] as Rect2).has_point(player.global_position):
				now = key
				break
		if now != "" and now != district:
			if district != "":
				hud.banner(D.DISTRICTS[now]["name"], "")
			district = now
	_update_night()


func _update_night() -> void:
	var xf := get_viewport().get_canvas_transform()
	var screen := Rect2(Vector2(-300, -300), Vector2(1880, 1320))
	var center := Vector2(640, 360)
	var cands = []
	var t := Time.get_ticks_msec() / 1000.0
	for l in static_lights:
		var sp: Vector2 = xf * (l[0] as Vector2)
		if screen.has_point(sp):
			var flick = 0.88 + 0.08 * sin(t * 9.0 + l[3]) + 0.04 * sin(t * 23.0 + l[3] * 2.0)
			cands.append([sp, float(l[1]), float(l[2]) * flick])
	for l in fx.lights():
		cands.append([xf * (l[0] as Vector2), float(l[1]), float(l[2])])
	# lanterna fraca em volta do jogador
	cands.append([xf * (player.global_position + Vector2(0, -30)), 230.0, 0.55])
	if lost_pickup != null:
		cands.append([xf * lost_pickup.position, 120.0, 0.7])
	cands.sort_custom(func(a, b): return (a[0] as Vector2).distance_squared_to(center) < (b[0] as Vector2).distance_squared_to(center))
	var count = mini(cands.size(), 32)
	var packed := PackedColorArray()
	packed.resize(32)
	for i in count:
		var c = cands[i]
		packed[i] = Color(c[0].x, c[0].y, c[1], c[2])
	night_mat.set_shader_parameter("lights", packed)
	night_mat.set_shader_parameter("light_count", count)


# ------------------------------------------------------------------ NPC e pickups

class Npc extends Node2D:
	var t := 0.0
	var tex: Texture2D
	var sp: Sprite2D

	func _ready() -> void:
		var path := "res://assets/chars/priestess_walk.png"
		if ResourceLoader.exists(path):
			tex = load(path)
			sp = Sprite2D.new()
			sp.texture = tex
			sp.hframes = 4
			sp.vframes = 3
			sp.scale = Vector2(0.72, 0.72)
			sp.offset = Vector2(0, -84)
			add_child(sp)

	func _process(delta: float) -> void:
		t += delta
		if sp != null:
			# respira devagar e segura a lanterna
			sp.frame = 0 if int(t * 1.2) % 2 == 0 else 2
		queue_redraw()

	func _draw() -> void:
		var pts := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			pts.append(Vector2(cos(a) * 22, 2 + sin(a) * 8))
		draw_colored_polygon(pts, Color(0, 0, 0, 0.35))
		if tex == null:
			draw_rect(Rect2(-12, -64, 24, 58), Color(0.85, 0.82, 0.75))
			draw_circle(Vector2(0, -72), 11, Color(0.95, 0.85, 0.75))
		# marcador de missão flutuando
		var y := -150.0 + sin(t * 3.0) * 4.0
		var col := Color(1.0, 0.8, 0.3) if G.quest_state != 1 else Color(0.7, 0.7, 0.75, 0.6)
		if G.quest_index < 4:
			draw_colored_polygon(PackedVector2Array([Vector2(0, y - 12), Vector2(8, y), Vector2(0, y + 12), Vector2(-8, y)]), col)


class LostEchoes extends Node2D:
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		for i in 3:
			var r := 10.0 + i * 8.0 + sin(t * 3.0 + i) * 3.0
			draw_circle(Vector2(0, -20), r, Color(0.85, 0.1, 0.2, 0.25 - i * 0.06))
		draw_circle(Vector2(0, -20), 7.0, Color(1.0, 0.35, 0.4))


func _exit_tree() -> void:
	if main != null:
		main.sfx.set_ambience(false)
