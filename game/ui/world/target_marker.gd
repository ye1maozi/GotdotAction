class_name TargetMarker
extends Node2D


var player: Player
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	if player == null or player.dead:
		return
	var target := player.current_target(Player.ACQUIRE_RANGE)
	if target == null:
		return
	var locked := target == player.locked_target
	var color := Color(1.0, 0.25, 0.2) if locked else Color(1.0, 0.9, 0.6, 0.85)
	var bounce := 1.0 if int(_t * 3.0) % 2 == 0 else 0.0
	var p := (target.global_position + Vector2(0, - target.body_height - 8.0 - bounce)).round()
	draw_rect(Rect2(p + Vector2(-2, -3), Vector2(5, 1)), color)
	draw_rect(Rect2(p + Vector2(-1, -2), Vector2(3, 1)), color)
	draw_rect(Rect2(p + Vector2(0, -1), Vector2(1, 1)), color)
	if locked:
		var f := target.global_position.round()
		var w := target.radius + 4.0

		draw_rect(Rect2(f + Vector2( - w, -3), Vector2(1, 7)), color)
		draw_rect(Rect2(f + Vector2( - w, -3), Vector2(3, 1)), color)
		draw_rect(Rect2(f + Vector2( - w, 3), Vector2(3, 1)), color)
		draw_rect(Rect2(f + Vector2(w, -3), Vector2(1, 7)), color)
		draw_rect(Rect2(f + Vector2(w - 2, -3), Vector2(3, 1)), color)
		draw_rect(Rect2(f + Vector2(w - 2, 3), Vector2(3, 1)), color)
