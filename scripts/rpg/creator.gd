extends Control
## Criação de personagem: classe, corpo, pele, cabelo, casaco e nome, com prévia ao vivo.

const D = preload("res://scripts/rpg/data.gd")
const DU = preload("res://scripts/draw_util.gd")
const RECOLOR = preload("res://shaders/recolor.gdshader")
const FONT_TITLE = preload("res://assets/fonts/PirataOne.ttf")
const FONT_UI_FILE = preload("res://assets/fonts/Cinzel.ttf")
const GOLD := Color("e0b45c")
const INK := Color("0d0406")
const TEXT := Color("efe3c8")
const NAMES := ["Aldric", "Morgana", "Vesper", "Corvin", "Isolde", "Thorne", "Lysandra", "Edrik", "Selene", "Ambrose"]

var main
var font: Font
var t := 0.0
var bg: Texture2D
var preview: Sprite2D
var preview_mat: ShaderMaterial
var preview_dir := 0
var dir_t := 0.0
var name_i := 0
var buttons: Array = []  # [rect, id]


func _ready() -> void:
	size = Vector2(1280, 720)
	var fv := FontVariation.new()
	fv.base_font = FONT_UI_FILE
	fv.variation_opentype = {"wght": 700}
	font = fv
	if ResourceLoader.exists("res://assets/ui/creator.jpg"):
		bg = load("res://assets/ui/creator.jpg")
	preview = Sprite2D.new()
	preview.hframes = 4
	preview.vframes = 3
	preview.position = Vector2(330, 560)
	preview.scale = Vector2(1.9, 1.9)
	preview.offset = Vector2(0, -84)
	preview_mat = ShaderMaterial.new()
	preview_mat.shader = RECOLOR
	preview.material = preview_mat
	add_child(preview)
	name_i = NAMES.find(G.hunter_name)
	if name_i < 0:
		name_i = 0
		G.hunter_name = NAMES[0]
	_refresh_preview()


func _refresh_preview() -> void:
	var path := "res://assets/chars/%s_walk.png" % G.sprite_id()
	var pose := "res://assets/chars/%s_pose.png" % G.sprite_id()
	if ResourceLoader.exists(path):
		preview.texture = load(path)
		preview.hframes = 4
		preview.vframes = 3
		preview.scale = Vector2(1.9, 1.9)
		preview.offset = Vector2(0, -84)
	elif ResourceLoader.exists(pose):
		preview.texture = load(pose)
		preview.hframes = 1
		preview.vframes = 1
		preview.scale = Vector2(1.15, 1.15)
		preview.offset = Vector2(0, -(378.0 - preview.texture.get_height() * 0.5))
	else:
		preview.texture = null
	var hc: Color = D.HAIR_COLORS[G.hair]
	var cc: Color = D.COAT_COLORS[G.coat]
	var st: Color = D.SKIN_TONES[G.skin]
	preview_mat.set_shader_parameter("use_keys", true)
	preview_mat.set_shader_parameter("hair_color", Vector3(hc.r, hc.g, hc.b))
	preview_mat.set_shader_parameter("coat_color", Vector3(cc.r, cc.g, cc.b))
	preview_mat.set_shader_parameter("skin_tint", Vector3(st.r, st.g, st.b))


func _process(delta: float) -> void:
	t += delta
	dir_t += delta
	if dir_t > 2.4:
		dir_t = 0.0
		preview_dir = (preview_dir + 1) % 4
	if preview.hframes == 4:
		var row = [0, 1, 2, 1][preview_dir]
		preview.flip_h = preview_dir == 3
		preview.frame = row * 4 + int(t * 7.0) % 4
	else:
		preview.flip_h = preview_dir >= 2
		preview.rotation = sin(t * 2.0) * 0.02
	queue_redraw()


func _input(event: InputEvent) -> void:
	var p := Vector2.INF
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		p = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		p = (event as InputEventMouseButton).position
	if p == Vector2.INF:
		return
	for b in buttons:
		if (b[0] as Rect2).has_point(p):
			_press(String(b[1]))
			main.sfx.play("click")
			return


func _press(id: String) -> void:
	if id == "start":
		G.save_game()
		main.start_world()
		return
	if id == "back":
		main.go_title()
		return
	if id == "rot":
		preview_dir = (preview_dir + 1) % 4
		dir_t = 0.0
		return
	var parts := id.split(":")
	match parts[0]:
		"class":
			G.char_class = parts[1]
		"body":
			G.body = int(parts[1])
		"skin":
			G.skin = int(parts[1])
		"hair":
			G.hair = int(parts[1])
		"coat":
			G.coat = int(parts[1])
		"name":
			name_i = (name_i + int(parts[1]) + NAMES.size()) % NAMES.size()
			G.hunter_name = NAMES[name_i]
	_refresh_preview()


func _draw() -> void:
	buttons.clear()
	if bg != null:
		draw_texture_rect(bg, Rect2(0, 0, 1280, 720), false)
	else:
		DU.vgrad(self, Rect2(0, 0, 1280, 720), Color("1a0a0e"), Color("060204"))
	# prévia do personagem num pedestal iluminado
	var base := Vector2(330, 562)
	for i in 5:
		DU.ellipse(self, base, 150.0 - i * 22.0, 34.0 - i * 5.0, Color(1.0, 0.7, 0.35, 0.05 + i * 0.03))
	if preview.texture == null:
		_fallback_figure(base)
	DU.text_c(self, FONT_TITLE, 330, 640, G.hunter_name, 46, TEXT, 7, INK)
	_arrow_button(Rect2(170, 605, 44, 44), "name:-1", "<")
	_arrow_button(Rect2(446, 605, 44, 44), "name:1", ">")
	_arrow_button(Rect2(470, 150, 60, 44), "rot", "girar")

	# painel de opções à direita (fora da arte principal)
	var panel := Rect2(640, 24, 616, 672)
	DU.rrect(self, panel.grow(2), 16.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.7))
	DU.rrect_grad(self, panel, 14.0, Color(0.1, 0.04, 0.05, 0.93), Color(0.04, 0.01, 0.02, 0.96))
	DU.text_c(self, FONT_TITLE, 948, 78, "Criar Caçador", 46, GOLD, 7, INK)

	var y := 112.0
	DU.text(self, font, Vector2(670, y + 14), "CLASSE", 13, GOLD)
	y += 24.0
	for i in D.CLASS_ORDER.size():
		var id: String = D.CLASS_ORDER[i]
		var r := Rect2(670 + i * 190, y, 178, 48)
		_choice(r, "class:" + id, D.CLASSES[id]["name"], G.char_class == id)
	y += 58.0
	_wrap(D.CLASSES[G.char_class]["desc"], Vector2(670, y + 14), 560.0, 14, Color(1, 1, 1, 0.75))
	var cd: Dictionary = D.CLASSES[G.char_class]
	DU.text(self, font, Vector2(670, y + 54), "Vida %d   Estamina %d   Dano %d   Especial: %s" % [int(cd["hp"]), int(cd["stamina"]), int(cd["dmg"]), cd["special_name"]], 12, GOLD)
	y += 74.0

	DU.text(self, font, Vector2(670, y + 14), "CORPO", 13, GOLD)
	y += 24.0
	for i in 2:
		_choice(Rect2(670 + i * 285, y, 272, 46), "body:%d" % i, D.BODY_NAMES[i], G.body == i)
	y += 66.0

	y = _swatches("PELE", D.SKIN_TONES, "skin", G.skin, y, true)
	y = _swatches("CABELO", D.HAIR_COLORS, "hair", G.hair, y, false)
	y = _swatches("CASACO", D.COAT_COLORS, "coat", G.coat, y, false)

	var start := Rect2(760, 612, 376, 62)
	DU.rrect(self, start.grow(3), 12.0, GOLD)
	DU.rrect_grad(self, start, 10.0, Color("a3162b"), Color("4e0812"))
	DU.text_c(self, font, start.get_center().x, start.get_center().y + 7, "Começar a Caçada", 20, TEXT, 5, INK)
	buttons.append([start, "start"])
	_arrow_button(Rect2(24, 24, 96, 40), "back", "voltar")


func _choice(r: Rect2, id: String, label: String, on: bool) -> void:
	DU.rrect(self, r.grow(2), 9.0, GOLD if on else Color(GOLD.r, GOLD.g, GOLD.b, 0.35))
	DU.rrect_grad(self, r, 8.0, Color("7a1222") if on else Color("2a1a1e"), Color("3a0810") if on else Color("140a0c"))
	DU.text_c(self, font, r.get_center().x, r.get_center().y + 6, label, 15, TEXT, 4, INK)
	buttons.append([r, id])


func _swatches(title: String, cols: Array, key: String, sel: int, y: float, skin: bool) -> float:
	DU.text(self, font, Vector2(670, y + 14), title, 13, GOLD)
	y += 24.0
	for i in cols.size():
		var c: Color = cols[i]
		if skin:
			c = Color(0.93, 0.74, 0.6) * c
			c.a = 1.0
		var r := Rect2(670 + i * 56, y, 46, 40)
		if i == sel:
			DU.rrect(self, r.grow(4), 8.0, GOLD)
		DU.rrect(self, r.grow(1), 7.0, INK)
		DU.rrect(self, r, 6.0, c)
		DU.rrect(self, Rect2(r.position + Vector2(4, 3), Vector2(r.size.x - 8, 10)), 4.0, Color(1, 1, 1, 0.15))
		buttons.append([r, "%s:%d" % [key, i]])
	return y + 60.0


func _arrow_button(r: Rect2, id: String, label: String) -> void:
	DU.rrect(self, r.grow(1), 8.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.6))
	DU.rrect(self, r, 7.0, Color(0.1, 0.04, 0.05, 0.9))
	DU.text_c(self, font, r.get_center().x, r.get_center().y + 6, label, 15, TEXT)
	buttons.append([r, id])


func _wrap(text: String, pos: Vector2, width: float, size: int, col: Color) -> void:
	var line := ""
	var y := pos.y
	for w in text.split(" "):
		var test := (line + " " + w).strip_edges()
		if font.get_string_size(test, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
			DU.text(self, font, Vector2(pos.x, y), line, size, col)
			y += size * 1.5
			line = w
		else:
			line = test
	DU.text(self, font, Vector2(pos.x, y), line, size, col)


func _fallback_figure(base: Vector2) -> void:
	var coat: Color = D.COAT_COLORS[G.coat].lightened(0.15)
	var hair: Color = D.HAIR_COLORS[G.hair]
	var skin: Color = Color(0.93, 0.74, 0.6) * D.SKIN_TONES[G.skin]
	skin.a = 1.0
	var bob := sin(t * 6.0) * 3.0
	draw_rect(Rect2(base.x - 22, base.y - 120 + bob, 44, 110), coat)
	draw_circle(Vector2(base.x, base.y - 140 + bob), 22, skin)
	draw_circle(Vector2(base.x, base.y - 152 + bob), 20, hair)
	draw_rect(Rect2(base.x - 16, base.y - 12, 12, 12), Color(0.1, 0.08, 0.08))
	draw_rect(Rect2(base.x + 4, base.y - 12, 12, 12), Color(0.1, 0.08, 0.08))
