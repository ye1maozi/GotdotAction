class_name FxRingSheet
extends Fx


var texture: Texture2D
var r0 := 6.0
var r1 := 48.0
var squash := 0.5
var count := 0
var inward := false
var arc_from := 0.0
var arc_to := TAU


static func flat_angle(dir: Vector2, squash_k := 0.5) -> float:
	return atan2(dir.y / squash_k, dir.x)


func _draw() -> void:
	if texture == null:
		return
	var w := texture.get_width() / frames
	var h := texture.get_height()
	var k := float(mini(frame, frames - 1)) / maxf(frames - 1, 1)
	k = 1.0 - (1.0 - k) * (1.0 - k)
	if inward:
		k = 1.0 - k
	var r := lerpf(r0, r1, k)
	var span := arc_to - arc_from
	var n := count if count > 0 else clampi(int(span * r * 0.75 / (w * 0.7)), 3 if span < TAU else 6, 48)
	var src := Rect2(w * mini(frame, frames - 1), 0, w, h)
	for i in n:
		var a := arc_from + span * i / n if span >= TAU else arc_from + span * (i + 0.5) / n
		var pt := Vector2(cos(a) * r, sin(a) * r * squash)
		var tangent := Vector2( - sin(a) * r, cos(a) * r * squash).angle()
		draw_set_transform(pt.round(), tangent, Vector2.ONE)
		draw_texture_rect_region(texture, Rect2( - w / 2, - h / 2, w, h), src)
	draw_set_transform(Vector2.ZERO)
