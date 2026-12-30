class_name FxLight
extends Node2D


enum Mode{FLASH, FOLLOW, GROW, PULSE}

const MAX := 16
const SQUASH := 0.75
const POOL_GAIN := 0.55


const REACH := 1.6
const LIGHT_GAIN := 1.25
const POOL_REACH := 1.25
const FLASH_FALL := 1.4

const SHADER := "\nshader_type canvas_item;\nrender_mode blend_add, unshaded;\nvoid fragment() {\n\tvec2 d = UV * 2.0 - 1.0;\n\tfloat g = clamp(1.0 - length(d), 0.0, 1.0);\n\tCOLOR = vec4(COLOR.rgb * g * g * COLOR.a, 1.0);\n}\n"


var _live: Array = []
static var _mat: ShaderMaterial
static var _tex: Texture2D

var color := Color.WHITE
var radius := 64.0
var energy := 1.0
var curve := Mode.FLASH
var life := 0.6
var flicker := 0.0
var follow: Node2D = null:
	set(v):
		follow = v
		_follows = v != null
var _follows := false
var follow_offset := Vector2.ZERO
var pool := 1.0

var _t := 0.0
var _src: LightSource
var _e := 0.0
var _r := 1.0
var _ending := -1.0
var _phase := randf() * TAU


func _ready() -> void:
	var scene_fx := SceneFeedback.of(self)
	if scene_fx != null:
		_live = scene_fx.lights
	_live.append(self)
	while _live.size() > MAX:
		var k := 0
		for i in _live.size() - 1:
			var l: Variant = _live[i]
			if is_instance_valid(l) and (l as FxLight).curve == Mode.FLASH:
				k = i
				break
		var old: Node = _live.pop_at(k)
		if is_instance_valid(old):
			old.queue_free()
	if _mat == null:
		_mat = ShaderMaterial.new()
		var sh := Shader.new()
		sh.code = SHADER
		_mat.shader = sh
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_tex = ImageTexture.create_from_image(img)
	material = _mat
	_src = LightSource.attach(self, color, radius, 0.0, 0.0)
	_step(0.0)


func _exit_tree() -> void:
	_live.erase(self)


func stop() -> void:
	if _ending < 0.0:
		_ending = _t


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if _follows:
		if is_instance_valid(follow) and follow.is_inside_tree():
			global_position = follow.global_position + follow_offset
		else:
			follow = null
			stop()
	_step(delta)


func _step(_delta: float) -> void:
	var e := 1.0
	var r := 1.0
	match curve:
		Mode.FLASH:
			var p := _t / maxf(life, 0.01)
			if p >= 1.0:
				queue_free()
				return
			e = pow(1.0 - p, FLASH_FALL)
			r = lerpf(0.7, 1.0, minf(p * 3.0, 1.0))
		Mode.GROW:
			var p := minf(_t / maxf(life, 0.01), 1.0)
			e = 0.08 + 0.92 * p * p
			r = lerpf(0.35, 1.0, p)
		Mode.FOLLOW:
			e = minf(_t / 0.08, 1.0)
		Mode.PULSE:
			e = 0.65 + 0.35 * sin(_t * 3.0 + _phase)
	if (curve == Mode.FOLLOW or curve == Mode.PULSE) and life > 0.0 and _t > life:
		stop()
	if _ending >= 0.0:
		var k := 1.0 - (_t - _ending) / 0.25
		if k <= 0.0:
			queue_free()
			return
		e *= k
	if flicker > 0.0:
		var n := sin(_t * 19.0 + _phase) * 0.6 + sin(_t * 31.0 + _phase * 2.0) * 0.4
		e *= 1.0 + n * flicker
		r *= 1.0 + n * flicker * 0.25
	_e = maxf(e, 0.0)
	_r = r
	_src.color = color
	_src.energy = energy * _e * LIGHT_GAIN
	_src.radius = radius * _r * REACH
	queue_redraw()


func _draw() -> void:
	if pool <= 0.0 or _e <= 0.01:
		return
	var half := Vector2(radius * _r, radius * _r * SQUASH) * POOL_REACH
	draw_texture_rect(_tex, Rect2( - half, half * 2.0), false, Color(color.r, color.g, color.b, clampf(energy * _e * pool * POOL_GAIN, 0.0, 1.0)))
