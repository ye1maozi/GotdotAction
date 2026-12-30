extends Monster


var _touch_cd := 0.0


func _setup() -> void:
	walks = false
	float_amp = 1.5


func _think(delta: float, p: Actor) -> Vector2:
	_touch_cd -= delta
	if p != null and _touch_cd <= 0.0 and in_reach(p, 0.15 * TILE):
		_sting(p)
	var t := combat.tide
	if t == null or not t.wet(MapGrid.cell_of(global_position)):
		float_amp = 0.0
		visual.position.y = 0.0
		return Vector2.ZERO
	float_amp = 1.5
	var v := chase(p, float(prm("drift", 0.6))) if aware and p != null else wander(delta) * 0.6
	if v == Vector2.ZERO:
		return v
	var ahead := global_position + v.normalized() * (radius + 4.0)
	if not t.wet(MapGrid.cell_of(ahead)):
		return Vector2.ZERO
	return v


func _sting(p: Actor) -> void:
	_touch_cd = float(prm("touch_cd", 2.0))
	combat.feedback.play(&"spark_crack", -6.0, 0.1)
	FxLib.glow(combat.feedback, p.global_position + Vector2(0, -10), 10.0, Color(0.65, 0.95, 1.0))
	hit_player(p, float(prm("damage", 0.05)))
	if p.has_method(&"paralyze"):
		p.call(&"paralyze", float(prm("paralyze", 1.0)), Color(0.7, 0.95, 1.0))
	anim.kick(-2.0)
