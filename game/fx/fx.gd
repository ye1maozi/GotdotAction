class_name Fx
extends Node2D


var fps := 15.0
var frames := 4
var loop := false
var additive := true
var follow: Node2D = null:
	set(v):
		follow = v
		_follows = v != null
var _follows := false
var follow_offset := Vector2.ZERO
var delay := 0.0
var time := 0.0
var frame := 0


var peak := -1
var peak_hold := 0.0
var tail := 1.0


func _ready() -> void:
	if additive:
		material = FxLib.add_mat()
	visible = delay <= 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if delay > 0.0:
		delay -= delta
		visible = delay <= 0.0
		return
	time += delta
	if _follows:
		if not is_instance_valid(follow) or not follow.is_inside_tree():
			queue_free()
			return
		global_position = follow.global_position + follow_offset
	var f := int(time * fps) if loop else frame_at(time)
	if f != frame:
		frame = f
		if not loop and frame >= frames:
			queue_free()
			return
		queue_redraw()
	_tick(delta)


func _tick(_delta: float) -> void:
	pass


func frame_at(t: float) -> int:
	var f := int(t * fps)
	if peak < 0 or f <= peak:
		return f
	var t0 := (peak + 1) / fps
	if t < t0 + peak_hold:
		return peak
	return peak + 1 + int((t - t0 - peak_hold) * fps / maxf(tail, 0.01))


func play_seconds() -> float:
	if peak < 0:
		return frames / fps
	return (peak + 1) / fps + peak_hold + maxi(frames - peak - 1, 0) * tail / fps


func progress() -> float:
	return clampf(float(frame) / maxf(frames - 1, 1), 0.0, 1.0)


static func pick(colors: Array, p: float) -> Color:
	var i := clampi(int(p * colors.size()), 0, colors.size() - 1)
	return colors[i]
