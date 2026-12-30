class_name MonsterLabels
extends Control


const COL_UNIQUE := Color(1.0, 0.85, 0.35)
const COL_ELITE := Color(0.9, 0.7, 0.3)
const COL_CHAMP := Color(0.5, 0.65, 1.0)
const COL_AFFIX := Color(0.85, 0.82, 0.75)
const COL_HIGH := Color(1.0, 0.3, 0.25)
const SIZE_NAME := 10
const SIZE_AFFIX := 8

var world_viewport: SubViewport


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if world_viewport == null:
		return
	var xf := world_viewport.get_canvas_transform()
	var font := ThemeDB.fallback_font
	var view := Rect2(Vector2.ZERO, size)
	for n in Combat.of(self).members():
		var m := n as Monster
		if m == null or not m.targetable() or not m.aware or m is Boss or not (m.elite or m.champion):
			continue
		var head := m.global_position + Vector2(0, m.visual.position.y - m.body_height * m.bob.scale.y - 9.0)
		var p := xf * head
		if not view.grow(-4.0).has_point(p):
			continue
		var name_text: String
		var col: Color
		if m.has_meta(&"unique"):
			name_text = String(m.get_meta(&"unique"))
			col = COL_UNIQUE
		elif m.elite:
			name_text = String(m.prm("name", ""))
			col = COL_ELITE
		else:
			name_text = "冠军 · " + String(m.prm("name", ""))
			col = COL_CHAMP
		var hi := MonsterLabels.high_text(m)
		if hi != "":
			name_text += hi
			col = COL_HIGH
		var affix := MonsterAffixes.describe(m)
		var y := p.y
		if affix != "":
			_text(font, Vector2(p.x, y), affix, SIZE_AFFIX, COL_AFFIX)
			y -= SIZE_AFFIX + 2.0
		_text(font, Vector2(p.x, y), name_text, SIZE_NAME, col)


static func high_text(m: Actor) -> String:
	var mo := m as Monster
	if mo == null or not (mo.combat.player is Player):
		return ""
	var g := Progression.level_gap(mo.level, (mo.combat.player as Player).level)
	return "（高 %d 级）" % g if g > Progression.GAP_FREE else ""


func _text(font: Font, at: Vector2, text: String, fs: int, col: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var pos := Vector2(roundf(at.x - w * 0.5), roundf(at.y))
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(0, 0, 0, 0.85))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
