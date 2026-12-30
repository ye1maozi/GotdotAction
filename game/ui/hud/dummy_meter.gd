class_name DummyMeter
extends Control


const W := 232.0
const ROW := 12.0
const HEAD := 15.0
const MAX_ROWS := 6
const NEAR := 9.0 * 32.0
const NAME_W := 74.0
const BAR_W := 56.0
const FONT := 10
const COL_HEAD := Color(0.95, 0.82, 0.55)
const COL_TEXT := Color(0.92, 0.9, 0.86)
const COL_DIM := Color(0.7, 0.68, 0.64)
const COL_BAR := Color(0.78, 0.3, 0.2)
const COL_BAR_BG := Color(1, 1, 1, 0.08)

var width := W
var _acc := 0.0
var _rows: Array = []
var _head := ""
var _idle := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _process(delta: float) -> void:
	_acc -= delta
	if _acc > 0.0:
		return
	_acc = 0.25
	var dm := Combat.of(self).dummy
	var p := Combat.of(self).player
	var show := is_instance_valid(dm) and dm.total > 0.0 and p != null and not p.dead\
	and p.global_position.distance_to(dm.global_position) <= NEAR
	visible = show
	if not show:
		return
	var list := dm.breakdown()
	if list.size() > MAX_ROWS:
		var keep: Array = []
		var rest := 0.0
		for r: Dictionary in list:
			if keep.size() < MAX_ROWS - 1 and r.name != "其他":
				keep.append(r)
			else:
				rest += float(r.dmg)
		keep.append({"name": "其他", "dmg": rest, "pct": rest / maxf(dm.total, 0.001)})
		list = keep
	_rows = list
	_idle = not dm.engaged()
	_head = "木桩 · %.1f 秒 · 每秒 %s" % [dm.seconds(), num(dm.dps())]
	size = Vector2(width, HEAD + ROW * _rows.size() + (ROW if _idle else 0.0) + 4.0)
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.75, 0.6, 0.35, 0.5), false, 1.0)
	_text(font, Vector2(6, 12), _head, COL_HEAD)
	var y := HEAD
	for r: Dictionary in _rows:
		_text(font, Vector2(6, y + 9), String(r.name), COL_TEXT, NAME_W - 4.0)
		var bx := 6.0 + NAME_W
		draw_rect(Rect2(bx, y + 3, BAR_W, 6), COL_BAR_BG)
		draw_rect(Rect2(bx, y + 3, roundf(BAR_W * clampf(float(r.pct), 0.0, 1.0)), 6), COL_BAR)
		_text(font, Vector2(bx + BAR_W + 4, y + 9), "%d%%" % roundi(float(r.pct) * 100.0), COL_TEXT)
		var amt := num(float(r.dmg))
		var aw := font.get_string_size(amt, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT).x
		_text(font, Vector2(size.x - 6.0 - aw, y + 9), amt, COL_DIM)
		y += ROW
	if _idle:
		_text(font, Vector2(6, y + 9), "停手了 · 再打就重新算", COL_DIM)


func _text(font: Font, at: Vector2, s: String, col: Color, max_w := -1.0) -> void:
	draw_string_outline(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, max_w, FONT, 3, Color(0, 0, 0, 0.8))
	draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, max_w, FONT, col)


static func num(v: float) -> String:
	if v < 10000.0:
		return "%d" % roundi(v)
	if v < 100000000.0:
		return "%.1f万" % (v / 10000.0)
	return "%.2f亿" % (v / 100000000.0)
