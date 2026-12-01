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
