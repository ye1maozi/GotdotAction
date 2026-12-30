class_name FxScatter
extends Fx


var texture: Texture2D
var items: Array = []
var _end := 0.0


func add(at: Vector2, wait := 0.0, flip := false, angle := 0.0, flip_v := false) -> void:
	items.append([at.round(), wait, Vector2(-1.0 if flip else 1.0, -1.0 if flip_v else 1.0), angle])
	_end = maxf(_end, wait)


func _ready() -> void:
	loop = true
	items.sort_custom( func(a, b): return a[0].y < b[0].y)
	super ()


func _tick(_delta: float) -> void:
	if time >= _end + play_seconds():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if texture == null:
		return
	var w := texture.get_width() / frames
	var h := texture.get_height()
	for it in items:
		var tt := time - float(it[1])
		if tt < 0.0:
			continue
		var f := frame_at(tt)
		if f >= frames:
			continue
		draw_set_transform(it[0], it[3], it[2])
		draw_texture_rect_region(texture, Rect2( - w / 2, - h / 2, w, h), Rect2(w * f, 0, w, h))
	draw_set_transform(Vector2.ZERO)
