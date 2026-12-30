class_name ButtonLayoutEditor
extends Control


signal closed

const HIT_PAD := 6.0
const GAP := 2.0

var _vs := Vector2.ZERO
var _centers := {}
var _views := {}
var _fixed: Array[Rect2] = []
var _bar: VBoxContainer
var _drag: StringName = &""
var _grab := Vector2.ZERO
var _start := Vector2.ZERO
var _bad := false
var _tip: Label
var _tip_left := 0.0


@onready var _controls := SceneFeedback.of(self).controls


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vs = get_viewport_rect().size
	_fixed = _controls.fixed_rects(_vs)
	var alpha := maxf(_controls.options.f(&"button_alpha"), 0.8)
	for id in ButtonLayout.MOVABLE:
		if id == &"stick":
			var j := AdventureJoystick.new()
			j.alpha = alpha
			add_child(j)
			_views[id] = j
		else:
			var b := VirtualButton.new()
			match id:
				&"attack": b.label = "攻击"
				&"pickup", &"talk": b.label = ButtonLayout.NAMES[id]
				_: b.label = str(ButtonLayout.MOVABLE.find(id) - 1)
			b.label_size = {&"attack": 15, &"pickup": 11, &"talk": 11}.get(id, 16)
			b.alpha = alpha
			add_child(b)
			_views[id] = b
	_load_centers(false)

	_bar = VBoxContainer.new()
	_bar.add_theme_constant_override("separation", 4)
	_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_bar.add_child(row)
	var reset := UiKit.button("重置", 12, 52)
	reset.pressed.connect( func():
		UiKit.confirm(self, "摇杆和技能键全部回到默认位置？", func():
			_controls.reset()
			_load_centers(true)
			_say("已恢复默认位置"), "重置"))
	row.add_child(reset)
	var cancel := UiKit.button("取消", 12, 52)
	cancel.pressed.connect(_close)
	row.add_child(cancel)
	var ok := UiKit.button("保存", 12, 52)
	ok.pressed.connect( func():
		_controls.save(_centers, _vs)
		_close())
	row.add_child(ok)
	var hint := UiKit.label("按住摇杆、技能键、拾取、交谈，拖到顺手的位置", 11, UiKit.DIM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bar.add_child(hint)
	_bar.reset_size()
	_bar.position = Vector2(roundf((_vs.x - _bar.size.x) * 0.5), 10.0)
	_fixed.append(Rect2(_bar.position, _bar.size).grow(4.0))

	_tip = UiKit.label("", 12, UiKit.GOLD)
	_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip.position = Vector2(0, _vs.y * 0.42)
	_tip.size = Vector2(_vs.x, 20)
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tip)


func _load_centers(defaults: bool) -> void:
	for id in ButtonLayout.MOVABLE:
		_centers[id] = _controls.mirror(_controls.default_center(id, _vs), _vs) if defaults else _controls.center(id, _vs)
		_place(id)
	queue_redraw()


func _place(id: StringName) -> void:
	var v: Control = _views[id]
	if v is AdventureJoystick:
		(v as AdventureJoystick).place(_centers[id], _controls.radius(id))
	else:
		(v as VirtualButton).place(_centers[id], _controls.radius(id))
		(v as VirtualButton).held = id == _drag


func _close() -> void:
	closed.emit()
	queue_free()


func _say(text: String) -> void:
	_tip.text = text
	_tip_left = 1.6


func _process(delta: float) -> void:
	_tip_left -= delta
	_tip.visible = _tip_left > 0.0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press(event.position)
		elif _drag != &"":
			_release()
		accept_event()
	elif event is InputEventMouseMotion and _drag != &"":
		var id := _drag
		_centers[id] = _controls.clamp_center(event.position + _grab, _controls.radius(id), _vs)
		_bad = _blocked(id)
		_place(id)
		queue_redraw()
		accept_event()


func _press(pos: Vector2) -> void:
	var ids := ButtonLayout.MOVABLE.duplicate()
	ids.reverse()
	for id in ids:
		if pos.distance_to(_centers[id]) <= _controls.radius(id) + HIT_PAD:
			_drag = id
			_grab = _centers[id] - pos
			_start = _centers[id]
			_bad = false
			_place(id)
			queue_redraw()
			return


func _release() -> void:
	var id := _drag
	_drag = &""
	if _bad:
		_centers[id] = _start
		_say("和别的按键挡在一起了，已放回原处")
	_bad = false
	_place(id)
	queue_redraw()


func _blocked(id: StringName) -> bool:
	var c: Vector2 = _centers[id]
	var r := _controls.radius(id)
	for other in ButtonLayout.MOVABLE:
		if other != id and c.distance_to(_centers[other]) < r + _controls.radius(other) + GAP:
			return true
	for rect in _fixed:
		var near := Vector2(clampf(c.x, rect.position.x, rect.end.x), clampf(c.y, rect.position.y, rect.end.y))
		if c.distance_to(near) < r:
			return true
	return false


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _vs), Color(0.07, 0.055, 0.045))

	var grid := Color(1, 1, 1, 0.04)
	for x in range(0, int(_vs.x), 40):
		draw_line(Vector2(x, 0), Vector2(x, _vs.y), grid)
	for y in range(0, int(_vs.y), 40):
		draw_line(Vector2(0, y), Vector2(_vs.x, y), grid)

	var names := ["血条", "功能键 · 小地图", "药水"]
	for k in _fixed.size() - 1:
		var r := _fixed[k]
		draw_rect(r, Color(1, 1, 1, 0.05))
		draw_rect(r, Color(0.55, 0.5, 0.45, 0.5), false, 1.0)
		_text(r.get_center(), names[k] if k < names.size() else "", 10, Color(0.6, 0.55, 0.5, 0.8))

	for id in ButtonLayout.MOVABLE:
		var c: Vector2 = _centers[id]
		var r := _controls.radius(id)
		if id == _drag:
			draw_arc(c, r + 4.0, 0.0, TAU, 48, UiKit.RED if _bad else UiKit.GOLD, 2.0, true)
		if id == &"stick" or id == &"attack":
			_text(c + Vector2(0, r + 9.0), ButtonLayout.NAMES[id], 10, Color(UiKit.TEXT, 0.8))
		elif id == &"pickup" or id == &"talk":
			_text(c - Vector2(0, r + 7.0), "平时隐藏", 9, Color(UiKit.DIM, 0.9))


func _text(center: Vector2, text: String, font_size: int, color: Color) -> void:
	if text == "":
		return
	var font := ThemeDB.fallback_font
	var sz := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var p := center + Vector2( - sz.x * 0.5, - sz.y * 0.5 + font.get_ascent(font_size))
	draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 3, Color(0, 0, 0, 0.7))
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
