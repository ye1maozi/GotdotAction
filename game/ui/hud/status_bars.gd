class_name StatusBars
extends Control

const StatusView = preload("res://game/ui/hud/status_view.gd")


const BAR_W := 132.0
const BUFF_Y := 32.0
const QUEST_Y := 62.0
const MERC_X := 222.0
const PET_ICON := 16.0
const PET_SEG := 3.0
const PET_ORDER := ["warrior", "archer", "golem", "risen"]
const BOSS_DROP := 36.0

var player: Player
var merc: Merc
var quest_text := ""
var quest_hidden := false
var quest_x := 0.0

var buffs: Array = []
var companion_y := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(260, 70)


var _previous: Array = []


func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	var state := [player.life, player.max_life, player.resource, player.resource_cap(), player.level,
		player.exp_ratio, quest_text, quest_hidden, quest_x, companion_y, player.status_list(),
		buffs.duplicate(true), MercDefs.current(player.session).get("kind", ""), player.combat.allies.size()]
	for ally in player.combat.allies:
		if is_instance_valid(ally):
			state.append([ally.get_instance_id(), ally.life, ally.max_life, ally.dead])
	if state != _previous:
		_previous = state
		queue_redraw()


func _draw() -> void:
	if player == null:
		return
	var list := StatusView.format_list(player.status_list())
	list.append_array(buffs.filter( func(b): return float(b.left) > 0.0))
	var board := UiKit.nine_cached("button", 6)
	board.modulate_color = Color(1, 1, 1, 0.88)
	draw_style_box(board, Rect2(-6, -6, 194, 56 if not list.is_empty() else 44))
	_bar(Rect2(0, 0, BAR_W, 9), player.life / player.max_life, Color(0.78, 0.13, 0.1))
	var res: Dictionary = player.cdef.resource
	_bar(Rect2(0, 13, BAR_W, 6), player.resource / player.resource_cap(), res.color)
	_bar(Rect2(0, 23, BAR_W, 3), player.exp_ratio, Color(0.85, 0.75, 0.3))
	_text(Vector2(BAR_W + 6, 9), "%d / %d" % [ceili(player.life - 0.01), roundi(player.max_life)], 11)
	_text(Vector2(BAR_W + 6, 21), "%s %d" % [res.name, floori(player.resource)], 11)
	_text(Vector2(BAR_W + 6, 33), "Lv %d" % player.level, 11)
	for i in list.size():
		var b: Dictionary = list[i]
		var x := i * 42.0
		var r := Rect2(x, BUFF_Y, 15, 15)
		draw_rect(r, Color(b.color, 0.9))
		draw_rect(r, Color(1, 0.55, 0.25), false, 1.0)
		_text(Vector2(x + 2, BUFF_Y + 12), String(b.short), 11)
		if int(b.get("count", 0)) > 1:
			_text(Vector2(x + 10, BUFF_Y + 17), str(b.count), 8)
		var left := float(b.left)
		_text(Vector2(x + 19, BUFF_Y + 12), "%dm" % ceili(left / 60.0) if left > 60.0 else "%ds" % ceili(left), 11)
	_draw_merc()
	if quest_text != "" and not quest_hidden:
		var lines := quest_text.split("\n")
		for i in lines.size():
			_text(Vector2(quest_x, QUEST_Y + i * 14.0), lines[i], 11 if i == 0 else 10)


func quest_line_at(p: Vector2) -> int:
	if quest_text == "" or quest_hidden:
		return -1
	var local := (p - global_position) / maxf(get_global_transform().get_scale().x, 0.001)
	var lines := quest_text.split("\n")
	var font := ThemeDB.fallback_font
	for i in lines.size():
		var base := QUEST_Y + i * 14.0
		var w := font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11 if i == 0 else 10).x
		if Rect2(quest_x - 4.0, base - 13.0, w + 12.0, 15.0).has_point(local):
			return i
	return -1


func _draw_merc() -> void:
	var x := MERC_X
	var y := companion_y
	var data := MercDefs.current(player.session)
	if not data.is_empty():
		var k: Dictionary = MercDefs.KINDS[data.kind]
		var down := merc == null or merc.dead
		var icon := Rect2(x, y, 18, 18)
		draw_rect(icon, Color(0.1, 0.07, 0.06, 0.9))
		draw_texture_rect_region(load(k.texture), icon, Rect2(9, 1, 16, 16), Color(0.45, 0.42, 0.42) if down else Color.WHITE)
		draw_rect(icon, Color(0.45, 0.3, 0.22), false, 1.0)
		_thin_bar(Rect2(x, y + 20, 18, 3), 0.0 if down else merc.life / merc.max_life)
		x += 24.0
	_draw_pets(x, y)


func _draw_pets(x: float, y: float) -> void:
	var groups := {}
	for a in player.combat.allies:
		if a is Minion and is_instance_valid(a) and not a.dead:
			(groups.get_or_add(String(a.kind), []) as Array).append(a)
	for kind: String in PET_ORDER:
		var list: Array = groups.get(kind, [])
		if list.is_empty():
			continue
		var n := list.size()
		var w := maxf(PET_ICON, n * (PET_SEG + 1.0) - 1.0)
		var icon := Rect2(x + floorf((w - PET_ICON) * 0.5), y + 1, PET_ICON, PET_ICON)
		draw_rect(icon, Color(0.1, 0.07, 0.06, 0.9))
		var m: Minion = list[0]
		var tex: Texture2D = Skill.icon_for(m.skill.id) if m.skill != null and kind != "risen" else null
		if tex != null:
			draw_texture_rect(tex, icon, false)
		else:
			var t: Texture2D = load(String(m.kdef.texture))
			draw_texture_rect_region(t, icon, Rect2(floorf((t.get_width() - 16) * 0.5), 1, 16, 16), Minion.TINT)
		draw_rect(icon, Color(0.45, 0.3, 0.22), false, 1.0)
		_text(Vector2(icon.position.x + PET_ICON - 5, icon.position.y + PET_ICON + 1), str(n), 9)
		for i in n:
			var a: Minion = list[i]
			_thin_bar(Rect2(x + i * (PET_SEG + 1.0), y + 20, PET_SEG, 3), a.life / maxf(a.max_life, 1.0))
		x += w + 6.0


func _thin_bar(r: Rect2, ratio: float) -> void:
	draw_rect(r.grow(1.0), Color(0, 0, 0, 0.7))
	draw_rect(r, Color(0.2, 0.06, 0.05))
	var f := clampf(ratio, 0.0, 1.0)
	if f > 0.0:
		draw_rect(Rect2(r.position, Vector2(maxf(1.0, roundf(r.size.x * f)), r.size.y)), Color(0.85, 0.2, 0.15) if f > 0.35 else Color(1.0, 0.55, 0.2))


func _bar(r: Rect2, ratio: float, color: Color) -> void:
	draw_rect(r, Color(0.08, 0.05, 0.04, 0.95))
	var fill := Rect2(r.position, Vector2(roundf(r.size.x * clampf(ratio, 0.0, 1.0)), r.size.y))
	draw_rect(fill, color)
	if r.size.y >= 5.0 and fill.size.x > 0.0:
		draw_rect(Rect2(fill.position, Vector2(fill.size.x, 1)), color.lightened(0.35))
		draw_rect(Rect2(fill.position + Vector2(0, r.size.y - 1), Vector2(fill.size.x, 1)), color.darkened(0.35))
	draw_style_box(UiKit.frame_box(), r.grow(2.0))


func _text(baseline: Vector2, text: String, font_size: int) -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 3, Color(0, 0, 0, 0.75))
	draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.96, 0.9, 0.8))
