extends CharacterBody2D
## Base de todo personagem animado (jogador e inimigos).
##
## Folhas de sprite (geradas pelo pipeline de arte), grades de 4x3 células de 192x192 px,
## pés em (96, 180) de cada célula:
##   <id>_walk.png  linha 0: andando para baixo (4 quadros)
##                  linha 1: andando para a direita (4 quadros; a esquerda é espelhada)
##                  linha 2: andando para cima (4 quadros)
##   <id>_act.png   linha 0: ataque p/ baixo (preparo, golpe), ataque p/ direita (preparo, golpe)
##                  linha 1: ataque p/ cima (preparo, golpe), dano p/ baixo, dano p/ direita
##                  linha 2: morte (4 quadros, de lado)
## Sem a arte, o personagem é desenhado com formas simples (para testes).

const D = preload("res://scripts/rpg/data.gd")
const RECOLOR = preload("res://shaders/recolor.gdshader")
const CELL := 192.0
const FEET_Y := 180.0
const ART_SCALE := 0.72

enum Dir { DOWN, SIDE, UP }

var world  # world.gd
var facing := Vector2.DOWN
var hp := 100.0
var max_hp := 100.0
var dead := false
var radius := 14.0
var size_mult := 1.0
var flash := 0.0
var invuln := 0.0
var knock := Vector2.ZERO
var anim_t := 0.0
var action := "idle"          # idle, walk, attack, hurt, death
var action_t := 0.0
var attack_frame_split := 0.18  # tempo do preparo antes do golpe
var death_done := false
var dissolve := 0.0
var fallback_color := Color(0.5, 0.5, 0.55)
var tint := Color.WHITE

var sprite: Sprite2D
var col_shape: CollisionShape2D
var mat: ShaderMaterial
var tex_walk: Texture2D
var tex_act: Texture2D
var pose_mode := false
var tex_pose: Texture2D
var tex_attack: Texture2D
var base_scale := Vector2.ONE
const POSE_SCALE := 0.36


func setup_body(sprite_id: String, scale_mult: float, body_radius: float) -> void:
	size_mult = scale_mult
	radius = body_radius * scale_mult
	col_shape = CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	col_shape.shape = circle
	add_child(col_shape)
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	tex_walk = _load_tex("res://assets/chars/%s_walk.png" % sprite_id)
	tex_act = _load_tex("res://assets/chars/%s_act.png" % sprite_id)
	if tex_walk == null:
		# modo pose: uma pose parada + pose de ataque, animadas por código
		tex_pose = _load_tex("res://assets/chars/%s_pose.png" % sprite_id)
		tex_attack = _load_tex("res://assets/chars/%s_attack.png" % sprite_id)
		if tex_pose != null:
			pose_mode = true
			sprite = Sprite2D.new()
			sprite.texture = tex_pose
			base_scale = Vector2.ONE * POSE_SCALE * scale_mult
			sprite.scale = base_scale
			sprite.offset = Vector2(0, -(378.0 - tex_pose.get_height() * 0.5))
			mat = ShaderMaterial.new()
			mat.shader = RECOLOR
			sprite.material = mat
			add_child(sprite)
	if tex_walk != null:
		sprite = Sprite2D.new()
		sprite.hframes = 4
		sprite.vframes = 3
		sprite.texture = tex_walk
		sprite.scale = Vector2.ONE * ART_SCALE * scale_mult
		sprite.offset = Vector2(0, -(FEET_Y - CELL * 0.5))
		mat = ShaderMaterial.new()
		mat.shader = RECOLOR
		sprite.material = mat
		add_child(sprite)


static func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func dir_index() -> int:
	if absf(facing.x) > absf(facing.y) * 0.8:
		return Dir.SIDE
	return Dir.DOWN if facing.y >= 0.0 else Dir.UP


func set_action(a: String) -> void:
	if dead and a != "death":
		return
	if action != a:
		action = a
		action_t = 0.0


func update_visuals(delta: float) -> void:
	anim_t += delta
	action_t += delta
	flash = maxf(0.0, flash - delta * 5.0)
	if death_done:
		dissolve = minf(1.0, dissolve + delta * 0.9)
	if sprite != null:
		_update_sprite_frame()
		mat.set_shader_parameter("flash", flash)
		mat.set_shader_parameter("dissolve", dissolve)
		mat.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	queue_redraw()


func _update_pose() -> void:
	var tex := tex_pose
	var rot := 0.0
	var sq := 0.0
	var bob := 0.0
	var flip := facing.x < -0.05
	match action:
		"walk":
			var s := sin(anim_t * 11.0)
			rot = s * 0.07
			bob = -absf(s) * 5.0
			sq = absf(s) * 0.04 - 0.015
		"attack":
			if action_t < attack_frame_split:
				rot = -0.14
				sq = -0.04
			else:
				if tex_attack != null:
					tex = tex_attack
				rot = 0.1 * maxf(0.0, 1.0 - (action_t - attack_frame_split) * 4.0)
				sq = 0.05
		"hurt":
			rot = -0.2
			sq = 0.06
		"death":
			var k := minf(1.0, action_t / 0.45)
			rot = lerpf(0.0, 1.45, k * k)
			bob = k * 10.0
		_:
			sq = sin(anim_t * 2.2) * 0.012
	if flip:
		rot = -rot
	sprite.texture = tex
	sprite.offset = Vector2(0, -(378.0 - tex.get_height() * 0.5))
	sprite.flip_h = flip
	sprite.rotation = rot
	sprite.position = Vector2(0, bob)
	sprite.scale = Vector2(base_scale.x * (1.0 + sq), base_scale.y * (1.0 - sq))


func _update_sprite_frame() -> void:
	if pose_mode:
		_update_pose()
		return
	var d := dir_index()
	sprite.flip_h = d == Dir.SIDE and facing.x < 0.0
	var frame := 0
	match action:
		"walk":
			sprite.texture = tex_walk
			frame = d * 4 + int(anim_t * 8.0) % 4
		"attack":
			if tex_act == null:
				sprite.texture = tex_walk
				frame = d * 4 + 1
			else:
				sprite.texture = tex_act
				var f := 0 if action_t < attack_frame_split else 1
				if d == Dir.DOWN:
					frame = f
				elif d == Dir.SIDE:
					frame = 2 + f
				else:
					frame = 4 + f
		"hurt":
			if tex_act == null:
				sprite.texture = tex_walk
				frame = d * 4
			else:
				sprite.texture = tex_act
				frame = 7 if d == Dir.SIDE else 6
		"death":
			if tex_act == null:
				sprite.texture = tex_walk
				frame = d * 4
				sprite.rotation = lerpf(sprite.rotation, (PI * 0.5) * (-1.0 if facing.x < 0.0 else 1.0), 0.2)
			else:
				sprite.texture = tex_act
				sprite.flip_h = facing.x < 0.0
				frame = 8 + mini(3, int(action_t / 0.16))
		_:
			sprite.texture = tex_walk
			# respiração: alterna devagar entre o 1º e o 3º quadro de caminhada
			frame = d * 4 + (2 if int(anim_t * 1.6) % 2 == 1 else 0)
	sprite.frame = frame


func _draw() -> void:
	# sombra no chão
	var sh := Color(0, 0, 0, 0.38 * (1.0 - dissolve))
	_ellipse(Vector2(0, 2), radius * 1.6, radius * 0.6, sh)
	if sprite == null:
		_draw_fallback()


func _draw_fallback() -> void:
	var a := 1.0 - dissolve
	var col := fallback_color.lerp(Color(1, 0.3, 0.3), flash)
	col.a = a
	var h := 70.0 * size_mult
	if action == "death":
		_ellipse(Vector2(0, -8), h * 0.45, 12.0 * size_mult, col)
		return
	var bob := sin(anim_t * 12.0) * 2.0 if action == "walk" else 0.0
	draw_rect(Rect2(-12 * size_mult, -h * 0.75 + bob, 24 * size_mult, h * 0.7), col)
	draw_circle(Vector2(0, -h * 0.85 + bob), 11.0 * size_mult, col.lightened(0.2))
	draw_line(Vector2(0, -h * 0.5), Vector2(0, -h * 0.5) + facing * 26.0 * size_mult, Color(1, 1, 1, 0.6 * a), 3.0)


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	if rx < 1.0 or ry < 1.0 or col.a <= 0.01:
		return
	var pts := PackedVector2Array()
	for i in 18:
		var ang := TAU * float(i) / 18.0
		pts.append(c + Vector2(cos(ang) * rx, sin(ang) * ry))
	draw_colored_polygon(pts, col)


func apply_knockback(delta: float) -> void:
	knock = knock.move_toward(Vector2.ZERO, 900.0 * delta)
