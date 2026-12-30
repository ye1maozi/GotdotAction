class_name Campfire
extends Node2D


const TEX_LIT := preload("res://assets/tiles/shared/act6_brazier_lit.png")
const TEX_COLD := preload("res://assets/tiles/shared/act6_brazier_cold.png")
const KILN_LIT := preload("res://assets/tiles/shared/act6_kiln_lit.png")
const KILN_COLD := preload("res://assets/tiles/shared/act6_kiln_cold.png")
const SPRING_TEX := preload("res://assets/tiles/shared/act6_spring.png")
const LIGHT_R := 170.0
const FIRE := Color(1.0, 0.62, 0.3)

var lit := false
var owned := false
var progress := 0.0
var statues: Array = []
var times_lit := 0
var big := false
var spring := false
var statue_n := -1
var takers_left := 2
var taker_t := 1.5
var doused := 0.0
var _light: LightSource
var _t := 0.0


func _ready() -> void:
	z_index = 0


func warm_r() -> float:
	return Frost.FIRE_WARM_R * (Frost.KILN_SCALE if big else (Frost.SPRING_SCALE if spring else 1.0))


func make_spring() -> void:
	spring = true
	lit = true
	owned = true
	progress = 1.0
	LightSource.attach(self, Color(0.55, 0.8, 0.9), 60.0, 0.5, 0.1, Vector2(0, -2))


func stand() -> Vector2:
	return global_position + Vector2(0, 18)


func light_up() -> void:
	lit = true
	progress = 1.0
	times_lit += 1
	_light = LightSource.attach(self, FIRE, LIGHT_R * (2.0 if big else 1.0), 1.0, 0.15, Vector2(0, -12 if big else -20))
	FxLib.glow(SceneFeedback.of(self), global_position + Vector2(0, -22), 40.0, Color(1.0, 0.6, 0.25))
	FxLib.sparks(SceneFeedback.of(self), global_position + Vector2(0, -24), Vector2.UP, 16)
	queue_redraw()


func extinguish() -> void:
	lit = false
	progress = 0.0
	if is_instance_valid(_light):
		_light.queue_free()
	_light = null
	FxLib.dust_ring(SceneFeedback.of(self), global_position + Vector2(0, -16), 8, 4.0, 30.0)
	queue_redraw()


func alive_statues() -> int:
	var n := 0
	for m in statues:
		if is_instance_valid(m) and not (m as Monster).dead:
			n += 1
	return n


func douse(seconds: float) -> void:
	if spring:
		return
	var was := doused > 0.0
	doused = maxf(doused, seconds)
	if not was:
		if lit:
			FxLib.dust_ring(SceneFeedback.of(self), global_position + Vector2(0, -16), 6, 4.0, 24.0)
		queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if doused > 0.0:
		doused = maxf(doused - delta, 0.0)
		if doused <= 0.0:
			queue_redraw()
	if is_instance_valid(_light):
		_light.energy = lerpf(_light.energy, 0.2 if doused > 0.0 else 1.0, minf(delta * 4.0, 1.0))
	if spring:
		queue_redraw()
		return
	if lit and doused > 0.0:
		if randf() < delta * 4.0:
			FxLib.dust(SceneFeedback.of(self), global_position + Vector2(randf_range(-6, 6), -20), 1, 3.0, Vector2.UP)
	elif lit and randf() < delta * (8.0 if big else 3.0):
		var top := Vector2(randf_range(-10, 10), -22) if big else Vector2(randf_range(-6, 6), -24)
		FxLib.sparks(SceneFeedback.of(self), global_position + top, Vector2.UP, 1, 0.4, Vector2(30.0, 70.0))
	if not lit or progress > 0.0:
		queue_redraw()


func _draw() -> void:
	if spring:
		_draw_spring()
		return
	var shown := lit and doused <= 0.0
	var tex := (KILN_LIT if shown else KILN_COLD) if big else (TEX_LIT if shown else TEX_COLD)
	draw_texture(tex, Vector2( - tex.get_width() * 0.5, - tex.get_height() + 6.0).round())
	if lit and doused > 0.0:
		var k := 0.5 + 0.5 * sin(_t * 5.0)
		for q in [Vector2(-2, -14), Vector2(0, -15), Vector2(2, -14), Vector2(-1, -13), Vector2(1, -13)]:
			draw_rect(Rect2(q + (Vector2(0, 6) if big else Vector2.ZERO), Vector2.ONE), Color(0.75, 0.2, 0.08, 0.5 + 0.4 * k))
	if not lit and progress > 0.0:
		PrimDraw.arc(self, Vector2(0, 4), 14.0, - PI * 0.5, - PI * 0.5 + TAU * progress, 24, Color(1.0, 0.7, 0.35, 0.9), 2.0)
	if lit and owned and doused <= 0.0:
		var k := 0.5 + 0.5 * sin(_t * 2.0)
		PrimDraw.arc(self, Vector2(0, 4), (30.0 if big else 20.0) + k * 2.0, 0.0, TAU, 32, Color(1.0, 0.7, 0.35, 0.35 + 0.3 * k), 1.0, Vector2(1.0, 0.42))


func _draw_spring() -> void:
	draw_texture(SPRING_TEX, Vector2( - SPRING_TEX.get_width() * 0.5, - SPRING_TEX.get_height() * 0.5).round())
	for i in 6:
		var u := fposmod(_t * 0.35 + i / 6.0, 1.0)
		var x := floorf(sin(_t * 1.3 + i * 2.1) * 3.0 + (i - 2.5) * 3.0)
		var y := floorf(-2.0 - u * 26.0)
		var s := 2.0 if u < 0.6 else 3.0
		draw_rect(Rect2(x, y, s, s), Color(0.9, 0.95, 1.0, 0.35 * (1.0 - u)))
