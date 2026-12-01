extends Node2D
## Efeitos e projéteis do mundo, desenhados num único nó (leve para celular).

const D = preload("res://scripts/rpg/data.gd")

var world
var slashes: Array = []      # {pos, dir, range, side, t, enemy}
var particles: Array = []    # {pos, vel, col, life, max, size, grav}
var numbers: Array = []      # {pos, text, life, col}
var projectiles: Array = []  # {pos, dir, kind, dmg, player, life, hit:[]}
var ghosts: Array = []       # {tex, frame_rect, pos, scale, flip, life}
var bats: Array = []         # {pos, vel, life, flap}
var flashes: Array = []      # {pos, life}
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	z_index = 2


func slash(pos: Vector2, dir: Vector2, reach: float, side: float, enemy: bool) -> void:
	slashes.append({"pos": pos, "dir": dir, "range": reach, "side": side, "t": 0.0, "enemy": enemy})


func blood(pos: Vector2, dir: Vector2, n: int) -> void:
	for i in n:
		var v := dir.rotated(rng.randf_range(-0.8, 0.8)) * rng.randf_range(80, 260) + Vector2(0, rng.randf_range(-160, -40))
		particles.append({"pos": pos, "vel": v, "col": Color(rng.randf_range(0.5, 0.8), 0.02, 0.05), "life": rng.randf_range(0.4, 0.8),
			"max": 0.8, "size": rng.randf_range(2.0, 4.5), "grav": 600.0})


func sparkle(pos: Vector2, col: Color, n: int, spread: float = 60.0) -> void:
	for i in n:
		particles.append({"pos": pos + Vector2(rng.randf_range(-spread, spread) * 0.3, rng.randf_range(-10, 10)),
			"vel": Vector2(rng.randf_range(-spread, spread), rng.randf_range(-120, -30)), "col": col,
			"life": rng.randf_range(0.5, 1.1), "max": 1.1, "size": rng.randf_range(1.5, 3.5), "grav": -20.0})


func number(pos: Vector2, amount: float) -> void:
	numbers.append({"pos": pos + Vector2(rng.randf_range(-10, 10), 0), "text": str(int(round(amount))), "life": 0.9,
		"col": Color(1, 0.85, 0.6)})


func projectile(kind: String, pos: Vector2, dir: Vector2, dmg: float, from_player: bool) -> void:
	var p: Dictionary = D.PROJECTILES[kind]
	projectiles.append({"pos": pos, "dir": dir.normalized(), "kind": kind, "dmg": dmg, "player": from_player,
		"life": float(p["life"]), "hit": []})


func ghost(actor) -> void:
	if actor.sprite == null:
		return
	var s: Sprite2D = actor.sprite
	var fw := float(s.texture.get_width()) / s.hframes
	var fh := float(s.texture.get_height()) / s.vframes
	var fr := Rect2((s.frame % s.hframes) * fw, int(s.frame / s.hframes) * fh, fw, fh)
	ghosts.append({"tex": s.texture, "rect": fr, "pos": actor.global_position, "scale": s.scale.x, "flip": s.flip_h,
		"offset": s.offset, "life": 0.3})


func bat_swarm(pos: Vector2) -> void:
	for i in 9:
		bats.append({"pos": pos + Vector2(rng.randf_range(-20, 20), rng.randf_range(-25, 25)),
			"vel": Vector2(rng.randf_range(-170, 170), rng.randf_range(-160, -30)), "life": rng.randf_range(0.6, 1.0),
			"flap": rng.randf() * 6.0, "size": rng.randf_range(6.0, 10.0)})


func muzzle(pos: Vector2) -> void:
	flashes.append({"pos": pos, "life": 0.12})


func lights() -> Array:
	# luzes dinâmicas para o shader da noite: [posição, raio, intensidade]
	var out := []
	for p in projectiles:
		var col: Color = D.PROJECTILES[p["kind"]]["color"]
		out.append([p["pos"], 110.0, 0.7 if col.r > 0.8 else 0.55])
	for f in flashes:
		out.append([f["pos"], 220.0, f["life"] / 0.12])
	return out


func _process(delta: float) -> void:
	for s in slashes:
		s["t"] += delta
	slashes = slashes.filter(func(s): return s["t"] < 0.18)
	for p in particles:
		p["life"] -= delta
		var v: Vector2 = p["vel"]
		v.y += p["grav"] * delta
		p["vel"] = v
		p["pos"] += v * delta
	particles = particles.filter(func(p): return p["life"] > 0.0)
	for n in numbers:
		n["life"] -= delta
		n["pos"] += Vector2(0, -40.0 * delta)
	numbers = numbers.filter(func(n): return n["life"] > 0.0)
	for g in ghosts:
		g["life"] -= delta
	ghosts = ghosts.filter(func(g): return g["life"] > 0.0)
	for b in bats:
		b["life"] -= delta
		b["pos"] += b["vel"] * delta
		b["flap"] += delta * 30.0
	bats = bats.filter(func(b): return b["life"] > 0.0)
	for f in flashes:
		f["life"] -= delta
	flashes = flashes.filter(func(f): return f["life"] > 0.0)
	_update_projectiles(delta)
	queue_redraw()


func _update_projectiles(delta: float) -> void:
	var space := get_world_2d().direct_space_state
	for p in projectiles:
		var def: Dictionary = D.PROJECTILES[p["kind"]]
		p["life"] -= delta
		if def.has("homing") and not p["player"] and not world.player.dead:
			var want: Vector2 = (world.player.global_position + Vector2(0, -30) - p["pos"]).normalized()
			p["dir"] = (p["dir"] as Vector2).lerp(want, clampf(float(def["homing"]) * delta, 0.0, 1.0)).normalized()
		p["pos"] += p["dir"] * float(def["speed"]) * delta
		if rng.randf() < 0.6:
			particles.append({"pos": p["pos"], "vel": Vector2(rng.randf_range(-20, 20), rng.randf_range(-20, 20)),
				"col": def["color"], "life": 0.3, "max": 0.3, "size": float(def["radius"]) * 0.45, "grav": 0.0})
		# paredes e construções
		var q := PhysicsPointQueryParameters2D.new()
		q.position = p["pos"] + Vector2(0, 30)
		q.collision_mask = 1
		if not space.intersect_point(q, 1).is_empty():
			p["life"] = 0.0
			sparkle(p["pos"], def["color"], 6)
			continue
		var r := float(def["radius"])
		if p["player"]:
			for e in world.nearby_enemies(p["pos"] + Vector2(0, 36), 80.0):
				if e.dead or e in p["hit"]:
					continue
				if (e.global_position + Vector2(0, -36.0 * e.size_mult)).distance_to(p["pos"]) < r + e.radius + 8.0:
					p["hit"].append(e)
					e.take_damage(p["dmg"], p["dir"], null)
					world.sfx("hit")
					if not def.get("pierce", false):
						p["life"] = 0.0
						break
		else:
			var pl = world.player
			if not pl.dead and (pl.global_position + Vector2(0, -34)).distance_to(p["pos"]) < r + pl.radius + 4.0:
				if pl.invuln <= 0.0:
					pl.take_damage(p["dmg"], p["dir"], null)
					p["life"] = 0.0
	projectiles = projectiles.filter(func(p): return p["life"] > 0.0)


func _draw() -> void:
	for g in ghosts:
		var a: float = g["life"] / 0.3 * 0.45
		var sc: float = g["scale"]
		var size: Vector2 = (g["rect"] as Rect2).size * sc
		var center: Vector2 = g["pos"] + g["offset"] * sc
		draw_set_transform(center, 0.0, Vector2(-1.0 if g["flip"] else 1.0, 1.0))
		draw_texture_rect_region(g["tex"], Rect2(-size * 0.5, size), g["rect"], Color(0.7, 0.75, 1.0, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for s in slashes:
		var t: float = s["t"] / 0.18
		var base: float = (s["dir"] as Vector2).angle()
		var span := 1.6
		var start: float = base - span * 0.5 * s["side"]
		var col := Color(1.0, 0.95, 0.85, 1.0 - t) if not s["enemy"] else Color(1.0, 0.3, 0.3, 0.8 * (1.0 - t))
		var r: float = s["range"] * (0.75 + 0.25 * t)
		var pts := PackedVector2Array()
		for i in 12:
			var k := float(i) / 11.0
			pts.append(s["pos"] + Vector2.from_angle(start + span * k * s["side"] * minf(1.0, t * 2.5)) * r * Vector2(1.0, 0.7))
		if pts.size() > 1:
			draw_polyline(pts, col, 6.0 * (1.0 - t) + 2.0, true)
			draw_polyline(pts, Color(1, 1, 1, col.a * 0.6), 2.0, true)
	for p in particles:
		var a2: float = clampf(p["life"] / p["max"], 0.0, 1.0)
		var c: Color = p["col"]
		draw_circle(p["pos"], p["size"], Color(c.r, c.g, c.b, a2))
	for p in projectiles:
		var def: Dictionary = D.PROJECTILES[p["kind"]]
		var c2: Color = def["color"]
		var r2 := float(def["radius"])
		draw_circle(p["pos"], r2 * 2.2, Color(c2.r, c2.g, c2.b, 0.18))
		draw_circle(p["pos"], r2, c2)
		draw_circle(p["pos"], r2 * 0.45, Color(1, 1, 1, 0.9))
	for b in bats:
		var a3: float = clampf(b["life"], 0.0, 1.0)
		var flap: float = sin(b["flap"]) * b["size"] * 0.7
		var s2: float = b["size"]
		var c3 := Color(0.08, 0.02, 0.06, a3)
		var bp: Vector2 = b["pos"]
		draw_colored_polygon(PackedVector2Array([bp, bp + Vector2(-s2, -flap), bp + Vector2(-s2 * 0.45, 2), bp + Vector2(0, -2)]), c3)
		draw_colored_polygon(PackedVector2Array([bp, bp + Vector2(s2, -flap), bp + Vector2(s2 * 0.45, 2), bp + Vector2(0, -2)]), c3)
		draw_circle(bp, s2 * 0.25, c3)
	for f in flashes:
		draw_circle(f["pos"], 18.0, Color(1, 0.85, 0.5, f["life"] / 0.12))
	var font := ThemeDB.fallback_font
	for n in numbers:
		var a4: float = clampf(n["life"] / 0.9, 0.0, 1.0)
		var pos2: Vector2 = n["pos"] - Vector2(40, 0)
		draw_string_outline(font, pos2, n["text"], HORIZONTAL_ALIGNMENT_CENTER, 80, 18, 5, Color(0, 0, 0, a4))
		draw_string(font, pos2, n["text"], HORIZONTAL_ALIGNMENT_CENTER, 80, 18, Color(n["col"], a4))
