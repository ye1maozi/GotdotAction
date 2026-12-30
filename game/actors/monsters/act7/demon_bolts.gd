class_name DemonBolts
extends Node2D


const HEIGHT := 18.0
const HEAD := 4.0
const LIFE := 7.0
const GLOW_R := 12.0
const HIT_R := 5.0

var bolts: Array = []
var bounds := Rect2()
var on_hit := Callable()
var closed := false
var _tex: Texture2D
var _glow: Glow
var _shadows: Shadows
var _t := 0.0


func _ready() -> void:
	material = FxLib.add_mat()
	_tex = DemonFx.tex("p_demon_bolt", 16, 10, 4)
	_glow = Glow.new()
	_glow.owner_bolts = self
	_glow.show_behind_parent = true
	add_child(_glow)
	_shadows = Shadows.new()
	_shadows.owner_bolts = self
	Combat.of(self).add_ground(_shadows, Vector2.ZERO)


func ring(center: Vector2, count: int, speed: float, phase := 0.0) -> void:
	for i in count:
		var d := Vector2.from_angle(phase + TAU * i / count)
		bolts.append([center + d * 10.0, d * speed, randf() * 0.25])


func close() -> void:
	closed = true


func pop(i: int) -> void:
	var b: Array = bolts[i]
	FxArt.sheet(SceneFeedback.of(self), DemonFx.tex("burst_s", 32, 32, 5), 5, b[0] + Vector2(0, - HEIGHT), false, 18.0)
	bolts.remove_at(i)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	var i := bolts.size() - 1
	while i >= 0:
		var b: Array = bolts[i]
		b[0] += b[1] * delta
		b[2] += delta
		if b[2] > LIFE or (bounds.has_area() and not bounds.has_point(b[0])):
			bolts.remove_at(i)
		i -= 1
	if on_hit.is_valid() and not bolts.is_empty():
		_collide()
	if closed and bolts.is_empty():
		queue_free()
		return
	queue_redraw()
	_glow.queue_redraw()
	_shadows.queue_redraw()


func _collide() -> void:
	var fs := Combat.of(self).friends()
	var i := bolts.size() - 1
	while i >= 0:
		var g: Vector2 = bolts[i][0]
		for f: Actor in fs:
			if f.dead:
				continue
			var r := f.radius + HIT_R
			if g.distance_squared_to(f.global_position) <= r * r:
				pop(i)
				on_hit.call(f)
				break
		i -= 1


func _exit_tree() -> void:
	if is_instance_valid(_shadows):
		_shadows.queue_free()


func _draw() -> void:
	for b: Array in bolts:
		var f := int((b[2] + _t) * 15.0) % 4
		var v: Vector2 = b[1]
		draw_set_transform((b[0] as Vector2) - Vector2(0, HEIGHT), v.angle(), Vector2(1.0, -1.0 if v.x < 0.0 else 1.0))
		draw_texture_rect_region(_tex, Rect2(-8.0 - HEAD, -5.0, 16.0, 10.0), Rect2(16 * f, 0, 16, 10))
	draw_set_transform(Vector2.ZERO)


class Glow extends Node2D:
	var owner_bolts: DemonBolts

	func _ready() -> void:
		material = SoftGlow.material_shared()

	func _draw() -> void:
		var t := owner_bolts._t
		for b: Array in owner_bolts.bolts:
			var k := 1.0 + sin(t * 23.0 + b[2] * 9.0) * 0.12
			SoftGlow.paint(self, (b[0] as Vector2) - Vector2(0, DemonBolts.HEIGHT), DemonBolts.GLOW_R * k, 1.0, DemonFx.GLOW, 0.7 * k)


class Shadows extends Node2D:
	var owner_bolts: DemonBolts

	func _draw() -> void:
		if not is_instance_valid(owner_bolts):
			return
		for b: Array in owner_bolts.bolts:
			var p: Vector2 = (b[0] as Vector2).round()
			draw_rect(Rect2(p + Vector2(-3, -1), Vector2(6, 2)), Color(0, 0, 0, 0.35))
			draw_rect(Rect2(p + Vector2(-2, -2), Vector2(4, 4)), Color(0, 0, 0, 0.35))
