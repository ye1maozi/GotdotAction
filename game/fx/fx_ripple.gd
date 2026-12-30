class_name FxRipple
extends Node2D


const MAX := 2
const SHADER := "\nshader_type canvas_item;\nrender_mode unshaded;\nuniform sampler2D screen_tex : hint_screen_texture, filter_nearest;\nuniform float prog = 0.0;\nuniform float strength = 4.0;\nuniform float width = 0.22;\nuniform vec4 tint : source_color = vec4(1.0);\nvoid fragment() {\n\tvec2 d = UV * 2.0 - 1.0;\n\tfloat r = length(d);\n\tfloat band = 1.0 - smoothstep(0.0, width, abs(r - prog));\n\tfloat fade = 1.0 - prog;\n\tfloat k = band * fade;\n\tvec2 off_px = round(normalize(d + vec2(0.0001)) * k * strength);\n\tvec4 c = texture(screen_tex, SCREEN_UV - off_px * SCREEN_PIXEL_SIZE);\n\tc.rgb += tint.rgb * k * 0.12;\n\tCOLOR = vec4(c.rgb, step(0.02, k));\n}\n"


static var _shader: Shader

var radius := 60.0
var life := 0.5
var strength := 4.0
var tint := Color.WHITE
var _t := 0.0
var _mat: ShaderMaterial


static func prewarm(scene_fx: SceneFeedback) -> void:
	var r := FxRipple.new()
	r.radius = 4000.0
	r.strength = 0.0
	r.life = 0.05
	r.tint = Color.BLACK
	FxLib.place(scene_fx, r, Vector2.ZERO)


static func spawn(scene_fx: SceneFeedback, pos: Vector2, radius: float, strength := 4.0, life := 0.5, elem := "phys") -> void:
	if scene_fx.options.f(&"fx_intensity") < 0.5:
		return
	scene_fx.ripples = scene_fx.ripples.filter( func(r): return is_instance_valid(r))
	if scene_fx.ripples.size() >= MAX:
		return
	var r := FxRipple.new()
	r.radius = radius
	r.strength = strength
	r.life = life * FxArt.LIGHT_LINGER * 0.6
	r.tint = FxArt.LIGHT.get(FxArt.ramp(elem), Color.WHITE)
	FxLib.place(scene_fx, r, pos + Vector2(0, -4))
	scene_fx.ripples.append(r)


func _ready() -> void:
	z_index = 2
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = _shader
	_mat.set_shader_parameter("strength", strength)
	_mat.set_shader_parameter("tint", tint)
	material = _mat
	_step()


func _process(delta: float) -> void:
	_t += delta
	if _t >= life:
		queue_free()
		return
	_step()


func _step() -> void:
	var k := _t / life
	_mat.set_shader_parameter("prog", 1.0 - pow(1.0 - k, 2.0))
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2( - radius, - radius * 0.55, radius * 2.0, radius * 1.1), Color.WHITE)
