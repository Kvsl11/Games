extends RefCounted
## Recorde e preferências salvos no aparelho.

const PATH := "user://save.cfg"

var best_score := 0
var best_time := 0.0
var sound := true
var music := true
var vibration := true


func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	best_score = int(cfg.get_value("record", "score", 0))
	best_time = float(cfg.get_value("record", "time", 0.0))
	sound = bool(cfg.get_value("settings", "sound", true))
	music = bool(cfg.get_value("settings", "music", true))
	vibration = bool(cfg.get_value("settings", "vibration", true))


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("record", "score", best_score)
	cfg.set_value("record", "time", best_time)
	cfg.set_value("settings", "sound", sound)
	cfg.set_value("settings", "music", music)
	cfg.set_value("settings", "vibration", vibration)
	cfg.save(PATH)
