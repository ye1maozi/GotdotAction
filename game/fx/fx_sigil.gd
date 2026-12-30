class_name FxSigil
extends Fx


var texture: Texture2D
var radius := 48.0
var squash := 0.5
var life := 1.2
var steps := 48
var spin := 1

const IN := 0.2
const OUT := 0.2


func _ready() -> void:
	loop = true
	super ()


func _tick(_delta: float) -> void:
	if time >= life:
		queue_free()


func _draw() -> void:
	if texture == null:
		return
	var w := texture.get_width() / frames
	var h := texture.get_height()
	var n := clampi(int(TAU * radius * 0.75 / (w * 0.9)), 6, 40)
	var shown := n
	if time < IN:
		shown = int(n * time / IN) + 1
	elif time > life - OUT:
		shown = int(n * (life - time) / OUT)
	var src := Rect2(w * (frame % frames), 0, w, h)
	var turn := TAU * float(frame * spin % steps) / steps
	for i in mini(shown, n):
		var a := TAU * i / n + turn
		var pt := Vector2(cos(a) * radius, sin(a) * radius * squash)
		var tangent := Vector2( - sin(a) * radius, cos(a) * radius * squash).angle()
		draw_set_transform(pt.round(), tangent, Vector2.ONE)
		draw_texture_rect_region(texture, Rect2( - w / 2, - h / 2, w, h), src)
	draw_set_transform(Vector2.ZERO)
