extends Monster


var _cd := 0.0
var _revive_cd := 0.0
var _targets: Array = []
var _beams: Array = []
var _aim := Vector2.RIGHT


func _setup() -> void:
	_cd = randf_range(0.5, 1.5)
	_revive_cd = 1.0


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_revive_cd -= delta
	match state:
		&"chant":
			anim.pose_stretch = 1.0 + float(int(state_t * 8.0) % 2)
			_targets = _targets.filter( func(m: Variant) -> bool: return is_instance_valid(m) and m.can_revive())
			if _targets.is_empty():
				_stop_chant()
				go(&"recover")
			elif state_t >= float(prm("chant", 1.0)):
				for m in _targets:
					m.revive()
				combat.feedback.play(&"revive", -2.0)
				FxLib.rally(combat.feedback, self, 1.5 * TILE, _beam_color())
				_stop_chant()
				_revive_cd = float(prm("revive_cd", 4.0))
				go(&"recover")
			return Vector2.ZERO
		&"cast":
			if p != null:
				_aim = (p.global_position - global_position).normalized()
				face(p.global_position)
			if state_t >= float(prm("windup", 0.4)):
				anim.kick(3.0)
				part_swing(-20.0)
				combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0)
				shoot(prm("bolt", Projectile.Kind.FIREBALL), _aim, float(prm("bolt_speed", 4.5)), float(prm("bolt_range", 7.0)), float(prm("damage", 0.04)), 16.0)
				_cd = float(prm("cooldown", 2.5)) * randf_range(0.9, 1.2)
				go(&"recover")
			return Vector2.ZERO
		&"recover":
			anim.pose_stretch = 0.0
			if state_t >= 0.3:
				go(&"idle")
			return Vector2.ZERO
	if not aware or p == null:
		return wander(delta)
	if _revive_cd <= 0.0 and _start_chant():
		return Vector2.ZERO
	if _cd <= 0.0 and dist_to(p) <= tiles("bolt_range", 7.0) * 0.9 and claim_shot(float(prm("windup", 0.4)) + 0.2):
		go(&"cast")
		part_raise(float(prm("windup", 0.4)), -130.0)
		return Vector2.ZERO
	face(p.global_position)
	return keep_distance(p, tiles("keep_near", 4.0), tiles("keep_far", 6.0))


func _start_chant() -> bool:
	var kinds: Array = prm("revive_kinds", [])
	_targets.clear()
	for m in nearby_monsters(tiles("revive_range", 5.0), true):
		if m.can_revive() and kinds.has(m.kind):
			_targets.append(m)
		if _targets.size() >= int(prm("revive_count", 1)):
			break
	if _targets.is_empty():
		return false
	go(&"chant")
	part_raise(0.2, -100.0)
	combat.feedback.play(&"chant", -2.0)
	var t := float(prm("chant", 1.0))
	for m in _targets:
		face(m.global_position)
		_beams.append(FxBeam.link(combat.feedback, rig if rig != null else self, Vector2.ZERO, m, t, _beam_color(), prm("beam_core", Color(1.0, 0.8, 0.6))))
	return true


func _beam_color() -> Color:
	return prm("beam", Color(0.9, 0.2, 0.15))


func _stop_chant() -> void:
	anim.pose_stretch = 0.0
	for b in _beams:
		if is_instance_valid(b):
			b.queue_free()
	_beams.clear()
	_targets.clear()


func _on_hurt(_dmg: float) -> void:
	if state == &"chant":
		_stop_chant()
		_revive_cd = 1.0
		anim.kick(-3.0)
		go(&"recover")


func _reset_ai() -> void:
	_stop_chant()
	go(&"idle")
