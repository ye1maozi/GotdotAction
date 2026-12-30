class_name PrimDraw
extends RefCounted


static func fill(ci: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	var n := pts.size()
	if n < 3:
		return
	var c := PackedColorArray([col])
	if n <= 4:
		ci.draw_primitive(pts, c, PackedVector2Array())
		return
	for i in range(1, n - 1):
		ci.draw_primitive(PackedVector2Array([pts[0], pts[i], pts[i + 1]]), c, PackedVector2Array())


static func seg(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, width: float, scale := Vector2.ONE, at := Vector2.ZERO) -> void:
	var d := b - a
	if d.length_squared() < 0.0001:
		return
	var n := d.normalized().orthogonal() * (width * 0.5)
	ci.draw_primitive(PackedVector2Array([at + (a + n) * scale, at + (b + n) * scale, at + (b - n) * scale, at + (a - n) * scale]),
		PackedColorArray([col]), PackedVector2Array())


static func line(ci: CanvasItem, pts: PackedVector2Array, col: Color, width := 1.0, closed := false) -> void:
	var n := pts.size()
	if n < 2:
		return
	for i in n - 1:
		seg(ci, pts[i], pts[i + 1], col, width)
	if closed and pts[n - 1] != pts[0]:
		seg(ci, pts[n - 1], pts[0], col, width)
	if width >= 2.0:
		var h := Vector2.ONE * (width * 0.5)
		for i in range(0 if closed else 1, n if closed else n - 1):
			ci.draw_rect(Rect2(pts[i] - h, h * 2.0), col)


static func arc(ci: CanvasItem, center: Vector2, r: float, a0: float, a1: float, points: int, col: Color, width := 1.0, scale := Vector2.ONE) -> void:
	if points < 2:
		return
	var prev := Vector2.from_angle(a0) * r
	for i in range(1, points):
		var p := Vector2.from_angle(lerpf(a0, a1, float(i) / (points - 1))) * r
		seg(ci, prev, p, col, width, scale, center)
		prev = p


static func disc(ci: CanvasItem, center: Vector2, r: float, col: Color, scale := Vector2.ONE, points := 32) -> void:
	var c := PackedColorArray([col])
	var prev := center + Vector2(r, 0) * scale
	for i in range(1, points + 1):
		var p := center + Vector2.from_angle(TAU * i / points) * r * scale
		ci.draw_primitive(PackedVector2Array([center, prev, p]), c, PackedVector2Array())
		prev = p
