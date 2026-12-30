class_name MonsterRemains
extends Node2D


var monster: Monster
var _bits: Array = []


func setup(m: Monster) -> void:
	monster = m
	var img := FxShards.image_of(m.body.texture)
	var size := img.get_size()
	var colors: Array = []
	for i in 80:
		var c := img.get_pixel(randi() % size.x, randi() % size.y)
		if c.a > 0.5:
			colors.append(c * m.anim.tint)
		if colors.size() >= 16:
			break
	if colors.is_empty():
		colors.append(Color(0.4, 0.3, 0.25))
	var bones := StringName(m.prm("death", "")) == &"bones"
	var count := 18 if bones else 12
	var spread := m.radius + (6.0 if bones else 4.0)
	for i in count:
		var a := randf() * TAU
		var r := sqrt(randf()) * spread
		var pos := Vector2(cos(a) * r, sin(a) * r * 0.45).round()
		var c: Color = colors[i % colors.size()]
		var bit := Vector2(2, 1) if bones and i % 2 == 0 else Vector2(2, 2) if i % 3 == 0 else Vector2.ONE
		_bits.append([pos, c.darkened(0.3), bit])
	queue_redraw()


func _process(_delta: float) -> void:
	if not is_instance_valid(monster):
		queue_free()
		return
	visible = monster.remains_left > 1.0 or int(monster.remains_left * 8.0) % 2 == 0


func _draw() -> void:
	for b in _bits:
		draw_rect(Rect2(b[0], b[2]), b[1])
