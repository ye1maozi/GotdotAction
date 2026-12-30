class_name FxNumber
extends Node2D


var text := "0"
var crit := false
var color := Color.WHITE
var life := 0.7
var _t := 0.0
var _vel := Vector2.ZERO


func _ready() -> void:
	_vel = Vector2(randf_range(-14.0, 14.0), -54.0)
	if crit:
		life = 1.0
		_vel.y = -64.0


func _process(delta: float) -> void:
	_t += delta
	_vel.y += 80.0 * delta
	position += _vel * delta
	queue_redraw()
	if _t >= life:
		queue_free()


func _draw() -> void:

	if life - _t < 0.2 and int(_t * 30.0) % 2 == 0:
		return
	var scale_px := 3 if _t < 0.06 else 2
	var c := color
	var shake := 0.0
	if crit:
		scale_px = 4 if _t < 0.1 else 3
		if _t < 0.06:
			c = Color.WHITE
		if _t < 0.2:
			shake = 1.0 if int(_t * 40.0) % 2 == 0 else -1.0
	var w := PixelFont.text_width(text, scale_px)
	PixelFont.draw(self, text, Vector2( - w / 2.0 + shake, -5.0 * scale_px).round(), scale_px, c)
