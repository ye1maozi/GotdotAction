class_name BodyAnimator
extends Node


const SHADER := preload("res://game/actors/anim/actor_body.gdshader")
const KICK_DECAY := 14.0

var _options: GameOptions


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	_options = ctx.options if ctx != null else GameOptions.new()


var sprite: Sprite2D
var bob_node: Node2D
var art_height := 26.0
var walk_scale := 1.0

var lean_scale := 1.0
var sway_scale := 1.0
var feet_scale := 1.0
var hat_px := 0.0
const HAT_LAG := 1.9


var move_ratio := 0.0
var stride := 1
var offset := 0
var _elapsed := 0.0

var pose_lean := 0.0
var pose_stretch := 0.0
var tint := Color.WHITE
var still := false


var phase := 0.0

var _walk_blend := 0.0
var _breath := 0.0
var _kick_lean := 0.0
var _kick_stretch := 0.0
var _flash_left := 0.0
var _jitter_left := 0.0
var _jitter_px := 0.0
var _mat: ShaderMaterial
var _last_tint := Color(-1, -1, -1, -1)
var _last_flash := -1.0
var _last_pose := Vector4(INF, INF, INF, INF)
var _last_hat := INF


signal pose_changed(name: StringName)
var poses := {}
var pose_name := &""
var _base_texture: Texture2D
var _pose_left := 0.0


func setup(p_sprite: Sprite2D, p_bob: Node2D, p_art_height: float) -> void:
	sprite = p_sprite
	bob_node = p_bob
	art_height = p_art_height
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	sprite.material = _mat
	_mat.set_shader_parameter("art_height", art_height)
	_mat.set_shader_parameter("feet_rows", roundf(art_height * 0.22))
	_breath = randf() * TAU


func apply_walk(cfg: Dictionary) -> void:
	lean_scale = float(cfg.get("lean", 1.0))
	sway_scale = float(cfg.get("sway", 1.0))
	feet_scale = float(cfg.get("feet", 1.0))
	hat_px = float(cfg.get("hat_px", 0.0))
	if cfg.has("feet_rows"):
		_mat.set_shader_parameter("feet_rows", float(cfg.feet_rows))
	_mat.set_shader_parameter("hat_row", float(cfg.get("hat_row", 999.0)))


func kick(lean_px: float, stretch_px := 0.0) -> void:
	_kick_lean += lean_px
	_kick_stretch += stretch_px


func flash(duration := 0.05, color := Color.WHITE) -> void:
	_flash_left = duration
	_mat.set_shader_parameter("flash_color", color)


func jitter(px: float, duration := 0.12) -> void:
	_jitter_px = maxf(_jitter_px if _jitter_left > 0.0 else 0.0, px)
	_jitter_left = maxf(_jitter_left, duration)


func pose(name: StringName, hold := 0.0) -> void:
	if sprite == null:
		return
	if _base_texture == null:
		_base_texture = sprite.texture
	if name != &"" and not poses.has(name):
		name = &""
	_pose_left = hold
	if name == pose_name:
		return
	pose_name = name
	sprite.texture = poses[name] if name != &"" else _base_texture
	pose_changed.emit(name)


func set_base(tex: Texture2D) -> void:
	_base_texture = tex
	if pose_name == &"" and sprite != null:
		sprite.texture = tex


func apply_tint() -> void:
	if _mat != null:
		_last_tint = tint
		_mat.set_shader_parameter("tint", tint)


func _sync_colors() -> void:
	var flash_value := 1.0 if _flash_left > 0.0 else 0.0
	if _last_flash != flash_value:
		_last_flash = flash_value
		_mat.set_shader_parameter("flash", flash_value)
	if tint != _last_tint:
		apply_tint()


func _process(delta: float) -> void:
	if sprite == null:
		return
	if _pose_left > 0.0:
		_pose_left -= delta
		if _pose_left <= 0.0:
			pose(&"")
	if still:
		_elapsed = 0.0
		_flash_left = maxf(_flash_left - delta, 0.0)
		_sync_colors()
		return
	if _jitter_left > 0.0:
		_jitter_left -= SceneFeedback.of(self).real_dt
		var side := 1.0 if (Time.get_ticks_msec() / 30) % 2 == 0 else -1.0
		sprite.position.x = roundf(_jitter_px * side) if _jitter_left > 0.0 else 0.0
	var frame_delta := delta
	_elapsed += delta
	if stride > 1 and _flash_left <= 0.0 and _jitter_left <= 0.0 and _pose_left <= 0.0 and (Engine.get_process_frames() + offset) % stride != 0:
		_sync_colors()
		return
	delta = _elapsed
	_elapsed = 0.0
	var moving := move_ratio > 0.05
	_walk_blend = move_toward(_walk_blend, 1.0 if moving else 0.0, delta * 8.0)
	if moving:

		phase += delta * _options.f(&"step_rate") * PI * clampf(move_ratio, 0.5, 1.5)
	elif _walk_blend <= 0.0:
		phase = 0.0
	_breath += delta * TAU * 0.5

	var step := sin(phase)
	var w := _walk_blend * walk_scale
	var bob_px := _options.f(&"walk_bob_px")
	var bob := absf(step) * bob_px * w
	var landing := 0.0
	if _walk_blend > 0.5 and absf(step) < 0.25 and bob_px >= 1.0:
		landing = -1.0
	var breath := (sin(_breath) * 0.5 + 0.5) * _options.f(&"breath_px") * (1.0 - _walk_blend)

	var decay := exp( - KICK_DECAY * delta)
	_kick_lean *= decay
	_kick_stretch *= decay
	if absf(_kick_lean) < 0.3:
		_kick_lean = 0.0
	if absf(_kick_stretch) < 0.3:
		_kick_stretch = 0.0
	_flash_left = maxf(_flash_left - frame_delta, 0.0)

	if bob_node.position.y != -roundf(bob):
		bob_node.position.y = -roundf(bob)
	var next := Vector4(_options.f(&"walk_lean_px") * w * lean_scale + pose_lean + _kick_lean,
		step * _options.f(&"walk_sway_px") * w * sway_scale, -step * _options.f(&"walk_feet_px") * w * feet_scale,
		roundf(breath + landing + pose_stretch + _kick_stretch))
	if next.x != _last_pose.x:
		_mat.set_shader_parameter("lean", next.x)
	if next.y != _last_pose.y:
		_mat.set_shader_parameter("sway", next.y)
	if next.z != _last_pose.z:
		_mat.set_shader_parameter("feet", next.z)
	if next.w != _last_pose.w:
		_mat.set_shader_parameter("stretch", next.w)
	_last_pose = next
	if hat_px > 0.0:
		var hat := roundf(sin(2.0 * phase - HAT_LAG) * hat_px * w)
		if _last_hat != hat:
			_mat.set_shader_parameter("hat", hat)
			_last_hat = hat
	_sync_colors()
