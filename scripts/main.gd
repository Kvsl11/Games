extends Node2D
## Taverna Carmesim — arcade de sobrevivência numa taverna gótica para monstros.
## Toque numa rua para mover a taverneira e use os botões para servir
## sangue, carne ou poção. Não deixe nenhum monstro invadir a taverna!

const B = preload("res://scripts/balance.gd")
const DU = preload("res://scripts/draw_util.gd")
const SfxScript = preload("res://scripts/sfx.gd")
const SaveScript = preload("res://scripts/save_data.gd")

# Arte gerada no Higgsfield (personagens e itens recortados do fundo).
const TEX_BG = preload("res://assets/sprites/background.jpg")
const TEX_SPLASH = preload("res://assets/sprites/menu_splash.jpg")
const TEX_LOGO = preload("res://assets/sprites/logo.png")
const TEX_PLATE = preload("res://assets/sprites/plate.png")
const TEX_KEEPER = preload("res://assets/sprites/keeper.png")
const TEX_MONSTER = [
	preload("res://assets/sprites/zombie.png"),
	preload("res://assets/sprites/werewolf.png"),
	preload("res://assets/sprites/vampire.png"),
	preload("res://assets/sprites/ghost.png"),
	preload("res://assets/sprites/witch.png"),
]
const TEX_ITEM = [
	preload("res://assets/sprites/blood.png"),
	preload("res://assets/sprites/meat.png"),
	preload("res://assets/sprites/potion.png"),
]
const ITEM_NAMES := ["SANGUE", "CARNE", "POÇÃO"]
const ITEM_KEYS := ["Z", "X", "C"]
const FONT_TITLE_FILE = preload("res://assets/fonts/PirataOne.ttf")
const FONT_UI_FILE = preload("res://assets/fonts/Cinzel.ttf")
# Nos PNGs de personagem (420x390), os pés ficam neste pixel; 3 px por unidade.
const CHAR_FEET := Vector2(210, 378)
const CHAR_PX := 3.0
const MONSTER_SCALE := 1.15

enum State { MENU, HOWTO, SETTINGS, COUNTDOWN, PLAYING, PAUSED, GAMEOVER }

const COL_TEXT := Color("efe3c8")
const COL_GOLD := Color("e0b45c")
const COL_BLOOD := Color("d91c35")
const COL_RED := Color("ff4058")
const COL_GREEN := Color("8fe07a")
const COL_TEAL := Color("7fd8d0")
const COL_ORANGE := Color("ff9f40")
const COL_PURPLE := Color("b77cff")
const COL_INK := Color("120507")
const ITEM_COLORS := [Color("d91c35"), Color("c8754a"), Color("a45cff")]


class Monster:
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
	var special := 0.0   # vampiro: tempo até o próximo avanço; fantasma: até ficar intangível
	var phase := 0.0     # fantasma: tempo restante intangível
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
	var bat := false


var state := State.MENU
var font: Font
var font_title: Font
var sfx  # sfx.gd
var save  # save_data.gd
var rng := RandomNumberGenerator.new()
var t := 0.0

# partida
var keeper_lane := 1
var keeper_y := 0.0
var throw_anim := 0.0
var throw_cd := 0.0
var monsters: Array = []  # de Monster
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
var embers: Array[Vector3] = []


func _ready() -> void:
	rng.randomize()
	var fv := FontVariation.new()
	fv.base_font = FONT_UI_FILE
	fv.variation_opentype = {"wght": 700}
	font = fv
	font_title = FONT_TITLE_FILE
	save = SaveScript.new()
	save.load_data()
	sfx = SfxScript.new()
	add_child(sfx)
	sfx.sound_on = save.sound
	sfx.set_music(save.music)
	for i in 30:
		embers.append(Vector3(rng.randf_range(0, 1280), rng.randf_range(0, 720), rng.randf_range(0.5, 1.5)))
	keeper_y = _feet_y(keeper_lane)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if state == State.PLAYING or state == State.COUNTDOWN:
			state = State.PAUSED


func _feet_y(lane: int) -> float:
	return float(B.LANE_FEET[lane])


# ---------------------------------------------------------------- ciclo

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	t += dt
	match state:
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
	keeper_y = lerpf(keeper_y, _feet_y(keeper_lane), minf(1.0, dt * 20.0))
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


func _pick_kind() -> int:
	var total := 0.0
	for k in B.KIND_WEIGHT.size():
		if time_alive >= float(B.KIND_UNLOCK[k]):
			total += float(B.KIND_WEIGHT[k])
	var r := rng.randf() * total
	for k in B.KIND_WEIGHT.size():
		if time_alive >= float(B.KIND_UNLOCK[k]):
			r -= float(B.KIND_WEIGHT[k])
			if r <= 0.0:
				return k
	return 0


func _spawn_monster() -> void:
	var lane := rng.randi_range(0, B.LANES - 1)
	for i in B.LANES:
		var busy := false
		for m in monsters:
			if m.lane == lane and not m.leaving and m.x < B.SPAWN_X + 70.0:
				busy = true
				break
		if not busy:
			break
		lane = (lane + 1) % B.LANES
	var kind := _pick_kind()
	var m := Monster.new()
	m.lane = lane
	m.kind = kind
	m.x = B.SPAWN_X
	m.want = rng.randi_range(0, B.ITEMS - 1)
	m.hp = int(B.KIND_HP[kind])
	m.anim = rng.randf() * 6.0
	if kind == 2:
		m.special = rng.randf_range(B.VAMPIRE_DASH_EVERY[0], B.VAMPIRE_DASH_EVERY[1])
	elif kind == 3:
		m.special = rng.randf_range(B.GHOST_PHASE_EVERY[0], B.GHOST_PHASE_EVERY[1])
	var spd := lerpf(B.SPEED_MIN, B.SPEED_MAX, _difficulty())
	spd *= float(B.KIND_SPEED[kind]) * (1.0 + horde / 100.0 * B.HORDE_SPEED_BONUS)
	m.speed = spd * rng.randf_range(0.9, 1.1)
	monsters.append(m)


func _update_game(dt: float) -> void:
	time_alive += dt
	throw_cd -= dt
	throw_anim = maxf(0.0, throw_anim - dt)
	horde = maxf(0.0, horde - B.HORDE_DECAY * dt)

	spawn_timer -= dt
	if spawn_timer <= 0.0:
		_spawn_monster()
		spawn_timer = _spawn_interval()

	# pedidos deslizando pelas ruas
	for f in foods:
		f.x -= B.FOOD_SPEED * dt
		var target: Monster = null
		for m in monsters:
			if m.lane == f.lane and not m.leaving and m.phase <= 0.0 and m.x + 24.0 >= f.x:
				if target == null or m.x > target.x:
					target = m
		if target != null:
			f.dead = true
			_hit(target, f)
		elif f.x < B.WASTE_X:
			f.dead = true
			wasted += 1
			combo = 0
			score = maxi(0, score - B.WASTE_PENALTY)
			_add_horde(B.HORDE_WASTE)
			_float_text("Desperdício! -%d" % B.WASTE_PENALTY, Vector2(110, _feet_y(f.lane) - 70), COL_ORANGE)
			sfx.play("waste")

	# monstros
	for m in monsters:
		m.anim += dt
		m.flash = maxf(0.0, m.flash - dt)
		if m.leaving:
			m.x -= B.LEAVE_SPEED * dt
			if m.has_plate:
				m.plate_timer -= dt
				if m.plate_timer <= 0.0 and m.x > 0.0:
					m.has_plate = false
					var p := Plate.new()
					p.lane = m.lane
					p.x = m.x + 20.0
					plates.append(p)
			if m.x < -90.0:
				m.dead = true
			continue
		m.x += m.speed * dt
		if m.kind == 2:
			m.special -= dt
			if m.special <= 0.0:
				m.special = rng.randf_range(B.VAMPIRE_DASH_EVERY[0], B.VAMPIRE_DASH_EVERY[1])
				_bats(Vector2(m.x, _feet_y(m.lane) - 60))
				m.x += B.VAMPIRE_DASH
				sfx.play("move")
		elif m.kind == 3:
			if m.phase > 0.0:
				m.phase -= dt
			else:
				m.special -= dt
				if m.special <= 0.0:
					m.phase = B.GHOST_PHASE_TIME
					m.special = rng.randf_range(B.GHOST_PHASE_EVERY[0], B.GHOST_PHASE_EVERY[1])
		if m.x >= B.LOSE_X:
			_game_over("%s invadiu a taverna pela rua %d." % [B.KIND_NAMES[m.kind], m.lane + 1])
			return

	# pratos vazios voltando
	for p in plates:
		p.x += B.PLATE_SPEED * dt
		p.spin += dt * 10.0
		if p.x >= B.FOOD_START_X:
			p.dead = true
			var pos := Vector2(B.COUNTER_X - 40, _feet_y(p.lane) - 60)
			if p.lane == keeper_lane:
				plates_caught += 1
				score += B.PLATE_POINTS
				_float_text("+%d" % B.PLATE_POINTS, pos, COL_GOLD)
				sfx.play("catch")
			else:
				plates_broken += 1
				combo = 0
				_add_horde(B.HORDE_BREAK)
				_float_text("CRASH!", pos, COL_RED)
				_burst(pos, Color("d8d8e0"), 14)
				shake = 6.0
				sfx.play("crash")
				_vibrate(60)

	monsters = monsters.filter(func(m: Monster) -> bool: return not m.dead)
	foods = foods.filter(func(f: Food) -> bool: return not f.dead)
	plates = plates.filter(func(p: Plate) -> bool: return not p.dead)


func _hit(m: Monster, f: Food) -> void:
	var pos := Vector2(m.x, _feet_y(m.lane) - 100)
	if f.kind == m.want:
		m.hp -= 1
		m.flash = 0.12
		combo += 1
		served += 1
		var pts := int(B.KIND_POINTS[m.kind]) * _multiplier()
		if m.hp <= 0:
			m.leaving = true
			m.angry = false
			m.has_plate = rng.randf() < B.PLATE_CHANCE
			m.plate_timer = rng.randf_range(0.35, 1.1)
		else:
			m.x -= 50.0
			m.want = rng.randi_range(0, B.ITEMS - 1)
			pts = int(pts / 2)
		score += pts
		horde = maxf(0.0, horde - B.HORDE_SERVE_RELIEF)
		_float_text("+%d" % pts, pos, COL_GOLD)
		_burst(pos + Vector2(0, 40), ITEM_COLORS[f.kind], 9)
		sfx.play("serve")
		if combo > 0 and combo % B.COMBO_STEP == 0 and _multiplier() <= B.COMBO_MAX:
			_float_text("COMBO x%d!" % _multiplier(), Vector2(640, 150), COL_GOLD, 40)
	else:
		combo = 0
		m.angry = true
		m.flash = 0.2
		m.speed *= B.WRONG_SPEED_MULT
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
		for i in B.BURST_MONSTERS:
			_spawn_monster()
		_float_text("A HORDA ESTOUROU!", Vector2(640, 190), COL_RED, 46)
		shake = 10.0
		sfx.play("burst")
		_vibrate(150)


func _serve(kind: int) -> void:
	if state != State.PLAYING or throw_cd > 0.0:
		return
	throw_cd = B.THROW_COOLDOWN
	throw_anim = 0.15
	var f := Food.new()
	f.lane = keeper_lane
	f.x = B.FOOD_START_X
	f.kind = kind
	foods.append(f)
	sfx.play("throw")


func _move(lane: int) -> void:
	if state != State.PLAYING:
		return
	lane = clampi(lane, 0, B.LANES - 1)
	if lane != keeper_lane:
		keeper_lane = lane
		sfx.play("move")


func _start_game() -> void:
	monsters.clear()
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
	keeper_lane = 1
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

func _float_text(s: String, pos: Vector2, col: Color, size: int = 30) -> void:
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


func _bats(pos: Vector2) -> void:
	for i in 7:
		var f := Fx.new()
		f.bat = true
		f.pos = pos + Vector2(rng.randf_range(-20, 20), rng.randf_range(-30, 30))
		f.vel = Vector2(rng.randf_range(40, 160), rng.randf_range(-120, -20))
		f.color = Color("1a0a14")
		f.life = rng.randf_range(0.5, 0.9)
		f.max_life = f.life
		f.size = rng.randf_range(6.0, 10.0)
		fx.append(f)


func _update_fx(dt: float) -> void:
	for f in fx:
		f.life -= dt
		f.pos += f.vel * dt
		if f.text == "" and not f.bat:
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
	if state == State.PLAYING and p.x < B.COUNTER_X + 200:
		for i in B.LANES:
			if p.y >= float(B.LANE_TAP[i]) and p.y < float(B.LANE_TAP[i + 1]):
				_move(i)
				return


func _on_key(key: Key) -> void:
	match state:
		State.PLAYING:
			match key:
				KEY_UP, KEY_W:
					_move(keeper_lane - 1)
				KEY_DOWN, KEY_S:
					_move(keeper_lane + 1)
				KEY_1, KEY_2, KEY_3:
					_move(int(key - KEY_1))
				KEY_Z, KEY_J:
					_serve(0)
				KEY_X, KEY_K:
					_serve(1)
				KEY_C, KEY_L:
					_serve(2)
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
			_float_text("Recorde zerado", Vector2(640, 620), COL_GOLD, 30)
		_:
			if id.begins_with("serve"):
				_serve(int(id.substr(5)))
			elif id.begins_with("lane"):
				_move(int(id.substr(4)))


func _btn(id: String, r: Rect2, label: String, style: String = "secondary") -> Dictionary:
	return {"id": id, "rect": r, "label": label, "style": style}


func _onoff(v: bool) -> String:
	return "LIGADO" if v else "DESLIGADO"


func _buttons() -> Array:
	match state:
		State.MENU:
			return [
				_btn("play", Rect2(490, 470, 300, 84), "JOGAR", "primary"),
				_btn("howto", Rect2(390, 576, 240, 58), "COMO JOGAR"),
				_btn("settings", Rect2(650, 576, 240, 58), "AJUSTES"),
			]
		State.HOWTO:
			return [_btn("back", Rect2(540, 598, 200, 60), "VOLTAR", "primary")]
		State.SETTINGS:
			return [
				_btn("snd", Rect2(440, 220, 400, 60), "SOM: " + _onoff(save.sound)),
				_btn("mus", Rect2(440, 295, 400, 60), "MÚSICA: " + _onoff(save.music)),
				_btn("vib", Rect2(440, 370, 400, 60), "VIBRAÇÃO: " + _onoff(save.vibration)),
				_btn("reset", Rect2(440, 445, 400, 60), "ZERAR RECORDE", "danger"),
				_btn("back", Rect2(540, 540, 200, 60), "VOLTAR", "primary"),
			]
		State.PLAYING:
			var list := [_btn("pause", Rect2(1206, 8, 62, 50), "II")]
			for i in B.ITEMS:
				list.append(_btn("serve%d" % i, Rect2(468 + i * 270, 636, 256, 78), ITEM_NAMES[i], "serve%d" % i))
			for i in B.LANES:
				list.append(_btn("lane%d" % i, Rect2(1196, _feet_y(i) - 84, 72, 72), str(i + 1), "lane"))
			return list
		State.PAUSED:
			return [
				_btn("resume", Rect2(490, 330, 300, 74), "CONTINUAR", "primary"),
				_btn("menu", Rect2(540, 425, 200, 60), "MENU"),
			]
		State.GAMEOVER:
			return [
				_btn("retry", Rect2(395, 520, 330, 70), "TENTAR DE NOVO", "primary"),
				_btn("menu", Rect2(745, 520, 140, 70), "MENU"),
			]
	return []


# ---------------------------------------------------------------- desenho

func _draw() -> void:
	if state == State.MENU:
		_draw_menu()
	else:
		var in_game := state in [State.COUNTDOWN, State.PLAYING, State.PAUSED, State.GAMEOVER]
		_draw_scene(in_game)
		if in_game:
			_draw_hud()
		_draw_fx()
		match state:
			State.HOWTO:
				_draw_howto()
			State.SETTINGS:
				_draw_settings()
			State.COUNTDOWN:
				_draw_countdown()
			State.PAUSED:
				_draw_overlay("Pausado", "A taverna espera por você.")
			State.GAMEOVER:
				_draw_gameover()
	for b in _buttons():
		_draw_button(b)


func _draw_scene(in_game: bool) -> void:
	draw_texture_rect(TEX_BG, Rect2(-8, -8, 1296, 736), false)
	# névoa e brasas animadas
	for i in 4:
		var fx_x := fmod(t * (10.0 + i * 5.0) + i * 380.0, 1500.0) - 250.0
		DU.ellipse(self, Vector2(fx_x, 250.0 + i * 120.0), 240, 28, Color(0.75, 0.75, 0.85, 0.05))
	for e in embers:
		var ey := fmod(e.y - t * 18.0 * e.z + 720.0 * 4.0, 720.0)
		var ex := e.x + sin(t + e.x) * 10.0
		if ex < B.COUNTER_X:
			draw_circle(Vector2(ex, ey), 1.4 * e.z, Color(1.0, 0.35, 0.2, 0.35 + 0.25 * sin(t * 3.0 + e.x)))

	if not in_game:
		return
	var pulse := 0.5 + 0.5 * sin(t * 2.5)
	var lt := float(B.LANE_TAP[keeper_lane])
	var lb := float(B.LANE_TAP[keeper_lane + 1])
	DU.rrect(self, Rect2(-20, lt + 30, B.COUNTER_X + 10, lb - lt - 30), 10.0, Color(1.0, 0.75, 0.35, 0.05 + 0.03 * pulse))
	for lane in B.LANES:
		var fy := _feet_y(lane)
		for p in plates:
			if p.lane == lane:
				_draw_plate(p, fy)
		for m in monsters:
			if m.lane == lane:
				_draw_monster(m, Vector2(m.x, fy))
		for f in foods:
			if f.lane == lane:
				_draw_food(f, fy)
	_draw_keeper(Vector2(B.KEEPER_X, keeper_y))


func _draw_char(tex: Texture2D, feet: Vector2, scale_v: float, flip: bool, rot: float = 0.0, mod: Color = Color.WHITE, squash: float = 0.0) -> void:
	var sc := scale_v / CHAR_PX
	var sx := sc * (1.0 + squash)
	var sy := sc * (1.0 - squash)
	draw_set_transform(feet, rot, Vector2(-sx if flip else sx, sy))
	draw_texture(tex, -CHAR_FEET, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_keeper(feet: Vector2) -> void:
	DU.ellipse(self, feet + Vector2(0, 2), 24, 6, Color(0, 0, 0, 0.4))
	var lean := -0.08 * (throw_anim / 0.15) if throw_anim > 0.0 else 0.0
	_draw_char(TEX_KEEPER, feet + Vector2(lean * 60.0, sin(t * 2.5) * 1.0), 1.15, true, lean, Color.WHITE, sin(t * 2.5) * 0.008)


func _draw_item(kind: int, c: Vector2, size: float) -> void:
	draw_texture_rect(TEX_ITEM[kind], Rect2(c - Vector2(size, size) * 0.5, Vector2(size, size)), false)


func _draw_monster(m: Monster, feet: Vector2) -> void:
	var speed_anim := 9.0 if m.kind == 1 else 5.0
	var step := sin(m.anim * speed_anim)
	var bob := -absf(step) * (5.0 if m.kind == 1 else 3.0)
	var rot := step * (0.05 if m.kind == 1 else 0.035)
	var squash := absf(step) * 0.03 - 0.012
	var mod := Color.WHITE
	if m.kind == 3:
		# fantasma: flutua e fica quase invisível quando intangível
		bob = -10.0 + sin(m.anim * 2.5) * 6.0
		rot = sin(m.anim * 1.7) * 0.03
		squash = 0.0
		var a := 0.22 + 0.08 * sin(t * 20.0) if m.phase > 0.0 else 0.78
		mod = Color(0.9, 1.0, 1.1, a)
	if m.flash > 0.0:
		mod = Color(1.8, 1.8, 1.8, mod.a)
	elif m.angry:
		mod = Color(1.3, 0.75, 0.75, mod.a)
	var sc := MONSTER_SCALE * (1.05 if m.kind == 4 else 1.0)
	if m.kind != 3:
		DU.ellipse(self, feet + Vector2(0, 2), 26.0 * sc, 6.0, Color(0, 0, 0, 0.45))
	_draw_char(TEX_MONSTER[m.kind], feet + Vector2(0, bob), sc, m.leaving, rot, mod, squash)
	if m.leaving and m.has_plate:
		var pp := feet + Vector2(-40.0 * sc, -62.0 * sc + bob)
		draw_texture_rect(TEX_PLATE, Rect2(pp - Vector2(20, 18), Vector2(40, 36)), false)
	if m.leaving:
		return
	if m.angry:
		var a2 := feet + Vector2(30, -148)
		for k in 2:
			var o := Vector2(k * 9, -k * 5)
			draw_line(a2 + o, a2 + o + Vector2(6, -6), COL_RED, 3.0)
			draw_line(a2 + o + Vector2(6, 0), a2 + o + Vector2(0, -6), COL_RED, 3.0)
	# balão do pedido: moldura gótica escura com borda dourada
	var bp := feet + Vector2(-56, -124)
	var bubble := Rect2(bp - Vector2(25, 24), Vector2(50, 48))
	draw_colored_polygon(PackedVector2Array([bp + Vector2(12, 16), bp + Vector2(28, 32), bp + Vector2(21, 12)]), COL_GOLD)
	DU.rrect(self, bubble.grow(3), 12.0, COL_GOLD if not m.angry else COL_RED)
	DU.rrect_grad(self, bubble, 10.0, Color("3a1a22"), Color("16070b"))
	_draw_item(m.want, bp, 42.0)
	if m.kind == 4:
		for i in m.hp:
			draw_circle(bp + Vector2(-8 + i * 16, 34), 6.0, COL_INK)
			draw_circle(bp + Vector2(-8 + i * 16, 34), 4.5, COL_BLOOD)


func _draw_food(f: Food, fy: float) -> void:
	var c := Vector2(f.x, fy - 42)
	for i in 3:
		draw_line(c + Vector2(26 + i * 10, -6 + i * 6), c + Vector2(48 + i * 16, -6 + i * 6), Color(1, 0.9, 0.7, 0.3 - i * 0.08), 3.0)
	DU.ellipse(self, Vector2(c.x, fy - 2), 18, 5, Color(0, 0, 0, 0.35))
	draw_texture_rect(TEX_PLATE, Rect2(c + Vector2(-24, 8), Vector2(48, 30)), false)
	_draw_item(f.kind, c, 46.0)


func _draw_plate(p: Plate, fy: float) -> void:
	var c := Vector2(p.x, fy - 26)
	var w := 40.0 * (0.7 + 0.3 * absf(cos(p.spin)))
	DU.ellipse(self, Vector2(c.x, fy - 2), 14, 4, Color(0, 0, 0, 0.35))
	draw_line(c + Vector2(-40, 0), c + Vector2(-22, 0), Color(1, 1, 1, 0.3), 3.0)
	draw_texture_rect(TEX_PLATE, Rect2(c - Vector2(w * 0.5, 14), Vector2(w, 28)), false)


func _draw_hud() -> void:
	DU.vgrad(self, Rect2(-20, -20, 1320, 86), Color(0.05, 0.01, 0.02, 0.92), Color(0.08, 0.02, 0.04, 0.5))
	draw_line(Vector2(-20, 66), Vector2(1300, 66), Color(0.88, 0.7, 0.36, 0.45), 2.0)
	DU.text(self, font, Vector2(22, 22), "PONTOS", 14, COL_GOLD)
	DU.text(self, font_title, Vector2(20, 58), "%07d" % score, 38, COL_TEXT, 7, COL_INK)
	DU.text(self, font, Vector2(196, 56), "RECORDE %d" % save.best_score, 13, Color(1, 1, 1, 0.6))
	DU.text_c(self, font, 420, 22, "TEMPO", 14, COL_GOLD)
	DU.text_c(self, font_title, 420, 58, _fmt_time(time_alive), 38, COL_TEXT, 7, COL_INK)
	var mult := _multiplier()
	DU.text_c(self, font_title, 640, 58, "x%d" % mult, 46, COL_BLOOD if mult > 1 else COL_TEXT, 8, COL_INK)
	DU.text(self, font, Vector2(700, 24), "SEQUÊNCIA %d" % combo, 14, COL_GOLD)
	var into := combo % B.COMBO_STEP
	for i in B.COMBO_STEP:
		var on := i < into or mult >= B.COMBO_MAX
		draw_circle(Vector2(712 + i * 20, 44), 7.5, COL_INK)
		draw_circle(Vector2(712 + i * 20, 44), 5.5, COL_BLOOD if on else Color(1, 1, 1, 0.15))

	# barra inferior
	DU.vgrad(self, Rect2(-20, 624, 1320, 120), Color(0.08, 0.02, 0.04, 0.6), Color(0.04, 0.01, 0.02, 0.96))
	draw_line(Vector2(-20, 625), Vector2(1300, 625), Color(0.88, 0.7, 0.36, 0.45), 2.0)
	var hcol := COL_GREEN
	var hlabel := "CALMA"
	if horde >= B.HORDE_AGITATED:
		hcol = COL_RED
		hlabel = "FURIOSA"
	elif horde >= B.HORDE_CALM:
		hcol = COL_ORANGE
		hlabel = "AGITADA"
	DU.text(self, font_title, Vector2(20, 668), "Horda", 32, COL_TEXT, 6, COL_INK)
	var bar := Rect2(106, 648, 230, 22)
	DU.rrect(self, bar.grow(3), 13.0, COL_GOLD.darkened(0.4))
	DU.rrect(self, bar, 11.0, Color(0, 0, 0, 0.6))
	var fill := bar.size.x * clampf(horde / 100.0, 0.0, 1.0)
	if fill > 22.0:
		DU.rrect_grad(self, Rect2(bar.position, Vector2(fill, bar.size.y)), 11.0, hcol.lightened(0.3), hcol.darkened(0.3))
	DU.text(self, font, Vector2(346, 666), "%s %d" % [hlabel, int(horde)], 15, hcol)
	DU.text(self, font, Vector2(20, 702), "Toque na rua para mover • botões para servir", 12, Color(1, 1, 1, 0.5))


func _draw_button(b: Dictionary) -> void:
	var r: Rect2 = b["rect"]
	var style: String = b["style"]
	var label: String = b["label"]
	var top := Color("3a2228")
	var bottom := Color("1a0c10")
	var border := COL_GOLD.darkened(0.25)
	var txt := COL_TEXT
	var size := 24
	match style:
		"primary":
			top = Color("a3162b")
			bottom = Color("4e0812")
			border = COL_GOLD
			size = 30 if r.size.y > 70 else 24
		"danger":
			top = Color("4a1520")
			bottom = Color("22070c")
		"lane":
			var active := int(String(b["id"]).substr(4)) == keeper_lane
			top = Color("e0b45c") if active else Color("3a2228")
			bottom = Color("8a5a16") if active else Color("1a0c10")
			txt = COL_INK if active else COL_TEXT
			size = 34
	if style.begins_with("serve"):
		var k := int(style.substr(5))
		var col: Color = ITEM_COLORS[k]
		top = col.darkened(0.25)
		bottom = col.darkened(0.75)
		border = COL_GOLD
	DU.rrect(self, Rect2(r.position + Vector2(0, 5), r.size), 12.0, Color(0, 0, 0, 0.55))
	DU.rrect(self, r.grow(3), 13.0, border)
	DU.rrect(self, r.grow(1), 12.0, COL_INK)
	DU.rrect_grad(self, r, 11.0, top, bottom)
	DU.rrect(self, Rect2(r.position + Vector2(6, 4), Vector2(r.size.x - 12, r.size.y * 0.28)), 8.0, Color(1, 1, 1, 0.1))
	var cy := r.position.y + r.size.y * 0.5 + size * 0.36
	if style.begins_with("serve"):
		var k2 := int(style.substr(5))
		_draw_item(k2, r.position + Vector2(44, r.size.y * 0.5), 62.0)
		DU.text(self, font_title, Vector2(r.position.x + 84, cy + 4), label.capitalize(), 34, COL_TEXT, 6, COL_INK)
		DU.text(self, font, Vector2(r.position.x + r.size.x - 22, r.position.y + 20), ITEM_KEYS[k2], 11, Color(1, 1, 1, 0.4))
	elif style == "lane":
		DU.text_c(self, font_title, r.get_center().x, cy + 4, label, size, txt, 0)
	else:
		DU.text_c(self, font, r.get_center().x, cy, label, size, txt, 5, COL_INK)


func _draw_fx() -> void:
	for f in fx:
		var a := clampf(f.life / f.max_life, 0.0, 1.0)
		var c := Color(f.color, a)
		if f.text != "":
			DU.text_c(self, font_title, f.pos.x, f.pos.y, f.text, int(f.size), c, 7, Color(0.07, 0.02, 0.03, a))
		elif f.bat:
			var flap := sin(t * 30.0 + f.pos.x) * f.size * 0.6
			var s := f.size
			draw_colored_polygon(PackedVector2Array([f.pos, f.pos + Vector2(-s, -flap), f.pos + Vector2(-s * 0.4, 2), f.pos + Vector2(0, -2)]), c)
			draw_colored_polygon(PackedVector2Array([f.pos, f.pos + Vector2(s, -flap), f.pos + Vector2(s * 0.4, 2), f.pos + Vector2(0, -2)]), c)
			draw_circle(f.pos, s * 0.25, c)
		else:
			draw_circle(f.pos, f.size, c)


func _draw_panel(r: Rect2) -> void:
	draw_rect(Rect2(-20, -20, 1320, 760), Color(0.03, 0.0, 0.01, 0.65))
	DU.rrect(self, Rect2(r.position + Vector2(0, 8), r.size), 18.0, Color(0, 0, 0, 0.5))
	DU.rrect(self, r.grow(3), 18.0, COL_GOLD.darkened(0.2))
	DU.rrect(self, r.grow(1), 17.0, COL_INK)
	DU.rrect_grad(self, r, 16.0, Color("2a1218"), Color("0e0406"))
	DU.rrect_outline(self, r.grow(-8), 12.0, Color(0.88, 0.7, 0.36, 0.35), 1.5)


func _draw_menu() -> void:
	# ilustração da tela inicial (Higgsfield) com leve movimento de câmera
	var drift := Vector2(sin(t * 0.25) * 10.0, cos(t * 0.2) * 6.0)
	draw_texture_rect(TEX_SPLASH, Rect2(Vector2(-30, -20) + drift, Vector2(1340, 760)), false)
	DU.vgrad(self, Rect2(-20, -20, 1320, 320), Color(0.03, 0.0, 0.01, 0.75), Color(0.03, 0.0, 0.01, 0.0))
	DU.vgrad(self, Rect2(-20, 520, 1320, 220), Color(0.03, 0.0, 0.01, 0.0), Color(0.03, 0.0, 0.01, 0.85))
	for e in embers:
		var ey := fmod(e.y - t * 22.0 * e.z + 720.0 * 4.0, 720.0)
		draw_circle(Vector2(e.x + sin(t + e.x) * 12.0, ey), 1.5 * e.z, Color(1.0, 0.4, 0.2, 0.4 + 0.3 * sin(t * 3.0 + e.x)))
	var lsz := TEX_LOGO.get_size() * 0.8
	draw_texture_rect(TEX_LOGO, Rect2(Vector2(640 - lsz.x * 0.5, 8 + sin(t * 1.5) * 3.0), lsz), false)
	DU.text_c(self, font, 640, 300, "Uma taverna gótica para monstros famintos", 20, COL_TEXT, 6, COL_INK)
	DU.text_c(self, font, 640, 664, "Recorde: %d pontos  •  Maior tempo: %s" % [save.best_score, _fmt_time(save.best_time)], 18, COL_GOLD, 6, COL_INK)
	DU.text_c(self, font, 640, 704, "Teclado: Enter para jogar", 13, Color(1, 1, 1, 0.45))


func _draw_howto() -> void:
	_draw_panel(Rect2(170, 50, 940, 630))
	DU.text_c(self, font_title, 640, 112, "Como jogar", 56, COL_GOLD, 8, COL_INK)
	var lines := [
		["Monstros famintos avançam pelas 3 ruas até a sua taverna.", COL_TEXT],
		["Toque numa rua (ou nos números 1-3) para mover a taverneira.", COL_TEXT],
		["Cada monstro mostra o pedido no balão:", COL_TEXT],
		["", COL_TEXT],
		["", COL_TEXT],
		["Acertou: ele vai embora satisfeito. Errou: fica furioso e mais rápido!", COL_TEXT],
		["Eles devolvem o prato vazio: esteja na rua certa para pegar.", COL_TEAL],
		["Vampiro avança virando morcegos • Fantasma fica intangível", COL_PURPLE],
		["Bruxa precisa ser servida 2 vezes • Lobisomem é muito rápido", COL_PURPLE],
		["Erros, desperdício e pratos perdidos enchem a HORDA.", COL_ORANGE],
		["Se um monstro invadir a taverna, a noite acaba!", COL_RED],
		["Teclado: setas movem • Z sangue • X carne • C poção • Esc pausa", Color(1, 1, 1, 0.5)],
	]
	var y := 165.0
	for l in lines:
		DU.text(self, font, Vector2(215, y), String(l[0]), 18, l[1])
		y += 36.0
	for i in B.ITEMS:
		var cx := 300.0 + i * 260.0
		_draw_item(i, Vector2(cx, 262), 60.0)
		DU.text(self, font_title, Vector2(cx + 36, 274), ITEM_NAMES[i].capitalize(), 30, ITEM_COLORS[i], 6, COL_INK)


func _draw_settings() -> void:
	_draw_panel(Rect2(380, 110, 520, 520))
	DU.text_c(self, font_title, 640, 184, "Ajustes", 56, COL_GOLD, 8, COL_INK)


func _draw_countdown() -> void:
	var c := ceili(countdown)
	var label := str(c) if c > 0 else "Já!"
	var frac := countdown - floorf(countdown)
	var size := int(130 + 60 * frac)
	DU.text_c(self, font_title, 640, 400, label, size, COL_BLOOD, 16, COL_INK)
	DU.text_c(self, font_title, 640, 470, "A noite começou. A fome também.", 40, COL_GOLD, 8, COL_INK)


func _draw_overlay(title: String, sub: String) -> void:
	_draw_panel(Rect2(390, 180, 500, 340))
	DU.text_c(self, font_title, 640, 262, title, 60, COL_GOLD, 8, COL_INK)
	DU.text_c(self, font, 640, 302, sub, 17, COL_TEXT)


func _draw_gameover() -> void:
	var r := Rect2(340, 100, 600, 520)
	_draw_panel(r)
	DU.text_c(self, font_title, 640, 172, "Fim da Noite", 60, COL_BLOOD, 8, COL_INK)
	DU.text_c(self, font, 640, 208, "A taverna fechou as portas.", 17, COL_TEXT)
	DU.text_c(self, font, 640, 236, lose_reason, 16, COL_GOLD)
	var stats := [
		["Pontuação", str(score), COL_GOLD],
		["Tempo", _fmt_time(time_alive), COL_TEXT],
		["Atendidos", str(served), COL_GREEN],
		["Pratos pegos", str(plates_caught), COL_TEAL],
		["Pratos perdidos", str(plates_broken), COL_RED],
		["Recorde", str(save.best_score), COL_ORANGE],
	]
	for i in stats.size():
		var cx := 440.0 + (i % 3) * 200.0
		var cy := 300.0 + (i / 3) * 95.0
		var s: Array = stats[i]
		DU.text_c(self, font, cx, cy, String(s[0]), 14, Color(1, 1, 1, 0.6))
		DU.text_c(self, font_title, cx, cy + 44, String(s[1]), 42, s[2], 7, COL_INK)
	if new_record:
		var pulse := 0.6 + 0.4 * sin(t * 6.0)
		DU.text_c(self, font_title, 640, 502, "Novo recorde!", 36, Color(COL_GOLD, pulse), 7, COL_INK)


func _fmt_time(sec: float) -> String:
	var s := int(sec)
	return "%02d:%02d" % [s / 60, s % 60]
