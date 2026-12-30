extends Monster


const BREAK_TIME := 1.0
const PUNCH_COOLDOWN := 0.9

var _chained := false
var _punches := 0
var _next_big := &"sweep"
var _cd := 0.0
var _dir := Vector2.RIGHT


func _setup() -> void:
	_chained = prm("chained", false) and not aware
	_punches = 0
	_next_big = StringName(prm("first_big", "sweep"))
	if _chained:
		go(&"chained")


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	match state:
		&"chained":
			if aware:
				go(&"break")
				anim.pose_stretch = 3.0
				combat.feedback.play(StringName(prm("sfx_notice", "")))
			return Vector2.ZERO
		&"break":
			anim.jitter(2.0, 0.05)
			if state_t >= BREAK_TIME:
				_chained = false
				anim.pose_stretch = 0.0
				anim.kick(-4.0, -3.0)
				FxLib.chains_break(combat.feedback, global_position)
				go(&"idle")
			return Vector2.ZERO
		&"punch":
			anim.pose_lean = -3.0
			if state_t >= float(prm("punch_windup", 0.35)):
				anim.pose_lean = 0.0
				anim.kick(7.0, -2.0)
				combat.feedback.play(StringName(prm("sfx_attack", "")), -2.0)
				FxLib.dust(combat.feedback, global_position + _dir * 20.0, 6, 6.0, _dir)
				if p != null and in_reach(p, tiles("punch_reach", 1.2) + 6.0):
					hit_player(p, float(prm("punch_damage", 0.06)), 16.0, _dir)
				_punches += 1
				_cd = PUNCH_COOLDOWN / attack_speed
				go(&"idle")
			return Vector2.ZERO
		&"sweep":
			anim.pose_lean = - roundf(4.0 * minf(state_t / float(prm("sweep_warn", 0.8)), 1.0))
			if state_t >= float(prm("sweep_warn", 0.8)):
				_sweep(p)
			return Vector2.ZERO
		&"slam":
			anim.pose_stretch = roundf(4.0 * minf(state_t / float(prm("slam_warn", 1.0)), 1.0))
			if state_t >= float(prm("slam_warn", 1.0)):
				_slam(p)
			return Vector2.ZERO
		&"recover":
			anim.pose_stretch = -1.0 if int(state_t * 3.0) % 2 == 0 else 0.0
			if state_t >= float(prm("recover", 1.2)):
				anim.pose_stretch = 0.0
				go(&"idle")
			return Vector2.ZERO
	if not aware or p == null:
		return Vector2.ZERO
	var big_range := tiles("sweep_radius", 2.0) * 0.8
	if _punches >= 2 and dist_to(p) <= big_range + radius:
		_start_big(p)
		return Vector2.ZERO
	if in_reach(p, tiles("punch_reach", 1.2)):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			go(&"punch")
		return Vector2.ZERO
	return chase(p)


func _start_big(p: Actor) -> void:
	_punches = 0
	_dir = (p.global_position - global_position).normalized()
	face(p.global_position)
	if _next_big == &"sweep":
		_next_big = &"slam"
		go(&"sweep")
		var half := deg_to_rad(float(prm("sweep_angle", 80.0)) * 0.5)
		telegraph_cone(_dir, tiles("sweep_radius", 2.0), half, float(prm("sweep_warn", 0.8)))
	else:
		_next_big = &"sweep"
		go(&"slam")
		telegraph_circle(global_position, tiles("slam_radius", 2.0), float(prm("slam_warn", 1.0)))


func _sweep(p: Actor) -> void:
	var r := tiles("sweep_radius", 2.0)
	var half := deg_to_rad(float(prm("sweep_angle", 80.0)) * 0.5)
	anim.pose_lean = 0.0
	anim.kick(8.0, -3.0)
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, half)
	go(&"recover")
	if p == null:
		return
	var d := p.global_position - global_position
	if d.length() <= r + p.radius and absf(_dir.angle_to(d)) <= half + 0.15:
		hit_player(p, float(prm("sweep_damage", 0.12)), 32.0, _dir)


func _slam(p: Actor) -> void:
	var r := tiles("slam_radius", 2.0)
	anim.pose_stretch = 0.0
	anim.kick(1.0, -6.0)
	FxLib.enemy_slam(combat.feedback, global_position, r)
	if prm("slam_wave", false):
		var w := WaterWave.new()
		w.level = level
		w.r0 = r
		w.r1 = tiles("wave_radius", 6.0)
		w.speed = tiles("wave_speed", 4.0)
		w.damage_ratio = float(prm("wave_damage", 0.08)) * damage_mult
		w.slow = prm("wave_slow", [])
		w.fire = prm("wave_style", "") == "fire"
		combat.add_ground(w, global_position)
		if w.fire:
			FxLib.fire_burst(combat.feedback, global_position, r)
		else:
			FxLib.splash(combat.feedback, global_position, 1.6)
	go(&"recover")
	if p != null and p.global_position.distance_to(global_position) <= r + p.radius:
		hit_player(p, float(prm("slam_damage", 0.15)), 28.0)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	if not _chained:
		go(&"idle")


func _draw_overlay(o: Node2D) -> void:
	if not _chained or dead:
		return

	for side in [-1.0, 1.0]:
		var a := Vector2(side * 10.0, -14.0)
		var b := Vector2(side * 30.0, 4.0)
		var n := 8
		for i in n + 1:
			var p := a.lerp(b, float(i) / n).round()
			o.draw_rect(Rect2(p, Vector2(2, 2)), Color(0.55, 0.55, 0.6) if i % 2 == 0 else Color(0.35, 0.35, 0.4))
		o.draw_rect(Rect2(b + Vector2(-2, -1), Vector2(5, 3)), Color(0.3, 0.3, 0.34))
