extends Control
## HUD, controles de toque e menus (lamparina, diálogo, pausa, morte).

const D = preload("res://scripts/rpg/data.gd")
const DU = preload("res://scripts/draw_util.gd")
const FONT_TITLE = preload("res://assets/fonts/PirataOne.ttf")
const FONT_UI_FILE = preload("res://assets/fonts/Cinzel.ttf")

const GOLD := Color("e0b45c")
const INK := Color("0d0406")
const TEXT := Color("efe3c8")
const BLOOD := Color("c8102e")
const SCREEN := Vector2(1280, 720)

# botões de combate (centro, raio, ação, rótulo)
const ACTION_BUTTONS := [
	[Vector2(1160, 600), 66.0, "attack", "Atacar"],
	[Vector2(1020, 650), 46.0, "dodge", "Esquivar"],
	[Vector2(1045, 520), 44.0, "special", "Especial"],
	[Vector2(1190, 455), 40.0, "heal", "Frasco"],
]

var world
var font: Font
var t := 0.0
var joy_id := -99
var joy_origin := Vector2.ZERO
var joy_pos := Vector2.ZERO
var btn_flash := {}
var banner_text := ""
var banner_sub := ""
var banner_t := 0.0
var toasts: Array = []        # [texto, tempo]
var echo_pop := 0.0
var echo_pop_val := 0
var boss_ref = null
var death_t := -1.0
var menu := ""                # "", lamp, level, travel, dialog, pause
var menu_lamp := ""
var menu_buttons: Array = []  # [rect, id, rótulo, estilo]
var dialog_text := ""
var hurt_vignette := 0.0
var last_hp := -1.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = SCREEN
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fv := FontVariation.new()
	fv.base_font = FONT_UI_FILE
	fv.variation_opentype = {"wght": 700}
	font = fv


# ------------------------------------------------------------------ API usada pelo mundo

func banner(text: String, sub: String) -> void:
	banner_text = text
	banner_sub = sub
	banner_t = 4.0


func toast(text: String) -> void:
	toasts.append([text, 3.0])
	if toasts.size() > 4:
		toasts.pop_front()


func echo_gain(n: int) -> void:
	echo_pop = 1.5
	echo_pop_val = n


func show_boss(b) -> void:
	boss_ref = b


func hide_boss() -> void:
	boss_ref = null


func show_death() -> void:
	death_t = 0.0
	banner_t = 0.0


func hide_death() -> void:
	death_t = -1.0


func open_lamp(id: String) -> void:
	menu_lamp = id
	_open("lamp")


func open_dialog() -> void:
	_open("dialog")


func _open(m: String) -> void:
	menu = m
	G.move_input = Vector2.ZERO
	joy_id = -99
	get_tree().paused = true


func _close() -> void:
	menu = ""
	get_tree().paused = false


# ------------------------------------------------------------------ entrada

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		_touch(e.index, _to_screen(e.position), e.pressed)
	elif event is InputEventScreenDrag:
		var e2 := event as InputEventScreenDrag
		if e2.index == joy_id:
			joy_pos = _to_screen(e2.position)
	elif event is InputEventMouseButton:
		var m := event as InputEventMouseButton
		if m.button_index == MOUSE_BUTTON_LEFT:
			_touch(100, _to_screen(m.position), m.pressed)
	elif event is InputEventMouseMotion:
		if joy_id == 100:
			joy_pos = _to_screen((event as InputEventMouseMotion).position)
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			_key(k.keycode)


func _to_screen(p: Vector2) -> Vector2:
	# o Godot já entrega os toques na resolução base (1280x720) com stretch "canvas_items"
	return p


func _key(key: Key) -> void:
	if menu != "":
		if key == KEY_ESCAPE:
			_close()
		return
	match key:
		KEY_J, KEY_ENTER:
			G.press("attack")
		KEY_K, KEY_SPACE, KEY_SHIFT:
			G.press("dodge")
		KEY_L:
			G.press("special")
		KEY_H, KEY_Q:
			G.press("heal")
		KEY_E, KEY_F:
			G.press("interact")
		KEY_ESCAPE, KEY_P:
			_open("pause")


func _touch(id: int, p: Vector2, pressed: bool) -> void:
	if menu != "":
		if pressed:
			for b in menu_buttons:
				if (b[0] as Rect2).has_point(p):
					_menu_action(String(b[1]))
					world.sfx("click")
					return
		return
	if death_t >= 0.0:
		return
	if not pressed:
		if id == joy_id:
			joy_id = -99
			G.move_input = Vector2.ZERO
		return
	# pausa
	if Rect2(1000, 14, 50, 46).has_point(p):
		_open("pause")
		return
	for b in ACTION_BUTTONS:
		if p.distance_to(b[0]) < float(b[1]) + 10.0:
			G.press(b[2])
			btn_flash[b[2]] = 0.15
			return
	var it: Dictionary = world.current_interactable()
	if not it.is_empty() and Rect2(800, 560, 170, 70).has_point(p):
		G.press("interact")
		btn_flash["interact"] = 0.15
		return
	if p.x < 640 and p.y > 160 and joy_id == -99:
		joy_id = id
		joy_origin = p
		joy_pos = p


# ------------------------------------------------------------------ menus

func _menu_action(id: String) -> void:
	match id:
		"close":
			_close()
		"rest":
			world.rest()
			toast("Você descansou. Os monstros voltaram às ruas.")
			_close()
		"level":
			menu = "level"
		"travel":
			menu = "travel"
		"back":
			menu = "lamp"
		"accept":
			G.quest_state = 1
			G.quest_progress = 0
			var q := G.current_quest()
			if q["targets"][0].begins_with("boss") and q["targets"][0] in G.bosses_dead:
				G.quest_state = 2
			banner("Nova missão", q["title"])
			world.sfx("quest")
			G.save_game()
			_close()
		"reward":
			var q2 := G.current_quest()
			G.echoes += int(q2["reward"])
			echo_gain(int(q2["reward"]))
			G.quest_index += 1
			G.quest_state = 0
			G.quest_progress = 0
			world.sfx("victory")
			if G.quest_index >= D.QUESTS.size():
				banner("A NOITE TERMINOU", "Velmora está livre. Obrigado por jogar!")
			else:
				banner("Recompensa recebida", "+%d ecos de sangue" % int(q2["reward"]))
			G.save_game()
			_close()
		"resume":
			_close()
		"snd":
			G.sound = not G.sound
			world.main.sfx.sound_on = G.sound
		"mus":
			G.music = not G.music
			world.main.sfx.set_music(G.music)
		"vib":
			G.vibration = not G.vibration
		"quit":
			G.save_game()
			_close()
			world.main.go_title()
		_:
			if id.begins_with("up_"):
				var stat := id.substr(3)
				var cost := G.level_cost()
				if G.echoes >= cost:
					G.echoes -= cost
					G.level += 1
					G.set(stat, int(G.get(stat)) + 1)
					world.player.refresh_stats()
					world.sfx("levelup")
					G.save_game()
				else:
					toast("Ecos insuficientes")
			elif id.begins_with("go_"):
				world.travel(id.substr(3))
				_close()


func _build_menu_buttons() -> void:
	menu_buttons.clear()
	match menu:
		"lamp":
			menu_buttons = [
				[Rect2(470, 250, 340, 64), "rest", "Descansar", "primary"],
				[Rect2(470, 330, 340, 64), "level", "Fortalecer", "normal"],
				[Rect2(470, 410, 340, 64), "travel", "Viajar", "normal"],
				[Rect2(470, 490, 340, 64), "close", "Partir", "normal"],
			]
		"level":
			var y := 300.0
			for s in [["vig", "Vigor (+vida)"], ["res", "Resistência (+estamina)"], ["forca", "Força (+dano)"]]:
				menu_buttons.append([Rect2(390, y, 500, 60), "up_" + s[0], "%s   Nv %d" % [s[1], int(G.get(s[0]))], "normal"])
				y += 74.0
			menu_buttons.append([Rect2(540, y + 10, 200, 56), "back", "Voltar", "primary"])
		"travel":
			var y2 := 230.0
			for id in G.lamps_found:
				menu_buttons.append([Rect2(420, y2, 440, 60), "go_" + id, D.LAMPS[id]["name"], "normal"])
				y2 += 72.0
			menu_buttons.append([Rect2(540, y2 + 10, 200, 56), "back", "Voltar", "primary"])
		"dialog":
			if G.quest_index >= D.QUESTS.size():
				dialog_text = "A lua empalidece. Velmora pode, enfim, dormir. Obrigada, caçador."
				menu_buttons = [[Rect2(540, 560, 200, 56), "close", "Fechar", "primary"]]
			else:
				var q := G.current_quest()
				match G.quest_state:
					0:
						dialog_text = q["intro"]
						menu_buttons = [[Rect2(420, 560, 230, 56), "accept", "Aceitar missão", "primary"],
							[Rect2(670, 560, 190, 56), "close", "Agora não", "normal"]]
					1:
						dialog_text = "A caçada continua. %s (%d/%d)" % [q["desc"], G.quest_progress, int(q["count"])]
						menu_buttons = [[Rect2(540, 560, 200, 56), "close", "Fechar", "primary"]]
					_:
						dialog_text = "Você voltou com vida... e com sangue nas mãos. Tome estes ecos, você os mereceu."
						menu_buttons = [[Rect2(460, 560, 360, 56), "reward", "Receber recompensa", "primary"]]
		"pause":
			menu_buttons = [
				[Rect2(490, 230, 300, 60), "resume", "Continuar", "primary"],
				[Rect2(490, 305, 300, 56), "snd", "Som: " + ("ligado" if G.sound else "desligado"), "normal"],
				[Rect2(490, 375, 300, 56), "mus", "Música: " + ("ligada" if G.music else "desligada"), "normal"],
				[Rect2(490, 445, 300, 56), "vib", "Vibração: " + ("ligada" if G.vibration else "desligada"), "normal"],
				[Rect2(490, 525, 300, 56), "quit", "Salvar e sair", "normal"],
			]


# ------------------------------------------------------------------ ciclo

func _process(delta: float) -> void:
	t += delta
	banner_t = maxf(0.0, banner_t - delta)
	echo_pop = maxf(0.0, echo_pop - delta)
	for tt in toasts:
		tt[1] -= delta
	toasts = toasts.filter(func(x): return x[1] > 0.0)
	for k in btn_flash.keys():
		btn_flash[k] -= delta
	if death_t >= 0.0:
		death_t += delta
	if joy_id != -99:
		var v := (joy_pos - joy_origin) / 70.0
		G.move_input = v.limit_length(1.0) if v.length() > 0.15 else Vector2.ZERO
	var p = world.player
	if p != null:
		if last_hp >= 0.0 and p.hp < last_hp:
			hurt_vignette = 1.0
		last_hp = p.hp
	hurt_vignette = maxf(0.0, hurt_vignette - delta * 1.5)
	if menu != "":
		_build_menu_buttons()
	queue_redraw()


# ------------------------------------------------------------------ desenho

func _draw() -> void:
	var p = world.player
	if p == null:
		return
	if hurt_vignette > 0.0:
		_vignette(Color(0.6, 0.0, 0.05, 0.45 * hurt_vignette))
	if p.hp < p.max_hp * 0.3 and not p.dead:
		_vignette(Color(0.5, 0.0, 0.05, 0.18 + 0.1 * sin(t * 5.0)))
	_draw_bars(p)
	_draw_quest()
	_draw_minimap(p)
	_draw_objective_arrow(p)
	_draw_boss()
	_draw_controls(p)
	_draw_banner()
	_draw_toasts()
	if death_t >= 0.0:
		_draw_death()
	if menu != "":
		_draw_menu()


func _vignette(c: Color) -> void:
	var w := 140.0
	DU.vgrad(self, Rect2(0, 0, 1280, w), c, Color(c.r, c.g, c.b, 0.0))
	DU.vgrad(self, Rect2(0, 720 - w, 1280, w), Color(c.r, c.g, c.b, 0.0), c)


func _bar(r: Rect2, frac: float, col: Color, extra: float = 0.0, extra_col: Color = Color.ORANGE) -> void:
	draw_rect(r.grow(2), Color(0, 0, 0, 0.75))
	draw_rect(r, Color(0.1, 0.05, 0.06, 0.9))
	if extra > 0.0:
		draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(frac + extra, 0.0, 1.0), r.size.y)), extra_col)
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(frac, 0.0, 1.0), r.size.y)), col)
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(frac, 0.0, 1.0), r.size.y * 0.35)), Color(1, 1, 1, 0.15))


func _draw_bars(p) -> void:
	var w = 300.0 + (p.max_hp - 100.0) * 0.8
	_bar(Rect2(24, 22, w, 16), p.hp / p.max_hp, Color(0.72, 0.06, 0.12), p.rally / p.max_hp, Color(0.95, 0.55, 0.15))
	_bar(Rect2(24, 46, 240.0 + (p.max_stamina - 100.0) * 0.8, 9), p.stamina / p.max_stamina, Color(0.75, 0.62, 0.25))
	# frascos de sangue
	for i in D.VIALS:
		var c := Vector2(36 + i * 22, 78)
		var on: bool = i < p.vials
		draw_rect(Rect2(c - Vector2(6, 8), Vector2(12, 16)), Color(0.6, 0.05, 0.1) if on else Color(0.2, 0.15, 0.15, 0.6))
		draw_rect(Rect2(c - Vector2(3, 12), Vector2(6, 4)), Color(0.75, 0.7, 0.6) if on else Color(0.3, 0.3, 0.3, 0.6))
	# ecos de sangue
	DU.text(self, FONT_TITLE, Vector2(150, 88), "%d ecos" % G.echoes, 26, TEXT, 5, INK)
	if echo_pop > 0.0:
		DU.text(self, FONT_TITLE, Vector2(150, 116), "+%d" % echo_pop_val, 22, Color(1.0, 0.4, 0.45, minf(1.0, echo_pop)), 4, INK)


func _draw_quest() -> void:
	var x := 24.0
	var y := 130.0
	if G.quest_index >= D.QUESTS.size():
		DU.text(self, font, Vector2(x, y), "Todas as caçadas concluídas", 14, GOLD, 4, INK)
		return
	var q := G.current_quest()
	match G.quest_state:
		0:
			DU.text(self, font, Vector2(x, y), "Fale com a Sacerdotisa na Praça", 14, GOLD, 4, INK)
		1:
			DU.text(self, FONT_TITLE, Vector2(x, y), q["title"], 22, GOLD, 4, INK)
			DU.text(self, font, Vector2(x, y + 22), "%s  %d/%d" % [q["desc"], G.quest_progress, int(q["count"])], 12, TEXT, 4, INK)
		_:
			DU.text(self, FONT_TITLE, Vector2(x, y), q["title"] + " — cumprida", 22, GOLD, 4, INK)
			DU.text(self, font, Vector2(x, y + 22), "Volte à Sacerdotisa na Praça da Lamparina", 12, TEXT, 4, INK)


func _objective() -> Vector2:
	if G.quest_index >= D.QUESTS.size():
		return Vector2.INF
	if G.quest_state == 1:
		return G.current_quest()["marker"]
	return D.NPC_POS


func _draw_minimap(p) -> void:
	var origin := Vector2(1070, 70)
	var k := 190.0 / D.WORLD_SIZE.x
	var size := D.WORLD_SIZE * k
	draw_rect(Rect2(origin - Vector2(4, 4), size + Vector2(8, 8)), Color(0, 0, 0, 0.7))
	draw_rect(Rect2(origin, size), Color(0.06, 0.08, 0.06, 0.85))
	var cols := {"praca": Color(0.3, 0.28, 0.32), "bairro": Color(0.22, 0.2, 0.25), "cemiterio": Color(0.2, 0.18, 0.15),
		"catedral": Color(0.25, 0.25, 0.3), "mansao": Color(0.3, 0.12, 0.15), "floresta": Color(0.08, 0.16, 0.08)}
	for key in cols:
		var r: Rect2 = D.DISTRICTS[key]["rect"]
		draw_rect(Rect2(origin + r.position * k, r.size * k), cols[key])
	for id in D.LAMPS:
		var lc := GOLD if id in G.lamps_found else Color(0.5, 0.45, 0.35)
		draw_circle(origin + (D.LAMPS[id]["pos"] as Vector2) * k, 3.0, lc)
	var obj := _objective()
	if obj != Vector2.INF:
		draw_circle(origin + obj * k, 4.0 + sin(t * 5.0) * 1.5, Color(1.0, 0.3, 0.3))
	for e in world.nearby_enemies(p.global_position, 700.0):
		if not e.dead:
			draw_circle(origin + e.global_position * k, 1.6 if not e.is_boss else 3.5, Color(0.9, 0.2, 0.2))
	var pp: Vector2 = origin + p.global_position * k
	var f: Vector2 = p.facing
	draw_colored_polygon(PackedVector2Array([pp + f * 6.0, pp + f.rotated(2.5) * 4.0, pp + f.rotated(-2.5) * 4.0]), Color.WHITE)
	# botão de pausa
	DU.rrect(self, Rect2(1000, 14, 50, 46), 8.0, Color(0, 0, 0, 0.55))
	draw_rect(Rect2(1015, 26, 6, 22), TEXT)
	draw_rect(Rect2(1029, 26, 6, 22), TEXT)


func _draw_objective_arrow(p) -> void:
	var obj := _objective()
	if obj == Vector2.INF:
		return
	var xf: Transform2D = world.get_viewport().get_canvas_transform()
	var sp: Vector2 = xf * obj
	var center := SCREEN * 0.5
	var screen := Rect2(Vector2(60, 60), SCREEN - Vector2(120, 120))
	var dist = int(p.global_position.distance_to(obj) / 10.0)
	if screen.has_point(sp):
		var y := sp.y - 150.0 + sin(t * 4.0) * 5.0
		draw_colored_polygon(PackedVector2Array([Vector2(sp.x, y + 14), Vector2(sp.x - 10, y), Vector2(sp.x + 10, y)]), Color(1, 0.75, 0.3, 0.9))
		return
	var dir := (sp - center).normalized()
	var edge := center + dir * 300.0
	edge.x = clampf(center.x + dir.x * 560.0, 80.0, 1200.0)
	edge.y = clampf(center.y + dir.y * 290.0, 90.0, 560.0)
	var a := dir.angle()
	var pts = PackedVector2Array([edge + Vector2.from_angle(a) * 18.0, edge + Vector2.from_angle(a + 2.4) * 12.0, edge + Vector2.from_angle(a - 2.4) * 12.0])
	draw_colored_polygon(pts, Color(1, 0.75, 0.3, 0.85))
	DU.text_c(self, font, edge.x, edge.y + 30.0, "%dm" % dist, 12, TEXT, 4, INK)


func _draw_boss() -> void:
	if boss_ref == null or not is_instance_valid(boss_ref) or boss_ref.dead or not boss_ref.aggro:
		return
	var r := Rect2(290, 650, 700, 14)
	DU.text_c(self, FONT_TITLE, 640, 640, boss_ref.def["name"], 28, TEXT, 6, INK)
	_bar(r, boss_ref.hp / boss_ref.max_hp, Color(0.6, 0.05, 0.1))


func _draw_controls(p) -> void:
	if p.dead or menu != "":
		return
	# joystick
	if joy_id != -99:
		draw_circle(joy_origin, 74.0, Color(1, 1, 1, 0.08))
		draw_arc(joy_origin, 74.0, 0, TAU, 40, Color(1, 1, 1, 0.25), 2.0)
		var knob := joy_origin + (joy_pos - joy_origin).limit_length(70.0)
		draw_circle(knob, 30.0, Color(1, 1, 1, 0.25))
	else:
		draw_arc(Vector2(170, 560), 74.0, 0, TAU, 40, Color(1, 1, 1, 0.12), 2.0)
		DU.text_c(self, font, 170, 566, "mover", 12, Color(1, 1, 1, 0.3))
	for b in ACTION_BUTTONS:
		var c: Vector2 = b[0]
		var r: float = b[1]
		var lit: bool = btn_flash.get(b[2], 0.0) > 0.0
		var usable := true
		if b[2] == "heal":
			usable = p.vials > 0
		elif b[2] == "special":
			usable = p.stamina >= float(p.cls["special_cost"])
		draw_circle(c, r + 3.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.55 if usable else 0.2))
		draw_circle(c, r, Color(0.25, 0.04, 0.07, 0.85) if lit else Color(0.08, 0.03, 0.04, 0.7))
		var label: String = b[3]
		if b[2] == "special":
			label = p.cls["special_name"]
		elif b[2] == "heal":
			label = "Frasco %d" % p.vials
		DU.text_c(self, font, c.x, c.y + 5.0, label, 13 if r < 50.0 else 16, TEXT if usable else Color(1, 1, 1, 0.35), 4, INK)
	var it: Dictionary = world.current_interactable()
	if not it.is_empty():
		var rr := Rect2(800, 560, 170, 70)
		DU.rrect(self, rr.grow(3), 12.0, GOLD)
		DU.rrect(self, rr, 10.0, Color(0.12, 0.05, 0.06, 0.92))
		DU.text_c(self, font, rr.get_center().x, rr.get_center().y + 6.0, it["label"], 16, TEXT, 4, INK)


func _draw_banner() -> void:
	if banner_t <= 0.0:
		return
	var a := clampf(minf(banner_t, 4.0 - banner_t) * 1.5, 0.0, 1.0)
	DU.vgrad(self, Rect2(0, 250, 1280, 60), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.55 * a))
	DU.vgrad(self, Rect2(0, 310, 1280, 60), Color(0, 0, 0, 0.55 * a), Color(0, 0, 0, 0.0))
	DU.text_c(self, FONT_TITLE, 640, 318, banner_text, 52, Color(TEXT.r, TEXT.g, TEXT.b, a), 8, Color(0, 0, 0, a))
	if banner_sub != "":
		DU.text_c(self, font, 640, 350, banner_sub, 16, Color(GOLD.r, GOLD.g, GOLD.b, a), 4, Color(0, 0, 0, a))


func _draw_toasts() -> void:
	var y := 200.0
	for tt in toasts:
		var a = clampf(float(tt[1]), 0.0, 1.0)
		DU.text_c(self, font, 640, y, String(tt[0]), 15, Color(TEXT.r, TEXT.g, TEXT.b, a), 4, Color(0, 0, 0, a))
		y += 26.0


func _draw_death() -> void:
	var a := clampf(death_t / 1.2, 0.0, 1.0)
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.55 * a))
	DU.vgrad(self, Rect2(0, 290, 1280, 70), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.7 * a))
	DU.vgrad(self, Rect2(0, 360, 1280, 70), Color(0, 0, 0, 0.7 * a), Color(0, 0, 0, 0.0))
	DU.text_c(self, FONT_TITLE, 640, 390, "VOCÊ PERECEU", 96, Color(0.75, 0.05, 0.1, a), 0)
	if G.echoes > 0:
		DU.text_c(self, font, 640, 440, "Seus ecos ficaram onde você caiu", 15, Color(TEXT.r, TEXT.g, TEXT.b, a * 0.8))


func _panel(r: Rect2) -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.6))
	DU.rrect(self, r.grow(3), 16.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.8))
	DU.rrect(self, r.grow(1), 15.0, INK)
	DU.rrect_grad(self, r, 14.0, Color("2a1218"), Color("0e0406"))


func _draw_menu() -> void:
	match menu:
		"lamp", "level", "travel":
			_panel(Rect2(330, 110, 620, 520))
			var title: String = D.LAMPS[menu_lamp]["name"] if menu == "lamp" else ("Fortalecer" if menu == "level" else "Viajar")
			DU.text_c(self, FONT_TITLE, 640, 180, title, 48, GOLD, 7, INK)
			if menu == "level":
				DU.text_c(self, font, 640, 220, "Nível %d  •  custo %d ecos  •  você tem %d" % [G.level, G.level_cost(), G.echoes], 15, TEXT)
				DU.text_c(self, font, 640, 250, "Vida %d  •  Estamina %d  •  Dano %d" % [int(G.max_hp()), int(G.max_stamina()), int(G.damage())], 14, Color(1, 1, 1, 0.6))
			elif menu == "lamp":
				DU.text_c(self, font, 640, 222, "Descansar recupera vida e frascos, mas os monstros voltam.", 13, Color(1, 1, 1, 0.65))
		"dialog":
			_panel(Rect2(180, 300, 920, 340))
			DU.text(self, FONT_TITLE, Vector2(220, 358), "Sacerdotisa Ilsa", 36, GOLD, 6, INK)
			var q := G.current_quest()
			if not q.is_empty():
				DU.text(self, font, Vector2(560, 352), q["title"], 15, Color(1, 1, 1, 0.6))
			_wrapped(dialog_text, Vector2(220, 400), 840.0, 17)
		"pause":
			_panel(Rect2(430, 140, 420, 480))
			DU.text_c(self, FONT_TITLE, 640, 205, "Pausado", 52, GOLD, 7, INK)
	for b in menu_buttons:
		var r: Rect2 = b[0]
		var primary: bool = b[3] == "primary"
		DU.rrect(self, r.grow(2), 10.0, GOLD if primary else Color(GOLD.r, GOLD.g, GOLD.b, 0.5))
		DU.rrect_grad(self, r, 9.0, Color("8f1426") if primary else Color("3a2228"), Color("400810") if primary else Color("1a0c10"))
		DU.text_c(self, font, r.get_center().x, r.get_center().y + 6.0, String(b[2]), 17, TEXT, 4, INK)


func _wrapped(text: String, pos: Vector2, width: float, size: int) -> void:
	var words := text.split(" ")
	var line := ""
	var y := pos.y
	for w in words:
		var test := (line + " " + w).strip_edges()
		if font.get_string_size(test, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
			DU.text(self, font, Vector2(pos.x, y), line, size, TEXT)
			y += size * 1.6
			line = w
		else:
			line = test
	if line != "":
		DU.text(self, font, Vector2(pos.x, y), line, size, TEXT)
