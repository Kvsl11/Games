extends RefCounted
## Funções de desenho: toda a arte do jogo é feita em código.

const BRAIN := Color("ff8fb1")
const BRAIN_LIGHT := Color("ffa9c6")
const BRAIN_LINE := Color("c2557a")
const DRINK := Color("62d84e")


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


static func brain(ci: CanvasItem, c: Vector2, s: float) -> void:
	ellipse(ci, c, 14.0 * s, 11.0 * s, BRAIN)
	ellipse(ci, c + Vector2(-6, -3) * s, 8.0 * s, 7.0 * s, BRAIN_LIGHT)
	ellipse(ci, c + Vector2(6, -3) * s, 8.0 * s, 7.0 * s, BRAIN_LIGHT)
	ci.draw_line(c + Vector2(0, -10) * s, c + Vector2(0, 9) * s, BRAIN_LINE, 2.0 * s)
	ci.draw_arc(c + Vector2(-7, 1) * s, 5.0 * s, 0.3, 2.6, 8, BRAIN_LINE, 1.6 * s)
	ci.draw_arc(c + Vector2(7, 1) * s, 5.0 * s, 0.5, 2.8, 8, BRAIN_LINE, 1.6 * s)


static func drink(ci: CanvasItem, c: Vector2, s: float) -> void:
	var cup := PackedVector2Array([c + Vector2(-9, -7) * s, c + Vector2(9, -7) * s, c + Vector2(6, 13) * s, c + Vector2(-6, 13) * s])
	ci.draw_colored_polygon(cup, DRINK)
	ci.draw_rect(Rect2(c + Vector2(-7, 0) * s, Vector2(14, 3) * s), Color("3fae36"))
	ci.draw_rect(Rect2(c + Vector2(-11, -11) * s, Vector2(22, 5) * s), Color("e8e8f0"))
	ci.draw_line(c + Vector2(3, -11) * s, c + Vector2(8, -21) * s, Color("ff4d6d"), 3.0 * s)
	ci.draw_circle(c + Vector2(-3, 6) * s, 1.6 * s, Color("c8ffb8"))
	ci.draw_circle(c + Vector2(2, 3) * s, 1.2 * s, Color("c8ffb8"))


static func item(ci: CanvasItem, kind: int, c: Vector2, s: float) -> void:
	if kind == 0:
		brain(ci, c, s)
	else:
		drink(ci, c, s)


static func tombstone(ci: CanvasItem, base: Vector2, style: int) -> void:
	var col := Color("564a78") if style != 1 else Color("4a4068")
	var w := 22.0 if style != 2 else 16.0
	var h := 28.0 if style != 2 else 34.0
	rrect(ci, Rect2(base.x - w * 0.5, base.y - h, w, h + 4.0), 8.0, col)
	ci.draw_rect(Rect2(base.x - w * 0.5 + 3.0, base.y - h + 6.0, 3.0, h - 6.0), Color(1, 1, 1, 0.08))
	if style == 2:
		ci.draw_line(base + Vector2(0, -h - 10), base + Vector2(0, -h + 4), Color("6a5e90"), 4.0)
		ci.draw_line(base + Vector2(-6, -h - 4), base + Vector2(6, -h - 4), Color("6a5e90"), 4.0)
	else:
		ci.draw_line(base + Vector2(-5, -h + 12), base + Vector2(5, -h + 12), Color(0, 0, 0, 0.3), 2.0)
		ci.draw_line(base + Vector2(-5, -h + 17), base + Vector2(3, -h + 17), Color(0, 0, 0, 0.3), 2.0)
	ci.draw_line(base + Vector2(-14, 3), base + Vector2(-10, -6), Color("3f8f4a"), 2.0)
	ci.draw_line(base + Vector2(12, 3), base + Vector2(15, -5), Color("3f8f4a"), 2.0)


## Zumbi desenhado com os pés na origem, olhando para +x.
## kind: 0 comum, 1 corredor, 2 grandão.
static func zombie(ci: CanvasItem, kind: int, anim: float, angry: bool, carrying: bool, flash: bool) -> void:
	var skins := [Color("8fc46a"), Color("b3dd6e"), Color("78a85a")]
	var shirts := [Color("7a5236"), Color("c23b4e"), Color("6b3fa0")]
	var skin: Color = skins[kind]
	var shirt: Color = shirts[kind]
	if flash:
		skin = skin.lightened(0.6)
		shirt = shirt.lightened(0.5)
	var pants := Color("3b3355")
	var w: float = [1.0, 0.85, 1.5][kind]
	var cycle := anim * (3.2 if kind == 1 else 2.0)
	var bob := absf(sin(cycle)) * 4.0
	var sw := sin(cycle) * 10.0

	# pernas
	ci.draw_line(Vector2(-6 * w, -30), Vector2(-6 * w + sw * 0.6, 0), pants, 9.0)
	ci.draw_line(Vector2(6 * w, -30), Vector2(6 * w - sw * 0.6, 0), pants, 9.0)
	ci.draw_line(Vector2(-6 * w + sw * 0.6 - 2, 0), Vector2(-6 * w + sw * 0.6 + 7, 0), Color("2a2238"), 6.0)
	ci.draw_line(Vector2(6 * w - sw * 0.6 - 2, 0), Vector2(6 * w - sw * 0.6 + 7, 0), Color("2a2238"), 6.0)

	# braço de trás
	var arm_y := -56.0 - bob
	if carrying:
		ci.draw_line(Vector2(-2 * w, arm_y + 8), Vector2(22 * w, arm_y + 16), skin.darkened(0.2), 7.0)
	else:
		ci.draw_line(Vector2(-2 * w, arm_y + 8), Vector2(30 * w + 4, arm_y + 10 + sin(cycle) * 3.0), skin.darkened(0.2), 7.0)

	# corpo
	rrect(ci, Rect2(-16 * w, -66 - bob, 32 * w, 40), 9.0, shirt)
	var torn := PackedVector2Array([
		Vector2(-16 * w, -30 - bob), Vector2(-8 * w, -24 - bob), Vector2(0, -30 - bob),
		Vector2(8 * w, -23 - bob), Vector2(16 * w, -30 - bob),
	])
	ci.draw_polyline(torn, shirt.darkened(0.3), 4.0)
	ci.draw_line(Vector2(-6 * w, -56 - bob), Vector2(2 * w, -46 - bob), shirt.darkened(0.35), 2.0)
	if kind == 1:
		ci.draw_line(Vector2(-12 * w, -64 - bob), Vector2(-12 * w, -30 - bob), Color.WHITE, 2.0)
		ci.draw_line(Vector2(12 * w, -64 - bob), Vector2(12 * w, -30 - bob), Color.WHITE, 2.0)

	# cabeça
	var hc := Vector2(4, -82 - bob)
	var hr := 16.0 if kind != 2 else 18.0
	ci.draw_circle(hc, hr, skin)
	ellipse(ci, hc + Vector2(-4, -hr + 5), 10.0, 6.0, BRAIN)
	ci.draw_arc(hc + Vector2(-6, -hr + 5), 3.5, 0.3, 2.8, 6, BRAIN_LINE, 1.5)
	ci.draw_arc(hc + Vector2(-1, -hr + 5), 3.5, 0.3, 2.8, 6, BRAIN_LINE, 1.5)
	ci.draw_circle(hc + Vector2(6, -3), 5.5, Color.WHITE)
	ci.draw_circle(hc + Vector2(-4, -2), 4.0, Color("f0f0d0"))
	var pupil := Color("e0233c") if angry else Color("2a1a2a")
	ci.draw_circle(hc + Vector2(7.5, -3), 2.4, pupil)
	ci.draw_circle(hc + Vector2(-3, -2), 1.8, pupil)
	if angry:
		ci.draw_line(hc + Vector2(0, -11), hc + Vector2(11, -8), Color("2a1a2a"), 2.5)
	ci.draw_line(hc + Vector2(1, 8), hc + Vector2(13, 6), Color("3a1a1a"), 3.0)
	ci.draw_line(hc + Vector2(5, 8), hc + Vector2(5, 11), Color.WHITE, 2.0)
	ci.draw_line(hc + Vector2(-hr + 3, 4), hc + Vector2(-hr + 8, 7), skin.darkened(0.3), 2.0)

	# braço da frente (+ prato quando estiver indo embora)
	if carrying:
		ci.draw_line(Vector2(4 * w, arm_y), Vector2(24 * w, arm_y + 6), skin, 7.0)
		ellipse(ci, Vector2(26 * w, arm_y + 4), 14.0, 4.5, Color("f4f4fa"))
		ellipse(ci, Vector2(26 * w, arm_y + 4), 9.0, 2.5, Color("d8d8e6"))
	else:
		ci.draw_line(Vector2(4 * w, arm_y), Vector2(34 * w + 4, arm_y + 4 + sin(cycle + 1.0) * 3.0), skin, 7.0)
		ci.draw_circle(Vector2(34 * w + 6, arm_y + 4 + sin(cycle + 1.0) * 3.0), 4.5, skin)


## Cozinheira com os pés na origem, olhando para a esquerda (para as filas).
static func cook(ci: CanvasItem, anim: float, throwing: float) -> void:
	var bob := sin(anim * 3.0) * 1.5
	var skin := Color("f2c29b")
	ci.draw_line(Vector2(-6, -24), Vector2(-6, 0), Color("2b2b44"), 8.0)
	ci.draw_line(Vector2(6, -24), Vector2(6, 0), Color("2b2b44"), 8.0)
	rrect(ci, Rect2(-19, -70 + bob, 38, 50), 10.0, Color("7b4dd6"))
	rrect(ci, Rect2(-14, -62 + bob, 28, 40), 6.0, Color("f4f1ea"))
	ci.draw_rect(Rect2(-14, -42 + bob, 28, 5), Color("ff4d6d"))
	# cabelo
	ellipse(ci, Vector2(6, -84 + bob), 16.0, 17.0, Color("2ec4b6"))
	ci.draw_circle(Vector2(-1, -84 + bob), 14.0, skin)
	ci.draw_circle(Vector2(-7, -86 + bob), 2.6, Color("221a2e"))
	ci.draw_line(Vector2(-11, -77 + bob), Vector2(-4, -76 + bob), Color("b0475e"), 2.0)
	ellipse(ci, Vector2(-9, -80 + bob), 3.0, 2.0, Color(1.0, 0.5, 0.55, 0.5))
	# chapéu de cozinheira
	ci.draw_rect(Rect2(-12, -104 + bob, 24, 9), Color.WHITE)
	ci.draw_circle(Vector2(-7, -107 + bob), 8.0, Color.WHITE)
	ci.draw_circle(Vector2(7, -107 + bob), 8.0, Color.WHITE)
	ci.draw_circle(Vector2(0, -113 + bob), 9.0, Color.WHITE)
	ci.draw_line(Vector2(-12, -96 + bob), Vector2(12, -96 + bob), Color("dcdce8"), 2.0)
	# braço
	var ext := 30.0 if throwing > 0.0 else 8.0
	ci.draw_line(Vector2(-10, -58 + bob), Vector2(-12 - ext, -60 + bob), skin, 7.0)
	ci.draw_circle(Vector2(-13 - ext, -60 + bob), 4.5, skin)
