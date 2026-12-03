extends RefCounted
## Funções de desenho para interface (painéis, botões, textos e efeitos).



static func ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color, seg: int = 20) -> void:
	if rx < 0.5 or ry < 0.5:
		return
	var pts := PackedVector2Array()
	for i in seg:
		var a := TAU * float(i) / float(seg)
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, col)


static func rrect_pts(r: Rect2, rad: float, seg: int = 5) -> PackedVector2Array:
	rad = clampf(rad, 1.0, minf(r.size.x, r.size.y) * 0.5 - 0.5)
	var cs := [
		Vector2(r.end.x - rad, r.position.y + rad),
		Vector2(r.end.x - rad, r.end.y - rad),
		Vector2(r.position.x + rad, r.end.y - rad),
		Vector2(r.position.x + rad, r.position.y + rad),
	]
	var pts := PackedVector2Array()
	for k in 4:
		var start := -PI * 0.5 + PI * 0.5 * k
		for i in seg + 1:
			var a := start + PI * 0.5 * float(i) / float(seg)
			pts.append(cs[k] + Vector2(cos(a), sin(a)) * rad)
	return pts


static func rrect(ci: CanvasItem, r: Rect2, rad: float, col: Color) -> void:
	if r.size.x < 3.0 or r.size.y < 3.0:
		return
	ci.draw_colored_polygon(rrect_pts(r, rad), col)


static func rrect_grad(ci: CanvasItem, r: Rect2, rad: float, top: Color, bottom: Color) -> void:
	if r.size.x < 3.0 or r.size.y < 3.0:
		return
	var pts := rrect_pts(r, rad)
	var cols := PackedColorArray()
	for p in pts:
		cols.append(top.lerp(bottom, clampf((p.y - r.position.y) / r.size.y, 0.0, 1.0)))
	ci.draw_polygon(pts, cols)


static func rrect_outline(ci: CanvasItem, r: Rect2, rad: float, col: Color, width: float) -> void:
	if r.size.x < 3.0 or r.size.y < 3.0:
		return
	var pts := rrect_pts(r, rad)
	pts.append(pts[0])
	ci.draw_polyline(pts, col, width, true)


static func vgrad(ci: CanvasItem, r: Rect2, top: Color, bottom: Color) -> void:
	var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	ci.draw_polygon(pts, PackedColorArray([top, top, bottom, bottom]))


static func text(ci: CanvasItem, font: Font, pos: Vector2, s: String, size: int, col: Color, outline: int = 0, ocol: Color = Color(0.08, 0.03, 0.14)) -> void:
	if outline > 0:
		ci.draw_string_outline(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, ocol)
	ci.draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## Texto centralizado horizontalmente em cx (y é a linha de base).
static func text_c(ci: CanvasItem, font: Font, cx: float, y: float, s: String, size: int, col: Color, outline: int = 0, ocol: Color = Color(0.08, 0.03, 0.14)) -> void:
	var pos := Vector2(cx - 640.0, y)
	if outline > 0:
		ci.draw_string_outline(font, pos, s, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, size, outline, ocol)
	ci.draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_CENTER, 1280.0, size, col)


# ------------------------------------------------------------------ estilo gótico (menus, HUD, botões)

const G_GOLD := Color("c9a05a")
const G_GOLD_DIM := Color("7a5f33")
const G_INK := Color("0b0305")
const G_TEXT := Color("efe3c8")


static func ornament(ci: CanvasItem, c: Vector2, s: float, col: Color) -> void:
	# losango com pontas, usado nos cantos e divisores
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s * 0.6, 0), c + Vector2(0, s), c + Vector2(-s * 0.6, 0)]), col)
	ci.draw_circle(c, s * 0.22, G_INK)


static func divider(ci: CanvasItem, cx: float, y: float, half: float, col: Color = G_GOLD) -> void:
	var tex := ui_tex("res://assets/ui/frames/divider.png")
	if tex != null:
		var h := 26.0
		var w := minf(half * 2.0, h * tex.get_width() / tex.get_height())
		ci.draw_line(Vector2(cx - half, y), Vector2(cx + half, y), Color(col.r, col.g, col.b, col.a * 0.7), 1.5, true)
		ci.draw_texture_rect(tex, Rect2(cx - w * 0.5, y - h * 0.5, w, h), false, Color(1, 1, 1, col.a))
		return
	ci.draw_line(Vector2(cx - half, y), Vector2(cx - 14, y), col, 1.5, true)
	ci.draw_line(Vector2(cx + 14, y), Vector2(cx + half, y), col, 1.5, true)
	ornament(ci, Vector2(cx, y), 8.0, col)
	ci.draw_circle(Vector2(cx - half, y), 2.5, col)
	ci.draw_circle(Vector2(cx + half, y), 2.5, col)


static func gothic_panel(ci: CanvasItem, r: Rect2, dim_screen: bool = true) -> void:
	if dim_screen:
		ci.draw_rect(Rect2(-20, -20, 1320, 760), Color(0.02, 0.0, 0.01, 0.62))
	if frame(ci, "panel", r.grow(10), 54.0):
		return
	rrect(ci, Rect2(r.position + Vector2(0, 10), r.size), 10.0, Color(0, 0, 0, 0.55))
	rrect(ci, r.grow(4), 10.0, G_GOLD_DIM)
	rrect(ci, r.grow(2), 9.0, G_INK)
	rrect_grad(ci, r, 8.0, Color("24100f"), Color("0c0406"))
	# textura de pedra/couro: faixas sutis
	for i in int(r.size.y / 6.0):
		ci.draw_line(Vector2(r.position.x + 6, r.position.y + 3 + i * 6), Vector2(r.end.x - 6, r.position.y + 3 + i * 6), Color(1, 1, 1, 0.012), 1.0)
	rrect_outline(ci, r.grow(-7), 6.0, Color(G_GOLD.r, G_GOLD.g, G_GOLD.b, 0.55), 1.2)
	for corner in [r.position + Vector2(7, 7), Vector2(r.end.x - 7, r.position.y + 7), r.end - Vector2(7, 7), Vector2(r.position.x + 7, r.end.y - 7)]:
		ornament(ci, corner, 9.0, G_GOLD)


static func gothic_button(ci: CanvasItem, r: Rect2, label: String, font: Font, size: int, primary: bool, lit: bool = false) -> void:
	var tex := ui_tex("res://assets/ui/frames/button.png")
	if tex != null:
		var mod := Color(1, 1, 1) if primary else Color(0.55, 0.5, 0.5)
		if lit:
			mod = Color(1.3, 1.2, 1.1)
		frame(ci, "button", r.grow(6), 40.0, mod)
		text_c(ci, font, r.get_center().x, r.get_center().y + size * 0.36, label, size, G_TEXT if primary else Color(0.85, 0.78, 0.66), 5, G_INK)
		return
	rrect(ci, Rect2(r.position + Vector2(0, 5), r.size), 6.0, Color(0, 0, 0, 0.6))
	rrect(ci, r.grow(3), 6.0, G_GOLD if primary else G_GOLD_DIM)
	rrect(ci, r.grow(1), 5.0, G_INK)
	var top := Color("7a1020") if primary else Color("2c1a1c")
	var bot := Color("2a0408") if primary else Color("100709")
	if lit:
		top = top.lightened(0.25)
	rrect_grad(ci, r, 4.0, top, bot)
	ci.draw_line(r.position + Vector2(8, 3), Vector2(r.end.x - 8, r.position.y + 3), Color(1, 0.9, 0.7, 0.18), 1.5)
	ornament(ci, Vector2(r.position.x + 12, r.get_center().y), 5.0, G_GOLD if primary else G_GOLD_DIM)
	ornament(ci, Vector2(r.end.x - 12, r.get_center().y), 5.0, G_GOLD if primary else G_GOLD_DIM)
	text_c(ci, font, r.get_center().x, r.get_center().y + size * 0.36, label, size, G_TEXT, 5, G_INK)


## Ícones vetoriais para os botões do HUD.
static func icon(ci: CanvasItem, kind: String, c: Vector2, s: float, col: Color) -> void:
	match kind:
		"attack":
			ci.draw_line(c + Vector2(-0.55, 0.55) * s, c + Vector2(0.6, -0.6) * s, col, s * 0.16, true)
			ci.draw_line(c + Vector2(-0.6, 0.15) * s, c + Vector2(-0.15, 0.6) * s, col, s * 0.12, true)
			ci.draw_circle(c + Vector2(-0.68, 0.68) * s, s * 0.1, col)
		"dodge":
			for k in 3:
				var o := Vector2(-0.45 + k * 0.38, 0) * s
				ci.draw_polyline(PackedVector2Array([c + o + Vector2(-0.15, -0.4) * s, c + o + Vector2(0.15, 0) * s, c + o + Vector2(-0.15, 0.4) * s]), Color(col, 0.45 + k * 0.27), s * 0.13, true)
		"pistola":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.7, -0.25) * s, c + Vector2(0.65, -0.25) * s, c + Vector2(0.65, 0.0) * s,
				c + Vector2(-0.2, 0.0) * s, c + Vector2(-0.35, 0.6) * s, c + Vector2(-0.65, 0.6) * s, c + Vector2(-0.5, 0.0) * s, c + Vector2(-0.7, 0.0) * s]), col)
		"investida":
			ci.draw_line(c + Vector2(-0.7, 0.35) * s, c + Vector2(0.7, -0.35) * s, col, s * 0.09, true)
			ci.draw_line(c + Vector2(-0.45, 0.05) * s, c + Vector2(-0.3, 0.45) * s, col, s * 0.14, true)
			for k in 3:
				ci.draw_line(c + Vector2(-0.8, -0.1 + k * 0.2) * s, c + Vector2(-0.45, -0.25 + k * 0.2) * s, Color(col, 0.5), s * 0.06)
		"chama":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -0.8) * s, c + Vector2(0.45, -0.1) * s, c + Vector2(0.4, 0.4) * s,
				c + Vector2(0, 0.65) * s, c + Vector2(-0.4, 0.4) * s, c + Vector2(-0.45, -0.1) * s, c + Vector2(-0.15, -0.3) * s]), col)
			ci.draw_circle(c + Vector2(0, 0.25) * s, s * 0.2, Color(1, 1, 1, 0.6))
		"heal":
			rrect(ci, Rect2(c + Vector2(-0.38, -0.2) * s, Vector2(0.76, 0.85) * s), s * 0.2, col)
			ci.draw_rect(Rect2(c + Vector2(-0.14, -0.55) * s, Vector2(0.28, 0.38) * s), col)
			ci.draw_rect(Rect2(c + Vector2(-0.2, -0.68) * s, Vector2(0.4, 0.14) * s), Color(col.lightened(0.4)))
			rrect(ci, Rect2(c + Vector2(-0.3, 0.15) * s, Vector2(0.6, 0.42) * s), s * 0.12, Color(0.75, 0.05, 0.1))
		"interact":
			ci.draw_arc(c, s * 0.55, 0, TAU, 24, col, s * 0.1, true)
			ci.draw_circle(c, s * 0.2, col)
		"echo":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -0.8) * s, c + Vector2(0.45, 0.1) * s, c + Vector2(0.3, 0.5) * s,
				c + Vector2(0, 0.62) * s, c + Vector2(-0.3, 0.5) * s, c + Vector2(-0.45, 0.1) * s]), col)


# ------------------------------------------------------------------ arte de interface (ícones e molduras pintadas)

static var _tex_cache := {}

const ICON_FILES := {"attack": "attack", "dodge": "dodge", "pistola": "pistol", "investida": "lunge", "chama": "flame",
	"heal": "vial", "echo": "echo", "interact": "lamp", "pause": "pause", "quest": "quest", "skull": "skull", "arrow": "arrow"}


static func ui_tex(path: String) -> Texture2D:
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[path]


## Desenha o ícone pintado (se existir); senão, o ícone vetorial.
static func icon_art(ci: CanvasItem, kind: String, c: Vector2, s: float, col: Color) -> void:
	var tex := ui_tex("res://assets/ui/icons/%s.png" % ICON_FILES.get(kind, kind))
	if tex == null:
		icon(ci, kind, c, s, col)
		return
	var k := (s * 2.0) / maxf(tex.get_width(), tex.get_height())
	var sz := tex.get_size() * k
	ci.draw_texture_rect(tex, Rect2(c - sz * 0.5, sz), false, Color(1, 1, 1, col.a) if col.v > 0.6 else Color(0.55, 0.5, 0.5, col.a))


## Moldura em 9 fatias: cantos fixos (margem m da textura, desenhados com tamanho d), centro esticado.
static func nine(ci: CanvasItem, tex: Texture2D, r: Rect2, m: Vector2, d: Vector2, mod: Color = Color.WHITE) -> void:
	var ts := tex.get_size()
	d = Vector2(minf(d.x, r.size.x * 0.5), minf(d.y, r.size.y * 0.5))
	var sx := [0.0, m.x, ts.x - m.x, ts.x]
	var sy := [0.0, m.y, ts.y - m.y, ts.y]
	var dx := [r.position.x, r.position.x + d.x, r.end.x - d.x, r.end.x]
	var dy := [r.position.y, r.position.y + d.y, r.end.y - d.y, r.end.y]
	for j in 3:
		for i in 3:
			var src := Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j])
			var dst := Rect2(dx[i], dy[j], dx[i + 1] - dx[i], dy[j + 1] - dy[j])
			if dst.size.x > 0.5 and dst.size.y > 0.5:
				ci.draw_texture_rect_region(tex, dst, src, mod)


static func frame(ci: CanvasItem, kind: String, r: Rect2, corner: float, mod: Color = Color.WHITE) -> bool:
	var tex := ui_tex("res://assets/ui/frames/%s.png" % kind)
	if tex == null:
		return false
	var ts := tex.get_size()
	var m := Vector2(ts.x * 0.22, ts.y * 0.3)
	if kind == "panel" or kind == "minimap":
		m = Vector2(minf(ts.x, ts.y) * 0.2, minf(ts.x, ts.y) * 0.2)
	elif kind == "bar":
		m = Vector2(ts.x * 0.1, ts.y * 0.49)
	var d := Vector2(corner, corner * m.y / m.x)
	if kind == "bar" or kind == "button":
		d = Vector2(r.size.y * m.x / m.y * 0.5 if kind == "bar" else corner, r.size.y * 0.5)
	nine(ci, tex, r, m, d, mod)
	return true
