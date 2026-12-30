extends "res://game/actors/monsters/ai/melee.gd"


var _volley_cd := 0.0


func _setup() -> void:
	super._setup()
	_volley_cd = 2.0


func _think(delta: float, p: Actor) -> Vector2:
	_volley_cd -= delta
	if aware and _volley_cd <= 0.0 and state == &"idle":
		_order_volley()
	return super._think(delta, p)


func _order_volley() -> void:
	_volley_cd = float(prm("volley_cd", 6.0))
	var archers: Array[Monster] = []
	for m in nearby_monsters(tiles("volley_range", 7.0)):
		if m.has_method(&"order_volley"):
			archers.append(m)
	if archers.is_empty():
		return
	part_raise(0.15, -150.0)
	if rig != null:
		rig.play([[0.15, -150.0, Vector2(0, -3)], [0.6, -150.0, Vector2(0, -3)], [0.85, rig.idle_angle, Vector2.ZERO]])
	SceneFeedback.of(self).play(&"captain_shout")
	FxLib.rally(SceneFeedback.of(self), self, 2.0 * TILE, Color(0.85, 0.85, 0.7))
	for a in archers:
		a.call(&"order_volley")


func _modify_incoming(amount: float, from: Vector2) -> float:
	if state == &"windup" or stun_left > 0.0:
		return amount
	var to_attacker := from - global_position
	if to_attacker.x * facing <= 0.0:
		return amount
	SceneFeedback.of(self).play(&"shield_block", -2.0, 0.1)
	FxLib.sparks(SceneFeedback.of(self), center() + Vector2(facing * 8.0, 0), to_attacker.normalized(), 8, 0.7)
	anim.kick(-2.0)
	return amount * (1.0 - float(prm("block", 0.7)))
