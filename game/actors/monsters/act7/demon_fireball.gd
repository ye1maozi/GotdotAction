class_name DemonFireball
extends Node2D


const UP := 300.0
const HEAD := 9.0

var from := Vector2.ZERO
var from_z := 70.0
var flight := 1.3
var radius := 28.0
var on_land := Callable()
var shake := 0.35

var _t := 0.0
var _ball: FxSheet
var _shadow: Texture2D
var _light: FxLight
var _prev := Vector2.INF
var _embers: FxBits
@onready var _haze := FxAtmos.make(SceneFeedback.of(self), Vector2.ZERO, false)
@onready var _glow := FxAtmos.make(SceneFeedback.of(self), Vector2.ZERO, true)


func _ready() -> void:
	z_index = 1
	_shadow = FxArt.tex("", "meteor_shadow", 48, 16, 4)
	var tg := FxTelegraph.new()
	tg.radius = radius
	tg.duration = flight
	Combat.of(self).add_ground(tg, global_position)
	_light = DemonFx.light(SceneFeedback.of(self), global_position, radius * 1.6, 1.2, flight, FxLight.Mode.GROW)
	_ball = FxSheet.new()
	_ball.texture = DemonFx.tex("p_demon_ball", 32, 20, 4)
	_ball.frames = 4
	_ball.loop = true
	_ball.fps = 15.0
	Combat.of(self).add_air(_ball, from - Vector2(0, from_z))
	DemonFx.glow(_ball, 36.0, 0.95, 0.15)
	DemonFx.glow(_ball, 11.0, 0.9, 0.1, Vector2.ZERO, Color(1.0, 0.85, 0.6))
	_place(0.0)


func _sky(k: float) -> Vector2:
	var g := from.lerp(global_position, smoothstep(0.12, 0.62, k))
	var z: float
	if k < 0.4:
		var u := 1.0 - k / 0.4
		z = lerpf(from_z, UP, 1.0 - u * u)
	else:
		var u := (k - 0.4) / 0.6
		z = UP * (1.0 - u * u)
	return g - Vector2(0, z)


func _place(k: float) -> Vector2:
	var at := _sky(k)
	if _prev != Vector2.INF and at.distance_squared_to(_prev) > 0.01:
		var dir := (at - _prev).normalized()
		_ball.angle = dir.angle()
		_ball.flip_y = dir.x < 0.0
		_ball.global_position = (at - dir * HEAD).round()
	else:
		_ball.global_position = at.round()
	_prev = at
	return at


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	var k := clampf(_t / flight, 0.0, 1.0)
	if k >= 1.0:
		_land()
		return
	var at := _place(k)
	_trail(at)
	queue_redraw()


func _trail(at: Vector2) -> void:
	var back := Vector2.from_angle(_ball.angle + PI)
	if not is_instance_valid(_embers) or _embers.is_queued_for_deletion():
		_embers = FxBits.new()
		_embers.texture = DemonFx.tex("ember", 3, 3, 3)
		_embers.frames = 3
		_embers.drag = 2.0
		_embers.lift = 40.0
		Combat.of(self).add_air(_embers, Vector2.ZERO)
	for i in FxLib.n(SceneFeedback.of(self), 2):
		_embers.emit(at + back * randf_range(6.0, 14.0) + Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0)),
			back * randf_range(20.0, 50.0) + Vector2(randf_range(-12.0, 12.0), 0.0), randf_range(0.3, 0.55))
	if FxAtmos.n(SceneFeedback.of(self), 1) > 0:
		var p := at + back * randf_range(8.0, 14.0)
		_glow.add(FxAtmos.K.FLARE, p, back * randf_range(10.0, 30.0), randf_range(0.2, 0.32), randf_range(4.0, 5.0), randf_range(1.5, 2.5),
			FxAtmos.FIRE_FLARE_SOFT, 0.0, 0.0, 0.0, 0.0, 2.0)
		if randf() < 0.6:
			_haze.add(FxAtmos.K.PUFF, p + back * 6.0, back * randf_range(5.0, 12.0), randf_range(0.9, 1.4) * FxArt.BITS_LINGER, 1.0,
				randf_range(4.0, 6.0), FxAtmos.FIRE_SMOKE, 0.04, 0.0, randf_range(2.0, 8.0), 3.0, 1.2, 1.0)


func _land() -> void:
	if is_instance_valid(_light):
		_light.stop()
	DemonFx.impact(SceneFeedback.of(self), global_position, radius, shake)
	if on_land.is_valid():
		on_land.call(global_position, radius)
	queue_free()


func _exit_tree() -> void:
	if is_instance_valid(_ball):
		_ball.queue_free()


func _draw() -> void:
	var k := clampf(_t / flight, 0.0, 1.0)
	if k < 0.45:
		return
	var f := mini(int((k - 0.45) / 0.55 * 4.0), 3)
	draw_texture_rect_region(_shadow, Rect2(-24, -8, 48, 16), Rect2(48 * f, 0, 48, 16))
