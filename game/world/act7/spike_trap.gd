class_name SpikeTrap
extends Node2D


enum {IDLE, PRIME, UP, DOWN}

const PLATE := preload("res://assets/tiles/bone_palace/plate.png")
const ARMED := preload("res://assets/tiles/bone_palace/plate_armed.png")
const SPIKE := preload("res://assets/tiles/bone_palace/spike.png")
const SIZE := 64.0
const SPIKE_H := 20
const RISE := 0.07
const SINK := 0.35

var armed := false
var delay := 0.8
var up_time := 2.0
var rest := 0.5
var on_fire := Callable()
var holes: Array = []
var state := IDLE
var t := 0.0
var h := 0.0
var _plate: Sprite2D
var _rows: Array = []


func setup(rows_parent: Node2D) -> void:
	_plate = Sprite2D.new()
	_plate.texture = PLATE
	_plate.centered = false
	add_child(_plate)
	var by_y := {}
	for hp: Array in holes:
		var y := float(hp[1])
		if not by_y.has(y):
			by_y[y] = []
		by_y[y].append(float(hp[0]))
	for y: float in by_y:
		var r := SpikeRow.new()
		r.trap = self
		r.xs = by_y[y]
		r.position = global_position + Vector2(0, y + 2.0)
		rows_parent.add_child(r)
		_rows.append(r)
	set_process(false)


func rect() -> Rect2:
	return Rect2(global_position, Vector2(SIZE, SIZE))


func set_armed(on: bool) -> void:
	armed = on
	if not on and state == PRIME:
		state = IDLE
		t = 0.0
		_plate.texture = PLATE
	if on:
		set_process(true)


func free_rows() -> void:
	for r in _rows:
		if is_instance_valid(r):
			r.queue_free()
	_rows.clear()


func _process(delta: float) -> void:
	t += delta
	match state:
		IDLE:
			if not armed:
				_plate.self_modulate = Color.WHITE
				if t >= 0.0:
					set_process(false)
				return
			var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
			_plate.self_modulate = Color(0.86 + 0.08 * pulse, 0.94 + 0.04 * pulse, 1.0 + 0.25 * pulse)
			var p := Combat.of(self).player
			if t >= 0.0 and p != null and not p.dead and rect().grow(-4.0).has_point(p.global_position):
				state = PRIME
				t = 0.0
				_plate.texture = ARMED
				SceneFeedback.of(self).play(&"spike_click", -2.0, 0.1)
		PRIME:
			_plate.self_modulate = Color(1.0, 0.9, 0.9) if int(t * 12.0) % 2 == 0 else Color.WHITE
			if t >= delay:
				state = UP
				t = 0.0
				_plate.self_modulate = Color.WHITE
				SceneFeedback.of(self).play(&"spike_thrust", 0.0, 0.08)
				if on_screen():
					FxLib.dust_ring(SceneFeedback.of(self), rect().get_center(), 10, 30.0, 70.0)
					SceneFeedback.of(self).shake(0.25)
				if on_fire.is_valid():
					on_fire.call(rect())
		UP:
			_set_h(minf(t / RISE, 1.0) * SPIKE_H)
			if t >= up_time:
				state = DOWN
				t = 0.0
				SceneFeedback.of(self).play(&"spike_retract", -6.0, 0.1)
		DOWN:
			_set_h((1.0 - minf(t / SINK, 1.0)) * SPIKE_H)
			if t >= SINK:
				state = IDLE
				t = - rest
				_plate.texture = PLATE
				_set_h(0.0)


func _set_h(v: float) -> void:
	v = roundf(v)
	if v == h:
		return
	h = v
	for r in _rows:
		if is_instance_valid(r):
			r.queue_redraw()


func on_screen() -> bool:
	var p := Combat.of(self).player
	if p == null:
		return false
	var d := rect().get_center() - p.global_position
	return absf(d.x) < Monster.SCREEN_HALF.x + 40.0 and absf(d.y) < Monster.SCREEN_HALF.y + 40.0


class SpikeRow extends Node2D:
	var trap: SpikeTrap
	var xs: Array = []

	func _draw() -> void:
		if not is_instance_valid(trap) or trap.h <= 0.0:
			return
		var hh := int(trap.h)
		for x: float in xs:
			draw_texture_rect_region(SpikeTrap.SPIKE, Rect2(roundf(x - 3.5), - hh, 7, hh), Rect2(0, 0, 7, hh))
