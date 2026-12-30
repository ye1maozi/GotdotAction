class_name WarlockBeam
extends Node2D


enum Kind{DEATH, ENERGY}

const COLORS := {
	Kind.DEATH: [Color(0.45, 0.1, 0.75, 0.22), Color(0.72, 0.32, 1.0, 0.6), Color(0.98, 0.9, 1.0, 1.0), Color(0.35, 0.05, 0.55)],
	Kind.ENERGY: [Color(0.15, 0.8, 0.25, 0.22), Color(0.4, 1.0, 0.45, 0.6), Color(0.92, 1.0, 0.9, 1.0), Color(0.05, 0.4, 0.12)],
}
const SPARK_GAP := 0.04

var kind := Kind.DEATH
var from := Vector2.ZERO
var to := Vector2.ZERO
var progress := -1.0
var progress_at := Vector2.ZERO
var progress_r := 9.0
var alpha := 0.0
var closing := false
var _t := 0.0
var _spark_t := 0.0
var _end_glow: SoftGlow
var _orb_glow: SoftGlow
var _light: LightSource


func _ready() -> void:
	top_level = true
	z_index = 3
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	var cols: Array = COLORS[kind]
	_end_glow = SoftGlow.new()
	_end_glow.color = cols[1]
	_end_glow.radius = 22.0
	_end_glow.strength = 0.5
	_end_glow.flicker = 0.15
	_end_glow.top_level = true
	add_child(_end_glow)
	_orb_glow = SoftGlow.new()
	_orb_glow.color = cols[1]
	_orb_glow.radius = 16.0
	_orb_glow.strength = 0.5
	_orb_glow.flicker = 0.1
	_orb_glow.top_level = true
	add_child(_orb_glow)
	_light = LightSource.attach(self, cols[1], 90.0, 0.9, 0.12)
	_light.top_level = true


func close() -> void:
	closing = true


func _process(delta: float) -> void:
	_t += delta
	alpha = move_toward(alpha, 0.0 if closing else 1.0, delta * (4.0 if closing else 6.0))
	if closing and alpha <= 0.0:
		queue_free()
		return
	_end_glow.global_position = to
	_end_glow.modulate.a = alpha
	_orb_glow.global_position = from
	_orb_glow.modulate.a = alpha
	_light.global_position = to
	_light.energy = 0.9 * alpha
	if not closing:
		_sparks(delta)
	queue_redraw()


func _sparks(delta: float) -> void:
	_spark_t -= delta
	if _spark_t > 0.0:
		return
	_spark_t = SPARK_GAP
	var cols: Array = COLORS[kind]
	var back := (from - to).normalized()
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 2.0
	for i in 3:
		var v := Vector2.from_angle(back.angle() + randf_range(-1.6, 1.6)) * randf_range(50.0, 130.0)
		fx.emit(Vector2(randf_range(-3, 3), randf_range(-3, 3)), v, randf_range(0.18, 0.4),
			cols[2] if i == 0 else cols[1], cols[3], 2.0 if i == 0 else 1.0)
	fx.emit(Vector2(randf_range(-4, 4), 0), Vector2(randf_range(-8, 8), - randf_range(30, 60)), randf_range(0.4, 0.7),
		cols[1], cols[3], 1.0)
	Combat.of(self).add_air(fx, to)
	if randf() < 0.4:
		var fo := FxParticles.new()
		fo.additive = true
		fo.drag = 3.0
		fo.emit(Vector2.ZERO, Vector2.from_angle(randf() * TAU) * 30.0, 0.25, cols[2], cols[3], 1.0)
		Combat.of(self).add_air(fo, from)


func _draw() -> void:
	if alpha <= 0.0:
		return
	var cols: Array = COLORS[kind]
	var a := from.round()
	var b := to.round()
	var flick := 1.0 if int(_t * 30.0) % 3 != 0 else 0.0
	var outer: Color = cols[0]
	var mid: Color = cols[1]
	var core: Color = cols[2]
	outer.a *= alpha
	mid.a *= alpha
	core.a *= alpha
	PrimDraw.seg(self, a, b, outer, 9.0 + flick * 2.0)
	PrimDraw.seg(self, a, b, mid, 4.0 + flick)
	PrimDraw.seg(self, a, b, core, 2.0)

	var d := b - a
	var n := maxi(int(d.length() / 18.0), 1)
	var phase := fmod(_t * 3.0, 1.0)
	for i in n:
		var k := (float(i) + phase) / float(n)
		var p := (a + d * k).round()
		draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), core)

	PrimDraw.disc(self, a, 4.0 + flick, mid)
	PrimDraw.disc(self, b, 5.0 + flick, mid)
	PrimDraw.disc(self, b, 2.0, core)
	if progress >= 0.0:
		_draw_progress(cols)


func _draw_progress(cols: Array) -> void:
	var c := progress_at.round()
	var dim: Color = cols[3]
	dim.a = 0.8 * alpha
	PrimDraw.arc(self, c, progress_r, 0.0, TAU, 24, dim, 2.0)
	if progress > 0.0:
		var hot: Color = cols[2] if progress > 0.7 and int(_t * 8.0) % 2 == 0 else cols[1]
		hot.a = alpha
		PrimDraw.arc(self, c, progress_r, - PI * 0.5, - PI * 0.5 + TAU * clampf(progress, 0.0, 1.0), 24, hot, 2.0)
