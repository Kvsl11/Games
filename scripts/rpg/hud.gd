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
var npc_tex: Texture2D
var lamp_tex: Texture2D
var cinematic := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = SCREEN
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fv := FontVariation.new()
	fv.base_font = FONT_UI_FILE
	fv.variation_opentype = {"wght": 700}
	font = fv
	if ResourceLoader.exists("res://assets/chars/priestess_walk.png"):
		npc_tex = load("res://assets/chars/priestess_walk.png")
	if ResourceLoader.exists("res://assets/props/checkpoint.png"):
		lamp_tex = load("res://assets/props/checkpoint.png")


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
		KEY_M, KEY_TAB:
			_open("map")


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
	# mapa completo
	if Rect2(1060, 20, 205, 205).has_point(p):
		_open("map")
		return
	# pausa
	if Rect2(1000, 14, 54, 54).has_point(p):
		_open("pause")
		return
	for b in ACTION_BUTTONS:
		if p.distance_to(b[0]) < float(b[1]) + 10.0:
			G.press(b[2])
			btn_flash[b[2]] = 0.15
			return
	var it: Dictionary = world.current_interactable()
	if not it.is_empty() and Rect2(796, 560, 184, 70).has_point(p):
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
				[Rect2(470, 296, 340, 60), "rest", "Descansar", "primary"],
				[Rect2(470, 372, 340, 60), "level", "Fortalecer", "normal"],
				[Rect2(470, 448, 340, 60), "travel", "Viajar", "normal"],
				[Rect2(470, 524, 340, 60), "close", "Partir", "normal"],
			]
		"level":
			var y := 316.0
			for s in [["vig", "Vigor (+vida)"], ["res", "Resistência (+estamina)"], ["forca", "Força (+dano)"]]:
				menu_buttons.append([Rect2(390, y, 500, 56), "up_" + s[0], "%s   Nv %d" % [s[1], int(G.get(s[0]))], "normal"])
				y += 70.0
			menu_buttons.append([Rect2(540, y + 10, 200, 56), "back", "Voltar", "primary"])
		"travel":
			var y2 := 262.0
			for id in G.lamps_found:
				menu_buttons.append([Rect2(420, y2, 440, 60), "go_" + id, D.LAMPS[id]["name"], "normal"])
				y2 += 68.0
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
		"map":
			menu_buttons = [[Rect2(1080, 640, 170, 54), "close", "Fechar", "primary"]]
		"pause":
			menu_buttons = [
				[Rect2(490, 244, 300, 58), "resume", "Continuar", "primary"],
				[Rect2(490, 316, 300, 54), "snd", "Som: " + ("ligado" if G.sound else "desligado"), "normal"],
				[Rect2(490, 384, 300, 54), "mus", "Música: " + ("ligada" if G.music else "desligada"), "normal"],
				[Rect2(490, 452, 300, 54), "vib", "Vibração: " + ("ligada" if G.vibration else "desligada"), "normal"],
				[Rect2(490, 530, 300, 54), "quit", "Salvar e sair", "normal"],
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
	var w := 160.0
	DU.vgrad(self, Rect2(0, 0, 1280, w), c, Color(c.r, c.g, c.b, 0.0))
	DU.vgrad(self, Rect2(0, 720 - w, 1280, w), Color(c.r, c.g, c.b, 0.0), c)


func _bar(r: Rect2, frac: float, col: Color, extra: float = 0.0, extra_col: Color = Color.ORANGE) -> void:
	if DU.ui_tex("res://assets/ui/frames/bar.png") != null:
		var fr := Rect2(r.position - Vector2(r.size.y * 1.6, r.size.y * 0.75), r.size + Vector2(r.size.y * 3.2, r.size.y * 1.5))
		DU.frame(self, "bar", fr, 0.0)
		if extra > 0.0:
			draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(frac + extra, 0.0, 1.0), r.size.y)), extra_col)
		var fw2 := r.size.x * clampf(frac, 0.0, 1.0)
		if fw2 > 1.0:
			DU.vgrad(self, Rect2(r.position, Vector2(fw2, r.size.y)), col.lightened(0.25), col.darkened(0.35))
			draw_rect(Rect2(r.position + Vector2(0, 1), Vector2(fw2, maxf(1.0, r.size.y * 0.25))), Color(1, 1, 1, 0.18))
		return
	# moldura de ferro com pontas ornamentadas
	draw_rect(r.grow(4), DU.G_INK)
	draw_rect(r.grow(3), DU.G_GOLD_DIM)
	draw_rect(r.grow(2), DU.G_INK)
	DU.vgrad(self, r, Color(0.12, 0.05, 0.06), Color(0.05, 0.02, 0.03))
	if extra > 0.0:
		draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(frac + extra, 0.0, 1.0), r.size.y)), extra_col)
	var fw := r.size.x * clampf(frac, 0.0, 1.0)
	if fw > 1.0:
		DU.vgrad(self, Rect2(r.position, Vector2(fw, r.size.y)), col.lightened(0.25), col.darkened(0.35))
		draw_rect(Rect2(r.position + Vector2(0, 1), Vector2(fw, maxf(1.0, r.size.y * 0.25))), Color(1, 1, 1, 0.18))
	DU.ornament(self, Vector2(r.position.x - 3, r.get_center().y), r.size.y * 0.75 + 4.0, DU.G_GOLD)
	DU.ornament(self, Vector2(r.end.x + 3, r.get_center().y), r.size.y * 0.75 + 4.0, DU.G_GOLD)


func _draw_bars(p) -> void:
	# placa escura atrás do bloco de status
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(560, 0), Vector2(0, 200)]),
		PackedColorArray([Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0)]))
	var w = 300.0 + (p.max_hp - 100.0) * 0.8
	_bar(Rect2(34, 24, w, 15), p.hp / p.max_hp, Color(0.72, 0.06, 0.12), p.rally / p.max_hp, Color(0.95, 0.55, 0.15))
	_bar(Rect2(34, 50, 240.0 + (p.max_stamina - 100.0) * 0.8, 8), p.stamina / p.max_stamina, Color(0.78, 0.66, 0.3))
	# frascos de sangue
	for i in D.VIALS:
		var c := Vector2(42 + i * 26, 86)
		var on: bool = i < p.vials
		DU.icon_art(self, "heal", c, 14.0, Color(1, 1, 1, 1.0) if on else Color(0.3, 0.3, 0.3, 0.45))
	# ecos de sangue
	DU.icon_art(self, "echo", Vector2(182, 84), 14.0, Color(1, 1, 1))
	DU.text(self, FONT_TITLE, Vector2(196, 94), "%d" % G.echoes, 28, TEXT, 6, INK)
	if echo_pop > 0.0:
		DU.text(self, FONT_TITLE, Vector2(196, 122), "+%d ecos" % echo_pop_val, 20, Color(1.0, 0.4, 0.45, minf(1.0, echo_pop)), 4, INK)


func _draw_quest() -> void:
	var x := 34.0
	var y := 142.0
	if G.quest_index >= D.QUESTS.size():
		DU.text(self, font, Vector2(x, y), "Todas as caçadas concluídas", 13, DU.G_GOLD, 4, INK)
		return
	var q := G.current_quest()
	DU.icon_art(self, "quest", Vector2(x - 12, y - 6), 11.0, Color(1, 1, 1))
	match G.quest_state:
		0:
			DU.text(self, font, Vector2(x, y), "Fale com a Sacerdotisa na Praça", 13, DU.G_GOLD, 4, INK)
		1:
			DU.text(self, FONT_TITLE, Vector2(x, y), q["title"], 22, DU.G_GOLD, 5, INK)
			DU.text(self, font, Vector2(x, y + 22), "%s  —  %d/%d" % [q["desc"], G.quest_progress, int(q["count"])], 11, TEXT, 4, INK)
		_:
			DU.text(self, FONT_TITLE, Vector2(x, y), q["title"] + " — cumprida", 22, DU.G_GOLD, 5, INK)
			DU.text(self, font, Vector2(x, y + 22), "Volte à Sacerdotisa na Praça da Lamparina", 11, TEXT, 4, INK)


func _objective() -> Vector2:
	if G.quest_index >= D.QUESTS.size():
		return Vector2.INF
	if G.quest_state == 1:
		return G.current_quest()["marker"]
	return D.NPC_POS


func _map_icon(name: String, c: Vector2, s: float, rot: float = 0.0, mod: Color = Color.WHITE) -> void:
	var tex := DU.ui_tex("res://assets/ui/map/%s.png" % name)
	if tex == null:
		draw_circle(c, s * 0.4, mod)
		return
	var k := s / maxf(tex.get_width(), tex.get_height())
	var sz := tex.get_size() * k
	draw_set_transform(c, rot, Vector2.ONE)
	draw_texture_rect(tex, Rect2(-sz * 0.5, sz), false, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Desenha o mapa (região `view` do mundo começando em `top_left`) dentro de `frame`, com todos os marcadores.
func _draw_map_area(p, frame: Rect2, top_left: Vector2, view: Vector2, icon: float) -> void:
	var map := DU.ui_tex("res://assets/ui/map/world_map.jpg")
	var to_map := func(w: Vector2) -> Vector2: return frame.position + (w - top_left) / view * frame.size
	var inside := func(m: Vector2) -> bool: return frame.grow(-3).has_point(m)
	if map != null:
		var k := map.get_size() / D.WORLD_SIZE
		draw_texture_rect_region(map, frame, Rect2(top_left * k, view * k))
	elif world.map_tex != null:
		draw_texture_rect(world.map_tex, frame, false, Color(0.92, 0.86, 0.8))
	for i in 5:
		draw_rect(frame.grow(-i * 3.0), Color(0, 0, 0, 0.1 * (5 - i) / 5.0), false, 3.0)
	var big := icon > 20.0
	if big:
		var ct: Vector2 = to_map.call(Vector2(2050, 620))
		_map_icon("cathedral", ct, icon * 1.1)
		var mn: Vector2 = to_map.call(Vector2(3300, 1000))
		_map_icon("manor", mn, icon * 1.1)
		for key in D.DISTRICTS:
			var r: Rect2 = D.DISTRICTS[key]["rect"]
			var lp: Vector2 = to_map.call(r.get_center() + Vector2(0, r.size.y * 0.32))
			DU.text_c(self, FONT_TITLE, lp.x, lp.y, D.DISTRICTS[key]["name"], 22, Color(0.95, 0.88, 0.72, 0.9), 6, INK)
	for id in D.LAMPS:
		var lp2: Vector2 = to_map.call(D.LAMPS[id]["pos"])
		if inside.call(lp2):
			_map_icon("lamp", lp2, icon, 0.0, Color.WHITE if id in G.lamps_found else Color(0.4, 0.4, 0.4))
	var np: Vector2 = to_map.call(D.NPC_POS)
	if inside.call(np):
		_map_icon("npc", np, icon)
	for e in world.nearby_enemies(p.global_position, 900.0 if not big else 1600.0):
		if e.dead:
			continue
		var ep: Vector2 = to_map.call(e.global_position)
		if inside.call(ep):
			if e.is_boss:
				_map_icon("boss", ep, icon * 1.2)
			else:
				_map_icon("enemy", ep, icon * 0.5)
	for b in [["boss_alpha", D.BOSS_ALPHA_POS], ["boss_countess", D.BOSS_COUNTESS_POS]]:
		if big and not b[0] in G.bosses_dead:
			var bp: Vector2 = to_map.call(b[1])
			_map_icon("boss", bp, icon * 1.2, 0.0, Color(1, 1, 1, 0.8))
	var obj := _objective()
	if obj != Vector2.INF:
		var op: Vector2 = to_map.call(obj)
		var pulse := 1.0 + 0.15 * sin(t * 5.0)
		if inside.call(op):
			_map_icon("quest", op, icon * pulse)
		else:
			var c := frame.get_center()
			var dir := (op - c).normalized()
			var edge := c + dir * (minf(frame.size.x, frame.size.y) * 0.44)
			_map_icon("quest", edge, icon * 0.8)
	var pp: Vector2 = to_map.call(p.global_position)
	_map_icon("player", pp, icon * 1.1, (p.facing as Vector2).angle() + PI * 0.5)


func _draw_minimap(p) -> void:
	var frame := Rect2(Vector2(1072, 34), Vector2(180, 180))
	var framed := DU.frame(self, "minimap", frame.grow(16), 34.0)
	if not framed:
		DU.rrect(self, frame.grow(3), 4.0, DU.G_INK)
	draw_rect(frame, Color(0.05, 0.04, 0.04, 1.0))
	var view := Vector2(1100, 1100)
	var center: Vector2 = p.global_position
	center.x = clampf(center.x, view.x * 0.5, D.WORLD_SIZE.x - view.x * 0.5)
	center.y = clampf(center.y, view.y * 0.5, D.WORLD_SIZE.y - view.y * 0.5)
	_draw_map_area(p, frame, center - view * 0.5, view, 16.0)
	if not framed:
		for corner in [frame.position, Vector2(frame.end.x, frame.position.y), frame.end, Vector2(frame.position.x, frame.end.y)]:
			DU.ornament(self, corner, 6.0, DU.G_GOLD)
	var dname: String = D.DISTRICTS[world.district]["name"] if world.district != "" else "Velmora"
	DU.text_c(self, font, frame.get_center().x, frame.end.y + 34.0, dname, 11, DU.G_GOLD, 4, INK)
	DU.text_c(self, font, frame.get_center().x, frame.end.y + 50.0, "toque para o mapa", 9, Color(1, 1, 1, 0.4))
	# botão de pausa
	DU.icon_art(self, "pause", Vector2(1026, 41), 24.0, Color(1, 1, 1))


func _draw_full_map(p) -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.0, 0.01, 0.75))
	var h := 600.0
	var frame := Rect2(Vector2(640 - h * D.WORLD_SIZE.x / D.WORLD_SIZE.y * 0.5, 60), Vector2(h * D.WORLD_SIZE.x / D.WORLD_SIZE.y, h))
	DU.frame(self, "minimap", frame.grow(34), 70.0)
	_draw_map_area(p, frame, Vector2.ZERO, D.WORLD_SIZE, 30.0)
	DU.text_c(self, FONT_TITLE, 640, 46, "Velmora", 44, DU.G_GOLD, 7, INK)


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
		var y := sp.y - 175.0 + sin(t * 4.0) * 5.0
		DU.ornament(self, Vector2(sp.x, y), 11.0, Color(1, 0.75, 0.3, 0.95))
		return
	var dir := (sp - center).normalized()
	var edge := Vector2(clampf(center.x + dir.x * 560.0, 80.0, 1200.0), clampf(center.y + dir.y * 290.0, 110.0, 540.0))
	var a := dir.angle()
	draw_circle(edge, 22.0, Color(0, 0, 0, 0.5))
	draw_arc(edge, 22.0, 0, TAU, 24, DU.G_GOLD_DIM, 1.5)
	var pts = PackedVector2Array([edge + Vector2.from_angle(a) * 16.0, edge + Vector2.from_angle(a + 2.5) * 11.0, edge + Vector2.from_angle(a - 2.5) * 11.0])
	draw_colored_polygon(pts, Color(1, 0.75, 0.3, 0.95))
	DU.text_c(self, font, edge.x, edge.y + 40.0, "%dm" % dist, 11, TEXT, 4, INK)


func _draw_boss() -> void:
	if boss_ref == null or not is_instance_valid(boss_ref) or boss_ref.dead or not boss_ref.aggro:
		return
	DU.vgrad(self, Rect2(0, 560, 1280, 160), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.6))
	DU.text_c(self, FONT_TITLE, 640, 628, boss_ref.def["name"], 32, TEXT, 7, INK)
	_bar(Rect2(300, 642, 680, 12), boss_ref.hp / boss_ref.max_hp, Color(0.62, 0.05, 0.1))


func _action_button(c: Vector2, r: float, icon: String, label: String, usable: bool, lit: bool) -> void:
	var ring := DU.ui_tex("res://assets/ui/frames/round.png")
	if ring != null:
		draw_circle(c + Vector2(0, 5), r + 6.0, Color(0, 0, 0, 0.45))
		var rs := Vector2(r, r * ring.get_height() / ring.get_width()) * 2.5
		var mod := Color(1.35, 1.2, 1.1) if lit else (Color.WHITE if usable else Color(0.5, 0.45, 0.45))
		draw_texture_rect(ring, Rect2(c - rs * 0.5, rs), false, mod)
		DU.icon_art(self, icon, c + Vector2(0, -3), r * 0.62, Color(1, 1, 1, 1.0) if usable else Color(0.4, 0.4, 0.4, 0.7))
		DU.text_c(self, font, c.x, c.y + r + 18.0, label, 10 if r < 50.0 else 12, Color(0.93, 0.86, 0.72) if usable else Color(0.5, 0.45, 0.42), 4, INK)
		return
	draw_circle(c + Vector2(0, 4), r + 4.0, Color(0, 0, 0, 0.45))
	draw_circle(c, r + 4.0, DU.G_INK)
	draw_arc(c, r + 2.5, 0, TAU, 48, DU.G_GOLD if usable else DU.G_GOLD_DIM, 2.0, true)
	for i in 6:
		var k := float(i) / 6.0
		draw_circle(c, r * (1.0 - k * 0.5), Color(0.16, 0.05, 0.07, 0.75).lerp(Color(0.05, 0.02, 0.03, 0.85), k) if not lit else Color(0.45, 0.08, 0.12, 0.9))
	draw_arc(c, r - 5.0, PI * 1.15, PI * 1.85, 16, Color(1, 0.9, 0.7, 0.15), 3.0, true)
	var col := Color(0.93, 0.86, 0.72) if usable else Color(0.5, 0.45, 0.42, 0.6)
	DU.icon_art(self, icon, c + Vector2(0, -4), r * 0.55, col)
	DU.text_c(self, font, c.x, c.y + r * 0.62 + 4.0, label, 10 if r < 50.0 else 12, col, 3, INK)


func _draw_controls(p) -> void:
	if p.dead or menu != "" or cinematic:
		return
	# joystick
	if joy_id != -99:
		draw_circle(joy_origin, 74.0, Color(0, 0, 0, 0.25))
		draw_arc(joy_origin, 74.0, 0, TAU, 48, Color(DU.G_GOLD.r, DU.G_GOLD.g, DU.G_GOLD.b, 0.5), 2.0, true)
		var knob := joy_origin + (joy_pos - joy_origin).limit_length(70.0)
		draw_circle(knob, 30.0, Color(0.15, 0.05, 0.07, 0.8))
		draw_arc(knob, 30.0, 0, TAU, 32, DU.G_GOLD, 2.0, true)
	else:
		draw_arc(Vector2(170, 560), 74.0, 0, TAU, 48, Color(DU.G_GOLD.r, DU.G_GOLD.g, DU.G_GOLD.b, 0.22), 2.0, true)
		DU.text_c(self, font, 170, 566, "mover", 11, Color(1, 1, 1, 0.3))
	for b in ACTION_BUTTONS:
		var lit: bool = btn_flash.get(b[2], 0.0) > 0.0
		var usable := true
		var icon: String = b[2]
		var label: String = b[3]
		if b[2] == "heal":
			usable = p.vials > 0
			label = "Frasco %d" % p.vials
		elif b[2] == "special":
			usable = p.stamina >= float(p.cls["special_cost"])
			icon = p.cls["special"]
			label = p.cls["special_name"]
		_action_button(b[0], b[1], icon, label, usable, lit)
	var it: Dictionary = world.current_interactable()
	if not it.is_empty():
		var rr := Rect2(800, 566, 176, 58)
		DU.gothic_button(self, rr, it["label"], font, 15, true, btn_flash.get("interact", 0.0) > 0.0)


func _draw_banner() -> void:
	if banner_t <= 0.0:
		return
	var a := clampf(minf(banner_t, 4.0 - banner_t) * 1.5, 0.0, 1.0)
	DU.vgrad(self, Rect2(0, 240, 1280, 70), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.6 * a))
	DU.vgrad(self, Rect2(0, 310, 1280, 70), Color(0, 0, 0, 0.6 * a), Color(0, 0, 0, 0.0))
	DU.text_c(self, FONT_TITLE, 640, 318, banner_text, 56, Color(TEXT.r, TEXT.g, TEXT.b, a), 8, Color(0, 0, 0, a))
	DU.divider(self, 640, 336, 220.0, Color(DU.G_GOLD.r, DU.G_GOLD.g, DU.G_GOLD.b, a))
	if banner_sub != "":
		DU.text_c(self, font, 640, 366, banner_sub, 15, Color(DU.G_GOLD.r, DU.G_GOLD.g, DU.G_GOLD.b, a), 4, Color(0, 0, 0, a))


func _draw_toasts() -> void:
	var y := 196.0
	for tt in toasts:
		var a = clampf(float(tt[1]), 0.0, 1.0)
		var w: float = font.get_string_size(String(tt[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 50.0
		DU.rrect(self, Rect2(640 - w * 0.5, y - 19, w, 28), 4.0, Color(0, 0, 0, 0.55 * a))
		DU.text_c(self, font, 640, y, String(tt[0]), 14, Color(TEXT.r, TEXT.g, TEXT.b, a), 4, Color(0, 0, 0, a))
		y += 34.0


func _draw_death() -> void:
	var a := clampf(death_t / 1.2, 0.0, 1.0)
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.05, 0, 0.01, 0.6 * a))
	DU.vgrad(self, Rect2(0, 280, 1280, 80), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.8 * a))
	DU.vgrad(self, Rect2(0, 360, 1280, 80), Color(0, 0, 0, 0.8 * a), Color(0, 0, 0, 0.0))
	DU.text_c(self, FONT_TITLE, 640, 392, "VOCÊ PERECEU", 104, Color(0.72, 0.04, 0.08, a), 0)
	if G.echoes > 0:
		DU.text_c(self, font, 640, 446, "Seus ecos de sangue ficaram onde você caiu", 14, Color(TEXT.r, TEXT.g, TEXT.b, a * 0.8))


func _panel(r: Rect2) -> void:
	DU.gothic_panel(self, r)


func _draw_menu() -> void:
	if menu == "map":
		_draw_full_map(world.player)
	match menu:
		"lamp", "level", "travel":
			_panel(Rect2(330, 100, 620, 540))
			if lamp_tex != null:
				var lh: float = 150.0
				var lw: float = lh * lamp_tex.get_width() / lamp_tex.get_height()
				draw_texture_rect(lamp_tex, Rect2(360, 300, lw, lh), false, Color(1, 1, 1, 0.85))
				draw_texture_rect(lamp_tex, Rect2(920 - lw, 300, lw, lh), false, Color(1, 1, 1, 0.85))
			var title: String = D.LAMPS[menu_lamp]["name"] if menu == "lamp" else ("Fortalecer" if menu == "level" else "Viajar")
			DU.text_c(self, FONT_TITLE, 640, 214, title, 44, DU.G_GOLD, 7, INK)
			DU.divider(self, 640, 230, 200.0)
			if menu == "level":
				DU.text_c(self, font, 640, 262, "Nível %d  •  custo %d ecos  •  você tem %d" % [G.level, G.level_cost(), G.echoes], 14, TEXT)
				DU.text_c(self, font, 640, 286, "Vida %d  •  Estamina %d  •  Dano %d" % [int(G.max_hp()), int(G.max_stamina()), int(G.damage())], 13, Color(1, 1, 1, 0.6))
			elif menu == "lamp":
				DU.text_c(self, font, 640, 262, "Descansar recupera vida e frascos, mas os monstros voltam.", 12, Color(1, 1, 1, 0.65))
		"dialog":
			_panel(Rect2(150, 290, 980, 360))
			if npc_tex != null:
				var src := Rect2(0, 0, npc_tex.get_width() / 4.0, npc_tex.get_height() / 3.0)
				draw_texture_rect_region(npc_tex, Rect2(160, 200, 260, 260), src)
			DU.text(self, FONT_TITLE, Vector2(420, 350), "Sacerdotisa Ilsa", 38, DU.G_GOLD, 6, INK)
			var q := G.current_quest()
			if not q.is_empty():
				DU.text(self, font, Vector2(760, 344), q["title"], 13, Color(1, 1, 1, 0.55))
			draw_line(Vector2(420, 362), Vector2(1090, 362), DU.G_GOLD_DIM, 1.0)
			_wrapped(dialog_text, Vector2(420, 396), 660.0, 16)
		"pause":
			_panel(Rect2(430, 130, 420, 500))
			DU.text_c(self, FONT_TITLE, 640, 196, "Pausado", 52, DU.G_GOLD, 7, INK)
			DU.divider(self, 640, 214, 140.0)
	for b in menu_buttons:
		DU.gothic_button(self, b[0], String(b[2]), font, 16, b[3] == "primary")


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
