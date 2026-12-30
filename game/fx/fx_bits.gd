class_name FxBits
extends Node2D


class B:
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var z := 0.0
	var vz := 0.0
	var life := 0.3
	var max_life := 0.3
	var delay := 0.0
	var rot := 0.0

var texture: Texture2D
var frames := 3
var additive := true
var gravity := 0.0
var drag := 3.0
var bounce := 0.3
var lift := 0.0
var align := false
var spin := 0.0
var bits: Array = []


func emit(pos: Vector2, vel: Vector2, life: float, vz := 0.0, delay := 0.0, z := 0.0) -> void:
	var b := B.new()
	b.pos = pos
	b.vel = vel
	b.vz = vz
	b.z = z
	b.life = life
	b.max_life = life
	b.delay = delay
	b.rot = randf() * TAU if spin != 0.0 else 0.0
	bits.append(b)


func _ready() -> void:
	if additive:
		material = FxLib.add_mat()


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	var alive: Array = []
	for b: B in bits:
		if b.delay > 0.0:
			b.delay -= delta
			alive.append(b)
			continue
		b.life -= delta
		if b.life <= 0.0:
			continue
		var damp := exp( - drag * delta)
		if gravity > 0.0:
			b.vz -= gravity * delta
			b.z += b.vz * delta
			if b.z <= 0.0:
				b.z = 0.0
				if b.vz < -60.0 and bounce > 0.0:
					b.vz = - b.vz * bounce
					b.vel *= 0.4
				else:
					b.vz = 0.0
					b.vel = Vector2.ZERO
		b.vel.y -= lift * delta
		b.vel *= damp
		b.pos += b.vel * delta
		if spin != 0.0 and (gravity <= 0.0 or b.z > 0.0):
			b.rot += spin * delta
		alive.append(b)
	bits = alive
	if bits.is_empty():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if texture == null:
		return
	var w := texture.get_width() / frames
	var h := texture.get_height()
	for b: B in bits:
		if b.delay > 0.0:
			continue
		var f := clampi(int((1.0 - b.life / b.max_life) * frames), 0, frames - 1)
		var at := (b.pos + Vector2(0, - b.z)).round()
		var a := b.rot
		if align and b.vel.length_squared() > 1.0:
			a = b.vel.angle()
		draw_set_transform(at, a, Vector2.ONE)
		draw_texture_rect_region(texture, Rect2( - w / 2, - h / 2, w, h), Rect2(w * f, 0, w, h))
	draw_set_transform(Vector2.ZERO)
