extends RefCounted
## Objetos do cenário: tamanho na tela, área de colisão na base, luz e balanço com o vento.
## Arte em res://assets/props/<nome>.png (fundo transparente, base no centro inferior).

const SWAY = preload("res://shaders/sway.gdshader")
const FLAME = preload("res://shaders/flame.gdshader")
const FIRE_PROPS := ["candles", "lamp_post", "checkpoint"]

const PROPS := {
	"house_a": {"size": Vector2(250, 260), "foot": Vector2(230, 90), "col": Color(0.25, 0.2, 0.22)},
	"house_b": {"size": Vector2(230, 280), "foot": Vector2(210, 90), "col": Color(0.22, 0.2, 0.25)},
	"house_c": {"size": Vector2(280, 250), "foot": Vector2(260, 90), "col": Color(0.27, 0.22, 0.2)},
	"cathedral": {"size": Vector2(640, 660), "foot": Vector2(580, 200), "col": Color(0.2, 0.2, 0.24)},
	"manor": {"size": Vector2(680, 540), "foot": Vector2(640, 180), "col": Color(0.26, 0.16, 0.18)},
	"crypt": {"size": Vector2(230, 230), "foot": Vector2(200, 80), "col": Color(0.24, 0.24, 0.27)},
	"grave_a": {"size": Vector2(44, 56), "foot": Vector2(30, 12), "col": Color(0.4, 0.4, 0.45)},
	"grave_b": {"size": Vector2(40, 64), "foot": Vector2(26, 12), "col": Color(0.38, 0.38, 0.42)},
	"grave_c": {"size": Vector2(58, 72), "foot": Vector2(36, 14), "col": Color(0.42, 0.4, 0.44)},
	"tree_dead": {"size": Vector2(180, 240), "foot": Vector2(26, 18), "sway": 3.0, "col": Color(0.16, 0.13, 0.12)},
	"tree_pine": {"size": Vector2(160, 250), "foot": Vector2(30, 20), "sway": 4.0, "col": Color(0.1, 0.18, 0.14)},
	"tree_oak": {"size": Vector2(210, 240), "foot": Vector2(34, 22), "sway": 5.0, "col": Color(0.13, 0.17, 0.12)},
	"lamp_post": {"size": Vector2(44, 150), "foot": Vector2(14, 10), "light": 200.0, "light_y": -130.0, "col": Color(0.15, 0.15, 0.17)},
	"fountain": {"size": Vector2(200, 170), "foot": Vector2(170, 64), "col": Color(0.35, 0.35, 0.4)},
	"statue": {"size": Vector2(90, 180), "foot": Vector2(50, 26), "col": Color(0.4, 0.4, 0.42)},
	"bench": {"size": Vector2(90, 50), "foot": Vector2(80, 14), "col": Color(0.25, 0.18, 0.12)},
	"fence": {"size": Vector2(130, 72), "foot": Vector2(130, 12), "col": Color(0.1, 0.1, 0.12)},
	"hedge": {"size": Vector2(140, 72), "foot": Vector2(134, 28), "sway": 1.2, "col": Color(0.1, 0.2, 0.12)},
	"carriage": {"size": Vector2(200, 150), "foot": Vector2(170, 46), "col": Color(0.15, 0.1, 0.1)},
	"barrels": {"size": Vector2(80, 80), "foot": Vector2(60, 26), "col": Color(0.3, 0.2, 0.12)},
	"rock": {"size": Vector2(72, 52), "foot": Vector2(56, 22), "col": Color(0.3, 0.3, 0.32)},
	"bush": {"size": Vector2(74, 54), "foot": Vector2(0, 0), "sway": 2.0, "col": Color(0.1, 0.18, 0.1)},
	"candles": {"size": Vector2(46, 38), "foot": Vector2(0, 0), "light": 100.0, "light_y": -14.0, "col": Color(0.9, 0.8, 0.6)},
	"checkpoint": {"size": Vector2(74, 180), "foot": Vector2(20, 14), "light": 280.0, "light_y": -140.0, "col": Color(0.6, 0.45, 0.2)},
}


## Cria o nó do objeto: corpo estático com colisão na base + sprite (ou silhueta, sem arte).
static func make(name: String, pos: Vector2, flip: bool = false, scale_mult: float = 1.0) -> Node2D:
	var def: Dictionary = PROPS[name]
	var root := StaticBody2D.new()
	root.position = pos
	root.collision_layer = 1
	root.collision_mask = 0
	var foot: Vector2 = def["foot"] * scale_mult
	if foot.x > 0.0 and foot.y > 0.0:
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = foot
		cs.shape = rect
		cs.position = Vector2(0, -foot.y * 0.5)
		root.add_child(cs)
	var size: Vector2 = def["size"] * scale_mult
	var path = "res://assets/props/%s.png" % name
	if ResourceLoader.exists(path):
		var tex: Texture2D = load(path)
		var sp := Sprite2D.new()
		sp.texture = tex
		var k := size.x / float(tex.get_width())
		sp.scale = Vector2(k, k)
		sp.offset = Vector2(0, -tex.get_height() * 0.5)
		sp.flip_h = flip
		if def.has("sway"):
			var m := ShaderMaterial.new()
			m.shader = SWAY
			m.set_shader_parameter("strength", float(def["sway"]) / k)
			m.set_shader_parameter("speed", randf_range(1.1, 1.7))
			sp.material = m
		elif name in FIRE_PROPS:
			var fm := ShaderMaterial.new()
			fm.shader = FLAME
			fm.set_shader_parameter("phase", randf() * 20.0)
			sp.material = fm
		root.add_child(sp)
	else:
		var fb := Fallback.new()
		fb.size = size
		fb.col = def["col"]
		fb.kind = name
		root.add_child(fb)
	root.set_meta("prop", name)
	return root


static func light_of(name: String) -> Array:
	var def: Dictionary = PROPS[name]
	if def.has("light"):
		return [float(def["light"]), float(def["light_y"])]
	return []


## Silhueta simples usada enquanto a arte do objeto não existe.
class Fallback extends Node2D:
	var size := Vector2(60, 60)
	var col := Color.GRAY
	var kind := ""

	func _draw() -> void:
		if kind.begins_with("tree") or kind == "bush" or kind == "hedge":
			draw_rect(Rect2(-6, -size.y * 0.4, 12, size.y * 0.4), col.darkened(0.3))
			draw_circle(Vector2(0, -size.y * 0.62), size.x * 0.38, col)
		elif kind == "lamp_post" or kind == "checkpoint":
			draw_rect(Rect2(-4, -size.y, 8, size.y), col)
			draw_circle(Vector2(0, -size.y + 10), 10, Color(1.0, 0.8, 0.4))
		elif kind == "candles":
			draw_circle(Vector2(0, -10), 6, Color(1.0, 0.85, 0.5))
		else:
			draw_rect(Rect2(-size.x * 0.5, -size.y, size.x, size.y), col)
			draw_rect(Rect2(-size.x * 0.5, -size.y, size.x, size.y * 0.25), col.darkened(0.35))
