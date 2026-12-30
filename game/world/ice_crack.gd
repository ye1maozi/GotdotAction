class_name IceCrack
extends Node2D


const TEX := preload("res://assets/tiles/shared/act6_crack.png")
const HALF := Vector2(12.0, 5.0)

var temp := false
var _t := randf() * 10.0
var _puffs: Array = []


func _ready() -> void:
	for i in 5:
		_puffs.append(Vector3(randf_range(-10.0, 10.0), randf(), randf_range(0.6, 1.2)))


func covers(pos: Vector2) -> bool:
	var d := pos - global_position
	return absf(d.x) <= HALF.x and absf(d.y) <= HALF.y


func _process(delta: float) -> void:
	_t += delta
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	draw_texture(TEX, Vector2( - TEX.get_width() * 0.5, - TEX.get_height() * 0.5).round())
	for p: Vector3 in _puffs:
		var u := fposmod(p.y + _t * 0.4 * p.z, 1.0)
		var x := p.x + sin(_t * 1.3 + p.x) * 2.0 * u
		var y := - u * 22.0
		var a := 0.55 * (1.0 - u)
		var s := 1.0 if u < 0.5 else 2.0
		draw_rect(Rect2(Vector2(x, y).round(), Vector2(s, s)), Color(0.78, 0.9, 1.0, a))
