extends "res://game/actors/monsters/ai/melee.gd"


var _horn_cd := 0.0
var _mules: Array = []


func _setup() -> void:
	super._setup()
	_horn_cd = 2.5


func _think(delta: float, p: Actor) -> Vector2:
	_horn_cd -= delta
	match state:
		&"horn":
			anim.pose_stretch = 1.0 if int(state_t * 8.0) % 2 == 0 else 0.0
			if state_t >= 0.5:
				anim.pose_stretch = 0.0
				go(&"horn_recover")
			return Vector2.ZERO
		&"horn_recover":
			if state_t >= 0.8:
				go(&"idle")
			return Vector2.ZERO
	if state != &"idle" or not aware or p == null:
		return super._think(delta, p)
	if _horn_cd <= 0.0 and on_screen() and _alive_mules() < int(prm("horn_cap", 6)):
		_blow(p)
		return Vector2.ZERO
	if in_reach(p, tiles("reach", 0.6)):
		return super._think(delta, p)
	var d := dist_to(p)
	if d > tiles("keep_far", 6.0):
		return chase(p)
	return keep_distance(p, tiles("keep_near", 3.0), tiles("keep_far", 6.0))


func _alive_mules() -> int:
	var n := 0
	for m in _mules:
		if is_instance_valid(m) and not (m as Monster).dead:
			n += 1
	return n


func _blow(p: Actor) -> void:
	_horn_cd = float(prm("horn_cd", 8.0)) * randf_range(0.9, 1.15)
	go(&"horn")
	if anim.poses.has(&"raise"):
		anim.pose(&"raise")
	face(p.global_position)
	anim.kick(-2.0, 2.0)
	SceneFeedback.of(self).play(StringName(prm("sfx_horn", "caravan_horn")), -1.0, 0.05)
	FxLib.rally(SceneFeedback.of(self), self, tiles("horn_range", 3.0), Color(1.0, 0.85, 0.55))
	SceneFeedback.of(self).shake(0.15)
	var dir := (p.global_position - global_position).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(facing, 0)
	var side := dir.orthogonal()
	var n := int(prm("horn_count", 3))
	var gap := tiles("horn_gap", 2.0)
	var warn := float(prm("horn_warn", 1.2))
	var k := StringName(prm("horn_kind", "pack_mule"))
	for i in n:
		var off := (float(i) - (n - 1) * 0.5) * gap
		var at := global_position - dir * TILE + side * off
		var m := summon(k, at)
		m.set_meta(&"summoned", true)
		_mules.append(m)

		var lane := m.global_position.distance_to(p.global_position + side * off) / TILE + 3.0
		m.def = m.def.duplicate()
		m.def["warn"] = warn
		m.def["charge_len"] = clampf(lane, 5.0, 11.0)
		if m.has_method(&"_begin_warn"):
			m.call(&"_begin_warn", dir)
