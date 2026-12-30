class_name Beacon
extends Node2D


const PERIOD := 9.0
const HALF := deg_to_rad(24.0)
const LAMP_R := 2.6 * 32.0
const LIT_HURT := 1.3
const LIT_SLOW := 0.8
const DARK_ALPHA := 0.3


var origin := Vector2.ZERO
var reach := 2000.0
var lamps: Array[Vector2] = []
var angle := 0.0
var _lamp_glows: Array[SoftGlow] = []


func lit_at(p: Vector2) -> bool:
	return lit(p)


func setup(g: MapGrid, lamp_spots: Array[Vector2]) -> void:
	origin = Vector2(g.size) * MapGrid.TILE * 0.5
	reach = Vector2(g.size).length() * MapGrid.TILE
	lamps = lamp_spots
	z_index = Lighting.OVERLAY_Z + 1
	for at in lamps:
		var s := Sprite2D.new()
		s.texture = load("res://assets/quest/cabin_lamp.png")
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.position = at + Vector2(0, -12)
		s.z_index = - z_index
		add_child(s)
		var gl := SoftGlow.new()
		gl.color = Color(1.0, 0.82, 0.45)
		gl.radius = LAMP_R
		gl.strength = 0.3
		gl.squash = 0.6
		gl.flicker = 0.08
		gl.position = at
		add_child(gl)
		_lamp_glows.append(gl)


func lit(p: Vector2) -> bool:
	for at in lamps:
		if p.distance_to(at) <= LAMP_R:
			return true
	var d := p - origin
	if d.length() < 24.0:
		return true
	return absf(angle_difference(d.angle(), angle)) <= HALF


func _process(delta: float) -> void:
	angle = wrapf(angle + TAU * delta / PERIOD, - PI, PI)
	queue_redraw()


func _draw() -> void:
	var pts := PackedVector2Array([origin])
	var steps := 10
	for i in steps + 1:
		var a := angle - HALF + 2.0 * HALF * i / steps
		pts.append(origin + Vector2.from_angle(a) * reach)
	draw_colored_polygon(pts, Color(1.0, 0.94, 0.7, 0.16))
	var inner := PackedVector2Array([origin])
	for i in steps + 1:
		var a := angle - HALF * 0.45 + HALF * 0.9 * i / steps
		inner.append(origin + Vector2.from_angle(a) * reach)
	draw_colored_polygon(inner, Color(1.0, 0.96, 0.8, 0.1))


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		ctx.beacon = self


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.beacon == self:
		ctx.beacon = null
