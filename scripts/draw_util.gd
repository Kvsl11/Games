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
