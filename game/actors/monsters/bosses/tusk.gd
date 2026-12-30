extends Boss


const WAVES := [0.75, 0.5, 0.25]
const SCREAM := 1.0
const RAGE_MULT := 1.3

var _cd := 0.0
var _leap_cd := 0.0
var _hits := 0
var _wave := 0
var _rage := false
var _leap_from := Vector2.ZERO
var _leap_to := Vector2.ZERO
var _dir := Vector2.RIGHT


func _setup() -> void:
	_cd = 0.0
	_leap_cd = 2.0
	_wave = 0
	_rage = false
	anim.tint = Color.WHITE
	visual.position.y = 0.0


func _speed() -> float:
	return RAGE_MULT if _rage else 1.0


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta * _speed()
	_leap_cd -= delta
	match state:
		&"slash":
			anim.pose_lean = -3.0
			var w := float(prm("windup", 0.4)) / _speed()
			if state_t >= w + _hits * float(prm("slash_gap", 0.25)):
				_slash(p)
			return Vector2.ZERO
		&"leap_warn":
			anim.pose_stretch = -3.0
			anim.jitter(1.0, 0.05)
			if state_t >= 0.25:
				go(&"leap")
				combat.feedback.play(&"tusk_leap")
				anim.pose_stretch = 3.0
			return Vector2.ZERO
		&"leap":
			var t := minf(state_t / (float(prm("leap_warn", 0.8)) - 0.25), 1.0)
			global_position = _leap_from.lerp(_leap_to, t)
			visual.position.y = - roundf(sin(t * PI) * 48.0)
			if t >= 1.0:
				_land(p)
			return Vector2.ZERO
		&"pant", &"scream":
			if state == &"scream":
				anim.jitter(2.0, 0.05)
			else:
				anim.pose_stretch = -1.0 if int(state_t * 3.0) % 2 == 0 else 0.0
			var wait := SCREAM if state == &"scream" else float(prm("pant", 1.0))
			if state_t >= wait:
				anim.pose_stretch = 0.0
				if state == &"scream":
					_spawn_wave()
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO

	var ratio := life / max_life
	if _wave < WAVES.size() and ratio <= WAVES[_wave]:
		_wave += 1
		go(&"scream")
		combat.feedback.play(&"tusk_screech")
		FxLib.rally(combat.feedback, self, arena_radius, Color(1.0, 0.4, 0.15))
		return Vector2.ZERO
	if not _rage and ratio <= 0.5:
		_rage = true
		anim.tint = Color(1.0, 0.6, 0.5)
		combat.feedback.play(&"tusk_roar")
		FxLib.sparks(combat.feedback, center(), Vector2.UP, 14)
	var d := dist_to(p)
	if _leap_cd <= 0.0 and d >= tiles("leap_min", 3.0) and d <= tiles("leap_max", 7.0):
		_start_leap(p)
		return Vector2.ZERO
	if in_reach(p, tiles("reach", 1.3)):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			_hits = 0
			go(&"slash")
		return Vector2.ZERO
	return chase(p, _speed())


func _slash(p: Actor) -> void:
	anim.kick(7.0, -2.0)
	part_swing(60.0 if _hits == 0 else -20.0)
	combat.feedback.play(&"tusk_slash")
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, tiles("reach", 1.3) + radius, deg_to_rad(50.0))
	if p != null and in_reach(p, tiles("reach", 1.3) + 6.0):
		hit_player(p, float(prm("damage", 0.06)), 10.0, _dir)
	_hits += 1
	if _hits >= 2:
		anim.pose_lean = 0.0
		_cd = float(prm("cooldown", 1.6))
		go(&"idle")


func _start_leap(p: Actor) -> void:
	_leap_cd = float(prm("leap_cd_rage", 4.0) if _rage else prm("leap_cd", 6.0))
	_leap_from = global_position
	_leap_to = p.global_position
	face(_leap_to)
	telegraph_circle(_leap_to, tiles("leap_radius", 1.5), float(prm("leap_warn", 0.8)))
	big_warning("leap")
	go(&"leap_warn")


func _land(p: Actor) -> void:
	visual.position.y = 0.0
	anim.pose_stretch = 0.0
	anim.kick(0.0, -6.0)
	combat.feedback.play(&"tusk_land")
	combat.feedback.shake(0.7)
	var r := tiles("leap_radius", 1.5)
	FxBoss.tusk_land(combat.feedback, global_position, r)
	hit_circle(global_position, r, float(prm("leap_damage", 0.18)), tiles("leap_knock", 1.5))
	go(&"pant")


func _spawn_wave() -> void:
	var n := randi_range(int(prm("wave_min", 6)), int(prm("wave_max", 8)))
	for i in n:
		var hole := arena_point(TAU * (i % 4) / 4.0 + PI / 4.0, 0.9)
		var m := call_minion(&"imp", hole + Vector2.from_angle(randf() * TAU) * 10.0)
		if m != null:
			m.rally_left = 5.0


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	if state == &"leap":
		global_position = _leap_to
		visual.position.y = 0.0
	go(&"idle")


func stun(seconds: float) -> void:
	if state in [&"scream", &"leap", &"leap_warn"]:
		return
	super.stun(seconds)
