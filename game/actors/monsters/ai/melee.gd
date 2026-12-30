extends Monster


const RISE_TIME := 1.0

var _cd := 0.0
var _buried := false


func _setup() -> void:
	_cd = randf() * 0.5
	if prm("rise", false) and not aware:
		_buried = true
		go(&"buried")
		visual.visible = false
		shadow.visible = false


func targetable() -> bool:
	return super.targetable() and not _buried


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	match state:
		&"buried":
			if aware:
				_rise()
			return Vector2.ZERO
		&"rise":
			var u := clampf(state_t / RISE_TIME, 0.0, 1.0)
			anim.pose_stretch = - roundf((body_height - 2.0) * (1.0 - u))
			if int(state_t * 10.0) % 3 == 0:
				FxLib.dust(combat.feedback, global_position, 1, 6.0)
			if state_t >= RISE_TIME:
				anim.pose_stretch = 0.0
				go(&"idle")
			return Vector2.ZERO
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
	if not aware or p == null:
		return wander(delta) if not prm("rise", false) else Vector2.ZERO
	if in_reach(p, tiles("reach", 0.5)):
		face(p.global_position)
		if _cd <= 0.0:
			_start_attack(p)
		return Vector2.ZERO
	return chase(p)


func _rise() -> void:
	_buried = false
	visual.visible = true
	shadow.visible = true
	anim.pose_stretch = - (body_height - 2.0)
	go(&"rise")
	combat.feedback.play(&"zombie_rise", -2.0)
	FxLib.dust_ring(combat.feedback, global_position, 10, 4.0, 50.0)
	var pts: Array = []
	for i in FxLib.n(SceneFeedback.of(self), 6):
		pts.append(Vector2.from_angle(randf() * TAU) * randf_range(2.0, 8.0))
	FxLib.rocks(combat.feedback, global_position, pts, [], 0.6)


func _start_attack(_p: Actor) -> void:
	go(&"windup")
	part_raise(float(prm("windup", 0.5)))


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
	if state != &"buried":
		go(&"idle")


func _draw_overlay(o: Node2D) -> void:
	if not _buried or dead:
		return

	var dirt := Color(0.3, 0.24, 0.19)
	var dark := Color(0.2, 0.16, 0.13)
	o.draw_rect(Rect2(-6, -2, 12, 2), dirt)
	o.draw_rect(Rect2(-4, -3, 8, 1), dirt)
	o.draw_rect(Rect2(-6, 0, 12, 1), dark)
	o.draw_rect(Rect2(1, -3, 1, 1), Color(0.55, 0.6, 0.45))
