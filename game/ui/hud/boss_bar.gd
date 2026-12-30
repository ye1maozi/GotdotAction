class_name BossBar
extends Control

const StatusView = preload("res://game/ui/hud/status_view.gd")


const W := 240.0
const H := 8.0
const ICON := 16.0
const ICON_GAP := 3.0
const ICON_Y := 28.0
const SWEEP := Color(0.02, 0.01, 0.01, 0.66)
const EDGE := Color(1.0, 0.55, 0.25)

var _total := {}
var _prev := {}

var boss_name := ""
var boss: Actor = null
var width := W:
	set(v):
		width = v
		size = Vector2(width, 46)
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(W, 46)


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var ratio := 1.0
	if boss != null and is_instance_valid(boss):
		ratio = boss.life / boss.max_life
	var font := ThemeDB.fallback_font
	var hi := MonsterLabels.high_text(boss) if boss != null and is_instance_valid(boss) else ""
	var shown := boss_name + hi

	var tw := font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 28.0
	draw_style_box(UiKit.nine_cached("plate", 6), Rect2(roundf((width - tw) * 0.5), -3, roundf(tw), 16))
	draw_string_outline(font, Vector2(0, 11), shown, HORIZONTAL_ALIGNMENT_CENTER, width, 12, 3, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2(0, 11), shown, HORIZONTAL_ALIGNMENT_CENTER, width, 12, MonsterLabels.COL_HIGH if hi != "" else Color(0.95, 0.8, 0.55))
	var r := Rect2(0, 15, width, H)
	draw_rect(r.grow(1.0), Color(0, 0, 0, 0.75))
	draw_rect(r, Color(0.16, 0.08, 0.07, 0.9))
	draw_rect(Rect2(r.position, Vector2(width * clampf(ratio, 0.0, 1.0), H)), Color(0.72, 0.1, 0.08))
	draw_rect(Rect2(r.position, Vector2(width * clampf(ratio, 0.0, 1.0), 2)), Color(1, 0.4, 0.3, 0.6))
	draw_style_box(UiKit.frame_box(), r.grow(2.0))
	_draw_status()


func _draw_status() -> void:
	var list: Array = []
	if boss != null and is_instance_valid(boss) and not boss.dead and boss.has_method("status_list"):
		list = StatusView.format_list(boss.status_list())
	var seen := {}
	for s: Dictionary in list:
		var key: String = s.key
		var left := float(s.left)
		seen[key] = true
		if not _total.has(key) or left > float(_prev.get(key, 0.0)) + 0.05:
			_total[key] = maxf(left, 0.01)
		_prev[key] = left
	for key in _total.keys():
		if not seen.has(key):
			_total.erase(key)
			_prev.erase(key)
	var n := list.size()
	if n == 0:
		return
	var font := ThemeDB.fallback_font
	var x0 := roundf((width - (n * ICON + (n - 1) * ICON_GAP)) * 0.5)
	for i in n:
		var s: Dictionary = list[i]
		var r := Rect2(x0 + i * (ICON + ICON_GAP), ICON_Y, ICON, ICON)
		draw_rect(r.grow(1.0), Color(0, 0, 0, 0.8))
		var tex: Texture2D = s.get("icon")
		if tex != null:
			draw_texture_rect(tex, r, false)
		else:
			draw_rect(r, Color(s.color, 0.95))
			draw_string_outline(font, Vector2(r.position.x, r.position.y + 12.5), String(s.short), HORIZONTAL_ALIGNMENT_CENTER, ICON, 11, 3, Color(0, 0, 0, 0.75))
			draw_string(font, Vector2(r.position.x, r.position.y + 12.5), String(s.short), HORIZONTAL_ALIGNMENT_CENTER, ICON, 11, Color(0.96, 0.9, 0.8))
		var gone := 1.0 - clampf(float(s.left) / float(_total.get(s.key, 1.0)), 0.0, 1.0)
		if gone > 0.001:
			PrimDraw.fill(self, sweep(r, gone), SWEEP)
		draw_rect(Rect2(r.position, Vector2(ICON, 1)), EDGE)
		draw_rect(Rect2(r.position + Vector2(0, ICON - 1), Vector2(ICON, 1)), EDGE)
		draw_rect(Rect2(r.position, Vector2(1, ICON)), EDGE)
		draw_rect(Rect2(r.position + Vector2(ICON - 1, 0), Vector2(1, ICON)), EDGE)
		if int(s.get("count", 0)) > 1:
			var t := str(s.count)
			var at := Vector2(r.position.x, r.end.y + 3.0)
			draw_string_outline(font, at, t, HORIZONTAL_ALIGNMENT_RIGHT, ICON + 2.0, 9, 3, Color(0, 0, 0, 0.85))
			draw_string(font, at, t, HORIZONTAL_ALIGNMENT_RIGHT, ICON + 2.0, 9, Color(1.0, 0.85, 0.5))


static func sweep(r: Rect2, k: float) -> PackedVector2Array:
	var c := r.get_center()
	var h := r.size * 0.5
	var pts := PackedVector2Array([c, Vector2(c.x, r.position.y)])
	for corner: Array in [[0.125, Vector2(r.end.x, r.position.y)], [0.375, r.end], [0.625, Vector2(r.position.x, r.end.y)], [0.875, r.position]]:
		if k > float(corner[0]):
			pts.append(corner[1])
	var a := clampf(k, 0.0, 1.0) * TAU
	var d := Vector2(sin(a), - cos(a))
	var t := minf(h.x / maxf(absf(d.x), 0.0001), h.y / maxf(absf(d.y), 0.0001))
	pts.append(c + d * t)
	return pts
