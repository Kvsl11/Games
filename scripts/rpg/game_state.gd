extends Node
## Estado global do jogo (autoload "G"): personagem, progresso, missões e opções.

const D = preload("res://scripts/rpg/data.gd")
const SAVE_PATH := "user://noite_escarlate.cfg"

# aparência e classe
var char_class := "cacador"
var body := 0
var skin := 1
var hair := 1
var coat := 0
var hunter_name := "Caçador"

# progresso
var level := 1
var vig := 0
var res := 0
var forca := 0
var echoes := 0
var lost_echoes := 0
var lost_pos := Vector2.ZERO
var last_lamp := "praca"
var lamps_found := ["praca"]
var quest_index := 0          # missão atual (índice em D.QUESTS)
var quest_state := 0          # 0 = não aceita, 1 = em andamento, 2 = concluída (voltar à praça)
var quest_progress := 0
var bosses_dead := []

# opções
var sound := true
var music := true
var vibration := true

# entrada vinda do HUD (controles de toque) — lida pelo jogador
var move_input := Vector2.ZERO
var pressed := {}             # ação -> true quando tocada neste quadro


func class_data() -> Dictionary:
	return D.CLASSES[char_class]


func sprite_id() -> String:
	return D.CLASSES[char_class]["sprites"][body]


func max_hp() -> float:
	return float(class_data()["hp"]) + vig * D.VIG_HP


func max_stamina() -> float:
	return float(class_data()["stamina"]) + res * D.RES_STAMINA


func damage() -> float:
	return float(class_data()["dmg"]) + forca * D.FOR_DMG


func level_cost() -> int:
	return D.LEVEL_BASE_COST + (level - 1) * D.LEVEL_COST_STEP


func current_quest() -> Dictionary:
	if quest_index < D.QUESTS.size():
		return D.QUESTS[quest_index]
	return {}


func press(action: String) -> void:
	pressed[action] = true


func consume(action: String) -> bool:
	if pressed.get(action, false):
		pressed.erase(action)
		return true
	return false


func new_game() -> void:
	level = 1
	vig = 0
	res = 0
	forca = 0
	echoes = 0
	lost_echoes = 0
	last_lamp = "praca"
	lamps_found = ["praca"]
	quest_index = 0
	quest_state = 0
	quest_progress = 0
	bosses_dead = []


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var c := ConfigFile.new()
	for k in ["char_class", "body", "skin", "hair", "coat", "hunter_name", "level", "vig", "res", "forca",
			"echoes", "lost_echoes", "lost_pos", "last_lamp", "lamps_found", "quest_index", "quest_state", "quest_progress",
			"bosses_dead", "sound", "music", "vibration"]:
		c.set_value("jogo", k, get(k))
	c.save(SAVE_PATH)


func load_game() -> bool:
	var c := ConfigFile.new()
	if c.load(SAVE_PATH) != OK:
		return false
	for k in c.get_section_keys("jogo"):
		set(k, c.get_value("jogo", k))
	return true


func load_options_only() -> void:
	var c := ConfigFile.new()
	if c.load(SAVE_PATH) == OK:
		sound = bool(c.get_value("jogo", "sound", true))
		music = bool(c.get_value("jogo", "music", true))
		vibration = bool(c.get_value("jogo", "vibration", true))


func vibrate(ms: int) -> void:
	if vibration:
		Input.vibrate_handheld(ms)
