class_name FxBolt
extends Node2D


const STEP := 13.0
const SHAPES := 3

var from_node: Node2D = null
var from_offset := Vector2.ZERO
var from_pos := Vector2.ZERO
var to_node: Node2D = null
var to_offset := Vector2.ZERO
var to_pos := Vector2.ZERO
var duration := 0.2
var texture: Texture2D
var _t := 0.0
var _tick := -1
var _rng := RandomNumberGenerator.new()
var _seed := 0


static func link(scene_fx: SceneFeedback, from: Variant, from_off: Vector2, to: Variant, seconds: float, r := "light") -> FxBolt:
	var b := FxBolt.new()
	if from is Node2D:
		b.from_node = from
		b.from_offset = from_off
	else:
		b.from_pos = Vector2(from) + from_off
	if to is Node2D:
		b.to_node = to
		b.to_offset = Vector2(0, - (to as Actor).body_height * 0.5) if to is Actor else Vector2.ZERO
	else:
		b.to_pos = to
	b.duration = seconds * FxArt.BOLT_LINGER
	b.texture = FxArt.tex(r, "bolt", 16, 9, 6)
	FxLib.place(scene_fx, b, Vector2.ZERO)
	return b


func _ready() -> void:
	material = FxLib.add_mat()
	_seed = randi()


func _process(delta: float) -> void:
	_t += delta
	if _t >= duration or (from_node != null and not is_instance_valid(from_node))\
	or (to_node != null and not is_instance_valid(to_node)):
		queue_free()
		return
	var k := int(_t * 20.0)
	if k != _tick:
		_tick = k
		queue_redraw()


func _draw() -> void:
	if texture == null:
		return
	var a := (from_node.global_position + from_offset if from_node != null else from_pos) - global_position
	var b := (to_node.global_position + to_offset if to_node != null else to_pos) - global_position
	var d := b - a
	var n := maxi(int(ceil(d.length() / STEP)), 1)
	var ang := d.angle()
	var dim := 1 if _t > duration * 0.6 else 0
	_rng.seed = _seed + _tick
	for i in n:
		var p := a + d * ((i + 0.5) / n)
		var shape := _rng.randi() % SHAPES
		draw_set_transform(p.round(), ang, Vector2(1, -1 if _rng.randi() % 2 == 0 else 1))
		draw_texture_rect_region(texture, Rect2(-8, -4, 16, 9), Rect2((shape * 2 + dim) * 16, 0, 16, 9))
	draw_set_transform(Vector2.ZERO)
