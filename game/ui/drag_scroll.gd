class_name DragScroll
extends ScrollContainer


const DRAG_START := 6.0
const FRICTION := 4.0
const MIN_SPEED := 30.0
const STILL := 0.08

var _tracking := false
var _dragging := false
var _y0 := 0.0
var _s0 := 0.0
var _pos := 0.0
var _vel := 0.0
var _last_y := 0.0
var _last_t := 0


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	var bar := get_v_scroll_bar()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track := StyleBoxFlat.new()
	track.bg_color = Color("120c07")
	track.content_margin_left = 1.5
	track.content_margin_right = 1.5
	var grab := track.duplicate() as StyleBoxFlat
	grab.bg_color = Color("8a8680")
	grab.border_color = Color("3e3a34")
	grab.set_border_width_all(1)
	for s in ["scroll", "scroll_focus"]:
		bar.add_theme_stylebox_override(s, track)
	for s in ["grabber", "grabber_highlight", "grabber_pressed"]:
		bar.add_theme_stylebox_override(s, grab)
	set_process(false)
	_let_buttons_pass(self)


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		_let_buttons_pass(self)


func _let_buttons_pass(n: Node) -> void:
	for c in n.get_children():
		if c is BaseButton and (c as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_PASS
		if not c is DragScroll:
			_let_buttons_pass(c)


func _cancel_presses(n: Node) -> void:
	for c in n.get_children():
		if c is BaseButton and not (c as BaseButton).disabled:
			(c as BaseButton).disabled = true
			(c as BaseButton).disabled = false
		if not c is DragScroll:
			_cancel_presses(c)


func is_dragging() -> bool:
	return _dragging


func _gui_input(e: InputEvent) -> void:
	var b := e as InputEventMouseButton
	if b != null:
		if b.button_index != MOUSE_BUTTON_LEFT:
			return
		if b.pressed:
			_tracking = true
			_dragging = false
			_vel = 0.0
			set_process(false)
			_y0 = b.position.y
			_s0 = scroll_vertical
			_last_y = b.position.y
			_last_t = Time.get_ticks_usec()
		elif _tracking:
			_release()
		accept_event()
		return
	var m := e as InputEventMouseMotion
	if m == null or not _tracking:
		return
	if (m.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
		_release()
		return
	var dy := m.position.y - _y0
	if not _dragging and absf(dy) > DRAG_START:
		_dragging = true
		_cancel_presses(self)
	if _dragging:
		scroll_vertical = roundi(_s0 - dy)
		var t := Time.get_ticks_usec()
		var dt := maxf(float(t - _last_t) / 1000000.0, 0.001)
		_vel = lerpf(_vel, - (m.position.y - _last_y) / dt, 0.6)
		_last_y = m.position.y
		_last_t = t
	accept_event()


func _release() -> void:
	_tracking = false
	if not _dragging:
		return
	_dragging = false
	if float(Time.get_ticks_usec() - _last_t) / 1000000.0 > STILL:
		_vel = 0.0
	if absf(_vel) > MIN_SPEED:
		_pos = scroll_vertical
		set_process(true)


func _process(delta: float) -> void:
	_pos += _vel * delta
	_vel *= exp( - FRICTION * delta)
	scroll_vertical = roundi(_pos)
	if absf(_vel) < MIN_SPEED or scroll_vertical != roundi(_pos):
		set_process(false)
