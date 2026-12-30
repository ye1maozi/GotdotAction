class_name BoneStorm
extends Node2D


const SOUL := Color(0.45, 0.75, 1.0)
const SOUL_HI := Color(0.85, 0.95, 1.0)
const SOUL_DARK := Color(0.06, 0.1, 0.26)
const TEX := preload("res://assets/placeholder/monsters/act7/king_bones.png")
const FW := 13
const FH := 9
const HEIGHT := 26.0
const HIT_R := 6.0
const HIT_GAP := 0.6
const LIFE := 6.0
const SWIRL_N := 12

var bones: Array = []
var bounds := Rect2()
var on_hit := Callable()
var closed := false
var swirl_at := Vector2.INF
var swirl_k := 0.0
var height := HEIGHT
var life := LIFE
var on_enemy := Callable()
var _targets: Array = []
var _done := {}
var _hit_at := {}
var _t := 0.0
var _crack_t := 0.0
var _shadows: Shadows


func _ready() -> void:
	_shadows = Shadows.new()
	_shadows.owner_storm = self
	Combat.of(self).add_ground(_shadows, Vector2.ZERO)


func wave(center: Vector2, count: int, speed: float, phase := 0.0) -> void:
	for i in count:
		var d := Vector2.from_angle(phase + TAU * i / count)
		bones.append([center + d * 18.0, d * speed * randf_range(0.94, 1.06), 0.0, randf_range(-14.0, 14.0), randi() % 2])


func close() -> void:
	closed = true
	swirl_at = Vector2.INF


func aim_at(center: Vector2, reach: float) -> void:
	_targets.clear()
	for a in Combat.of(self).in_circle(center, reach):
		if Combat.of(self).awake(a):
			_targets.append(a)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	_crack_t -= delta
	var pal := Combat.of(self).bone_palace
	var i := bones.size() - 1
	while i >= 0:
		var b: Array = bones[i]
		b[0] += b[1] * delta
		b[2] += delta
		if b[2] > life:
			if on_enemy.is_valid():
				_shatter(b[0])
			bones.remove_at(i)
		elif bounds.has_area() and not bounds.has_point(b[0]):
			_shatter(b[0])
			bones.remove_at(i)
		elif pal != null and pal.blocked(b[0]):
			_shatter(b[0])
			bones.remove_at(i)
		i -= 1
	if on_hit.is_valid() and not bones.is_empty():
		_collide()
	if on_enemy.is_valid() and not bones.is_empty():
		_strike()
	if closed and bones.is_empty():
		queue_free()
		return
	queue_redraw()
	_shadows.queue_redraw()


func _shatter(at: Vector2) -> void:
	if Combat.of(self).player == null:
		return
	var d := at - Combat.of(self).player.global_position
	if absf(d.x) > Monster.SCREEN_HALF.x or absf(d.y) > Monster.SCREEN_HALF.y:
		return
	FxArt.chunks(SceneFeedback.of(self), at + Vector2(0, - height * 0.5), "bone", 2, Vector2(30.0, 80.0), Vector2(40.0, 90.0), Vector2(0.4, 0.6))
	if _crack_t <= 0.0:
		_crack_t = 0.09
		SceneFeedback.of(self).play(&"bone_clatter", -8.0, 0.15)


func _collide() -> void:
	var now := _t
	for f: Actor in Combat.of(self).friends():
		if f.dead:
			continue
		var id := f.get_instance_id()
		if now < float(_hit_at.get(id, -1.0)):
			continue
		var r := f.radius + HIT_R
		var i := bones.size() - 1
		while i >= 0:
			var g: Vector2 = bones[i][0]
			if g.distance_squared_to(f.global_position) <= r * r:
				var b: Array = bones[i]
				FxArt.chunks(SceneFeedback.of(self), g + Vector2(0, - height), "bone", 4, Vector2(40.0, 110.0), Vector2(50.0, 110.0), Vector2(0.4, 0.7))
				bones.remove_at(i)
				_hit_at[id] = now + HIT_GAP
				f.knockback(b[1], 10.0)
				on_hit.call(f)
				break
			i -= 1


func _strike() -> void:
	for t in _targets:
		if not is_instance_valid(t):
			continue
		var e := t as Actor
		if e == null or e.dead:
			continue
		var id := e.get_instance_id()
		if _done.has(id):
			continue
		var r := e.radius + HIT_R
		for b: Array in bones:
			var g: Vector2 = b[0]
			if g.distance_squared_to(e.global_position) <= r * r:
				_done[id] = true
				FxArt.chunks(SceneFeedback.of(self), g + Vector2(0, - height), "bone", 2, Vector2(30.0, 90.0), Vector2(40.0, 90.0), Vector2(0.3, 0.5))
				on_enemy.call(e, (b[1] as Vector2).normalized())
				break


func _exit_tree() -> void:
	if is_instance_valid(_shadows):
		_shadows.queue_free()


func _draw() -> void:
	for b: Array in bones:
		var p: Vector2 = (b[0] as Vector2) - Vector2(0, height)
		draw_set_transform(p.round(), (b[2] as float) * (b[3] as float) + (b[1] as Vector2).angle())
		draw_texture_rect_region(TEX, Rect2( - FW * 0.5, - FH * 0.5, FW, FH), Rect2(FW * int(b[4]), 0, FW, FH))
	if swirl_at != Vector2.INF:
		var k := clampf(swirl_k, 0.0, 1.0)
		for j in SWIRL_N:
			var a := _t * (2.0 + 7.0 * k) + TAU * j / SWIRL_N
			var r := 22.0 + 16.0 * k + 4.0 * sin(_t * 5.0 + j)
			var h := 4.0 + 46.0 * k * (0.6 + 0.4 * sin(j * 1.7))
			var p := swirl_at + Vector2(cos(a) * r, sin(a) * r * 0.5 - h)
			draw_set_transform(p.round(), a * 1.5 + j)
			draw_texture_rect_region(TEX, Rect2( - FW * 0.5, - FH * 0.5, FW, FH), Rect2(FW * (j % 2), 0, FW, FH))
	draw_set_transform(Vector2.ZERO)


class Shadows extends Node2D:
	var owner_storm: BoneStorm

	func _draw() -> void:
		if not is_instance_valid(owner_storm):
			return
		for b: Array in owner_storm.bones:
			var p: Vector2 = (b[0] as Vector2).round()
			draw_rect(Rect2(p + Vector2(-4, -1), Vector2(8, 2)), Color(0, 0, 0, 0.32))
		if owner_storm.swirl_at != Vector2.INF:
			var k := clampf(owner_storm.swirl_k, 0.0, 1.0)
			PrimDraw.disc(self, owner_storm.swirl_at, 30.0 + 16.0 * k, Color(0, 0, 0, 0.18 + 0.12 * k), Vector2(1.0, 0.5), 24)
