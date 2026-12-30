extends Monster


const FLEE_TIME := 1.5
const CROUCH := 0.35
const POUNCE_TIME := 0.3
const POUNCE_SPEED := 3.2

var _slot := Vector2.ZERO
var _reach := 0.0
var _pounce := 0.0
var _cd := 0.0
var _flee_dir := Vector2.ZERO
var _pounce_cd := 0.0
var _pounce_dir := Vector2.ZERO


func _setup() -> void:
	_slot = Vector2.from_angle(randf() * TAU)
	_reach = tiles("reach", 0.4)
	_pounce = tiles("pounce", 0.0)
	_cd = randf() * 0.5
	_pounce_cd = randf() * float(prm("pounce_cd", 3.0))


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_pounce_cd -= delta
	match state:
		&"crouch":
			anim.pose_lean = -3.0
			if state_t >= CROUCH:
				anim.pose_lean = 1.0
				anim.kick(5.0, -2.0)
				go(&"pounce")
			return Vector2.ZERO
		&"pounce":
			if state_t >= POUNCE_TIME or (p != null and in_reach(p, tiles("reach", 0.4))):
				_strike(p)
				return Vector2.ZERO
			return _pounce_dir * move_speed * POUNCE_SPEED
		&"windup":
			anim.pose_lean = -2.0
			if state_t >= float(prm("windup", 0.3)):
				_strike(p)
			return Vector2.ZERO
		&"recover":
			if state_t >= 0.15:
				go(&"idle")
			return Vector2.ZERO
		&"flee":
			if state_t >= FLEE_TIME:
				go(&"idle")
			return _flee_dir * move_speed
	if not aware or p == null:
		return wander(delta)
	var reach := _reach
	var pounce := _pounce
	if pounce > 0.0 and _pounce_cd <= 0.0 and not in_reach(p, reach + TILE) and in_reach(p, pounce):
		_pounce_cd = float(prm("pounce_cd", 3.0))
		face(p.global_position)
		_pounce_dir = dir_to(p.global_position)
		part_raise(CROUCH)
		go(&"crouch")
		return Vector2.ZERO
	if in_reach(p, reach):
		face(p.global_position)
		if _cd <= 0.0:
			_start_attack()
		return Vector2.ZERO
	var to := p.global_position - global_position
	if to.length_squared() < 9.0 * TILE * TILE:
		var spot := p.global_position + _slot * (radius + p.radius + reach * 0.5)
		return dir_to(spot) * move_speed
	return dir_to(p.global_position) * move_speed


func _start_attack() -> void:
	go(&"windup")
	part_raise(float(prm("windup", 0.3)))


func _strike(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(4.0, -1.0)
	part_swing()
	combat.feedback.play(StringName(prm("sfx_attack", "")), -4.0, 0.15)
	_cd = float(prm("cooldown", 0.9))
	go(&"recover")
	if p != null and in_reach(p, tiles("reach", 0.4) + 4.0):
		hit_player(p, float(prm("damage", 0.03)))


func _on_ally_died(ally: Monster) -> void:
	if not aware or rally_left > 0.0 or state == &"flee" or randf() >= float(prm("flee", 0.0)):
		return
	var p := _player()
	var from := p.global_position if p != null else ally.global_position
	_flee_dir = (global_position - from).normalized().rotated(randf_range(-0.6, 0.6))
	anim.pose_lean = 0.0
	part_swing(-30.0)
	go(&"flee")
	combat.feedback.play(StringName(prm("sfx_notice", "")), -2.0, 0.2)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	go(&"idle")
