class_name ItemSlot
extends Control


signal pressed
signal long_pressed

const HOLD := 0.5
const DRAG_CANCEL := 6.0
const FIT := Color("60c060")
const REMOVE := Color("e0904a")
const STRIPE := Color(0.75, 0.28, 0.23, 0.22)

var item: Dictionary = {}:
	set(v):
		item = v
		queue_redraw()
var selected := false:
	set(v):
		selected = v
		queue_redraw()
var unusable := false:
	set(v):
		unusable = v
		queue_redraw()
var silhouette := false:
	set(v):
		silhouette = v
		queue_redraw()
var fit := false:
	set(v):
		fit = v
		queue_redraw()
var will_remove := false:
	set(v):
		will_remove = v
		queue_redraw()
var checked := false:
	set(v):
		checked = v
		queue_redraw()
var faded := false:
	set(v):
		faded = v
		queue_redraw()
var badge := "":
	set(v):
		badge = v
		queue_redraw()
var empty_icon: Texture2D
var empty_text := ""
var count := -1
var icon_scale := 1.0

var _down := false
var _held := 0.0
var _long_sent := false
var _press_pos := Vector2.ZERO


func _init(px := 24.0) -> void:
	custom_minimum_size = Vector2(px, px)
	mouse_filter = Control.MOUSE_FILTER_PASS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _gui_input(event: InputEvent) -> void:
	var b := event as InputEventMouseButton
	if b != null and b.button_index == MOUSE_BUTTON_LEFT:
		if b.pressed:
			_down = true
			_held = 0.0
			_long_sent = false
			_press_pos = b.global_position
		elif _down:
			_down = false
			if not _long_sent:
				CrashTrail.note("点格子 %s" % (String(item.get("name", "")) if not item.is_empty() else "（空）"))
				pressed.emit()
		return
	var m := event as InputEventMouseMotion
	if m != null and _down and m.global_position.distance_to(_press_pos) > DRAG_CANCEL:
		_down = false


func _process(delta: float) -> void:
	if fit:
		queue_redraw()
	if not _down:
		return
	_held += delta
	if _held >= HOLD and not _long_sent:
		_long_sent = true
		CrashTrail.note("长按格子 %s" % (String(item.get("name", "")) if not item.is_empty() else "（空）"))
		long_pressed.emit()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)

	draw_rect(r.grow(-2.0), Color(0.06, 0.04, 0.03, 0.95))
	draw_style_box(UiKit.frame_box(), r)
	if item.is_empty():
		if empty_icon != null:
			_icon(empty_icon, Color(1, 1, 1, 0.18))
		if empty_text != "":
			var font := ThemeDB.fallback_font
			draw_string(font, Vector2(0, size.y - 3), empty_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, Color(UiKit.DIM, 0.75))
		_draw_marks(r)
		return
	var q := int(item.get("quality", 0))
	var col: Color = UiKit.QUALITY[clampi(q, 0, UiKit.QUALITY.size() - 1)]
	if silhouette:
		col = UiKit.DIM
	draw_rect(r.grow(-3.0), Color(col, 0.1))
	var tex := Items.icon(item)
	var tint := Color(0, 0, 0, 0.85) if silhouette else (Color(0.3, 0.3, 0.3) if faded else (Color(0.45, 0.45, 0.45) if unusable else Color.WHITE))
	_icon(tex, tint)
	if unusable and not silhouette and not faded:
		_stripes()
	var w := 1.0 if q == 0 or silhouette else 2.0
	if q > 0 or silhouette:
		draw_rect(r.grow(-2.0 - w * 0.5), col, false, w)
	if item.get("locked", false):
		_lock(Vector2(size.x - 7, 2))
	if item.get("new", false):
		draw_circle(Vector2(4.5, 4.5), 2.0, UiKit.GOLD)
	if int(item.get("sockets", 0)) > 0 and not silhouette:
		for i in int(item.sockets):
			var filled: bool = i < item.get("socketed", []).size()
			var p := Vector2(3 + i * 4, size.y - 4)
			draw_rect(Rect2(p, Vector2(3, 3)), Color(0.75, 0.7, 0.6) if filled else Color(0, 0, 0, 0.8))
			draw_rect(Rect2(p, Vector2(3, 3)), Color(0.6, 0.55, 0.45), false, 1.0)
	if count >= 0:
		_corner_number(str(count), UiKit.TEXT)
	elif item.has("base_id") and item.has("ilvl") and not silhouette:
		_corner_number(str(int(item.ilvl)), UiKit.DIM if unusable else UiKit.TEXT)
	if checked:
		_check(r)
	_draw_marks(r)


func _check(r: Rect2) -> void:
	draw_rect(r.grow(-2.0), Color(0, 0, 0, 0.35))
	var pts := PackedVector2Array([Vector2(0.26, 0.52), Vector2(0.43, 0.7), Vector2(0.76, 0.32)])
	for i in pts.size():
		pts[i] = (pts[i] * size).floor() + Vector2(0.5, 0.5)
	draw_polyline(pts, Color.BLACK, 6.0)
	draw_polyline(pts, FIT, 3.0)


func _corner_number(t: String, col: Color) -> void:
	var font := ThemeDB.fallback_font
	var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	draw_string_outline(font, Vector2(size.x - tw - 2, size.y - 2), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color.BLACK)
	draw_string(font, Vector2(size.x - tw - 2, size.y - 2), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)


func _draw_marks(r: Rect2) -> void:
	if selected:
		draw_rect(r.grow(-1.0), Color.WHITE, false, 2.0)
		draw_rect(r.grow(1.5), UiKit.GOLD, false, 2.0)
	elif fit:
		var a := 0.55 + 0.45 * sin(Time.get_ticks_msec() / 1000.0 * TAU)
		draw_rect(r.grow(-1.0), FIT, false, 2.0)
		draw_rect(r.grow(-3.0), Color(FIT, 0.35 * a), false, 2.0)
	elif will_remove:
		var c := [r.position + Vector2(1, 1), Vector2(r.end.x - 1, r.position.y + 1), r.end - Vector2(1, 1), Vector2(r.position.x + 1, r.end.y - 1)]
		for i in 4:
			draw_dashed_line(c[i], c[(i + 1) % 4], REMOVE, 2.0, 4.0)
	if badge != "":
		var br := Rect2(Vector2(size.x - 14, 1), Vector2(13, 13))
		draw_rect(br, Color("1e4a1e"))
		draw_rect(br, FIT, false, 1.0)
		draw_string(ThemeDB.fallback_font, br.position + Vector2(0, 11), badge, HORIZONTAL_ALIGNMENT_CENTER, 13, 11, UiKit.UP)


func _stripes() -> void:
	var k := - size.y
	while k < size.x:
		var t0 := maxf(0.0, - k)
		var t1 := minf(size.y, size.x - k)
		if t0 < t1:
			draw_line(Vector2(k + t0, size.y - t0), Vector2(k + t1, size.y - t1), STRIPE, 1.0)
		k += 5.0


func _icon(tex: Texture2D, tint: Color) -> void:
	if tex == null:
		return
	var k := maxf(1.0, floorf((minf(size.x, size.y) - 6.0) / tex.get_width())) * icon_scale
	var s := tex.get_size() * k
	draw_texture_rect(tex, Rect2(((size - s) * 0.5).floor(), s), false, tint)


func _lock(p: Vector2) -> void:
	draw_rect(Rect2(p + Vector2(0, 2), Vector2(5, 4)), UiKit.GOLD)
	draw_rect(Rect2(p + Vector2(1, 0), Vector2(3, 3)), UiKit.GOLD, false, 1.0)
