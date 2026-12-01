extends Control
## Tela de título. O nome do jogo faz parte da própria ilustração (assets/ui/title.jpg);
## os botões ficam numa faixa escura na base, sem cobrir a arte.

const DU = preload("res://scripts/draw_util.gd")
const FONT_TITLE = preload("res://assets/fonts/PirataOne.ttf")
const FONT_UI_FILE = preload("res://assets/fonts/Cinzel.ttf")
const GOLD := Color("e0b45c")
const INK := Color("0d0406")
const TEXT := Color("efe3c8")

var main
var font: Font
var art: Texture2D
var t := 0.0
var buttons: Array = []
var embers: Array = []


func _ready() -> void:
	size = Vector2(1280, 720)
	var fv := FontVariation.new()
	fv.base_font = FONT_UI_FILE
	fv.variation_opentype = {"wght": 700}
	font = fv
	if ResourceLoader.exists("res://assets/ui/title.jpg"):
		art = load("res://assets/ui/title.jpg")
	for i in 40:
		embers.append(Vector3(randf_range(0, 1280), randf_range(0, 720), randf_range(0.5, 1.6)))


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _input(event: InputEvent) -> void:
	var p := Vector2.INF
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		p = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		p = (event as InputEventMouseButton).position
	elif event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode in [KEY_ENTER, KEY_SPACE]:
		_press("continue" if G.has_save() else "new")
		return
	if p == Vector2.INF:
		return
	for b in buttons:
		if (b[0] as Rect2).has_point(p):
			main.sfx.play("click")
			_press(String(b[1]))
			return


func _press(id: String) -> void:
	match id:
		"new":
			G.new_game()
			main.go_creator()
		"continue":
			if G.load_game():
				main.start_world()


func _draw() -> void:
	buttons.clear()
	if art != null:
		# leve "respiração" da câmera sobre a ilustração
		var z := 1.03 + sin(t * 0.2) * 0.015
		var sz := Vector2(1280, 720) * z
		draw_texture_rect(art, Rect2((Vector2(1280, 720) - sz) * 0.5 + Vector2(sin(t * 0.13) * 8.0, 0), sz), false)
	else:
		DU.vgrad(self, Rect2(0, 0, 1280, 720), Color("2a0a10"), Color("050103"))
		DU.text_c(self, FONT_TITLE, 640, 300, "Noite Escarlate", 110, Color("c8102e"), 12, INK)
	for e in embers:
		var y := fmod(e.y - t * 20.0 * e.z + 720.0 * 4.0, 720.0)
		draw_circle(Vector2(e.x + sin(t + e.x) * 14.0, y), 1.4 * e.z, Color(1.0, 0.45, 0.25, 0.35 + 0.3 * sin(t * 3.0 + e.x)))
	# faixa escura inferior com os botões
	DU.vgrad(self, Rect2(0, 540, 1280, 180), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.85))
	var items := [["new", "Nova Caçada"]]
	if G.has_save():
		items.push_front(["continue", "Continuar"])
	var total := items.size() * 300.0 - 20.0
	var x := 640.0 - total * 0.5
	for it in items:
		var r := Rect2(x, 628, 280, 58)
		DU.rrect(self, r.grow(2), 10.0, GOLD)
		DU.rrect_grad(self, r, 9.0, Color("8f1426"), Color("400810"))
		DU.text_c(self, font, r.get_center().x, r.get_center().y + 7, String(it[1]), 20, TEXT, 5, INK)
		buttons.append([r, it[0]])
		x += 300.0
