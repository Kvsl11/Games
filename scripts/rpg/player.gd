extends "res://scripts/rpg/actor.gd"
## O caçador controlado pelo jogador.

var stamina := 100.0
var max_stamina := 100.0
var vials := 5
var rally := 0.0            # vida que ainda pode ser recuperada atacando
var rally_timer := 0.0
var attack_cd := 0.0
var dodge_t := 0.0
var dodge_dir := Vector2.ZERO
var heal_t := 0.0
var special_t := 0.0
var swing_side := 1.0
var hit_done := false
var stamina_delay := 0.0
var speed := 150.0
var cls := {}
var _after_t := 0.0
var _step_t := 0.0


func setup() -> void:
	cls = G.class_data()
	setup_body(G.sprite_id(), 1.0, 14.0)
	add_to_group("player")
	max_hp = G.max_hp()
	hp = max_hp
	max_stamina = G.max_stamina()
	stamina = max_stamina
	vials = D.VIALS
	speed = float(cls["speed"])
	fallback_color = D.COAT_COLORS[G.coat].lightened(0.25)
	apply_appearance()
	var cam := Camera2D.new()
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 7.0
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(D.WORLD_SIZE.x)
	cam.limit_bottom = int(D.WORLD_SIZE.y)
	cam.offset = Vector2(0, -30)
	add_child(cam)
	cam.make_current()


func apply_appearance() -> void:
	if mat == null:
		return
	var hc: Color = D.HAIR_COLORS[G.hair]
	var cc: Color = D.COAT_COLORS[G.coat]
	var st: Color = D.SKIN_TONES[G.skin]
	mat.set_shader_parameter("use_keys", true)
	mat.set_shader_parameter("hair_color", Vector3(hc.r, hc.g, hc.b))
	mat.set_shader_parameter("coat_color", Vector3(cc.r, cc.g, cc.b))
	mat.set_shader_parameter("skin_tint", Vector3(st.r, st.g, st.b))


func busy() -> bool:
	return dead or dodge_t > 0.0 or heal_t > 0.0 or special_t > 0.0 or (action == "attack" and action_t < 0.3) or (action == "hurt" and action_t < 0.22)


func _physics_process(delta: float) -> void:
	invuln = maxf(0.0, invuln - delta)
	attack_cd = maxf(0.0, attack_cd - delta)
	stamina_delay = maxf(0.0, stamina_delay - delta)
	rally_timer = maxf(0.0, rally_timer - delta)
	if rally_timer <= 0.0:
		rally = maxf(0.0, rally - 25.0 * delta)
	if dead:
		velocity = Vector2.ZERO
		update_visuals(delta)
		return
	if stamina_delay <= 0.0 and dodge_t <= 0.0:
		stamina = minf(max_stamina, stamina + D.STAMINA_REGEN * delta)

	var input := G.move_input
	var kb := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if kb != Vector2.ZERO:
		input = kb.normalized()
	if input.length() > 1.0:
		input = input.normalized()

	# ações
	if not busy():
		if G.consume("attack"):
			_start_attack()
		elif G.consume("dodge"):
			_start_dodge(input)
		elif G.consume("special"):
			_start_special()
		elif G.consume("heal"):
			_start_heal()
		elif G.consume("interact"):
			world.player_interact()
	else:
		# guarda o toque de esquiva para sair do golpe rápido
		if dodge_t <= 0.0 and G.consume("dodge") and action == "attack" and action_t > 0.15:
			_start_dodge(input)

	# movimento
	if dodge_t > 0.0:
		dodge_t -= delta
		velocity = dodge_dir * D.DODGE_SPEED * (0.55 + dodge_t / D.DODGE_TIME * 0.6)
		_after_t -= delta
		if _after_t <= 0.0:
			_after_t = 0.05
			world.spawn_afterimage(self)
	elif heal_t > 0.0:
		heal_t -= delta
		velocity = input * speed * 0.35
	elif special_t > 0.0:
		special_t -= delta
		if cls["special"] == "investida":
			velocity = facing * 520.0
			_lunge_hits()
		else:
			velocity = Vector2.ZERO
	elif action == "attack" and action_t < 0.3:
		velocity = facing * (90.0 if action_t < 0.12 else 10.0)
		if not hit_done and action_t >= attack_frame_split:
			hit_done = true
			_melee_hit()
	elif action == "hurt" and action_t < 0.22:
		velocity = Vector2.ZERO
	else:
		velocity = input * speed
		if input.length() > 0.1:
			facing = input.normalized()
			set_action("walk")
			_step_t -= delta
			if _step_t <= 0.0:
				_step_t = 0.34
				world.sfx("step")
		else:
			set_action("idle")
	velocity += knock
	apply_knockback(delta)
	move_and_slide()
	update_visuals(delta)


func _start_attack() -> void:
	if stamina < D.ATTACK_COST * 0.5 or attack_cd > 0.0:
		return
	stamina -= D.ATTACK_COST
	stamina_delay = 0.5
	attack_cd = float(cls["attack_cd"])
	set_action("idle")
	set_action("attack")
	hit_done = false
	swing_side = -swing_side
	world.sfx("swing")


func _melee_hit() -> void:
	var rng = float(cls["range"])
	var arc = deg_to_rad(float(cls["arc"]))
	var dmg := G.damage()
	world.spawn_slash(global_position + Vector2(0, -34), facing, rng, swing_side)
	var hit_any := false
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.dead:
			continue
		var to: Vector2 = e.global_position - global_position
		if to.length() > rng + e.radius + 10.0:
			continue
		if to.length() > 8.0 and absf(facing.angle_to(to)) > arc:
			continue
		e.take_damage(dmg, to.normalized(), self)
		hit_any = true
		if rally > 0.0:
			var gain := minf(rally, dmg * 0.8)
			rally -= gain
			hp = minf(max_hp, hp + gain)
	if hit_any:
		world.sfx("hit")
		world.hitstop(0.04)


func _start_dodge(input: Vector2) -> void:
	if stamina < D.DODGE_COST * 0.5:
		return
	stamina -= D.DODGE_COST
	stamina_delay = 0.6
	dodge_dir = input.normalized() if input.length() > 0.2 else facing
	facing = dodge_dir
	dodge_t = D.DODGE_TIME
	invuln = D.DODGE_TIME
	set_action("walk")
	world.sfx("dodge")


func _start_heal() -> void:
	if vials <= 0 or hp >= max_hp:
		return
	vials -= 1
	heal_t = 0.6
	hp = minf(max_hp, hp + max_hp * D.VIAL_HEAL)
	rally = 0.0
	world.spawn_heal_fx(self)
	world.sfx("heal")


func _start_special() -> void:
	var cost = float(cls["special_cost"])
	if stamina < cost:
		return
	stamina -= cost
	stamina_delay = 0.7
	match cls["special"]:
		"pistola":
			special_t = 0.25
			set_action("attack")
			hit_done = true
			world.spawn_projectile("bala", global_position + Vector2(0, -36) + facing * 20.0, facing, 9.0, true)
			world.sfx("shot")
			world.flash_light(global_position + facing * 30.0)
		"investida":
			special_t = 0.28
			set_action("attack")
			hit_done = true
			_lunge_targets.clear()
			world.sfx("dodge")
		"chama":
			special_t = 0.35
			set_action("attack")
			hit_done = true
			world.spawn_projectile("chama", global_position + Vector2(0, -36) + facing * 20.0, facing, 26.0, true)
			world.sfx("magic")


var _lunge_targets = []


func _lunge_hits() -> void:
	invuln = maxf(invuln, 0.05)
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.dead or e in _lunge_targets:
			continue
		if e.global_position.distance_to(global_position) < 46.0 + e.radius:
			_lunge_targets.append(e)
			e.take_damage(G.damage() * 1.5, facing, self)
			world.sfx("hit")
			world.spawn_slash(e.global_position + Vector2(0, -30), facing, 50.0, 1.0)


func take_damage(amount: float, dir: Vector2, _src) -> void:
	if dead or invuln > 0.0:
		return
	hp -= amount
	rally = minf(amount * D.RALLY_RATIO, max_hp * 0.5)
	rally_timer = D.RALLY_WINDOW
	invuln = D.INVULN_AFTER_HIT
	flash = 1.0
	knock = dir * 260.0
	heal_t = 0.0
	special_t = 0.0
	set_action("hurt")
	world.spawn_blood(global_position + Vector2(0, -36), dir, 10)
	world.sfx("hurt")
	world.shake(6.0)
	G.vibrate(60)
	if hp <= 0.0:
		hp = 0.0
		dead = true
		set_action("death")
		col_shape.set_deferred("disabled", true)
		world.on_player_died()


func revive_at(pos: Vector2) -> void:
	global_position = pos
	dead = false
	death_done = false
	dissolve = 0.0
	hp = max_hp
	stamina = max_stamina
	vials = D.VIALS
	rally = 0.0
	knock = Vector2.ZERO
	action = "idle"
	if sprite != null:
		sprite.rotation = 0.0
	col_shape.set_deferred("disabled", false)
	invuln = 1.0


func refresh_stats() -> void:
	max_hp = G.max_hp()
	max_stamina = G.max_stamina()
	hp = max_hp
	stamina = max_stamina
