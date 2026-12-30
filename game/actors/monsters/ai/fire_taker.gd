extends Monster


const LIT_TEX := preload("res://assets/placeholder/monsters/fire_taker_lit.png")
const FIRE := Color(1.0, 0.62, 0.3)

var carrying := false
var _cd := 0.0
var _angry := 0.0
var _target: Campfire
var _look_t := 0.0


func _setup() -> void:
	_cd = randf() * 0.5
	if prm("lit", false):
		_take_fire(true)


func _on_hurt(_dmg: float) -> void:
	_angry = float(prm("angry", 4.0))
	if state == &"steal":
		_stop_steal()


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_angry -= delta
	match state:
		&"windup":
			anim.pose_lean = -2.0
			anim.pose_stretch = 1.0
			if state_t >= float(prm("windup", 0.5)):
				_strike(p)
			return Vector2.ZERO
		&"recover":
			if state_t >= 0.25:
				go(&"idle")
			return Vector2.ZERO
		&"steal":
			return _steal(p)

	if _angry > 0.0 and p != null:
		return _fight(p)

	if carrying and prm("flee", true):
		if p != null and global_position.distance_to(p.global_position) < 9.0 * TILE:
			var away := (global_position - p.global_position).normalized()
			return dir_to(global_position + away * 3.0 * TILE) * move_speed * 1.1
		return wander(delta)

	_look_t -= delta
	if _look_t <= 0.0:
		_look_t = 0.5
		_target = _find_fire()
	if _target != null:
		if not is_instance_valid(_target) or not _target.lit or _target.owned:
			_target = null
		else:
			var at := _target.stand()
			if global_position.distance_to(_target.global_position) < Frost.LIGHT_NEAR:
				face(_target.global_position)
				go(&"steal")
				combat.feedback.play(&"fire_whoosh", -8.0, 0.1)
				return Vector2.ZERO
			return dir_to(at) * move_speed
	if not aware or p == null:
		return wander(delta)
	return _fight(p)


func _fight(p: Actor) -> Vector2:
	if in_reach(p, tiles("reach", 0.5)):
		face(p.global_position)
		if _cd <= 0.0:
			go(&"windup")
			part_raise(float(prm("windup", 0.5)))
		return Vector2.ZERO
	return chase(p)


func _find_fire() -> Campfire:
	var fr := combat.frost
	if fr == null:
		return null
	var best: Campfire = null
	var best_d := tiles("seek", 10.0)
	for f in fr.fires:
		if not is_instance_valid(f) or not f.lit or f.owned:
			continue
		var d := global_position.distance_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f
	return best


func _steal(_p: Actor) -> Vector2:
	if not is_instance_valid(_target) or not _target.lit or _target.owned:
		_stop_steal()
		return Vector2.ZERO
	var need := float(prm("steal", 1.2))
	anim.pose_lean = 1.0
	if randf() < get_physics_process_delta_time() * 12.0:
		var from := _target.global_position + Vector2(randf_range(-5, 5), -22)
		FxLib.sparks(combat.feedback, from, (global_position + Vector2(8, -8) - from).normalized(), 1, 0.35, Vector2(40.0, 90.0))
	if state_t >= need:
		_target.extinguish()
		_take_fire()
		_target = null
		go(&"idle")
	return Vector2.ZERO


func _stop_steal() -> void:
	anim.pose_lean = 0.0
	if state == &"steal":
		go(&"idle")


func _take_fire(quiet := false) -> void:
	carrying = true
	body.texture = LIT_TEX
	anim.set_base(LIT_TEX)
	LightSource.attach(self, FIRE, 70.0, 0.8, 0.25, Vector2(8, -8))
	if quiet:
		return
	FxLib.glow(combat.feedback, global_position + Vector2(8, -8), 16.0, FIRE)
	combat.feedback.play(&"fire_burst", -10.0, 0.1)
	if combat.frost != null and combat.frost.hud != null:
		combat.frost.hud.show_toast("取火人把火抢走了！追上它", 2.0, Color(1.0, 0.6, 0.35))


func _strike(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	anim.kick(5.0, -2.0)
	part_swing()
	combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0, 0.12)
	_cd = float(prm("cooldown", 1.4))
	go(&"recover")
	if p != null and in_reach(p, tiles("reach", 0.5) + 6.0):
		hit_player(p, float(prm("damage", 0.05)), 6.0)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")
