class_name SceneFeedback
extends Node

# Scene local display and audio routing. The same mixer can span menu transitions.
const CONTEXT := &"scene_feedback"
var options: GameOptions
var controls: ButtonLayout
var audio: GameAudio
var ground: Node2D
var air: Node2D
var atmos: Array = [null, null, null, null]
var particles := 0
var highlight_until := 0
var lights: Array = []
var ripples: Array = []
var bright_frame := -1
var bright_count := 0
var spare_frame := -1
var spare_count := 0


func bind(root: Node, mixer: GameAudio, settings: GameOptions) -> void:
	options = settings
	controls = ButtonLayout.new(settings)
	audio = mixer
	root.set_meta(CONTEXT, self)


static func of(source: Node) -> SceneFeedback:
	while is_instance_valid(source):
		if source.has_meta(CONTEXT):
			return source.get_meta(CONTEXT)
		source = source.get_parent()
	return null


func play(sound: StringName, volume_db := 0.0, pitch_var := 0.08) -> void:
	if is_instance_valid(audio):
		audio.play(sound, volume_db + linear_to_db(maxf(options.f(&"sfx_volume"), 0.0001)), pitch_var)


func music(track: StringName) -> void:
	if is_instance_valid(audio):
		audio.soundtrack.play(track)


func _exit_tree() -> void:
	if frozen:
		_end_hit_stop()



const FRAME = 1.0 / 60.0
const MAX_SHAKE_PX = 7.0
const TRAUMA_DECAY = 2.2
const KICK_RETURN = 16.0
const MAX_KICK_PX = 10.0


@export var hit_stop_enabled: bool = false:
	set(enabled):
		hit_stop_enabled = enabled
		if not enabled and frozen:
			_end_hit_stop()


@export_range(0.1, 1.0, 0.05) var attack_move_melee: float = 0.85
@export_range(0.1, 1.0, 0.05) var attack_move_ranged: float = 0.7


@export_range(0.0, 400.0, 8.0) var melee_chase_range: float = 160.0

var shake_offset: Vector2 = Vector2.ZERO
var frozen: bool = false
var real_dt: float = 0.0

var _freeze_left: float = 0.0
var _time_scale_before_hit_stop: float = 1.0
var _trauma: float = 0.0
var _kick: Vector2 = Vector2.ZERO
var _last_usec: int = 0
var _flash: ColorRect
var _vignette: TextureRect
var _flash_a: float = 0.0
var _flash_color: Color = Color.WHITE
var _vig_a: float = 0.0
var _vig_color: Color = Color.RED


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_last_usec = Time.get_ticks_usec()

	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	_vignette = TextureRect.new()
	_vignette.texture = _make_vignette()
	_vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vignette.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.modulate = Color(1, 1, 1, 0)
	layer.add_child(_vignette)
	_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash = ColorRect.new()
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color(1, 1, 1, 0)
	layer.add_child(_flash)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func hit_stop(frames: int) -> void:
	if not hit_stop_enabled or frames <= 0:
		return
	if not frozen or Engine.time_scale != 0.0:
		_time_scale_before_hit_stop = Engine.time_scale
	_freeze_left = maxf(_freeze_left, frames * FRAME)
	frozen = true
	Engine.time_scale = 0.0


func _end_hit_stop() -> void:
	_freeze_left = 0.0
	frozen = false
	if Engine.time_scale == 0.0:
		Engine.time_scale = _time_scale_before_hit_stop


func shake(amount: float) -> void:
	_trauma = clampf(_trauma + amount * options.f(&"shake_mult"), 0.0, 1.0)


func kick(dir: Vector2, px: float) -> void:
	if dir == Vector2.ZERO:
		return
	_kick = (_kick - dir.normalized() * px * options.f(&"camera_kick")).limit_length(MAX_KICK_PX)


func flash(color: Color = Color.WHITE, strength: float = 0.15) -> void:
	if not options.b(&"screen_flash"):
		return
	_flash_color = color
	_flash_a = maxf(_flash_a, strength)


func vignette(color: Color, strength: float = 0.4) -> void:
	_vig_color = color
	_vig_a = maxf(_vig_a, strength)


func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	real_dt = minf((now - _last_usec) / 1000000.0, 0.1)
	_last_usec = now

	if _freeze_left > 0.0:
		_freeze_left -= real_dt
		if _freeze_left <= 0.0:
			_end_hit_stop()

	_trauma = maxf(_trauma - TRAUMA_DECAY * real_dt, 0.0)
	_kick *= exp( - KICK_RETURN * real_dt)
	var s: float = _trauma * _trauma * MAX_SHAKE_PX
	shake_offset = (Vector2(randf_range( - s, s), randf_range( - s, s)) + _kick).round()

	_flash_a = maxf(_flash_a - real_dt * 2.5, 0.0)
	_flash.color = Color(_flash_color, _flash_a)
	_vig_a = maxf(_vig_a - real_dt * 1.2, 0.0)
	_vignette.modulate = Color(_vig_color, _vig_a)


func _make_vignette() -> GradientTexture2D:
	var g: Gradient = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0), Color(1, 1, 1, 1)])
	var t: GradientTexture2D = GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	return t
