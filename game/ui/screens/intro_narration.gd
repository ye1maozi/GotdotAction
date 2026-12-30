class_name IntroNarration
extends Control


signal finished

const FADE_IN := 0.6
const HOLD := 2.0
const FADE_OUT := 0.5

var lines: Array = []
var _i := -1
var _t := 0.0
var _who: Label
var _text: Label
var _done := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var vs := get_viewport_rect().size
	_who = UiKit.label("", 11, UiKit.DIM)
	_who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_who.position = Vector2(0, vs.y * 0.5 - 30)
	_who.size = Vector2(vs.x, 16)
	add_child(_who)
	_text = UiKit.label("", 15, UiKit.TEXT)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.position = Vector2(0, vs.y * 0.5 - 10)
	_text.size = Vector2(vs.x, 24)
	add_child(_text)
	var skip := UiKit.button("跳过 →", 11, 60)
	skip.modulate.a = 0.75
	skip.pressed.connect(_finish)
	add_child(skip)
	skip.reset_size()
	skip.position = Vector2(vs.x - skip.size.x - 10, 10)
	_next.call_deferred()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)


func _next() -> void:
	_i += 1
	if _i >= lines.size():
		_finish()
		return
	_who.text = String(lines[_i][0])
	_text.text = String(lines[_i][1])
	_t = 0.0


func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	var a := 1.0
	if _t < FADE_IN:
		a = _t / FADE_IN
	elif _t > FADE_IN + HOLD:
		a = 1.0 - (_t - FADE_IN - HOLD) / FADE_OUT
	_who.modulate.a = clampf(a, 0.0, 1.0)
	_text.modulate.a = clampf(a, 0.0, 1.0)
	if _t >= FADE_IN + HOLD + FADE_OUT:
		_next()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if _t < FADE_IN + HOLD:
			_t = FADE_IN + HOLD
		else:
			_next()


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
