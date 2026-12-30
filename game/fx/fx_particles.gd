class_name FxParticles
extends Node2D


class P:
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var z := 0.0
	var vz := 0.0
	var life := 0.3
	var max_life := 0.3
	var delay := 0.0
	var color := Color.WHITE
	var dark := Color.GRAY
	var size := 1.0

var gravity := 0.0
var drag := 4.0
var streak := 0.0
var bounce := 0.3
var additive := false
var parts: Array = []


func emit(pos: Vector2, vel: Vector2, life: float, color: Color, dark: Color, size := 1.0, vz := 0.0, delay := 0.0) -> void:
	var p := P.new()
	p.pos = pos
	p.vel = vel
	p.vz = vz
	p.life = life
	p.max_life = life
	p.color = color
	p.dark = dark
	p.size = size
	p.delay = delay
	parts.append(p)


func _ready() -> void:
	if additive:
		material = FxLib.add_mat()


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	var alive: Array = []
	for p: P in parts:
		if p.delay > 0.0:
			p.delay -= delta
			alive.append(p)
			continue
		p.life -= delta
		if p.life <= 0.0:
			continue
		var damp := exp( - drag * delta)
		if gravity > 0.0:
			p.vz -= gravity * delta
			p.z += p.vz * delta
			if p.z <= 0.0:
				p.z = 0.0
				if p.vz < -60.0 and bounce > 0.0:
					p.vz = - p.vz * bounce
					p.vel *= 0.4
				else:
					p.vz = 0.0
					p.vel = Vector2.ZERO
		p.vel *= damp
		p.pos += p.vel * delta
		alive.append(p)
	parts = alive
	if parts.is_empty():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	for p: P in parts:
		if p.delay > 0.0:
			continue
		var c := p.color if p.life > p.max_life / 3.0 else p.dark
		var at := (p.pos + Vector2(0, - p.z)).round()
		if streak > 0.0 and p.vel.length() > 25.0:
			draw_line(at, (at - p.vel * streak).round(), c, p.size)
		else:
			draw_rect(Rect2(at, Vector2(p.size, p.size)), c)
