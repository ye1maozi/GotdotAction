class_name LootLabels
extends Control


var world_viewport: SubViewport
var _rects: Array = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


static func shown(g: GroundLoot) -> bool:
	var it := g.item()
	match int(it.get("quality", 0)):
		0:
			if int(it.get("sockets", 0)) > 0 and Combat.session_of(g).options.value("show_socketed") == 0:
				return true
			return Combat.session_of(g).options.value("show_white") == 0
		1:
			return Combat.session_of(g).options.value("show_blue") == 0
	return true


func pick(screen_pos: Vector2) -> Node2D:
	for r in _rects:
		if (r[0] as Rect2).grow(3.0).has_point(screen_pos) and is_instance_valid(r[1]):
			return r[1]
	return null


func _draw() -> void:
	_rects.clear()
	if world_viewport == null:
		return
	var xf := world_viewport.get_canvas_transform()
	var font := ThemeDB.fallback_font
	var vs := size
	var taken: Array = []

	var pulse := 0.65 + 0.35 * sin(Time.get_ticks_msec() / 220.0)
	for n in Combat.scoped_nodes(self, &"quest_loot"):
		var q := n as QuestItem
		if q == null or q.is_queued_for_deletion() or q.flying():
			continue
		var qp := xf * q.global_position
		if not Rect2(Vector2.ZERO, vs).has_point(qp):
			_edge_arrow(qp, vs, Color(QuestItem.COLOR, pulse), 1.5)
			continue
		var qt := q.title()
		var qw := font.get_string_size(qt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var top := xf * (q.global_position + Vector2(0, -26))
		var qr := Rect2(Vector2(qp.x - qw * 0.5 - 3, top.y - 15).round(), Vector2(roundf(qw + 6), 15))
		taken.append(qr)
		_rects.append([qr, q])
		draw_rect(qr, Color(0, 0, 0, 0.75))
		draw_rect(qr, Color(QuestItem.COLOR, pulse), false, 1.0)
		draw_string(font, qr.position + Vector2(3, 11.5), qt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, QuestItem.COLOR)
	for n in Combat.scoped_nodes(self, &"loot"):
		var g := n as GroundLoot
		if g == null or g.auto_pickup() or not g.landed() or not shown(g):
			continue
		var it := g.item()
		var q := int(it.get("quality", 0))
		var col: Color = UiKit.QUALITY[q]
		var p := xf * g.global_position
		if not Rect2(Vector2.ZERO, vs).has_point(p):
			if q >= 3:
				_edge_arrow(p, vs, col)
			continue
		var text := String(it.get("name", ""))
		var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var r := Rect2(p + Vector2( - tw * 0.5 - 3, -34), Vector2(tw + 6, 15))

		for i in 6:
			var hit := false
			for o in taken:
				if (o as Rect2).intersects(r):
					hit = true
					break
			if not hit:
				break
			r.position.y -= 16
		taken.append(r)
		_rects.append([r, g])
		draw_rect(r, Color(0, 0, 0, 0.7))
		if q >= 3:
			draw_rect(r, Color(col, 0.8), false, 1.0)
		draw_string(font, r.position + Vector2(3, 11.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)


func _edge_arrow(p: Vector2, vs: Vector2, col: Color, k := 1.0) -> void:
	var c := vs * 0.5
	var dir := (p - c).normalized()
	var m := 18.0 * k
	var t := minf((c.x - m) / maxf(absf(dir.x), 0.001), (c.y - m) / maxf(absf(dir.y), 0.001))
	var at := c + dir * t
	var side := dir.orthogonal() * 5.0 * k
	draw_colored_polygon(PackedVector2Array([at + dir * 8.0 * k, at + side, at - side]), col)
