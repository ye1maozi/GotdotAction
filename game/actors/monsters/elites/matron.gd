extends "res://game/actors/monsters/ai/caster.gd"


const SACRIFICE_TIME := 0.6

var _shield_cd := 0.0
var _sac_cd := 0.0
var _victim: Monster


func _setup() -> void:
	super._setup()
	hover = 4.0
	_shield_cd = 1.0
	_sac_cd = 0.0


func _think(delta: float, p: Actor) -> Vector2:
	_shield_cd -= delta
	_sac_cd -= delta
	if state == &"sacrifice":
		anim.pose_stretch = 2.0
		if not is_instance_valid(_victim) or _victim.dead:
			anim.pose_stretch = 0.0
			go(&"recover")
		elif state_t >= SACRIFICE_TIME:
			_victim.revivable = false
			_victim.take_damage(_victim.life + _victim.shield_hp + 1.0, false, global_position)
			heal(max_life * float(prm("sacrifice_heal", 0.3)))
			FxLib.blood_mist(SceneFeedback.of(self), center(), 20)
			FxLib.glow(SceneFeedback.of(self), center(), 16.0, Color(1.0, 0.3, 0.3)).grow = 1.8
			anim.pose_stretch = 0.0
			go(&"recover")
		return Vector2.ZERO
	if aware and state == &"idle":
		if life < max_life * 0.4 and _sac_cd <= 0.0 and _start_sacrifice():
			return Vector2.ZERO
		if _shield_cd <= 0.0:
			_cast_shields()
	return super._think(delta, p)


func _cast_shields() -> void:
	_shield_cd = float(prm("shield_cd", 8.0))
	var ratio := float(prm("shield_ratio", 0.3))
	shield_hp = max_life * ratio
	SceneFeedback.of(self).play(&"blood_shield", -2.0)
	FxLib.rally(SceneFeedback.of(self), self, tiles("shield_range", 5.0), Color(0.9, 0.15, 0.2))
	for m in nearby_monsters(tiles("shield_range", 5.0)):
		if m.family == family:
			m.shield_hp = m.max_life * ratio
			FxBeam.link(SceneFeedback.of(self), self, Vector2(0, - body_height * 0.6), m, 0.35, Color(0.9, 0.15, 0.2), Color(1.0, 0.7, 0.7))


func _start_sacrifice() -> bool:
	var best: Monster = null
	for m in nearby_monsters(4.0 * TILE):
		if m.family == family and not m.elite:
			if best == null or m.global_position.distance_to(global_position) < best.global_position.distance_to(global_position):
				best = m
	if best == null:
		return false
	_victim = best
	_sac_cd = float(prm("sacrifice_cd", 10.0))
	go(&"sacrifice")
	SceneFeedback.of(self).play(&"nun_whisper", 0.0)
	FxBeam.link(SceneFeedback.of(self), _victim, Vector2(0, -12), self, SACRIFICE_TIME, Color(0.9, 0.1, 0.15), Color(1.0, 0.6, 0.6))
	_victim.stun(SACRIFICE_TIME + 0.1)
	return true
