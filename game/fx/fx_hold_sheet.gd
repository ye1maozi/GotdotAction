class_name FxHoldSheet
extends FxSheet


var loop_from := 0
var loop_to := 0
var loop_fps := 0.0
var hold := 0.0
var _released := -1.0


func release() -> void:
	if _released < 0.0:
		_released = time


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
	if hold > 0.0 and _released < 0.0 and time >= hold:
		release()
	var f: int
	var intro := loop_from / fps
	if _released < 0.0:
		if time < intro:
			f = int(time * fps)
		else:
			var lf := loop_fps if loop_fps > 0.0 else fps
			f = loop_from + int((time - intro) * lf) % (loop_to - loop_from + 1)
	else:
		f = loop_to + 1 + int((time - _released) * fps)
		if f >= frames:
			queue_free()
			return
	if f != frame:
		frame = f
		queue_redraw()
