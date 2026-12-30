class_name GiantFireball
extends Node2D


const HEAD := 17.0

var start := Vector2.ZERO
var start_z := 180.0
var target := Vector2.ZERO
var flight := 1.6
var radius := 64.0
var on_land := Callable()

var _t := 0.0
var _sheet: FxSheet
var _light: FxLight
var _embers: FxBits
@onready var _haze := FxAtmos.make(SceneFeedback.of(self), Vector2.ZERO, false)
@onready var _glow := FxAtmos.make(SceneFeedback.of(self), Vector2.ZERO, true)


func _ready() -> void:
	_sheet = FxSheet.new()
	_sheet.texture = DemonFx.tex("p_demon_giant", 56, 32, 4)
	_sheet.frames = 4
	_sheet.loop = true
	_sheet.fps = 12.0
	add_child(_sheet)
	DemonFx.glow(self, 64.0, 0.7, 0.2)
	DemonFx.glow(self, 20.0, 0.55, 0.1, Vector2.ZERO, Color(1.0, 0.85, 0.6))
	_light = DemonFx.light(SceneFeedback.of(self), start, 80.0, 0.8, 0.0, FxLight.Mode.FOLLOW)
	_light.flicker = 0.2
	SceneFeedback.of(self).play(&"meteor_fall", 2.0, 0.0)
	_place(0.0)


func _ground(k: float) -> Vector2:
	return start.lerp(target, k)


func _place(k: float) -> void:
	var e := k * k * 0.4 + k * 0.6
	var g := _ground(e)
	var z := start_z * (1.0 - e)
	var at := g - Vector2(0, z)
	var d := (target - start) - Vector2(0, - start_z)
	var dir := d.normalized()
	_sheet.angle = dir.angle()
	_sheet.flip_y = dir.x < 0.0
	global_position = at.round()
	_sheet.position = ( - dir * HEAD).round()
	if is_instance_valid(_light):
		_light.global_position = g
		_light.radius = lerpf(80.0, 150.0, e)
		_light.energy = lerpf(0.8, 1.8, e)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	var k := clampf(_t / flight, 0.0, 1.0)
	if k >= 1.0:
		if is_instance_valid(_light):
			_light.stop()
		DemonFx.blast(SceneFeedback.of(self), target, radius)
		if on_land.is_valid():
			on_land.call(target)
		queue_free()
		return
	_place(k)
	_trail()


func _trail() -> void:
	var back := Vector2.from_angle(_sheet.angle + PI)
	var at := global_position
	if not is_instance_valid(_embers) or _embers.is_queued_for_deletion():
		_embers = FxBits.new()
		_embers.texture = DemonFx.tex("ember", 3, 3, 3)
		_embers.frames = 3
		_embers.drag = 1.8
		_embers.lift = 30.0
		Combat.of(self).add_air(_embers, Vector2.ZERO)
	for i in FxLib.n(SceneFeedback.of(self), 4):
		_embers.emit(at + back * randf_range(10.0, 30.0) + Vector2(randf_range(-8.0, 8.0), randf_range(-8.0, 8.0)),
			back * randf_range(30.0, 80.0) + Vector2(randf_range(-20.0, 20.0), randf_range(-20.0, 20.0)), randf_range(0.4, 0.8))
	for i in FxAtmos.n(SceneFeedback.of(self), 3):
		var p := at + back * randf_range(14.0, 34.0) + Vector2(randf_range(-6.0, 6.0), randf_range(-6.0, 6.0))
		_glow.add(FxAtmos.K.FLARE, p, back * randf_range(20.0, 50.0), randf_range(0.3, 0.5), randf_range(7.0, 10.0), randf_range(3.0, 5.0),
			FxAtmos.FIRE_FLARE_SOFT, 0.0, 0.0, 0.0, 0.0, 2.0)
	if FxAtmos.n(SceneFeedback.of(self), 2) > 0:
		var p := at + back * randf_range(30.0, 44.0)
		_haze.add(FxAtmos.K.PUFF, p, back * randf_range(10.0, 25.0), randf_range(1.2, 1.8) * FxArt.BITS_LINGER, 3.0, randf_range(7.0, 11.0),
			FxAtmos.FIRE_SMOKE, 0.04, 0.0, randf_range(2.0, 8.0), 3.0, 1.2, 1.0)


func _exit_tree() -> void:
	if is_instance_valid(_light):
		_light.stop()
