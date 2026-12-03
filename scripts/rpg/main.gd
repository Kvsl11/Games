extends Node
## Raiz do jogo: troca entre título, criação de personagem e o mundo.

const SfxScript = preload("res://scripts/sfx.gd")
const TitleScript = preload("res://scripts/rpg/title.gd")
const CreatorScript = preload("res://scripts/rpg/creator.gd")
const WorldScript = preload("res://scripts/rpg/world.gd")

const D_LAMP_PRACA := Vector2(1960, 1700)

var sfx
var screen = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	G.load_options_only()
	sfx = SfxScript.new()
	add_child(sfx)
	sfx.sound_on = G.sound
	sfx.set_music(G.music)
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		_dev_mode(args)
		return
	go_title()


# ------------------------------------------------------------------ modo de teste (só por linha de comando)
# uso: godot --path . -- --tour=<pasta>   percorre as telas, simula o jogador e salva prints

func _dev_mode(args: PackedStringArray) -> void:
	if "--trailer" in args:
		var tr = load("res://scripts/rpg/trailer.gd").new()
		tr.main = self
		add_child(tr)
		await tr.run()
		get_tree().quit()
		return
	var dir := ""
	for a in args:
		if a.begins_with("--tour="):
			dir = a.substr(7)
	if dir == "":
		go_title()
		return
	sfx.sound_on = false
	sfx.set_music(false)
	await _tour(dir)
	get_tree().quit()


func _shot(dir: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [dir, name])
	print("print salvo: ", name)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _tour(dir: String) -> void:
	go_title()
	await _wait(1.0)
	await _shot(dir, "01_titulo")
	G.new_game()
	go_creator()
	await _wait(0.8)
	await _shot(dir, "02_criacao")
	G.char_class = "duelista"
	G.body = 1
	G.hair = 7
	G.coat = 2
	G.skin = 2
	screen._refresh_preview()
	await _wait(0.6)
	await _shot(dir, "03_criacao_variacao")
	G.char_class = "cacador"
	G.body = 0
	G.hair = 1
	G.coat = 0
	start_world()
	await _wait(2.0)
	await _shot(dir, "04_praca")
	var p = screen.player
	# anda até o Bairro Velho e luta
	for i in 40:
		G.move_input = Vector2(-1, 0.1)
		await _wait(0.1)
	G.move_input = Vector2.ZERO
	await _shot(dir, "05_rua")
	for i in 12:
		G.press("attack")
		await _wait(0.25)
		if i == 2:
			await _shot(dir, "06_combate")
	p.global_position = Vector2(700, 520)
	await _wait(1.5)
	await _shot(dir, "07_cemiterio")
	p.global_position = Vector2(2050, 1150)
	await _wait(1.5)
	await _shot(dir, "08_catedral")
	p.global_position = Vector2(3280, 1700)
	await _wait(1.5)
	await _shot(dir, "09_mansao")
	p.global_position = Vector2(2150, 2950)
	await _wait(1.5)
	await _shot(dir, "10_floresta_chefe")
	p.global_position = Vector2(2700, 2860)
	await _wait(1.5)
	await _shot(dir, "10b_lago")
	p.global_position = D_LAMP_PRACA + Vector2(40, 40)
	await _wait(1.0)
	screen.hud.open_dialog()
	await _wait(0.5)
	await _shot(dir, "11_missao")
	screen.hud._close()
	screen.hud.open_lamp("praca")
	await _wait(0.5)
	await _shot(dir, "12_lamparina")
	screen.hud._close()
	screen.hud._open("map")
	await _wait(0.5)
	await _shot(dir, "12b_mapa")
	screen.hud._close()
	p.take_damage(9999.0, Vector2.RIGHT, null)
	await _wait(1.5)
	await _shot(dir, "13_morte")


func _swap(n) -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	G.move_input = Vector2.ZERO
	G.pressed.clear()
	if screen != null:
		screen.queue_free()
	screen = n
	n.main = self
	add_child(n)


func go_title() -> void:
	_swap(TitleScript.new())


func go_creator() -> void:
	_swap(CreatorScript.new())


func start_world() -> void:
	var w = WorldScript.new()
	w.process_mode = Node.PROCESS_MODE_PAUSABLE
	_swap(w)


func _notification(what: int) -> void:
	if screen == null or screen.get("hud") == null:
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		screen.hud._open("pause")
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if screen.hud.menu == "":
			screen.hud._open("pause")
		G.save_game()
