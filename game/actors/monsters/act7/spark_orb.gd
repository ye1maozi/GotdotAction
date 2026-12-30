class_name SparkOrb
extends Node2D


const HEIGHT := 16.0

var light_radius := 110.0
var _t := 0.0
var _sheet: FxSheet
var _halo: SoftGlow
var _core: SoftGlow
var _light: FxLight
var _sparks: FxBits
@onready var _air := FxAtmos.make(SceneFeedback.of(self), Vector2.ZERO, true)
var _spark_t := 0.0
var _gone := false


func _ready() -> void:
	_sheet = FxSheet.new()
	_sheet.texture = DemonFx.tex("spark_orb", 25, 25, 4, "ember")
	_sheet.frames = 4
	_sheet.loop = true
	_sheet.fps = 10.0
	_sheet.position = Vector2(0, - HEIGHT)
	add_child(_sheet)
	_halo = DemonFx.glow(self, 46.0, 0.55, 0.0, Vector2(0, - HEIGHT), DemonFx.ORB)
	_core = DemonFx.glow(self, 14.0, 0.9, 0.0, Vector2(0, - HEIGHT), Color(1.0, 0.95, 0.8))
	_light = DemonFx.light(SceneFeedback.of(self), global_position, light_radius, 1.4, 0.0, FxLight.Mode.FOLLOW, DemonFx.ORB)
	_light.follow = self
	_light.flicker = 0.08
	_light.pool = 1.3


func burst_in() -> void:
	FxArt.bits(SceneFeedback.of(self), global_position + Vector2(0, - HEIGHT), "ember", "spark", 16, Vector2(60.0, 160.0), Vector2(0.2, 0.4))
	DemonFx.light(SceneFeedback.of(self), global_position, light_radius * 1.3, 1.6, 0.8, FxLight.Mode.FLASH, DemonFx.ORB)
	_air.origin = global_position
	FxAtmos.motes(SceneFeedback.of(self), global_position, 18.0, 14, "fire", 0.6, 40.0, HEIGHT)


func _process(delta: float) -> void:
	if delta <= 0.0 or _gone:
		return
	_t += delta

	var beat := 0.5 + 0.5 * sin(_t * 7.0) * sin(_t * 2.3 + 1.0)
	var pop := 1.0 if fmod(_t, 1.7) < 0.08 else 0.0
	_halo.strength = 0.45 + 0.2 * beat + 0.25 * pop
	_halo.radius = 42.0 + 6.0 * beat + 8.0 * pop
	_core.strength = 0.8 + 0.2 * beat + 0.2 * pop
	_halo.queue_redraw()
	_core.queue_redraw()
	_sheet.position = Vector2(0, - HEIGHT + roundf(sin(_t * 3.0) * 1.5))

	_spark_t -= delta
	if _spark_t <= 0.0:
		_spark_t = randf_range(0.06, 0.16)
		if not is_instance_valid(_sparks) or _sparks.is_queued_for_deletion():
			_sparks = FxBits.new()
			_sparks.texture = DemonFx.tex("spark", 6, 3, 3, "ember")
			_sparks.frames = 3
			_sparks.drag = 2.5
			_sparks.gravity = 260.0
			_sparks.align = true
			Combat.of(self).add_air(_sparks, Vector2.ZERO)
		for i in FxLib.n(SceneFeedback.of(self), randi_range(1, 3)):
			var d := Vector2.from_angle(randf() * TAU) * Vector2(1.0, 0.5)
			_sparks.emit(global_position + d * 3.0, d * randf_range(60.0, 130.0), randf_range(0.25, 0.45), randf_range(20.0, 70.0), 0.0, HEIGHT)
		if FxAtmos.n(SceneFeedback.of(self), 1) > 0:
			_air.origin = global_position
			_air.add(FxAtmos.K.DOT, Vector2(randf_range(-5.0, 5.0), 0.0), Vector2(randf_range(-8.0, 8.0), 0.0), randf_range(0.6, 1.0),
				1.0, 1.0, FxAtmos.EMBER, 0.0, HEIGHT + randf_range(-3.0, 3.0), randf_range(15.0, 35.0), 6.0, 1.5, randf_range(1.0, 2.0), 0.5)


func vanish() -> void:
	_gone = true
	if is_instance_valid(_light):
		_light.stop()
	queue_free()
