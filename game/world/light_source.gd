class_name LightSource
extends Node2D


var color := Color(1.0, 0.75, 0.45)
var radius := 96.0
var energy := 1.0
var flicker := 0.0

var _phase := randf() * TAU


static func attach(parent: Node, col: Color, r: float, e := 1.0, flick := 0.0, offset := Vector2.ZERO) -> LightSource:
	var l := LightSource.new()
	l.color = col
	l.radius = r
	l.energy = e
	l.flicker = flick
	l.position = offset
	parent.add_child(l)
	return l


func _enter_tree() -> void:
	add_to_group(&"lights")


func sample(t: float) -> Vector2:
	if flicker <= 0.0:
		return Vector2(radius, energy)
	var k := sin(t * 7.0 + _phase) * 0.6 + sin(t * 13.0 + _phase * 2.0) * 0.4
	return Vector2(radius * (1.0 + k * flicker * 0.5), energy * (1.0 + k * flicker))
