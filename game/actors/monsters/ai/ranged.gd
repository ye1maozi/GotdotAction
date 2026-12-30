extends Monster


const VOLLEY_DRAW := 0.35

var _cd := 0.0
var _aim := Vector2.RIGHT
var _draw_time := 0.5


func _setup() -> void:
	_cd = randf_range(0.3, 1.2)


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	match state:
		&"draw":
			anim.pose_lean = -1.0
			if p != null:
				_aim = (p.global_position - global_position).normalized()
				face(p.global_position)
				part_aim(_aim, 0.05)
			if state_t >= _draw_time:
				_release()
			return Vector2.ZERO
		&"recover":
			if state_t >= 0.3:
				go(&"idle")
			return Vector2.ZERO
	if not aware or p == null:
		return wander(delta)
	var d := dist_to(p)
	if _cd <= 0.0 and d <= tiles("arrow_range", 9.0) * 0.9 and claim_shot(float(prm("draw", 0.5)) + 0.2):
		_begin_draw(float(prm("draw", 0.5)))
		return Vector2.ZERO
	face(p.global_position)
	return keep_distance(p, tiles("keep_near", 3.0), tiles("keep_far", 7.0), 0.75)


func _begin_draw(seconds: float) -> void:
	_draw_time = seconds
	go(&"draw")
	combat.feedback.play(StringName(prm("sfx_draw", "")), -4.0)


func order_volley() -> void:
	if dead or not aware or state == &"draw":
		return
	_cd = 0.0
	_begin_draw(VOLLEY_DRAW)


func _release() -> void:
	anim.pose_lean = 0.0
	anim.kick(-2.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0, 0.1)
	shoot(prm("arrow_kind", Projectile.Kind.ARROW), _aim, float(prm("arrow_speed", 7.0)), float(prm("arrow_range", 9.0)), float(prm("damage", 0.04)), 14.0)
	_cd = float(prm("cooldown", 1.8)) * randf_range(0.9, 1.2)
	if rig != null:
		rig.play([[0.25, rig.idle_angle, Vector2.ZERO]])
	go(&"recover")


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	go(&"idle")
