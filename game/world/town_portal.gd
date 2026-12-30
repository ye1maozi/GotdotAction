class_name TownPortal
extends Node2D


const W := 14.0
const H := 30.0
const OPEN_TIME := 0.4
const LAYERS_RED := [[1.0, Color(1.0, 0.25, 0.15, 0.35)], [0.78, Color(0.85, 0.08, 0.06, 0.45)], [0.5, Color(0.25, 0.0, 0.02, 0.5)]]
const LAYERS_BLUE := [[1.0, Color(0.35, 0.7, 1.0, 0.35)], [0.78, Color(0.1, 0.35, 0.95, 0.45)], [0.5, Color(0.0, 0.04, 0.25, 0.5)]]

var clear := false
var _t := 0.0
var _sparks: Array = []
var _foot: SoftGlow


func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	for i in 10:
		_sparks.append([randf() * TAU, randf(), randf_range(0.4, 0.8)])


func _process(delta: float) -> void:
	_t += delta
	for s in _sparks:
		s[1] += s[2] * delta
		if s[1] > 1.0:
			s[1] = 0.0
			s[0] = randf() * TAU
	queue_redraw()


func _draw() -> void:
	var open := clampf(_t / OPEN_TIME, 0.0, 1.0)
	var pulse := 1.0 + sin(_t * 5.0) * 0.06
	var c := Vector2(0, - H)

	if _foot == null:
		_foot = SoftGlow.new()
		_foot.squash = 0.35
		_foot.show_behind_parent = true
		add_child(_foot)
	_foot.color = Color(0.2, 0.5, 1.0) if clear else Color(0.9, 0.15, 0.1)
	_foot.radius = W * 1.6 * open
	_foot.strength = 0.3
	_foot.queue_redraw()

	var layers: Array = LAYERS_BLUE if clear else LAYERS_RED
	for l in layers:
		draw_set_transform(c, 0.0, Vector2(W * open * l[0] * pulse, H * l[0]))
		draw_circle(Vector2.ZERO, 1.0, l[1])
	draw_set_transform(Vector2.ZERO)

	for s in _sparks:
		var y := lerpf(0.0, - H * 2.0, s[1])
		var x := cos(s[0]) * W * open * sin(PI * s[1]) * 1.1
		draw_rect(Rect2(Vector2(x, y).round(), Vector2(1, 1)), Color(0.6, 0.85, 1.0, 0.8 * (1.0 - s[1])) if clear else Color(1.0, 0.6, 0.4, 0.8 * (1.0 - s[1])))
