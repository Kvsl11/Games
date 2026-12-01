extends "res://scripts/rpg/actor.gd"
## Inimigo com IA simples: vaga, persegue, telegrafa o ataque, golpeia, sofre dano e morre.

var kind := "zombie_m"
var def := {}
var home := Vector2.ZERO
var state := "idle"         # idle, chase, windup, strike, recover, lunge, return
var state_t := 0.0
var cd := 0.0
var wander_target := Vector2.ZERO
var speed := 60.0
var dmg := 10.0
var reach := 46.0
var sight := 280.0
var is_boss := false
var aggro := false
var hit_done := false
var lunge_dir := Vector2.ZERO
var special_cd := 0.0
var summoned := false
var show_bar := 0.0
var rng := RandomNumberGenerator.new()


func setup(enemy_kind: String, pos: Vector2) -> void:
	kind = enemy_kind
	def = D.ENEMIES[kind]
	rng.randomize()
	global_position = pos
	home = pos
	wander_target = pos
	setup_body(String(def["sprite"]), float(def["scale"]), 14.0)
	add_to_group("enemies")
	max_hp = float(def["hp"])
	hp = max_hp
	speed = float(def["speed"]) * rng.randf_range(0.92, 1.08)
	dmg = float(def["dmg"])
	reach = float(def["range"])
	sight = float(def["sight"])
	is_boss = def.get("boss", false)
	if def.has("tint"):
		tint = def["tint"]
	fallback_color = Color(0.45, 0.55, 0.4) if kind.begins_with("zombie") else Color(0.5, 0.2, 0.25)
	cd = rng.randf_range(0.3, 1.0)
	special_cd = rng.randf_range(2.0, 4.0)
	anim_t = rng.randf() * 3.0
	attack_frame_split = 0.12


func _physics_process(delta: float) -> void:
	show_bar = maxf(0.0, show_bar - delta)
	if dead:
		velocity = Vector2.ZERO
		if action_t > 0.75 and not death_done:
			death_done = true
		if dissolve >= 1.0:
			queue_free()
		update_visuals(delta)
		return
	var player = world.player
	cd = maxf(0.0, cd - delta)
	special_cd = maxf(0.0, special_cd - delta)
	state_t += delta
	var to_p: Vector2 = player.global_position - global_position
	var dist := to_p.length()
	var dir := to_p / maxf(dist, 0.001)
	var player_ok: bool = not player.dead

	if not aggro and player_ok and dist < sight:
		aggro = true
		state = "chase"
		if is_boss:
			world.boss_engaged(self)
	if aggro and (not player_ok or global_position.distance_to(home) > 1100.0 or dist > sight * 2.2):
		aggro = false
		state = "return"

	var move := Vector2.ZERO
	match state:
		"idle":
			if global_position.distance_to(wander_target) < 12.0 or state_t > 4.0:
				wander_target = home + Vector2(rng.randf_range(-90, 90), rng.randf_range(-90, 90))
				state_t = 0.0
			if state_t > 1.2:
				move = (wander_target - global_position).normalized() * speed * 0.35
		"return":
			move = (home - global_position).normalized() * speed
			hp = minf(max_hp, hp + max_hp * 0.2 * delta)
			if global_position.distance_to(home) < 20.0:
				state = "idle"
		"chase":
			_think_chase(dist, dir, delta)
			if state == "chase":
				move = _chase_move(dist, dir)
		"windup":
			facing = dir if not _locks_facing() else facing
			if state_t >= _windup_time():
				_do_attack(dist, dir)
		"strike":
			if state_t > 0.35:
				state = "recover"
				state_t = 0.0
		"recover":
			move = _chase_move(dist, dir) * 0.3
			if state_t > 0.35:
				state = "chase"
				state_t = 0.0
		"lunge":
			move = lunge_dir * (560.0 if is_boss else 480.0)
			if not hit_done and player_ok and dist < reach * 0.8 + player.radius:
				hit_done = true
				player.take_damage(dmg, lunge_dir, self)
			if state_t > (0.42 if is_boss else 0.32):
				state = "recover"
				state_t = 0.0

	if move.length() > 1.0:
		if action != "attack" or action_t > 0.4:
			set_action("walk")
		if state != "lunge":
			facing = move.normalized()
	elif state in ["idle", "chase", "recover", "return"] and (action != "attack" or action_t > 0.4) and not (action == "hurt" and action_t < 0.2):
		set_action("idle")
	velocity = move + knock + _separation()
	apply_knockback(delta)
	move_and_slide()
	update_visuals(delta)


func _locks_facing() -> bool:
	return def["ai"] in ["lunge", "boss_wolf"] and state_t > 0.2


func _windup_time() -> float:
	if is_boss:
		return 0.45
	return 0.55 if def["ai"] in ["caster"] else 0.42


func _chase_move(dist: float, dir: Vector2) -> Vector2:
	var ai: String = def["ai"]
	if ai in ["caster", "boss_vamp"]:
		if dist < 170.0:
			return -dir * speed
		if dist > reach * 0.85:
			return dir * speed
		return dir.orthogonal() * speed * 0.5 * (1.0 if int(anim_t) % 4 < 2 else -1.0)
	if dist > reach * 0.8:
		return dir * speed
	return Vector2.ZERO


func _think_chase(dist: float, dir: Vector2, _delta: float) -> void:
	var ai: String = def["ai"]
	if ai == "blink" and special_cd <= 0.0 and dist > 110.0 and dist < 380.0:
		special_cd = rng.randf_range(4.0, 6.0)
		_blink_behind()
		return
	if ai == "boss_vamp" and special_cd <= 0.0:
		special_cd = rng.randf_range(4.5, 6.5)
		if not summoned and hp < max_hp * 0.55:
			summoned = true
			world.boss_summon(self, "thrall", 4)
		else:
			_blink_behind()
		return
	if ai == "boss_wolf" and not summoned and hp < max_hp * 0.5:
		summoned = true
		world.boss_summon(self, "werewolf", 2)
		world.sfx("howl")
	if cd > 0.0:
		return
	var want_range := reach
	if ai in ["lunge", "boss_wolf"]:
		want_range = 230.0 if ai == "lunge" else 300.0
	if dist <= want_range:
		state = "windup"
		state_t = 0.0
		facing = dir
		set_action("attack")
		action_t = 0.0
		world.spawn_warning(self)


func _do_attack(dist: float, dir: Vector2) -> void:
	var ai: String = def["ai"]
	hit_done = false
	cd = float(def["cd"]) * rng.randf_range(0.85, 1.15)
	state_t = 0.0
	if ai in ["caster", "boss_vamp"]:
		state = "strike"
		var proj: String = def.get("proj", "sangue")
		var origin := global_position + Vector2(0, -40.0 * size_mult)
		if ai == "boss_vamp":
			for a in [-0.35, 0.0, 0.35]:
				world.spawn_projectile(proj, origin, dir.rotated(a), dmg, false)
		else:
			world.spawn_projectile(proj, origin, dir, dmg, false)
		world.sfx("magic")
		return
	if ai in ["lunge", "boss_wolf"] and dist > reach:
		state = "lunge"
		lunge_dir = facing
		world.sfx("lunge")
		return
	state = "strike"
	world.spawn_slash(global_position + Vector2(0, -30.0 * size_mult), facing, reach, 1.0, true)
	world.sfx("swing")
	if dist <= reach + world.player.radius + 8.0 and absf(facing.angle_to(dir)) < 1.2:
		world.player.take_damage(dmg, dir, self)


func _blink_behind() -> void:
	var p = world.player
	world.spawn_bats(global_position + Vector2(0, -40))
	var behind: Vector2 = p.global_position - p.facing * 70.0
	global_position = behind
	facing = (p.global_position - global_position).normalized()
	world.spawn_bats(global_position + Vector2(0, -40))
	world.sfx("blink")
	state = "windup"
	state_t = 0.0
	set_action("attack")
	action_t = 0.0
	cd = 0.0
	world.spawn_warning(self)


func _separation() -> Vector2:
	var push := Vector2.ZERO
	for e in world.nearby_enemies(global_position, 60.0):
		if e == self or e.dead:
			continue
		var d: Vector2 = global_position - e.global_position
		var l := d.length()
		if l > 0.1 and l < radius + e.radius + 6.0:
			push += d / l * 60.0
	return push


func take_damage(amount: float, dir: Vector2, _src) -> void:
	if dead:
		return
	hp -= amount
	flash = 1.0
	show_bar = 4.0
	aggro = true
	if state == "idle" or state == "return":
		state = "chase"
		if is_boss:
			world.boss_engaged(self)
	var poise := is_boss or kind == "vampire_brute"
	knock = dir * (60.0 if poise else 220.0)
	world.spawn_blood(global_position + Vector2(0, -36.0 * size_mult), dir, 8)
	world.spawn_damage_number(global_position + Vector2(0, -80.0 * size_mult), amount)
	if not poise and state != "lunge":
		set_action("hurt")
		if state == "windup":
			state = "recover"
			state_t = 0.0
	if hp <= 0.0:
		_die()


func _die() -> void:
	dead = true
	hp = 0.0
	set_action("death")
	remove_from_group("enemies")
	col_shape.set_deferred("disabled", true)
	world.on_enemy_killed(self)


func _draw() -> void:
	super._draw()
	if dead or is_boss:
		return
	if show_bar > 0.0 and hp < max_hp:
		var w := 46.0 * size_mult
		var y := -96.0 * size_mult
		draw_rect(Rect2(-w * 0.5 - 1, y - 1, w + 2, 7), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(-w * 0.5, y, w * hp / max_hp, 5), Color(0.8, 0.1, 0.15))
	if state == "windup":
		# aviso do ataque: brilho vermelho pulsante sobre a cabeça
		var a := 0.5 + 0.5 * sin(state_t * 30.0)
		draw_circle(Vector2(0, -104.0 * size_mult), 6.0, Color(1, 0.2, 0.2, a))
