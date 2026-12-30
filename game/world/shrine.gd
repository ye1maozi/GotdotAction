class_name Shrine
extends Node2D


const RADIUS := 30.0
const DURATION := 120.0

const KINDS := {
	&"exp": {"name": "经验神龛", "short": "经", "color": Color(0.35, 0.75, 0.35), "desc": "获得的经验 +50%"},
	&"mf": {"name": "寻宝神龛", "short": "宝", "color": Color(0.85, 0.65, 0.2), "desc": "寻宝 +100%"},
	&"damage": {"name": "力量神龛", "short": "力", "color": Color(0.75, 0.2, 0.15), "desc": "伤害 +30%"},
	&"speed": {"name": "迅捷神龛", "short": "速", "color": Color(0.3, 0.55, 0.9), "desc": "移动速度 +30%"},
}

var used := false
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	if not used:
		queue_redraw()


static func roll(rng: RandomNumberGenerator) -> StringName:
	var keys := KINDS.keys()
	return keys[rng.randi_range(0, keys.size() - 1)]


func use() -> void:
	used = true
	FxLib.glow(SceneFeedback.of(self), global_position + Vector2(0, -20), 26.0, Color(1.0, 0.85, 0.45))
	FxLib.sparks(SceneFeedback.of(self), global_position + Vector2(0, -16), Vector2.UP, 16)
	queue_redraw()


func _draw() -> void:
	if used:
		return
	var k := 0.5 + 0.5 * sin(_t * 3.0)
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1.0, 0.42))
	draw_arc(Vector2.ZERO, 16.0 + k * 2.0, 0.0, TAU, 32, Color(1.0, 0.82, 0.4, 0.4 + 0.4 * k), 1.0)
	draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 32, Color(1.0, 0.7, 0.3, 0.25), 1.0)
	draw_set_transform(Vector2.ZERO)

	for i in 3:
		var u := fmod(_t * 0.6 + i / 3.0, 1.0)
		var x := sin(_t * 2.0 + i * 2.1) * 6.0
		draw_rect(Rect2(Vector2(x, -4.0 - u * 30.0).round(), Vector2.ONE), Color(1.0, 0.9, 0.55, 1.0 - u))
