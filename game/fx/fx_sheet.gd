class_name FxSheet
extends Fx


var texture: Texture2D
var tint := Color.WHITE
var angle := 0.0
var flip_y := false
var flip_x := false
var reverse := false


static func spawn(scene_fx: SceneFeedback, tex: Texture2D, frame_count: int, pos: Vector2, ground := false, fps_override := 15.0, add := true, wait := 0.0) -> FxSheet:
	var fx := FxSheet.new()
	fx.texture = tex
	fx.frames = frame_count
	fx.fps = fps_override
	fx.additive = add
	fx.delay = wait
	if ground:
		FxLib.place(scene_fx, fx, pos, true)
	else:
		FxLib.place(scene_fx, fx, pos)
	return fx


func _draw() -> void:
	if texture == null:
		return
	var w := texture.get_width() / frames
	var h := texture.get_height()
	var f := frame % frames if loop else mini(frame, frames - 1)
	if reverse:
		f = frames - 1 - f
	var src := Rect2(w * f, 0, w, h)
	draw_set_transform(Vector2.ZERO, angle, Vector2(-1.0 if flip_x else 1.0, -1.0 if flip_y else 1.0))
	draw_texture_rect_region(texture, Rect2( - w / 2, - h / 2, w, h), src, tint)
	draw_set_transform(Vector2.ZERO)
