extends Control


const DEADZONE: float = 0.15

var base_radius: float = 44.0:
	set(value):
		if is_equal_approx(base_radius, value):
			return
		base_radius = value
		queue_redraw()

var follow: bool = false:
	set(value):
		if follow == value:
			return
		follow = value
		queue_redraw()

var mirrored: bool = false
var home: Vector2 = Vector2.ZERO
var value: Vector2 = Vector2.ZERO
var active: bool = false:
	set(is_active):
		if active == is_active:
			return
		active = is_active
		queue_redraw()

var keyboard_vec: Vector2 = Vector2.ZERO:
	set(vector):
		if keyboard_vec == vector:
			return
		keyboard_vec = vector
		if not active:
			queue_redraw()

var alpha: float = 0.8:
	set(amount):
		if is_equal_approx(alpha, amount):
			return
		alpha = amount
		queue_redraw()

var _center: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func place(p_home: Vector2, r: float) -> void:
	home = p_home
	base_radius = r
	if not active and _center != home:
		_center = home
		queue_redraw()


func zone_contains(pos: Vector2) -> bool:
	if follow:
		var view_size: Vector2 = get_viewport_rect().size
		var on_side: bool = pos.x > view_size.x * 0.55 if mirrored else pos.x < view_size.x * 0.45
		return on_side and pos.y > 60.0
	return pos.distance_to(home) <= base_radius * 1.6


func touch_down(pos: Vector2) -> void:
	active = true
	_center = pos if follow else home
	touch_move(pos)
	queue_redraw()


func touch_move(pos: Vector2) -> void:
	var previous_center: Vector2 = _center
	var offset: Vector2 = pos - _center
	if follow and offset.length() > base_radius:
		_center += offset - offset.normalized() * base_radius
		offset = pos - _center
	var knob_offset: Vector2 = offset.limit_length(base_radius)
	if knob_offset != _knob or _center != previous_center:
		_knob = knob_offset
		queue_redraw()
	var vector: Vector2 = _knob / base_radius
	value = vector if vector.length() > DEADZONE else Vector2.ZERO


func touch_up() -> void:
	active = false
	_knob = Vector2.ZERO
	value = Vector2.ZERO
	_center = home
