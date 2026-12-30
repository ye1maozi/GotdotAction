class_name Lighting
extends Node


const SCALE := 0.5
const SQUASH := 0.75
const LEVELS := 5.0
const OVERLAY_Z := 2


const NIGHT_TINT := Color(0.12, 0.14, 0.24)
const NIGHT_TINT_MIX := 0.2


const CORE := 0.33


const FIRE_CORE := Color(1.0, 0.78, 0.5)
const FIRE_OUTER_MIX := 0.3

const SHADER := "\nshader_type canvas_item;\nrender_mode blend_mul, unshaded;\nuniform float levels = 5.0;\nuniform vec3 base = vec3(1.0);\nvoid fragment() {\n\tCOLOR = vec4(clamp(texture(TEXTURE, UV).rgb, 0.0, 1.0), 1.0);\n}\n"


var _options: GameOptions
var view: SubViewport
var enabled := false
var ambient := Color(1, 1, 1)
var night_kind := &"wild"

var _vp: SubViewport
var _ambient_rect: ColorRect
var _painter: Painter
var _overlay: Overlay
var _t := 0.0
var _last_size := Vector2i.ZERO


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		_options = ctx.options
		ctx.lighting = self


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.lighting == self:
		ctx.lighting = null


func setup(world_view: SubViewport) -> void:
	view = world_view
	process_priority = 100
	_vp = SubViewport.new()
	_vp.disable_3d = true
	_vp.transparent_bg = false
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	add_child(_vp)
	_ambient_rect = ColorRect.new()
	_vp.add_child(_ambient_rect)
	_painter = Painter.new()
	_painter.lighting = self
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_painter.material = add
	_vp.add_child(_painter)
	_overlay = Overlay.new()
	_overlay.lighting = self
	_overlay.z_index = OVERLAY_Z
	_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = SHADER
	mat.shader = sh
	mat.set_shader_parameter(&"levels", LEVELS)
	_overlay.material = mat
	_overlay.visible = false
	view.add_child(_overlay)


var _fade: Tween


func fade_to(c: Color, seconds := 1.2) -> void:
	if not enabled:
		return
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_method(_set_base, ambient, c, seconds)


func night_k() -> float:
	match night_kind:
		&"town": return clampf(_options.value("brightness") / 100.0, 0.0, 1.0)
		&"day": return 1.0
	return clampf(_options.value("brightness") / 100.0, 0.0, 1.0)


func dark(c: Color) -> Color:
	var n := night_k()
	if n >= 1.0:
		return c
	var mix := NIGHT_TINT_MIX * clampf((1.0 - n) / 0.45, 0.0, 1.0)
	return Color(c.r * n, c.g * n, c.b * n).lerp(NIGHT_TINT, mix)


func _set_base(c: Color) -> void:
	ambient = c
	(_overlay.material as ShaderMaterial).set_shader_parameter(&"base", Vector3(c.r, c.g, c.b))


func set_ambient(c: Variant, kind := &"wild", blend := 0.0) -> void:
	if _fade != null:
		_fade.kill()
	var was_enabled := enabled
	enabled = c != null
	night_kind = kind
	_last_size = Vector2i.ZERO
	if enabled:
		if was_enabled and blend > 0.0:
			fade_to(c, blend)
		else:
			_set_base(c)
	_overlay.visible = enabled
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if enabled else SubViewport.UPDATE_DISABLED


func _process(delta: float) -> void:
	if not enabled:
		return
	_t += delta
	var size := Vector2i((Vector2(view.size) * SCALE).ceil())
	if _vp.size != size:
		_vp.size = size
	var on := _options.b(&"lighting")
	_ambient_rect.color = dark(ambient) if on else ambient
	_ambient_rect.size = Vector2(size)
	if on != _painter.visible or _vp.size != _last_size:
		_painter.visible = on
		_last_size = _vp.size
		_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_ONCE
	_painter.queue_redraw()
	_overlay.queue_redraw()


func to_map(world_pos: Vector2) -> Vector2:
	return view.get_canvas_transform() * world_pos * SCALE


class Painter extends Node2D:
	var lighting: Lighting
	var _tex: GradientTexture2D
	var _core: GradientTexture2D

	func _ready() -> void:
		_tex = _radial(CORE, [[0.45, 0.82], [0.58, 0.55], [0.7, 0.32], [0.82, 0.14], [0.92, 0.04]])
		_core = _radial(CORE * 0.7, [[CORE, 0.7], [CORE + 0.12, 0.3], [CORE + 0.22, 0.08]], CORE + 0.3)


	static func _radial(flat: float, pts: Array, end := 1.0) -> GradientTexture2D:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(0, 0, 0, 1))
		g.add_point(flat, Color(1, 1, 1, 1))
		for p in pts:
			g.add_point(p[0], Color(p[1], p[1], p[1], 1))
		if end < 1.0:
			g.add_point(end, Color(0, 0, 0, 1))
		g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 128
		t.height = 128
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		return t


	static func is_fire(c: Color) -> bool:
		return c.r >= 0.9 and c.r - c.b >= 0.45 and c.g - c.b >= 0.15

	func _draw() -> void:
		var ct := lighting.view.get_canvas_transform()
		var k := ct.x.x * SCALE
		var bounds := Rect2(Vector2.ZERO, Vector2(lighting._vp.size))
		for n in Combat.scoped_nodes(self, &"lights"):
			var l := n as LightSource
			if l == null or not l.is_visible_in_tree() or l.energy <= 0.0:
				continue
			var s := l.sample(lighting._t)
			var c := lighting.to_map(l.global_position)
			var half := Vector2(s.x, s.x * SQUASH) * k
			var r := Rect2(c - half, half * 2.0)
			if not r.intersects(bounds):
				continue
			var col := l.color
			var fire := is_fire(col)
			if fire:
				col = col.lerp(FIRE_CORE, FIRE_OUTER_MIX)
			draw_texture_rect(_tex, r, false, Color(col.r * s.y, col.g * s.y, col.b * s.y, 1.0))
			if fire:
				var d := Color(maxf(FIRE_CORE.r - col.r, 0.0), maxf(FIRE_CORE.g - col.g, 0.0), maxf(FIRE_CORE.b - col.b, 0.0))
				draw_texture_rect(_core, r, false, Color(d.r * s.y, d.g * s.y, d.b * s.y, 1.0))


class Overlay extends Node2D:
	var lighting: Lighting

	func _draw() -> void:
		var inv := lighting.view.get_canvas_transform().affine_inverse()
		var a := inv * Vector2.ZERO
		var b := inv * Vector2(lighting.view.size)
		draw_texture_rect(lighting._vp.get_texture(), Rect2(a, b - a), false)
