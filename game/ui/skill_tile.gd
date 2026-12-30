class_name SkillTile
extends Control


signal tapped(tile: SkillTile)
signal drag_moved(tile: SkillTile, global_pos: Vector2)
signal drag_ended(tile: SkillTile, global_pos: Vector2)

enum Mode{CELL, KEY, GHOST}

const DRAG_START := 8.0
const TILE := 40.0
const KEY := 46.0
const ATTACK_KEY := 60.0
const GHOST := 36.0
const BORDER := Color("5a3a2a")
const RING := Color(0.72, 0.6, 0.42, 0.75)
const FILL := Color("100c0b")
const SEL := Color("d8b060")
const BADGE_RED := Color("7a2a20")
const PLUS := Color("70d070")

var mode := Mode.CELL
var skill_id := ""
var slot := -1
var passive := false
var learned := true
var level := 0
var slot_badge := ""
var can_learn := false
var selected := false
var hot := false
var dragging_out := false
var remove := false
var caption := ""
var short := ""

var _icon: Texture2D
var _press := Vector2.INF
var _dragging := false
var _flash_t := 0.0
var _clock := 0.0


func setup(p_mode: Mode, id: String) -> SkillTile:
	mode = p_mode
	set_skill(id)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE if mode == Mode.GHOST else Control.MOUSE_FILTER_STOP
	match mode:
		Mode.CELL: custom_minimum_size = Vector2(48, 56)
		Mode.KEY: custom_minimum_size = Vector2(ATTACK_KEY if slot == 0 else KEY, (ATTACK_KEY if slot == 0 else KEY) + 12.0)
		Mode.GHOST: custom_minimum_size = Vector2(GHOST, GHOST)
	size = custom_minimum_size
	return self


func set_skill(id: String) -> void:
	skill_id = id
	_icon = Skill.icon_for(id) if id != "" else null
	var info := SkillDefs.info(id) if id != "" else {}
	short = String(info.get("short", ""))
	passive = info.get("passive", false)
	queue_redraw()


func flash() -> void:
	_flash_t = 0.5
	set_process(true)


func _ready() -> void:
	set_process(mode == Mode.CELL)


func _process(delta: float) -> void:
	_clock += delta
	_flash_t = maxf(_flash_t - delta, 0.0)
	if mode != Mode.CELL and _flash_t <= 0.0:
		set_process(false)
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if mode == Mode.GHOST:
		return
	var b := e as InputEventMouseButton
	if b != null and b.button_index == MOUSE_BUTTON_LEFT:
		if b.pressed:
			_press = b.global_position
			_dragging = false
		else:
			if _dragging:
				drag_ended.emit(self, b.global_position)
			elif _press != Vector2.INF:
				tapped.emit(self)
			_press = Vector2.INF
			_dragging = false
		accept_event()
		return
	var m := e as InputEventMouseMotion
	if m != null and _press != Vector2.INF:
		if not _dragging and m.global_position.distance_to(_press) > DRAG_START and skill_id != "" and not passive:
			_dragging = true
		if _dragging:
			drag_moved.emit(self, m.global_position)
		accept_event()


func cancel_drag() -> void:
	_press = Vector2.INF
	_dragging = false


func _draw() -> void:
	var font := get_theme_default_font()
	match mode:
		Mode.CELL: _draw_cell(font)
		Mode.KEY: _draw_key(font)
		Mode.GHOST: _draw_ghost()


func _draw_icon(center: Vector2, font: Font, dim := false) -> void:
	var tint := Color(0.45, 0.42, 0.4) if dim else Color.WHITE
	if _icon != null:
		var sz := _icon.get_size()
		draw_texture_rect(_icon, Rect2((center - sz * 0.5).round(), sz), false, tint)
	elif short != "":
		draw_string(font, center + Vector2(-8, 6), short, HORIZONTAL_ALIGNMENT_CENTER, 16, 15, Color(0.85, 0.69, 0.38) * tint)


func _draw_cell(font: Font) -> void:
	var r := Rect2(Vector2((size.x - TILE) * 0.5, 0), Vector2(TILE, TILE))
	var c := r.get_center()
	var border := BORDER if learned else Color("3a2a22")
	if passive:
		draw_circle(c, TILE * 0.5, FILL)
		draw_arc(c, TILE * 0.5, 0.0, TAU, 32, SEL if selected else border, 2.0 if selected else 1.0)
	else:

		draw_rect(r.grow(-2.0), FILL)
		draw_style_box(UiKit.frame_box(), r)
		if selected:
			draw_rect(r.grow(-3.0), SEL, false, 2.0)
	if selected:
		if passive:
			draw_arc(c, TILE * 0.5 + 2.0, 0.0, TAU, 32, Color(SEL, 0.25), 1.0)
		else:
			draw_rect(r.grow(2.0), Color(SEL, 0.45), false, 1.0)
	_draw_icon(c, font, not learned)
	if _flash_t > 0.0 and int(_flash_t * 12.0) % 2 == 0:
		if passive:
			draw_arc(c, TILE * 0.5 + 2.0, 0.0, TAU, 32, SEL, 2.0)
		else:
			draw_rect(r.grow(2.0), SEL, false, 2.0)

	if level >= 0:
		var t := str(level)
		var w := 6.0 + 5.0 * t.length()
		var br := Rect2(r.end - Vector2(w - 3.0, 9.0), Vector2(w, 11))
		draw_rect(br, Color.BLACK)
		draw_rect(br, Color("8a5a3a"), false, 1.0)
		draw_string(font, br.position + Vector2(0, 9), t, HORIZONTAL_ALIGNMENT_CENTER, w, 9, Color.WHITE)

	if slot_badge != "":
		var bc := r.position + Vector2(2, 2)
		draw_circle(bc, 6.5, BADGE_RED)
		draw_arc(bc, 6.5, 0.0, TAU, 16, Color("c0473a"), 1.0)
		draw_string(font, bc + Vector2(-6, 3.5), slot_badge, HORIZONTAL_ALIGNMENT_CENTER, 12, 8, Color.WHITE)

	if can_learn and int(_clock * 1.6) % 2 == 0:
		var pr := Rect2(Vector2(r.end.x - 7.0, r.position.y - 3.0), Vector2(10, 10))
		draw_rect(pr, Color("1e4a1e"))
		draw_rect(pr, Color("60c060"), false, 1.0)
		draw_string(font, pr.position + Vector2(0, 8.5), "+", HORIZONTAL_ALIGNMENT_CENTER, 10, 10, PLUS)

	draw_string(font, Vector2(0, TILE + 12.0), caption, HORIZONTAL_ALIGNMENT_CENTER, size.x, 10,
		Color("d8ccb0") if learned else Color("8a7f6c"))


func _draw_key(font: Font) -> void:
	var d := ATTACK_KEY if slot == 0 else KEY
	var c := Vector2(size.x * 0.5, d * 0.5)


	var flashing := hot or (_flash_t > 0.0 and int(_flash_t * 12.0) % 2 == 0)
	var tex := UiKit.tex(("ring_skill" if slot == 0 else "ring_small") + ("_down" if selected or flashing else ""))
	var ts := tex.get_size()
	draw_circle(c, ts.x * 0.5 - 3.0, Color("1a120e"))
	if skill_id != "":
		_draw_icon(c, font, dragging_out)
	else:
		draw_string(font, c + Vector2(-10, 4), "空", HORIZONTAL_ALIGNMENT_CENTER, 20, 10, Color("5a4a3a"))
	draw_texture_rect(tex, Rect2((c - ts * 0.5).round(), ts), false)
	if flashing:
		draw_arc(c, ts.x * 0.5 + 1.5, 0.0, TAU, 40, Color.WHITE, 1.5)
	elif selected:
		draw_arc(c, ts.x * 0.5 + 1.5, 0.0, TAU, 40, Color(SEL, 0.5), 1.0)
	draw_string(font, Vector2(0, d + 10.0), caption, HORIZONTAL_ALIGNMENT_CENTER, size.x, 9, Color("8a7f6c"))


func _draw_ghost() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(FILL, 0.85))
	draw_rect(r, Color("c0473a") if remove else SEL, false, 1.0)
	_draw_icon(r.get_center(), get_theme_default_font(), remove)
	if remove:
		var x := Vector2(size.x - 2.0, 2.0)
		draw_circle(x, 6.0, Color("c0473a"))
		draw_line(x + Vector2(-3, -3), x + Vector2(3, 3), Color.WHITE, 1.0)
		draw_line(x + Vector2(3, -3), x + Vector2(-3, 3), Color.WHITE, 1.0)
