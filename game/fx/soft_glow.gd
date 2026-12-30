class_name SoftGlow
extends Node2D


const SHADER := "\nshader_type canvas_item;\nrender_mode blend_add, unshaded;\nvoid fragment() {\n\tvec2 d = UV * 2.0 - 1.0;\n\tfloat g = clamp(1.0 - length(d), 0.0, 1.0);\n\tCOLOR = vec4(COLOR.rgb * g * g * COLOR.a, 1.0);\n}\n"


static var _mat: ShaderMaterial
static var _tex: Texture2D

var color := Color.WHITE
var radius := 16.0
var squash := 1.0
var strength := 0.6
var flicker := 0.0
var _t := 0.0
var _phase := randf() * TAU


static func material_shared() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		var sh := Shader.new()
		sh.code = SHADER
		_mat.shader = sh
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_tex = ImageTexture.create_from_image(img)
	return _mat


static func paint(ci: CanvasItem, center: Vector2, r: float, sq: float, c: Color, a: float) -> void:
	if a <= 0.004 or r <= 0.5:
		return
	material_shared()
	var half := Vector2(r, r * sq)
	ci.draw_texture_rect(_tex, Rect2(center - half, half * 2.0), false, Color(c.r, c.g, c.b, clampf(a, 0.0, 1.0)))


func _ready() -> void:
	material = material_shared()


func _process(delta: float) -> void:
	_t += delta
	if flicker > 0.0:
		queue_redraw()


func _draw() -> void:
	var k := 1.0
	if flicker > 0.0:
		k += (sin(_t * 23.0 + _phase) * 0.6 + sin(_t * 37.0 + _phase * 2.0) * 0.4) * flicker
	paint(self, Vector2.ZERO, radius * (1.0 + (k - 1.0) * 0.3), squash, color, strength * k)
