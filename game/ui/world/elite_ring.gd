extends Node2D

var m: Monster


func _process(_delta: float) -> void:
	visible = m.targetable()
	queue_redraw()


func _draw() -> void:
	var r := m.radius + 6.0 + float(int(m._clock * 4.0) % 2)
	var sq := Vector2(1.0, 0.42)
	if m.elite:
		PrimDraw.arc(self, Vector2.ZERO, r, 0.0, TAU, 32, Color(0.95, 0.75, 0.25, 0.85), 1.0, sq)
		PrimDraw.arc(self, Vector2.ZERO, r - 2.0, 0.0, TAU, 32, Color(0.8, 0.5, 0.15, 0.45), 1.0, sq)
	elif m.champion:
		PrimDraw.arc(self, Vector2.ZERO, r - 2.0, 0.0, TAU, 32, Color(0.4, 0.55, 1.0, 0.7), 1.0, sq)
	var k := 0
	for a in m.affixes:
		if MonsterAffixes.COLORS.has(a):
			k += 1
			var rr := (Monster.COLD_RADIUS if a == &"cold" else r + 3.0 * k)
			var c: Color = MonsterAffixes.COLORS[a]
			c.a = 0.35 if a == &"cold" else 0.7
			PrimDraw.arc(self, Vector2.ZERO, rr, 0.0, TAU, 40, c, 1.0, sq)

	if &"swift" in m.affixes and m.anim.move_ratio > 0.0:
		draw_set_transform(Vector2(-6.0 * m.facing, m.visual.position.y), 0.0, Vector2(m.facing, 1.0) * m.bob.scale)
		draw_texture(m.body.texture, m.body.offset, Color(1, 1, 1, 0.25))
		draw_set_transform(Vector2.ZERO)
