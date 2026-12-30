class_name FxBeam
extends Node2D


var from_node: Node2D
var from_offset := Vector2.ZERO
var to_node: Node2D
var to_offset := Vector2.ZERO
var to_pos := Vector2.ZERO
var duration := 1.0
var color := Color(0.9, 0.2, 0.2)
var core := Color(1.0, 0.75, 0.7)

var _t := 0.0
var _jag := 0.0
var _pts := PackedVector2Array()


static func link(scene_fx: SceneFeedback, from: Node2D, from_off: Vector2, to: Variant, seconds: float, col: Color, core_col: Color) -> FxBeam:
	var b := FxBeam.new()
	b.from_node = from
	b.from_offset = from_off
	if to is Node2D:
		b.to_node = to
	else:
		b.to_pos = to
	b.duration = seconds
	b.color = col
	b.core = core_col
	FxLib.place(scene_fx, b, Vector2.ZERO)
	return b


func _ready() -> void:
	material = FxLib.add_mat()


func _process(delta: float) -> void:
	_t += delta
	if _t >= duration or not is_instance_valid(from_node) or (to_node != null and not is_instance_valid(to_node)):
		queue_free()
		return
	_jag -= delta
	if _jag <= 0.0:
		_jag = 0.05
		var a := from_node.global_position + from_offset
		var b := (to_node.global_position + to_offset) if to_node != null else to_pos
		var n := maxi(int(a.distance_to(b) / 8.0), 2)
		var side := (b - a).normalized().orthogonal()
		_pts = PackedVector2Array()
		for i in n + 1:
			var u := float(i) / n
			var off := 0.0 if i == 0 or i == n else randf_range(-2.5, 2.5)
			_pts.append((a.lerp(b, u) + side * off).round())
	queue_redraw()


func _draw() -> void:
	if _pts.size() < 2:
		return
	draw_polyline(_pts, Color(color, 0.6), 3.0)
	draw_polyline(_pts, core, 1.0)
