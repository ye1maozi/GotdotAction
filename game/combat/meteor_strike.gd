class_name MeteorStrike
extends Node2D


const FROM := Vector2(84.0, -168.0)
const ROCK_IN_TAIL := Vector2(9, 39)

var delay := 1.2
var radius := 56.0
var on_land := Callable()

var _t := 0.0
var _landed := false
var _shadow: Texture2D
var _tail: FxSheet
var _rock: FxSheet
var _light: FxLight
var _embers: FxBits
@onready var _haze := FxAtmos.make(SceneFeedback.of(self), Vector2.ZERO, false)
@onready var _glow := FxAtmos.make(SceneFeedback.of(self), Vector2.ZERO, true)


func _ready() -> void:
	z_index = 1
	_shadow = FxArt.tex("", "meteor_shadow", 48, 16, 4)
	_light = FxArt.grow(SceneFeedback.of(self), global_position, "fire", radius * 1.6, 1.3, delay)
	_tail = _sky(FxArt.tex("fire", "p_meteor", 32, 48, 4), 4, true, 15.0)
	_rock = _sky(FxArt.tex("", "meteor_rock", 16, 16, 4), 4, false, 10.0)
	_place(0.0)


func _sky(t: Texture2D, n: int, add: bool, fps: float) -> FxSheet:
	var s := FxSheet.new()
	s.texture = t
	s.frames = n
	s.loop = true
	s.fps = fps
	s.additive = add
	Combat.of(self).add_air(s, global_position + FROM)
	return s


func _place(k: float) -> Vector2:
	var at := global_position + FROM.lerp(Vector2(0, -6), k * k)
	_rock.global_position = at.round()
	_tail.global_position = (at + Vector2(16, 24) - ROCK_IN_TAIL).round()
	return at


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if _t >= delay:
		if not _landed:
			_landed = true
			_land()
		queue_free()
		return
	var at := _place(clampf(_t / delay, 0.0, 1.0))
	if not is_instance_valid(_embers) or _embers.is_queued_for_deletion():
		_embers = FxBits.new()
		_embers.texture = FxArt.tex("fire", "ember", 3, 3, 3)
		_embers.frames = 3
		_embers.drag = 2.0
		_embers.lift = 40.0
		Combat.of(self).add_air(_embers, Vector2.ZERO)
	var back := FROM.normalized()
	for i in FxLib.n(SceneFeedback.of(self), 3):
		_embers.emit(at + back * randf_range(4.0, 12.0) + Vector2(randf_range(-5.0, 5.0), randf_range(-5.0, 5.0)),
			back * randf_range(20.0, 60.0) + Vector2(randf_range(-15.0, 15.0), 0.0), randf_range(0.3, 0.6))
	for i in FxAtmos.n(SceneFeedback.of(self), 2):
		var p := at + back * randf_range(6.0, 16.0) + Vector2(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0))
		_glow.add(FxAtmos.K.FLARE, p, back * randf_range(10.0, 30.0), randf_range(0.25, 0.4), randf_range(4.0, 6.0), randf_range(2.0, 3.0),
			FxAtmos.FIRE_FLARE_SOFT, 0.0, 0.0, 0.0, 0.0, 2.0)
		_haze.add(FxAtmos.K.PUFF, p + back * 8.0, back * randf_range(5.0, 15.0), randf_range(1.0, 1.6) * FxArt.BITS_LINGER, 2.0, randf_range(5.0, 8.0),
			FxAtmos.FIRE_SMOKE, 0.05, 0.0, randf_range(2.0, 8.0), 3.0, 1.2, 1.0)
	queue_redraw()


func _exit_tree() -> void:
	for s in [_tail, _rock]:
		if is_instance_valid(s):
			s.queue_free()


func _land() -> void:
	if is_instance_valid(_light):
		_light.stop()
	FxArt.meteor_impact(SceneFeedback.of(self), global_position, radius)
	FxSpell.feel(SceneFeedback.of(self), 2, Vector2.DOWN, "fire")
	SceneFeedback.of(self).play(&"meteor_impact", 0.0, 0.05)
	Combat.of(self).smash_circle(global_position, radius)
	if on_land.is_valid():
		on_land.call(global_position, radius)


func _draw() -> void:
	if _shadow == null:
		return
	var f := mini(int(clampf(_t / delay, 0.0, 1.0) * 4.0), 3)
	draw_texture_rect_region(_shadow, Rect2(-24, -8, 48, 16), Rect2(48 * f, 0, 48, 16))
