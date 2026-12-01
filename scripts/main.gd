extends Node2D
## Cérebro Express — arcade de sobrevivência num fast food para zumbis.
## Toque numa fila para mover a cozinheira; use os botões para servir
## cérebro ou suco verde. Não deixe nenhum zumbi chegar ao balcão!

const B = preload("res://scripts/balance.gd")
const DU = preload("res://scripts/draw_util.gd")
const SfxScript = preload("res://scripts/sfx.gd")
const SaveScript = preload("res://scripts/save_data.gd")

# Arte ilustrada (gerada em alta resolução; personagens em 3x, cenário em 1,5x).
const TEX_BG = preload("res://assets/sprites/background.png")
const TEX_LOGO = preload("res://assets/sprites/logo.png")
const TEX_SPLASH = preload("res://assets/sprites/menu_splash.jpg")
const TEX_BRAIN = preload("res://assets/sprites/brain.png")
const TEX_DRINK = preload("res://assets/sprites/drink.png")
const TEX_PLATE = preload("res://assets/sprites/plate.png")
# Personagens gerados no Higgsfield (recortados do fundo; 420x390, 3 px por unidade).
const TEX_COOK = preload("res://assets/sprites/cook.png")
const TEX_ZOMBIE = [
	preload("res://assets/sprites/zombie0.png"),
	preload("res://assets/sprites/zombie1.png"),
	preload("res://assets/sprites/zombie2.png"),
]
const FONT_TITLE_FILE = preload("res://assets/fonts/LuckiestGuy.ttf")
const FONT_UI_FILE = preload("res://assets/fonts/Fredoka.ttf")
# Nos PNGs de personagem (420x390), os pés ficam neste pixel:
const CHAR_FEET := Vector2(210, 378)
const CHAR_PX := 3.0
const ZOMBIE_SCALE := 1.0

enum State { MENU, HOWTO, SETTINGS, COUNTDOWN, PLAYING, PAUSED, GAMEOVER }

const COL_TEXT := Color("fff4e6")
const COL_YELLOW := Color("ffd23f")
const COL_PINK := Color("ff4fa3")
const COL_GREEN := Color("9cff3a")
const COL_TEAL := Color("3ee6c1")
const COL_RED := Color("ff3b5c")
const COL_ORANGE := Color("ff9f1c")
const COL_PANEL := Color("1d1236")


class Zombie:
	var lane := 0
	var x := 0.0
	var speed := 40.0
	var kind := 0
	var want := 0
	var hp := 1
	var leaving := false
	var angry := false
	var has_plate := false
	var plate_timer := 0.0
	var anim := 0.0
	var flash := 0.0
	var dead := false


class Food:
	var lane := 0
	var x := 0.0
	var kind := 0
	var dead := false


class Plate:
	var lane := 0
	var x := 0.0
	var spin := 0.0
	var dead := false


class Fx:
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var color := Color.WHITE
	var life := 1.0
	var max_life := 1.0
	var size := 4.0
	var text := ""


var state := State.MENU
var font: Font
var font_title: Font
var sfx  # sfx.gd
var save  # save_data.gd
var rng := RandomNumberGenerator.new()
var t := 0.0

# partida
var cook_lane := 1
var cook_y := 0.0
var throw_anim := 0.0
var throw_cd := 0.0
var zombies: Array = []  # de Zombie
var foods: Array = []  # de Food
var plates: Array = []  # de Plate
var fx: Array = []  # de Fx
var score := 0
var time_alive := 0.0
var horde := 0.0
var combo := 0
var served := 0
var plates_caught := 0
var plates_broken := 0
var wasted := 0
var spawn_timer := 0.0
var countdown := 0.0
var last_count := 0
var shake := 0.0
var lose_reason := ""
var new_record := false

# cenário
var stars: Array[Vector3] = []
var tombs: Array[Vector3] = []
var puddles: Array[Vector3] = []
var menu_zombies: Array = []


func _ready() -> void:
	rng.randomize()
	var fv := FontVariation.new()
	fv.base_font = FONT_UI_FILE
	fv.variation_opentype = {"wght": 600}
	font = fv
	font_title = FONT_TITLE_FILE
	save = SaveScript.new()
	save.load_data()
	sfx = SfxScript.new()
	add_child(sfx)
	sfx.sound_on = save.sound
	sfx.set_music(save.music)
	_build_scenery()
	cook_y = _feet_y(cook_lane)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if state == State.PLAYING or state == State.COUNTDOWN:
			state = State.PAUSED


# ---------------------------------------------------------------- cenário

func _build_scenery() -> void:
	stars.clear()
	for i in 45:
		stars.append(Vector3(rng.randf_range(0, 1280), rng.randf_range(0, 96), rng.randf_range(0.6, 1.8)))
	tombs.clear()
	for row in B.LANES + 1:
		var y := B.LANE_TOP + row * B.LANE_H
		var x := rng.randf_range(20, 90)
		while x < B.COUNTER_X - 50:
			tombs.append(Vector3(x, y + rng.randf_range(-2, 6), rng.randi_range(0, 2)))
			x += rng.randf_range(110, 240)
	puddles.clear()
	for lane in B.LANES:
		for i in 2:
			puddles.append(Vector3(rng.randf_range(100, 900), _feet_y(lane) - rng.randf_range(10, 40), rng.randf_range(14, 26)))
	menu_zombies.clear()
	for lane in B.LANES:
		var z := Zombie.new()
		z.lane = lane
		z.kind = rng.randi_range(0, 2)
		z.x = rng.randf_range(-100, 900)
		z.speed = rng.randf_range(30, 60) * float(B.KIND_SPEED[z.kind])
		z.anim = rng.randf() * 6.0
		menu_zombies.append(z)


func _feet_y(lane: int) -> float:
	return B.LANE_TOP + lane * B.LANE_H + B.LANE_H - 24.0


# ---------------------------------------------------------------- ciclo

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	t += dt
	match state:
		State.MENU, State.HOWTO, State.SETTINGS:
			for z in menu_zombies:
				z.x += z.speed * dt
				z.anim += dt
				if z.x > B.COUNTER_X + 60:
					z.x = -60
		State.COUNTDOWN:
			countdown -= dt
			var c := ceili(countdown)
			if c != last_count:
				last_count = c
				if c > 0:
					sfx.play("tick")
			if countdown <= 0.0:
				state = State.PLAYING
				sfx.play("go")
		State.PLAYING:
			_update_game(dt)
	if state != State.PAUSED:
		_update_fx(dt)
	cook_y = lerpf(cook_y, _feet_y(cook_lane), minf(1.0, dt * 20.0))
	if shake > 0.0:
		shake = maxf(0.0, shake - dt * 25.0)
		position = Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake))
	else:
		position = Vector2.ZERO
	queue_redraw()


func _difficulty() -> float:
	return clampf(time_alive / B.RAMP_TIME, 0.0, 1.0)


func _spawn_interval() -> float:
	var base := lerpf(B.SPAWN_START, B.SPAWN_END, _difficulty())
	return base / (1.0 + horde / 100.0 * B.HORDE_SPAWN_BONUS) * rng.randf_range(0.8, 1.2)


func _spawn_zombie() -> void:
	var lane := rng.randi_range(0, B.LANES - 1)
	for i in 4:
		var busy := false
		for z in zombies:
			if z.lane == lane and not z.leaving and z.x < B.SPAWN_X + 60.0:
				busy = true
				break
		if not busy:
			break
		lane = (lane + 1) % B.LANES
	var kind := 0
	var r := rng.randf()
	if time_alive > B.FAT_UNLOCK and r < B.FAT_CHANCE:
		kind = 2
	elif time_alive > B.RUNNER_UNLOCK and r < B.FAT_CHANCE + B.RUNNER_CHANCE:
		kind = 1
	var z := Zombie.new()
	z.lane = lane
	z.kind = kind
	z.x = B.SPAWN_X
	z.want = rng.randi_range(0, 1)
	z.hp = int(B.KIND_HP[kind])
	z.anim = rng.randf() * 6.0
	var spd := lerpf(B.SPEED_MIN, B.SPEED_MAX, _difficulty())
	spd *= float(B.KIND_SPEED[kind]) * (1.0 + horde / 100.0 * B.HORDE_SPEED_BONUS)
	z.speed = spd * rng.randf_range(0.9, 1.1)
	zombies.append(z)


func _update_game(dt: float) -> void:
	time_alive += dt
	throw_cd -= dt
	throw_anim = maxf(0.0, throw_anim - dt)
	horde = maxf(0.0, horde - B.HORDE_DECAY * dt)

	spawn_timer -= dt
	if spawn_timer <= 0.0:
		_spawn_zombie()
		spawn_timer = _spawn_interval()

	# comida deslizando pelas filas
	for f in foods:
		f.x -= B.FOOD_SPEED * dt
		var target: Zombie = null
		for z in zombies:
			if z.lane == f.lane and not z.leaving and z.x + 22.0 >= f.x:
				if target == null or z.x > target.x:
					target = z
		if target != null:
			f.dead = true
			_hit(target, f)
		elif f.x < B.WASTE_X:
			f.dead = true
			wasted += 1
			combo = 0
			score = maxi(0, score - B.WASTE_PENALTY)
			_add_horde(B.HORDE_WASTE)
			_float_text("Desperdício! -%d" % B.WASTE_PENALTY, Vector2(90, _feet_y(f.lane) - 60), COL_ORANGE)
			sfx.play("waste")

	# zumbis
	for z in zombies:
		z.anim += dt
		z.flash = maxf(0.0, z.flash - dt)
		if z.leaving:
			z.x -= B.LEAVE_SPEED * dt
			if z.has_plate:
				z.plate_timer -= dt
				if z.plate_timer <= 0.0 and z.x > 0.0:
					z.has_plate = false
					var p := Plate.new()
					p.lane = z.lane
					p.x = z.x + 20.0
					plates.append(p)
			if z.x < -80.0:
				z.dead = true
		else:
			z.x += z.speed * dt
			if z.x >= B.LOSE_X:
				_game_over("Um zumbi faminto invadiu o balcão pela fila %d." % (z.lane + 1))
				return

	# pratos vazios voltando
	for p in plates:
		p.x += B.PLATE_SPEED * dt
		p.spin += dt * 10.0
		if p.x >= B.FOOD_START_X:
			p.dead = true
			var pos := Vector2(B.COUNTER_X - 30, _feet_y(p.lane) - 50)
			if p.lane == cook_lane:
				plates_caught += 1
				score += B.PLATE_POINTS
				_float_text("+%d" % B.PLATE_POINTS, pos, COL_TEAL)
				sfx.play("catch")
			else:
				plates_broken += 1
				combo = 0
				_add_horde(B.HORDE_BREAK)
				_float_text("CRASH!", pos, COL_RED)
				_burst(pos, Color("f4f4fa"), 14)
				shake = 6.0
				sfx.play("crash")
				_vibrate(60)

	zombies = zombies.filter(func(z: Zombie) -> bool: return not z.dead)
	foods = foods.filter(func(f: Food) -> bool: return not f.dead)
	plates = plates.filter(func(p: Plate) -> bool: return not p.dead)


func _hit(z: Zombie, f: Food) -> void:
	var pos := Vector2(z.x, _feet_y(z.lane) - 90)
	if f.kind == z.want:
		z.hp -= 1
		z.flash = 0.12
		combo += 1
		served += 1
		var pts := int(B.KIND_POINTS[z.kind]) * _multiplier()
		if z.hp <= 0:
			z.leaving = true
			z.has_plate = rng.randf() < B.PLATE_CHANCE
			z.plate_timer = rng.randf_range(0.35, 1.1)
		else:
			z.x -= 50.0
			z.want = rng.randi_range(0, 1)
			pts = int(pts / 2)
		score += pts
		horde = maxf(0.0, horde - B.HORDE_SERVE_RELIEF)
		_float_text("+%d" % pts, pos, COL_GREEN)
		_burst(pos + Vector2(0, 30), DU.BRAIN if f.kind == 0 else DU.DRINK, 8)
		sfx.play("serve")
		if combo > 0 and combo % B.COMBO_STEP == 0 and _multiplier() <= B.COMBO_MAX:
			_float_text("COMBO x%d!" % _multiplier(), Vector2(640, 140), COL_YELLOW, 32)
	else:
		combo = 0
		z.angry = true
		z.flash = 0.2
		z.speed *= B.WRONG_SPEED_MULT
		_add_horde(B.HORDE_WRONG)
		_float_text("Pedido errado!", pos, COL_RED)
		sfx.play("wrong")
		_vibrate(40)


func _multiplier() -> int:
	return mini(1 + combo / B.COMBO_STEP, B.COMBO_MAX)


func _add_horde(amount: float) -> void:
	horde += amount
	if horde >= 100.0:
		horde = B.HORDE_BURST_RESET
		for i in B.BURST_ZOMBIES:
			_spawn_zombie()
		_float_text("A HORDA ESTOUROU!", Vector2(640, 180), COL_RED, 40)
		shake = 10.0
		sfx.play("burst")
		_vibrate(150)


func _serve(kind: int) -> void:
	if state != State.PLAYING or throw_cd > 0.0:
		return
	throw_cd = B.THROW_COOLDOWN
	throw_anim = 0.15
	var f := Food.new()
	f.lane = cook_lane
	f.x = B.FOOD_START_X
	f.kind = kind
	foods.append(f)
	sfx.play("throw")


func _move(lane: int) -> void:
	if state != State.PLAYING:
		return
	lane = clampi(lane, 0, B.LANES - 1)
	if lane != cook_lane:
		cook_lane = lane
		sfx.play("move")


func _start_game() -> void:
	zombies.clear()
	foods.clear()
	plates.clear()
	fx.clear()
	score = 0
	time_alive = 0.0
	horde = 0.0
	combo = 0
	served = 0
	plates_caught = 0
	plates_broken = 0
	wasted = 0
	cook_lane = 1
	spawn_timer = B.FIRST_SPAWN
	countdown = 3.0
	last_count = 0
	new_record = false
	state = State.COUNTDOWN


func _game_over(reason: String) -> void:
	lose_reason = reason
	state = State.GAMEOVER
	new_record = score > save.best_score
	if new_record:
		save.best_score = score
	if time_alive > save.best_time:
		save.best_time = time_alive
	save.save_data()
	shake = 12.0
	sfx.play("gameover")
	_vibrate(300)


func _go_back() -> void:
	match state:
		State.PLAYING, State.COUNTDOWN:
			state = State.PAUSED
		State.PAUSED:
			state = State.PLAYING
		State.HOWTO, State.SETTINGS, State.GAMEOVER:
			state = State.MENU
		State.MENU:
			get_tree().quit()


func _vibrate(ms: int) -> void:
	if save.vibration:
		Input.vibrate_handheld(ms)


# ---------------------------------------------------------------- efeitos

func _float_text(s: String, pos: Vector2, col: Color, size: int = 24) -> void:
	var f := Fx.new()
	f.text = s
	f.pos = pos
	f.vel = Vector2(0, -45)
	f.color = col
	f.life = 1.1
	f.max_life = 1.1
	f.size = size
	fx.append(f)


func _burst(pos: Vector2, col: Color, n: int) -> void:
	for i in n:
		var f := Fx.new()
		f.pos = pos
		f.vel = Vector2(rng.randf_range(-160, 160), rng.randf_range(-220, -40))
		f.color = col
		f.life = rng.randf_range(0.35, 0.7)
		f.max_life = f.life
		f.size = rng.randf_range(2.5, 5.0)
		fx.append(f)


func _update_fx(dt: float) -> void:
	for f in fx:
		f.life -= dt
		f.pos += f.vel * dt
		if f.text == "":
			f.vel.y += 500.0 * dt
	fx = fx.filter(func(f: Fx) -> bool: return f.life > 0.0)


# ---------------------------------------------------------------- entrada

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var local := make_input_local(mb) as InputEventMouseButton
			_on_tap(local.position)
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			_on_key(k.keycode)


func _on_tap(p: Vector2) -> void:
	for b in _buttons():
		var r: Rect2 = b["rect"]
		if r.has_point(p):
			_press(String(b["id"]))
			return
	if state == State.PLAYING:
		var lanes_bottom := B.LANE_TOP + B.LANES * B.LANE_H
		if p.y >= B.LANE_TOP and p.y < lanes_bottom:
			_move(int((p.y - B.LANE_TOP) / B.LANE_H))


func _on_key(key: Key) -> void:
	match state:
		State.PLAYING:
			match key:
				KEY_UP, KEY_W:
					_move(cook_lane - 1)
				KEY_DOWN, KEY_S:
					_move(cook_lane + 1)
				KEY_1, KEY_2, KEY_3, KEY_4:
					_move(int(key - KEY_1))
				KEY_Z, KEY_J, KEY_LEFT, KEY_A:
					_serve(0)
				KEY_X, KEY_K, KEY_RIGHT, KEY_D:
					_serve(1)
				KEY_ESCAPE, KEY_P:
					state = State.PAUSED
		State.PAUSED:
			if key in [KEY_ESCAPE, KEY_P, KEY_ENTER, KEY_SPACE]:
				state = State.PLAYING
		State.MENU:
			if key in [KEY_ENTER, KEY_SPACE]:
				_start_game()
		State.GAMEOVER:
			if key in [KEY_ENTER, KEY_SPACE]:
				_start_game()
			elif key == KEY_ESCAPE:
				state = State.MENU
		State.HOWTO, State.SETTINGS:
			if key in [KEY_ESCAPE, KEY_ENTER, KEY_SPACE]:
				state = State.MENU


func _press(id: String) -> void:
	if not (id.begins_with("serve") or id.begins_with("lane")):
		sfx.play("click")
	match id:
		"play", "retry":
			_start_game()
		"howto":
			state = State.HOWTO
		"settings":
			state = State.SETTINGS
		"menu", "back":
			state = State.MENU
		"pause":
			state = State.PAUSED
		"resume":
			state = State.PLAYING
		"serve0":
			_serve(0)
		"serve1":
			_serve(1)
		"snd":
			save.sound = not save.sound
			sfx.sound_on = save.sound
			save.save_data()
		"mus":
			save.music = not save.music
			sfx.set_music(save.music)
			save.save_data()
		"vib":
			save.vibration = not save.vibration
			save.save_data()
			_vibrate(80)
		"reset":
			save.best_score = 0
			save.best_time = 0.0
			save.save_data()
			_float_text("Recorde zerado", Vector2(640, 620), COL_YELLOW, 26)
		_:
			if id.begins_with("lane"):
				_move(int(id.substr(4)))


func _btn(id: String, r: Rect2, label: String, style: String = "secondary") -> Dictionary:
	return {"id": id, "rect": r, "label": label, "style": style}


func _onoff(v: bool) -> String:
	return "LIGADO" if v else "DESLIGADO"


func _buttons() -> Array:
	match state:
		State.MENU:
			return [
				_btn("play", Rect2(490, 470, 300, 86), "JOGAR", "primary"),
				_btn("howto", Rect2(400, 576, 230, 58), "COMO JOGAR"),
				_btn("settings", Rect2(650, 576, 230, 58), "AJUSTES"),
			]
		State.HOWTO:
			return [_btn("back", Rect2(540, 594, 200, 62), "VOLTAR", "primary")]
		State.SETTINGS:
			return [
				_btn("snd", Rect2(440, 220, 400, 62), "SOM: " + _onoff(save.sound)),
				_btn("mus", Rect2(440, 295, 400, 62), "MÚSICA: " + _onoff(save.music)),
				_btn("vib", Rect2(440, 370, 400, 62), "VIBRAÇÃO: " + _onoff(save.vibration)),
				_btn("reset", Rect2(440, 445, 400, 62), "ZERAR RECORDE", "danger"),
				_btn("back", Rect2(540, 540, 200, 62), "VOLTAR", "primary"),
			]
		State.PLAYING:
			var list := [
				_btn("pause", Rect2(1206, 8, 62, 50), "II"),
				_btn("serve0", Rect2(745, 634, 245, 80), "CÉREBRO", "serve0"),
				_btn("serve1", Rect2(1005, 634, 265, 80), "SUCO", "serve1"),
			]
			for i in B.LANES:
				list.append(_btn("lane%d" % i, Rect2(1196, _feet_y(i) - 70, 72, 72), str(i + 1), "lane"))
			return list
		State.PAUSED:
			return [
				_btn("resume", Rect2(490, 330, 300, 74), "CONTINUAR", "primary"),
				_btn("menu", Rect2(540, 425, 200, 62), "MENU"),
			]
		State.GAMEOVER:
			return [
				_btn("retry", Rect2(395, 520, 330, 70), "TENTAR NOVAMENTE", "go"),
				_btn("menu", Rect2(745, 520, 140, 70), "MENU"),
			]
	return []


# ---------------------------------------------------------------- desenho

func _draw() -> void:
	var in_game := state in [State.COUNTDOWN, State.PLAYING, State.PAUSED, State.GAMEOVER]
	_draw_scene(in_game)
	if in_game:
		_draw_hud()
	_draw_fx()
	match state:
		State.MENU:
			_draw_menu()
		State.HOWTO:
			_draw_howto()
		State.SETTINGS:
			_draw_settings()
		State.COUNTDOWN:
			_draw_countdown()
		State.PAUSED:
			_draw_overlay("PAUSADO", "O balcão espera por você.")
		State.GAMEOVER:
			_draw_gameover()
	for b in _buttons():
		_draw_button(b)


func _draw_scene(in_game: bool) -> void:
	draw_texture_rect(TEX_BG, Rect2(-8, -8, 1296, 736), false)
	# névoa animada por cima do chão
	for i in 4:
		var fx_x := fmod(t * (12.0 + i * 5.0) + i * 380.0, 1500.0) - 250.0
		DU.ellipse(self, Vector2(fx_x, 190.0 + i * 120.0), 220, 26, Color(0.8, 0.72, 1.0, 0.05))
	# brilho pulsante das poças e velas
	var pulse := 0.5 + 0.5 * sin(t * 2.5)
	draw_rect(Rect2(-10, 60, B.COUNTER_X, 570), Color(0.48, 1.0, 0.3, 0.015 * pulse))

	if in_game:
		var lt := B.LANE_TOP + cook_lane * B.LANE_H
		DU.rrect(self, Rect2(-20, lt + 10, B.COUNTER_X + 20, B.LANE_H - 14), 12.0, Color(0.25, 1.0, 0.82, 0.07 + 0.03 * pulse))
		for lane in B.LANES:
			var fy := _feet_y(lane)
			for p in plates:
				if p.lane == lane:
					_draw_plate(p, fy)
			for z in zombies:
				if z.lane == lane:
					_draw_zombie(z, Vector2(z.x, fy))
			for f in foods:
				if f.lane == lane:
					_draw_food(f, fy)
		_draw_cook(Vector2(B.COOK_X, cook_y), 1.08)
	else:
		for z in menu_zombies:
			_draw_zombie(z, Vector2(z.x, _feet_y(z.lane)), false)


func _draw_char(tex: Texture2D, feet: Vector2, scale_v: float, flip: bool, rot: float = 0.0, mod: Color = Color.WHITE, squash: float = 0.0) -> void:
	var sc := scale_v / CHAR_PX
	var sx := sc * (1.0 + squash)
	var sy := sc * (1.0 - squash)
	draw_set_transform(feet, rot, Vector2(-sx if flip else sx, sy))
	draw_texture(tex, -CHAR_FEET, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_cook(feet: Vector2, scale_v: float) -> void:
	var bob := sin(t * 3.0) * 1.2
	var lean := -0.1 * (throw_anim / 0.15) if throw_anim > 0.0 else 0.0
	_draw_char(TEX_COOK, feet + Vector2(-6.0 * absf(lean) * 10.0, bob), scale_v, false, lean, Color.WHITE, sin(t * 3.0) * 0.01)


func _draw_item(kind: int, c: Vector2, size: float) -> void:
	var tex: Texture2D = TEX_BRAIN if kind == 0 else TEX_DRINK
	var k := size / 56.0
	var off := Vector2(28, 28) if kind == 0 else Vector2(28, 38)
	var sz := tex.get_size() / CHAR_PX * k
	draw_texture_rect(tex, Rect2(c - off * k, sz), false)


func _draw_zombie(z: Zombie, feet: Vector2, show_order: bool = true) -> void:
	var speed_anim := 9.0 if z.kind == 1 else 5.5
	var step := sin(z.anim * speed_anim)
	var bob := -absf(step) * (5.0 if z.kind == 1 else 3.5)
	var rot := step * (0.06 if z.kind == 1 else 0.045)
	var squash := absf(step) * 0.035 - 0.015
	var mod := Color.WHITE
	if z.flash > 0.0:
		mod = Color(1.8, 1.8, 1.8)
	elif z.angry:
		mod = Color(1.25, 0.78, 0.78)
	var sc := ZOMBIE_SCALE * (1.08 if z.kind == 2 else 1.0)
	DU.ellipse(self, feet + Vector2(0, 1), 26.0 * sc * (1.3 if z.kind == 2 else 1.0), 6.0, Color(0, 0, 0, 0.35))
	_draw_char(TEX_ZOMBIE[z.kind], feet + Vector2(0, bob), sc, z.leaving, rot, mod, squash)
	if z.leaving and z.has_plate:
		# prato vazio nas mãos (o zumbi está virado para a esquerda)
		var pp := feet + Vector2(-46.0 * sc, -70.0 * sc + bob)
		draw_texture_rect(TEX_PLATE, Rect2(pp - Vector2(20, 10), Vector2(40, 20)), false)
	if z.angry and not z.leaving:
		var a := feet + Vector2(24, -124)
		for k in 2:
			var o := Vector2(k * 9, -k * 5)
			draw_line(a + o, a + o + Vector2(6, -6), COL_RED, 3.0)
			draw_line(a + o + Vector2(6, 0), a + o + Vector2(0, -6), COL_RED, 3.0)
	if show_order and not z.leaving:
		var bp := feet + Vector2(-50, -100)
		var bubble := Rect2(bp - Vector2(23, 21), Vector2(46, 42))
		draw_colored_polygon(PackedVector2Array([bp + Vector2(10, 14), bp + Vector2(26, 30), bp + Vector2(19, 11)]), Color("1c0d2e"))
		DU.rrect(self, bubble.grow(3), 14.0, Color("1c0d2e"))
		DU.rrect_grad(self, bubble, 12.0, Color("ffffff"), Color("dcd6ee"))
		draw_colored_polygon(PackedVector2Array([bp + Vector2(11, 12), bp + Vector2(23, 25), bp + Vector2(18, 10)]), Color("e6e1f2"))
		if z.angry:
			DU.rrect_outline(self, bubble.grow(1), 13.0, COL_RED, 3.0)
		_draw_item(z.want, bp + Vector2(0, -1), 36.0)
		if z.kind == 2:
			for i in z.hp:
				draw_circle(bp + Vector2(-7 + i * 14, 30), 5.5, Color("1c0d2e"))
				draw_circle(bp + Vector2(-7 + i * 14, 30), 4.0, COL_RED)


func _draw_food(f: Food, fy: float) -> void:
	var c := Vector2(f.x, fy - 38)
	for i in 3:
		draw_line(c + Vector2(26 + i * 10, -6 + i * 6), c + Vector2(46 + i * 16, -6 + i * 6), Color(1, 1, 1, 0.3 - i * 0.08), 3.0)
	DU.ellipse(self, Vector2(c.x, fy - 2), 18, 5, Color(0, 0, 0, 0.3))
	var k := 1.25
	draw_texture_rect(TEX_PLATE, Rect2(c + Vector2(-18, 4) * k, Vector2(36, 18) * k), false)
	_draw_item(f.kind, c, 40.0)


func _draw_plate(p: Plate, fy: float) -> void:
	var c := Vector2(p.x, fy - 30)
	var w := 36.0 * (0.7 + 0.3 * absf(cos(p.spin)))
	DU.ellipse(self, Vector2(c.x, fy - 2), 14, 4, Color(0, 0, 0, 0.3))
	draw_line(c + Vector2(-40, 0), c + Vector2(-22, 0), Color(1, 1, 1, 0.3), 3.0)
	draw_texture_rect(TEX_PLATE, Rect2(c - Vector2(w * 0.5, 9), Vector2(w, 18)), false)


func _draw_hud() -> void:
	DU.vgrad(self, Rect2(-20, -20, 1320, 86), Color(0.04, 0.01, 0.1, 0.92), Color(0.08, 0.03, 0.16, 0.55))
	draw_line(Vector2(-20, 66), Vector2(1300, 66), Color(0.24, 0.9, 0.76, 0.35), 2.0)
	DU.text(self, font, Vector2(22, 22), "PONTOS", 15, COL_PINK)
	DU.text(self, font_title, Vector2(20, 57), "%07d" % score, 34, COL_YELLOW, 8)
	DU.text(self, font, Vector2(212, 56), "RECORDE %d" % save.best_score, 15, Color(1, 1, 1, 0.65))
	DU.text_c(self, font, 420, 22, "TEMPO", 15, COL_PINK)
	DU.text_c(self, font_title, 420, 57, _fmt_time(time_alive), 34, COL_TEXT, 8)
	var mult := _multiplier()
	DU.text_c(self, font_title, 640, 58, "x%d" % mult, 40, COL_TEAL if mult > 1 else COL_TEXT, 9)
	DU.text(self, font, Vector2(700, 24), "SEQUÊNCIA %d" % combo, 15, COL_PINK)
	var into := combo % B.COMBO_STEP
	for i in B.COMBO_STEP:
		var on := i < into or mult >= B.COMBO_MAX
		draw_circle(Vector2(710 + i * 20, 44), 7.5, Color("1c0d2e"))
		draw_circle(Vector2(710 + i * 20, 44), 5.5, COL_GREEN if on else Color(1, 1, 1, 0.18))

	# barra inferior
	DU.vgrad(self, Rect2(-20, 624, 1320, 120), Color(0.08, 0.03, 0.16, 0.6), Color(0.04, 0.01, 0.1, 0.95))
	draw_line(Vector2(-20, 625), Vector2(1300, 625), Color(0.24, 0.9, 0.76, 0.35), 2.0)
	var hcol := COL_GREEN
	var hlabel := "CALMA"
	if horde >= B.HORDE_AGITATED:
		hcol = COL_RED
		hlabel = "FURIOSA"
	elif horde >= B.HORDE_CALM:
		hcol = COL_ORANGE
		hlabel = "AGITADA"
	DU.text(self, font_title, Vector2(20, 670), "HORDA", 26, COL_TEXT, 7)
	var face := Vector2(132, 660)
	draw_circle(face, 17, Color("1c0d2e"))
	draw_circle(face, 14, hcol)
	draw_circle(face + Vector2(-5, -3), 2.6, Color("1c0d2e"))
	draw_circle(face + Vector2(5, -3), 2.6, Color("1c0d2e"))
	if horde >= B.HORDE_AGITATED:
		draw_arc(face + Vector2(0, 8), 6, PI + 0.4, TAU - 0.4, 8, Color("1c0d2e"), 2.5)
	elif horde >= B.HORDE_CALM:
		draw_line(face + Vector2(-6, 6), face + Vector2(6, 6), Color("1c0d2e"), 2.5)
	else:
		draw_arc(face + Vector2(0, 2), 6, 0.4, PI - 0.4, 8, Color("1c0d2e"), 2.5)
	var bar := Rect2(162, 646, 360, 26)
	DU.rrect(self, bar.grow(3), 15.0, Color("1c0d2e"))
	DU.rrect(self, bar, 13.0, Color(1, 1, 1, 0.1))
	var fill := bar.size.x * clampf(horde / 100.0, 0.0, 1.0)
	if fill > 26.0:
		DU.rrect_grad(self, Rect2(bar.position, Vector2(fill, bar.size.y)), 13.0, hcol.lightened(0.35), hcol.darkened(0.2))
		DU.rrect(self, Rect2(bar.position + Vector2(8, 4), Vector2(fill - 16, 6)), 3.0, Color(1, 1, 1, 0.3))
	DU.text(self, font_title, Vector2(536, 671), "%s %d" % [hlabel, int(horde)], 24, hcol, 7)
	DU.text(self, font, Vector2(162, 702), "Toque na fila para mover  •  botões para servir", 15, Color(1, 1, 1, 0.55))


func _draw_button(b: Dictionary) -> void:
	var r: Rect2 = b["rect"]
	var style: String = b["style"]
	var label: String = b["label"]
	var top := Color("5a3a9a")
	var bottom := Color("3b2466")
	var edge := Color("241540")
	var txt := COL_TEXT
	var size := 26
	match style:
		"primary":
			top = Color("ff5a6e")
			bottom = Color("d61f3c")
			edge = Color("7d1022")
			size = 38 if r.size.y > 70 else 28
		"go":
			top = Color("b6ff7a")
			bottom = Color("4fd12a")
			edge = Color("2a7a16")
			txt = Color("14251a")
		"danger":
			top = Color("7a2a50")
			bottom = Color("4a1530")
			edge = Color("2a0a1a")
		"serve0":
			top = Color("ff7ab0")
			bottom = Color("b8306e")
			edge = Color("5e1236")
		"serve1":
			top = Color("7cf05a")
			bottom = Color("2f9a30")
			edge = Color("15521a")
		"lane":
			var active := int(String(b["id"]).substr(4)) == cook_lane
			top = Color("8cffe6") if active else Color("5a3a9a")
			bottom = Color("22b89a") if active else Color("3b2466")
			edge = Color("0f5e4e") if active else Color("241540")
			txt = Color("0c2a24") if active else COL_TEXT
			size = 34
	DU.rrect(self, Rect2(r.position + Vector2(-3, -3), r.size + Vector2(6, 12)), 19.0, Color("1c0d2e"))
	DU.rrect(self, Rect2(r.position + Vector2(0, 6), r.size), 16.0, edge)
	DU.rrect_grad(self, r, 16.0, top, bottom)
	DU.rrect(self, Rect2(r.position + Vector2(8, 5), Vector2(r.size.x - 16, r.size.y * 0.3)), 10.0, Color(1, 1, 1, 0.22))
	var cy := r.position.y + r.size.y * 0.5 + size * 0.38
	if style == "serve0" or style == "serve1":
		var kind := 0 if style == "serve0" else 1
		_draw_item(kind, r.position + Vector2(46, r.size.y * 0.5 + 1), 54.0)
		DU.text(self, font_title, Vector2(r.position.x + 86, cy + 2), label, 30, COL_TEXT, 8)
		DU.text(self, font, Vector2(r.position.x + r.size.x - 30, r.position.y + 24), "Z" if kind == 0 else "X", 14, Color(1, 1, 1, 0.45))
	else:
		var oc := Color("1c0d2e") if style != "go" and style != "lane" else Color(0, 0, 0, 0)
		DU.text_c(self, font_title, r.get_center().x, cy + 2, label, size, txt, 7 if oc.a > 0 else 0, oc)


func _draw_fx() -> void:
	for f in fx:
		var a := clampf(f.life / f.max_life, 0.0, 1.0)
		var c := Color(f.color, a)
		if f.text != "":
			DU.text_c(self, font_title, f.pos.x, f.pos.y, f.text, int(f.size), c, 8, Color(0.08, 0.03, 0.14, a))
		else:
			draw_circle(f.pos, f.size, c)


func _draw_panel(r: Rect2) -> void:
	draw_rect(Rect2(-20, -20, 1320, 760), Color(0.05, 0.02, 0.1, 0.62))
	DU.rrect(self, Rect2(r.position + Vector2(-4, -4), r.size + Vector2(8, 16)), 26.0, Color("1c0d2e"))
	DU.rrect_grad(self, r, 22.0, Color("2e1b55"), Color("170c2e"))
	DU.rrect_outline(self, r.grow(-6), 18.0, Color(0.24, 0.9, 0.76, 0.6), 2.5)


func _draw_menu() -> void:
	# ilustração da tela inicial (gerada no Higgsfield) com leve movimento de câmera
	var drift := Vector2(sin(t * 0.25) * 10.0, cos(t * 0.2) * 6.0)
	draw_texture_rect(TEX_SPLASH, Rect2(Vector2(-30, -20) + drift, Vector2(1340, 760)), false)
	DU.vgrad(self, Rect2(-20, -20, 1320, 300), Color(0.04, 0.01, 0.1, 0.55), Color(0.04, 0.01, 0.1, 0.0))
	DU.vgrad(self, Rect2(-20, 560, 1320, 180), Color(0.04, 0.01, 0.1, 0.0), Color(0.04, 0.01, 0.1, 0.8))
	var wob := sin(t * 2.0)
	var lsz := TEX_LOGO.get_size() * 0.72
	draw_texture_rect(TEX_LOGO, Rect2(Vector2(640 - lsz.x * 0.5, 4 + wob * 4.0), lsz), false)
	DU.text_c(self, font, 640, 270, "O fast food mais faminto do apocalipse", 22, COL_TEXT, 7)
	DU.text_c(self, font, 640, 664, "Recorde: %d pontos  •  Maior tempo: %s" % [save.best_score, _fmt_time(save.best_time)], 20, COL_YELLOW, 7)
	DU.text_c(self, font, 640, 704, "Teclado: Enter para jogar", 14, Color(1, 1, 1, 0.5))


func _draw_howto() -> void:
	var r := Rect2(180, 60, 920, 620)
	_draw_panel(r)
	DU.text_c(self, font_title, 640, 124, "COMO JOGAR", 48, COL_YELLOW, 10)
	var lines := [
		["Zumbis famintos avançam pelas 4 filas até o seu balcão.", COL_TEXT],
		["Toque numa fila (ou nos números 1-4) para se mover.", COL_TEXT],
		["Cada zumbi mostra o pedido no balão:", COL_TEXT],
		["", COL_TEXT],
		["Acertou: o zumbi vai embora feliz. Errou: ele fica furioso!", COL_TEXT],
		["Eles devolvem o prato vazio: esteja na fila para pegar!", COL_TEAL],
		["Erros, desperdício e pratos quebrados enchem a HORDA.", COL_ORANGE],
		["Horda cheia = vários zumbis de uma vez!", COL_ORANGE],
		["Acertos seguidos aumentam o multiplicador de pontos.", COL_GREEN],
		["Se um zumbi chegar ao balcão, o expediente acaba!", COL_RED],
		["Teclado: setas/W-S movem • Z cérebro • X suco • Esc pausa", Color(1, 1, 1, 0.5)],
	]
	var y := 175.0
	for l in lines:
		DU.text(self, font, Vector2(230, y), String(l[0]), 21, l[1])
		y += 37.0
	_draw_item(0, Vector2(330, 278), 44.0)
	DU.text(self, font_title, Vector2(362, 290), "CÉREBRO", 24, DU.BRAIN, 6)
	_draw_item(1, Vector2(560, 278), 44.0)
	DU.text(self, font_title, Vector2(592, 290), "SUCO VERDE", 24, DU.DRINK, 6)
	DU.text(self, font, Vector2(800, 288), "Grandão: come 2x", 18, Color(1, 1, 1, 0.7))


func _draw_settings() -> void:
	_draw_panel(Rect2(380, 110, 520, 520))
	DU.text_c(self, font_title, 640, 184, "AJUSTES", 48, COL_YELLOW, 10)


func _draw_countdown() -> void:
	var c := ceili(countdown)
	var label := str(c) if c > 0 else "JÁ!"
	var frac := countdown - floorf(countdown)
	var size := int(120 + 60 * frac)
	DU.text_c(self, font_title, 640, 390, label, size, COL_GREEN, 22, Color("1c0d2e"))
	DU.text_c(self, font_title, 640, 460, "O turno começou. A fome também.", 30, COL_YELLOW, 9)


func _draw_overlay(title: String, sub: String) -> void:
	_draw_panel(Rect2(390, 180, 500, 340))
	DU.text_c(self, font_title, 640, 256, title, 52, COL_YELLOW, 10)
	DU.text_c(self, font, 640, 298, sub, 20, COL_TEXT)


func _draw_gameover() -> void:
	var r := Rect2(340, 100, 600, 520)
	_draw_panel(r)
	DU.text_c(self, font_title, 640, 170, "FIM DO EXPEDIENTE", 46, COL_YELLOW, 10)
	DU.text_c(self, font, 640, 204, "O atendimento acabou.", 20, COL_TEXT)
	DU.text_c(self, font, 640, 232, lose_reason, 19, COL_PINK)
	var stats := [
		["Pontuação", str(score), COL_YELLOW],
		["Tempo", _fmt_time(time_alive), COL_TEXT],
		["Atendidos", str(served), COL_GREEN],
		["Pratos pegos", str(plates_caught), COL_TEAL],
		["Pratos quebrados", str(plates_broken), COL_RED],
		["Recorde", str(save.best_score), COL_ORANGE],
	]
	for i in stats.size():
		var cx := 440.0 + (i % 3) * 200.0
		var cy := 300.0 + (i / 3) * 95.0
		var s: Array = stats[i]
		DU.text_c(self, font, cx, cy, String(s[0]), 17, Color(1, 1, 1, 0.65))
		DU.text_c(self, font_title, cx, cy + 42, String(s[1]), 36, s[2], 8)
	if new_record:
		var pulse := 0.6 + 0.4 * sin(t * 6.0)
		DU.text_c(self, font_title, 640, 502, "NOVO RECORDE!", 30, Color(COL_GREEN, pulse), 8)


func _fmt_time(sec: float) -> String:
	var s := int(sec)
	return "%02d:%02d" % [s / 60, s % 60]
