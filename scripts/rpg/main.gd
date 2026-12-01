extends Node
## Raiz do jogo: troca entre título, criação de personagem e o mundo.

const SfxScript = preload("res://scripts/sfx.gd")
const TitleScript = preload("res://scripts/rpg/title.gd")
const CreatorScript = preload("res://scripts/rpg/creator.gd")
const WorldScript = preload("res://scripts/rpg/world.gd")

var sfx
var screen = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	G.load_options_only()
	sfx = SfxScript.new()
	add_child(sfx)
	sfx.sound_on = G.sound
	sfx.set_music(G.music)
	go_title()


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
