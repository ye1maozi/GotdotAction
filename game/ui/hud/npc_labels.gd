class_name NpcLabels
extends Control


const NAME_SIZE := 11
const ROLE_SIZE := 9
const NAME_COLOR := Color(1.0, 0.86, 0.55)
const ROLE_COLOR := Color(0.78, 0.76, 0.7)
const MARK_SIZE := 18
const MARK_COLOR := Color(1.0, 0.82, 0.2)
const NEWS_COLOR := Color(0.86, 0.86, 0.92)
const BUBBLE_SIZE := 10
const GAP := 28.0

var world_viewport: SubViewport


var places: Array = []
var _marks: Dictionary[StringName, String] = {}
var _mark_age := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func invalidate_marks() -> void:
	_marks.clear()
	_mark_age = 0.0


func _process(delta: float) -> void:
	_mark_age += delta
	if _mark_age >= 0.25:
		invalidate_marks()
	queue_redraw()


func _draw() -> void:
	if world_viewport == null:
		return
	var xf := world_viewport.get_canvas_transform()
	var font := ThemeDB.fallback_font
	_bubbles.clear()
	for n in Combat.scoped_nodes(self, &"npcs"):
		var npc := n as TownNpc
		if npc == null or npc.title == "" or not npc.visible:
			continue
		var p := xf * (npc.global_position - Vector2(0, GAP))
		var nw := font.get_string_size(npc.title, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x
		var rw := font.get_string_size(npc.role, HORIZONTAL_ALIGNMENT_LEFT, -1, ROLE_SIZE).x
		var w := maxf(nw, rw) + 8.0
		var nh := 25.0 if npc.role != "" else 14.0
		var r := Rect2(Vector2(p.x - w * 0.5, p.y - nh).round(), Vector2(roundf(w), nh))
		if not r.intersects(Rect2(Vector2.ZERO, size)):
			continue
		draw_rect(r, Color(0, 0, 0, 0.6))

		if not _marks.has(npc.id):
			_marks[npc.id] = Combat.session_of(self).quests.npc_mark(npc.id)
		var mark := _marks[npc.id]
		if mark != "":
			var bob := roundf(sin(Time.get_ticks_msec() / 180.0) * 2.0)
			var mw := font.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, MARK_SIZE).x
			var mp := Vector2(p.x - mw * 0.5, r.position.y - 4.0 + bob).round()
			draw_string_outline(font, mp, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, MARK_SIZE, 4, Color(0, 0, 0, 0.85))
			draw_string(font, mp, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, MARK_SIZE, NEWS_COLOR if mark == Quests.NEWS_MARK else MARK_COLOR)
		draw_string(font, Vector2(p.x - nw * 0.5, r.position.y + 11.0).round(), npc.title, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, NAME_COLOR)
		if npc.role != "":
			draw_string(font, Vector2(p.x - rw * 0.5, r.position.y + 22.0).round(), npc.role, HORIZONTAL_ALIGNMENT_LEFT, -1, ROLE_SIZE, ROLE_COLOR)
		if npc.bubble_left > 0.0:
			_bubble(font, npc, Vector2(p.x, r.position.y - (20.0 if mark != "" else 6.0)))
	for pl: Dictionary in places:
		var p := xf * (Vector2(pl.pos) - Vector2(0, float(pl.get("gap", GAP))))
		var role := String(pl.get("role", ""))
		var nw := font.get_string_size(String(pl.title), HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x
		var rw := font.get_string_size(role, HORIZONTAL_ALIGNMENT_LEFT, -1, ROLE_SIZE).x
		var w := maxf(nw, rw) + 8.0
		var hgt := 25.0 if role != "" else 14.0
		var r := Rect2(Vector2(p.x - w * 0.5, p.y - hgt).round(), Vector2(roundf(w), hgt))
		if not r.intersects(Rect2(Vector2.ZERO, size)):
			continue
		draw_rect(r, Color(0, 0, 0, 0.6))
		draw_string(font, Vector2(p.x - nw * 0.5, r.position.y + 11.0).round(), String(pl.title), HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, NAME_COLOR)
		if role != "":
			draw_string(font, Vector2(p.x - rw * 0.5, r.position.y + 22.0).round(), role, HORIZONTAL_ALIGNMENT_LEFT, -1, ROLE_SIZE, ROLE_COLOR)


func _bubble(font: Font, npc: TownNpc, bottom: Vector2) -> void:
	var a := clampf(npc.bubble_left / 0.25, 0.0, 1.0)
	var tw := font.get_string_size(npc.bubble, HORIZONTAL_ALIGNMENT_LEFT, -1, BUBBLE_SIZE).x
	var box := Rect2(Vector2(bottom.x - tw * 0.5 - 6.0, bottom.y - 22.0).round(), Vector2(roundf(tw + 12.0), 17.0))
	box.position.x = clampf(box.position.x, 2.0, maxf(size.x - box.size.x - 2.0, 2.0))
	for i in 4:
		if not _bubbles.any( func(b: Rect2): return b.grow(2.0).intersects(box)):
			break
		box.position.y -= box.size.y + 4.0
	_bubbles.append(box)
	var lift := bottom.y - 22.0 - box.position.y
	var bg := Color(0.05, 0.035, 0.035, 0.92 * a)
	draw_style_box(_box_style(bg, Color(0.69, 0.54, 0.25, a)), box)
	if lift < 1.0:
		var tx := roundf(bottom.x)
		var ty := box.end.y
		var tip := PackedVector2Array([Vector2(tx - 4.0, ty - 1.0), Vector2(tx + 4.0, ty - 1.0), Vector2(tx, ty + 4.0)])
		draw_colored_polygon(tip, bg)
		var edge := Color(0.69, 0.54, 0.25, a)
		draw_line(Vector2(tx - 4.5, ty - 0.5), Vector2(tx + 0.5, ty + 4.5), edge, 1.0)
		draw_line(Vector2(tx + 4.5, ty - 0.5), Vector2(tx + 0.5, ty + 4.5), edge, 1.0)
	draw_string(font, Vector2(box.position.x + 6.0, box.position.y + 13.0).round(), npc.bubble, HORIZONTAL_ALIGNMENT_LEFT, -1, BUBBLE_SIZE, Color(UiKit.TEXT, a))


var _style: StyleBoxFlat
var _bubbles: Array[Rect2] = []


func _box_style(bg: Color, border: Color) -> StyleBoxFlat:
	if _style == null:
		_style = StyleBoxFlat.new()
		_style.set_corner_radius_all(2)
		_style.set_border_width_all(1)
	_style.bg_color = bg
	_style.border_color = border
	return _style
