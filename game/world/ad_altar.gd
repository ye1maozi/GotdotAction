class_name AdAltar
extends Node2D


const TEX := preload("res://assets/tiles/shared/prop_shrine.png")
const W := 32.0
const H := 64.0
const RED := Color(0.85, 0.16, 0.12)

var _t := 0.0
var _flash := 0.0


func _ready() -> void:
	LightSource.attach(self, RED, 80.0, 0.8, 0.15, Vector2(0, -30))


func _process(delta: float) -> void:
	_t += delta
	_flash = maxf(0.0, _flash - delta)
	queue_redraw()


func rect() -> Rect2:
	return Rect2(global_position + Vector2( - W * 0.5, - H), Vector2(W, H + 4.0))


func stand() -> Vector2:
	return global_position + Vector2(0, 14)


func bless() -> void:
	_flash = 0.8
	FxLib.glow(SceneFeedback.of(self), global_position + Vector2(0, -30), 34.0, Color(1.0, 0.45, 0.3))
	FxLib.sparks(SceneFeedback.of(self), global_position + Vector2(0, -24), Vector2.UP, 18)


func _draw() -> void:
	if Combat.session_of(self).offers.left_today(&"altar") != 0 or _flash > 0.0:
		var k := 0.5 + 0.5 * sin(_t * 2.4) + _flash
		draw_set_transform(Vector2(0, 2), 0.0, Vector2(1.0, 0.42))
		draw_arc(Vector2.ZERO, 17.0 + k * 2.0, 0.0, TAU, 32, Color(RED, 0.35 + 0.35 * k), 1.0)
		draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 32, Color(0.6, 0.08, 0.06, 0.3), 1.0)
		draw_set_transform(Vector2.ZERO)
	draw_texture(TEX, Vector2( - W * 0.5, - H))
	if Combat.session_of(self).offers.left_today(&"altar") != 0:
		for i in 3:
			var u := fmod(_t * 0.5 + i / 3.0, 1.0)
			var x := sin(_t * 1.7 + i * 2.1) * 6.0
			draw_rect(Rect2(Vector2(x, -10.0 - u * 34.0).round(), Vector2.ONE), Color(1.0, 0.35, 0.25, 1.0 - u))
