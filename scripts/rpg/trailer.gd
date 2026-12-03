extends Node
## Diretor do trailer (só por linha de comando: godot --path . --write-movie x.avi -- --trailer).
## Encadeia cenas com piloto automático, câmeras cinematográficas, cartelas e transições.

const D = preload("res://scripts/rpg/data.gd")
const DU = preload("res://scripts/draw_util.gd")
const FONT_TITLE = preload("res://assets/fonts/PirataOne.ttf")
const FONT_UI = preload("res://assets/fonts/Cinzel.ttf")

var main
var overlay: Overlay
var cam: Camera2D
var rng := RandomNumberGenerator.new()


class Overlay extends Control:
	var bars := 0.0          # 0..1 faixas de cinema
	var fade := 1.0          # 1 = tela preta
	var flash := 0.0
	var card := ""
	var card_sub := ""
	var card_a := 0.0
	var font_t: Font
	var font_u: Font

	func _ready() -> void:
		size = Vector2(1280, 720)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var h := 78.0 * bars
		if h > 0.5:
			draw_rect(Rect2(0, 0, 1280, h), Color.BLACK)
			draw_rect(Rect2(0, 720 - h, 1280, h), Color.BLACK)
		if card_a > 0.0:
			var a := card_a
			DU.vgrad(self, Rect2(0, 250, 1280, 110), Color(0, 0, 0, 0), Color(0, 0, 0, 0.65 * a))
			DU.vgrad(self, Rect2(0, 360, 1280, 110), Color(0, 0, 0, 0.65 * a), Color(0, 0, 0, 0))
			DU.text_c(self, font_t, 640, 372, card, 74, Color(0.94, 0.88, 0.76, a), 10, Color(0, 0, 0, a))
			if card_sub != "":
				DU.text_c(self, font_u, 640, 420, card_sub, 20, Color(0.85, 0.65, 0.35, a), 5, Color(0, 0, 0, a))
		if fade > 0.0:
			draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, fade))
		if flash > 0.0:
			draw_rect(Rect2(0, 0, 1280, 720), Color(1, 0.95, 0.9, flash))


func _ready() -> void:
	rng.seed = 7
	var layer := CanvasLayer.new()
	layer.layer = 50
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	overlay = Overlay.new()
	overlay.font_t = FONT_TITLE
	var fv := FontVariation.new()
	fv.base_font = FONT_UI
	fv.variation_opentype = {"wght": 700}
	overlay.font_u = fv
	layer.add_child(overlay)


# ------------------------------------------------------------------ utilidades

func wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func tw(obj: Object, prop: String, to, dur: float, trans := Tween.TRANS_SINE) -> void:
	var t := create_tween().set_trans(trans).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(obj, prop, to, dur)


func fade_in(dur: float = 1.0) -> void:
	tw(overlay, "fade", 0.0, dur)
	await wait(dur)


func fade_out(dur: float = 1.0) -> void:
	tw(overlay, "fade", 1.0, dur)
	await wait(dur)


func card(text: String, sub: String, hold: float) -> void:
	overlay.card = text
	overlay.card_sub = sub
	tw(overlay, "card_a", 1.0, 0.8)
	await wait(0.8 + hold)
	tw(overlay, "card_a", 0.0, 0.8)
	await wait(0.8)


func black_card(text: String, sub: String, hold: float) -> void:
	overlay.fade = 1.0
	await card(text, sub, hold)


func world():
	return main.screen


func start_world(cls: String, body: int, hair: int, coat: int, skin: int) -> void:
	G.new_game()
	G.char_class = cls
	G.body = body
	G.hair = hair
	G.coat = coat
	G.skin = skin
	G.forca = 18
	G.vig = 10
	main.start_world()
	await wait(0.3)
	var w = world()
	w.hud.cinematic = true
	w.hud.banner_t = 0.0
	# noite mais clara e câmera mais próxima para o vídeo
	w.night_mat.set_shader_parameter("night_color", Color(0.05, 0.03, 0.09, 0.42))
	for c in w.player.get_children():
		if c is Camera2D:
			c.zoom = Vector2.ONE * 1.3
	cam = null


func cine_cam(pos: Vector2, zoom: float) -> void:
	var w = world()
	cam = Camera2D.new()
	cam.global_position = pos
	cam.zoom = Vector2.ONE * zoom
	w.add_child(cam)
	cam.make_current()


func player_cam() -> void:
	var w = world()
	if cam != null:
		cam.queue_free()
		cam = null
	for c in w.player.get_children():
		if c is Camera2D:
			c.make_current()
			c.zoom = Vector2.ONE * 1.3


func fly(to: Vector2, zoom: float, dur: float) -> void:
	tw(cam, "global_position", to, dur)
	tw(cam, "zoom", Vector2.ONE * zoom, dur)
	await wait(dur)


func place_player(pos: Vector2) -> void:
	var w = world()
	w.player.global_position = pos
	w.player.invuln = 2.0


func spawn_around(kind: String, center: Vector2, n: int, r: float) -> void:
	var w = world()
	for i in n:
		var e = w._spawn(kind, center + Vector2.from_angle(TAU * i / n + rng.randf()) * r)
		e.aggro = true
		e.state = "chase"


func clear_enemies_near(pos: Vector2, r: float) -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.global_position.distance_to(pos) < r and not e.is_boss:
			e.queue_free()


## Piloto automático: o caçador luta sozinho por `dur` segundos.
func autopilot(dur: float, god: bool = true, special_every: float = 3.5) -> void:
	var w = world()
	var p = w.player
	var t := 0.0
	var sp_t := special_every * 0.5
	while t < dur:
		var dt := get_process_delta_time()
		t += dt
		sp_t -= dt
		if p.dead:
			await get_tree().process_frame
			continue
		if god and p.hp < p.max_hp * 0.35:
			p.hp = p.max_hp * 0.75
		var target = null
		var best := 99999.0
		for e in get_tree().get_nodes_in_group("enemies"):
			if e.dead:
				continue
			var d: float = e.global_position.distance_to(p.global_position)
			if d < best and d < 700.0:
				best = d
				target = e
		if target == null:
			G.move_input = Vector2(sin(t * 0.7), cos(t * 0.5)).normalized() * 0.6
		else:
			var to: Vector2 = target.global_position - p.global_position
			var dir: Vector2 = to.normalized()
			var reach: float = float(p.cls["range"]) + target.radius
			var ranged: bool = p.cls["special"] != "investida" and best > 160.0 and best < 420.0
			if target.state == "windup" and best < 140.0 and rng.randf() < 0.08:
				G.move_input = dir.orthogonal() * (1.0 if rng.randf() < 0.5 else -1.0)
				G.press("dodge")
			elif sp_t <= 0.0 and (ranged or (p.cls["special"] == "investida" and best < 260.0)):
				sp_t = special_every
				p.facing = dir
				G.move_input = Vector2.ZERO
				G.press("special")
			elif best > reach * 0.9:
				G.move_input = dir
			else:
				G.move_input = Vector2.ZERO
				p.facing = dir
				G.press("attack")
			if p.hp < p.max_hp * 0.5 and p.vials > 0 and rng.randf() < 0.01:
				G.press("heal")
		await get_tree().process_frame
	G.move_input = Vector2.ZERO


# ------------------------------------------------------------------ o trailer

func run() -> void:
	main.sfx.sound_on = true
	# a trilha do trailer é mixada depois (música do usuário); aqui só efeitos e ambiente
	main.sfx.set_music(false)
	overlay.fade = 1.0

	# 1. abertura: tela de título
	main.go_title()
	main.screen.cinematic = true
	await wait(0.5)
	await black_card("Velmora não dorme", "", 2.2)
	await fade_in(2.0)
	await wait(5.5)
	await fade_out(1.2)
	overlay.bars = 1.0

	# 2. o mundo: sobrevoo cinematográfico
	await black_card("Sob a Lua Escarlate", "uma cidade inteira apodrece", 2.0)
	await start_world("cacador", 0, 1, 0, 1)
	var w = world()
	w.player.visible = false
	w.player.invuln = 999.0
	w.hud.visible = false
	cine_cam(Vector2(1960, 2150), 1.0)
	await fade_in(1.5)
	await fly(Vector2(1960, 1750), 1.2, 5.0)
	overlay.flash = 0.0
	await fade_out(0.6)
	cam.global_position = Vector2(800, 520)
	cam.zoom = Vector2.ONE * 1.05
	await fade_in(0.6)
	await fly(Vector2(1100, 700), 1.25, 5.0)
	await fade_out(0.6)
	cam.global_position = Vector2(2050, 1250)
	cam.zoom = Vector2.ONE * 1.0
	await fade_in(0.6)
	await fly(Vector2(2050, 900), 1.1, 5.0)
	await fade_out(0.6)
	cam.global_position = Vector2(3300, 1950)
	cam.zoom = Vector2.ONE * 1.05
	await fade_in(0.6)
	await fly(Vector2(3300, 1500), 1.15, 5.0)
	await fade_out(0.6)
	cam.global_position = Vector2(2700, 2700)
	cam.zoom = Vector2.ONE * 1.05
	await fade_in(0.6)
	await fly(Vector2(2950, 2950), 1.2, 5.0)
	await fade_out(1.0)

	# 3. criação de personagem
	await black_card("Crie seu Caçador", "três classes  •  corpo, pele, cabelo e casaco", 2.0)
	G.new_game()
	main.go_creator()
	overlay.bars = 0.0
	await fade_in(1.0)
	var looks := [["cacador", 0, 1, 0, 1], ["cacador", 1, 7, 2, 0], ["duelista", 1, 4, 1, 2], ["duelista", 0, 9, 8, 3],
		["ocultista", 1, 8, 6, 1], ["ocultista", 0, 5, 3, 4], ["cacador", 0, 0, 5, 5]]
	for l in looks:
		G.char_class = l[0]
		G.body = l[1]
		G.hair = l[2]
		G.coat = l[3]
		G.skin = l[4]
		main.screen._refresh_preview()
		main.sfx.play("click")
		await wait(1.9)
	await fade_out(1.0)

	overlay.bars = 1.0
	# 4. caçador no Bairro Velho
	await black_card("Caçador", "lâmina serrilhada e pistola", 1.6)
	await start_world("cacador", 0, 1, 0, 1)
	w = world()
	place_player(Vector2(900, 1750))
	spawn_around("zombie_m", Vector2(900, 1750), 3, 260.0)
	spawn_around("zombie_f", Vector2(900, 1750), 2, 320.0)
	await fade_in(0.8)
	await autopilot(24.0)
	await fade_out(0.8)

	# 5. duelista contra vampiros
	await black_card("Duelista", "rapieira veloz contra a nobreza da noite", 1.6)
	await start_world("duelista", 1, 7, 2, 1)
	w = world()
	place_player(Vector2(2950, 1850))
	clear_enemies_near(Vector2(2950, 1850), 500.0)
	spawn_around("vampire_lord", Vector2(2950, 1850), 1, 280.0)
	spawn_around("vampire_bride", Vector2(2950, 1850), 1, 300.0)
	spawn_around("thrall", Vector2(2950, 1850), 3, 260.0)
	await fade_in(0.8)
	await autopilot(24.0)
	await fade_out(0.8)

	# 6. ocultista no cemitério
	await black_card("Ocultista", "chama arcana contra bruxas e mortos", 1.6)
	await start_world("ocultista", 1, 8, 6, 0)
	w = world()
	place_player(Vector2(850, 620))
	spawn_around("witch_old", Vector2(850, 620), 1, 330.0)
	spawn_around("witch_young", Vector2(850, 620), 1, 360.0)
	spawn_around("zombie_m", Vector2(850, 620), 2, 280.0)
	await fade_in(0.8)
	await autopilot(24.0, true, 2.0)
	await fade_out(0.8)

	# 7. chefes
	await black_card("Enfrente o que espreita na névoa", "", 1.8)
	await start_world("cacador", 1, 1, 0, 1)
	w = world()
	G.forca = 30
	w.player.refresh_stats()
	place_player(D.BOSS_ALPHA_POS + Vector2(0, 260))
	await fade_in(0.8)
	await autopilot(28.0)
	await fade_out(0.8)
	await black_card("A Condessa Escarlate", "aguarda em sua mansão", 1.8)
	await start_world("duelista", 0, 9, 8, 3)
	w = world()
	G.forca = 34
	w.player.refresh_stats()
	place_player(D.BOSS_COUNTESS_POS + Vector2(0, 300))
	await fade_in(0.8)
	await autopilot(22.0)

	# 8. a morte
	w.player.invuln = 0.0
	G.move_input = Vector2.ZERO
	w.player.take_damage(99999.0, Vector2.RIGHT, null)
	await wait(3.2)
	await fade_out(1.2)

	# 9. final
	await black_card("Cada noite, uma nova caçada", "mundo aberto  •  missões  •  chefes", 2.2)
	main.go_title()
	main.screen.cinematic = true
	overlay.bars = 0.0
	await fade_in(2.0)
	await wait(4.0)
	await card("Em breve", "no seu celular", 2.5)
	await fade_out(2.5)
	await wait(1.0)
