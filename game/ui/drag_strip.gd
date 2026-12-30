class_name DragStrip
extends HBoxContainer


signal picked(index: int)

const DRAG_START := 6.0
const WHEEL_STEP := 40
const ARROW_W := 7.0
const ARROW_ON := Color(0.85, 0.7, 0.4)
const ARROW_OFF := Color(0.85, 0.7, 0.4, 0.0)

var buttons: Array[Button] = []
var _scroll: ScrollContainer
var _row: HBoxContainer
var _left: Control
var _right: Control
var _tracking := false
var _dragging := false
var _x0 := 0.0
var _s0 := 0


func _init(width := 260.0, gap := 2) -> void:
	add_theme_constant_override("separation", 1)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_left = _arrow(false)
	add_child(_left)
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size.x = width
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.follow_focus = false
	add_child(_scroll)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", gap)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.add_child(_row)
	_right = _arrow(true)
	add_child(_right)
	_scroll.get_h_scroll_bar().value_changed.connect( func(_v): _update_arrows())
	_row.resized.connect(_update_arrows)
	_scroll.resized.connect(_update_arrows)


func add(b: Button) -> void:
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.focus_mode = Control.FOCUS_NONE
	_row.add_child(b)
	buttons.append(b)


func show_index(i: int) -> void:
	if i < 0 or i >= buttons.size():
		return
	var b := buttons[i]
	_reveal.call_deferred(b)


func _reveal(b: Button) -> void:
	if not is_instance_valid(b) or not b.visible:
		return
	var left := b.position.x
	var right := b.position.x + b.size.x
	var view := _scroll.size.x
	if left < _scroll.scroll_horizontal:
		_scroll.scroll_horizontal = int(left)
	elif right > _scroll.scroll_horizontal + view:
		_scroll.scroll_horizontal = int(ceil(right - view))
	_update_arrows()


func _gui_input(e: InputEvent) -> void:
	var mb := e as InputEventMouseButton
	if mb != null:
		if mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
			_scroll.scroll_horizontal -= WHEEL_STEP
			accept_event()
			return
		if mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
			_scroll.scroll_horizontal += WHEEL_STEP
			accept_event()
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_tracking = true
			_dragging = false
			_x0 = mb.position.x
			_s0 = _scroll.scroll_horizontal
		elif _tracking:
			_tracking = false
			if not _dragging:
				_pick_at(get_global_transform() * mb.position)
			_dragging = false
		accept_event()
		return
	var mm := e as InputEventMouseMotion
	if mm == null or not _tracking:
		return
	if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
		_tracking = false
		_dragging = false
		return
	var dx := mm.position.x - _x0
	if not _dragging and absf(dx) > DRAG_START:
		_dragging = true
	if _dragging:
		_scroll.scroll_horizontal = roundi(_s0 - dx)
	accept_event()


func _pick_at(global: Vector2) -> void:
	if not _scroll.get_global_rect().has_point(global):
		return
	for i in buttons.size():
		var b := buttons[i]
		if b.visible and not b.disabled and b.get_global_rect().has_point(global):
			b.pressed.emit()
			picked.emit(i)
			return


func _update_arrows() -> void:
	var bar := _scroll.get_h_scroll_bar()
	var maxv := bar.max_value - bar.page
	_left.modulate = ARROW_ON if _scroll.scroll_horizontal > 1 else ARROW_OFF
	_right.modulate = ARROW_ON if _scroll.scroll_horizontal < maxv - 1 else ARROW_OFF


func _arrow(right: bool) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(ARROW_W, 0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.modulate = ARROW_OFF
	c.draw.connect( func():
		var mid := floorf(c.size.y * 0.5)
		for k in 3:
			var h := 5.0 - k * 2.0
			var x := (2.0 + k) if right else (4.0 - k)
			c.draw_rect(Rect2(x, mid - floorf(h * 0.5), 1, h), Color.WHITE))
	return c
