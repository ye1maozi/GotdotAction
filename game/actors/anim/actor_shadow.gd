class_name ActorShadow
extends Node2D


var width := 14.0
var lift := 0.0:
	set(v):
		if v != lift:
			lift = v
			queue_redraw()


func _draw() -> void:
	var a := roundf(width * 0.5 * clampf(1.0 - lift / 80.0, 0.5, 1.0))
	var b := maxf(roundf(a * 0.4), 1.0)
	var color := Color(0, 0, 0, 0.35)
	for y in range( - int(b), int(b) + 1):
		var hw := roundf(a * sqrt(maxf(1.0 - float(y * y) / (b * b), 0.0)))
		if hw > 0.0:
			draw_rect(Rect2( - hw, y, hw * 2.0, 1.0), color)
