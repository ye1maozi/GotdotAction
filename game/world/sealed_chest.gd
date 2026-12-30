class_name SealedChest
extends Node2D


const TEX := preload("res://assets/tiles/shared/prop_chest.png")
const W := 32.0
const H := 32.0
const TINT := Color(1.0, 0.62, 0.62)
const RED := Color(0.85, 0.16, 0.12)

var ilvl := 1
var _t := 0.0


func _ready() -> void:
	LightSource.attach(self, RED, 60.0, 0.7, 0.15, Vector2(0, -12))
	var l := UiKit.label("封印宝箱", 9, Color(1.0, 0.55, 0.45))
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(60, 12)
	l.position = Vector2(-30, - H - 14)
	add_child(l)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func rect() -> Rect2:
	return Rect2(global_position + Vector2( - W * 0.5, - H), Vector2(W, H + 4.0))


func stand() -> Vector2:
	return global_position + Vector2(0, 14)


func open() -> void:
	FxLib.glow(SceneFeedback.of(self), global_position + Vector2(0, -12), 40.0, Color(1.0, 0.5, 0.35))
	FxLib.sparks(SceneFeedback.of(self), global_position + Vector2(0, -10), Vector2.UP, 22)
	FxLib.dust_ring(SceneFeedback.of(self), global_position, 12, 20.0, 60.0)
	queue_free()


func _draw() -> void:
	var k := 0.5 + 0.5 * sin(_t * 2.4)
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1.0, 0.42))
	draw_arc(Vector2.ZERO, 16.0 + k * 2.0, 0.0, TAU, 32, Color(RED, 0.35 + 0.35 * k), 1.0)
	draw_arc(Vector2.ZERO, 11.0, 0.0, TAU, 32, Color(0.6, 0.08, 0.06, 0.3), 1.0)
	draw_set_transform(Vector2.ZERO)
	draw_texture(TEX, Vector2( - W * 0.5, - H), TINT)
	for i in 3:
		var u := fmod(_t * 0.5 + i / 3.0, 1.0)
		var x := sin(_t * 1.7 + i * 2.1) * 7.0
		draw_rect(Rect2(Vector2(x, -8.0 - u * 26.0).round(), Vector2.ONE), Color(1.0, 0.35, 0.25, 1.0 - u))
