extends Boss


const SCREAM_TIME := 1.5
const ARC_WINDUP := 0.5
const SUMMON_AT := 0.65
const PILLAR_STUN := 2.0

var phase := 1
var _sweep_cd := 0.0
var _arc_cd := 0.0
var _rain_cd := 0.0
var _charge_cd := 0.0
var _summoned := false
var _dir := Vector2.RIGHT
var _charge_left := 0.0
var _trail_d := 0.0


func _setup() -> void:
	phase = 1
	_sweep_cd = 1.0
	_arc_cd = 2.0
	_rain_cd = 3.0
	_charge_cd = 5.0
	_summoned = false
	invulnerable = false
	anim.tint = Color.WHITE
	hover = 8.0
	float_amp = 2.0
	walks = false
	if echo:
		phase = 2
		_rain_cd = 2.5
		_charge_cd = 4.0


func echo_tint() -> Color:
	return Color(0.86, 0.66, 0.82)


func _on_notice() -> void:
	combat.feedback.play(&"queen_laugh")


func _fight(delta: float, p: Actor) -> Vector2:
	_sweep_cd -= delta
	_arc_cd -= delta
	_rain_cd -= delta
	_charge_cd -= delta
	match state:
		&"sweep":
			anim.pose_lean = -3.0
			if state_t >= float(prm("sweep_warn", 0.6)):
				_sweep(p)
			return Vector2.ZERO
		&"arc":
			if state_t >= ARC_WINDUP:
				_arc(p)
			return Vector2.ZERO
		&"scream":
			anim.jitter(2.0, 0.05)
			if state_t >= SCREAM_TIME:
				invulnerable = false
				go(&"idle")
			return Vector2.ZERO
		&"rain":
			if state_t >= float(prm("rain_warn", 1.0)):
				_rain_hit(p)
			return Vector2.ZERO
		&"charge_warn":
			anim.pose_lean = -4.0
			if state_t >= float(prm("charge_warn", 0.8)):
				anim.pose_lean = 4.0
				_charge_left = tiles("charge_len", 12.0)
				combat.feedback.play(&"queen_charge")
				go(&"charge")
			return Vector2.ZERO
		&"charge":
			return _charging(delta, p)
		&"dizzy":
			if state_t >= PILLAR_STUN:
				anim.pose_lean = 0.0
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	face(p.global_position)
	var ratio := life / max_life
	if phase == 1 and ratio <= 0.5:
		_change_phase(p)
		return Vector2.ZERO
	if phase == 1 and not _summoned and ratio <= SUMMON_AT:
		_summon_imps()
	if phase == 2 and _rain_cd <= 0.0:
		_start_rain(p)
		return Vector2.ZERO
	if phase == 2 and _charge_cd <= 0.0 and dist_to(p) > TILE * 2.5:
		_start_charge(p)
		return Vector2.ZERO
	var reach := tiles("sweep_radius", 2.5)
	if dist_to(p) <= reach * 0.8 + radius:
		if _sweep_cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			telegraph_cone(_dir, reach + radius, deg_to_rad(float(prm("sweep_angle", 100.0)) * 0.5), float(prm("sweep_warn", 0.6)))
			part_raise(0.4)
			go(&"sweep")
		return Vector2.ZERO
	if _arc_cd <= 0.0 and dist_to(p) > tiles("arc_min", 4.0):
		part_raise(ARC_WINDUP, -130.0)
		go(&"arc")
		return Vector2.ZERO
	return chase(p)


func _sweep(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -2.0)
	part_swing(70.0)
	combat.feedback.play(&"queen_slash")
	_sweep_cd = float(prm("sweep_cd2", 2.0) if phase == 2 else prm("sweep_cd", 3.0))
	var r := tiles("sweep_radius", 2.5) + radius
	var half := deg_to_rad(float(prm("sweep_angle", 100.0)) * 0.5)
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, half)
	go(&"idle")
	hit_cone(_dir, r, half + 0.15, float(prm("damage", 0.1)), 20.0)


func _arc(p: Actor) -> void:
	_arc_cd = float(prm("arc_cd", 3.0))
	part_swing(60.0)
	go(&"idle")
	if p == null:
		return
	combat.feedback.play(&"queen_slash")
	shoot(Projectile.Kind.BLOOD, p.global_position - global_position, float(prm("arc_speed", 6.0)), 10.0, float(prm("damage", 0.1)), 20.0)


func _summon_imps() -> void:
	_summoned = true
	combat.feedback.play(&"queen_laugh")
	for i in 4:
		var at := arena_point(TAU * i / 4.0 + PI / 4.0, 0.85)
		var pool := BloodPool.new()
		pool.radius = 16.0
		pool.duration = 2.0
		pool.damage_ratio = 0.0
		pool.heal_ratio = 0.0
		combat.add_ground(pool, at)
		call_minion(&"imp", at)


func _change_phase(p: Actor) -> void:
	phase = 2
	invulnerable = true
	clear_telegraphs()
	go(&"scream")
	anim.tint = Color(1.0, 0.75, 0.75)
	combat.feedback.play(&"queen_scream")
	combat.feedback.shake(1.0)
	combat.feedback.flash(Color(0.8, 0.1, 0.1), 0.35)
	FxLib.rally(combat.feedback, self, tiles("scream_push", 3.0) + radius, Color(0.9, 0.1, 0.1))
	FxLib.blood_mist(combat.feedback, center(), 30)
	_rain_cd = 2.5
	_charge_cd = 6.0
	hit_circle(global_position, tiles("scream_push", 3.0) + radius, float(prm("scream_damage", 0.05)), tiles("scream_push", 3.0))


func _start_rain(p: Actor) -> void:
	_rain_cd = float(prm("rain_cd", 8.0)) * (ECHO_CD if echo else 1.0)
	combat.feedback.play(&"blood_rain")
	big_warning("rain")
	var warn := float(prm("rain_warn", 1.0))
	var r := tiles("rain_radius", 1.2)
	_rain_spots.clear()
	_rain_spots.append(p.global_position)
	var more := ECHO_RAIN if echo else 1.0
	for i in randi_range(int(prm("rain_min", 8) * more), int(prm("rain_max", 10) * more)) - 1:
		_rain_spots.append(arena_point(randf() * TAU, sqrt(randf()) * 0.9))
	for at in _rain_spots:
		telegraph_circle(at, r, warn)
	part_raise(0.3, -160.0)
	go(&"rain")


var _rain_spots: Array[Vector2] = []


func _rain_hit(p: Actor) -> void:
	part_swing(0.0)
	var r := tiles("rain_radius", 1.2)
	var hit := {}
	for at in _rain_spots:
		FxLib.glow(combat.feedback, at, r, Color(0.9, 0.1, 0.1), true)
		FxBoss.blood_rain(combat.feedback, at, r)
		for f in friends_in(at, r):
			if not hit.has(f):
				hit[f] = true
				hit_player(f, float(prm("rain_damage", 0.3)))
	combat.feedback.shake(0.5)
	_rain_spots.clear()
	go(&"idle")


func _start_charge(p: Actor) -> void:
	_charge_cd = float(prm("charge_cd", 7.0))
	_dir = (p.global_position - global_position).normalized()
	face(p.global_position)
	telegraph_line(_dir, tiles("charge_len", 12.0), radius * 2.0 + 8.0, float(prm("charge_warn", 0.8)))
	big_warning("charge")
	go(&"charge_warn")
	_charge_hit = {}


var _charge_hit := {}


func _charging(delta: float, p: Actor) -> Vector2:
	var step := tiles("charge_speed", 14.0) * delta
	var next := global_position + _dir * (step + radius)
	if combat.map != null and not combat.map.walkable_at(next):

		combat.feedback.play(&"queen_stun")
		combat.feedback.shake(1.0)
		FxLib.dust_ring(combat.feedback, next, 12, 10.0, 70.0)
		anim.pose_lean = -2.0
		stun_left = 0.0
		apply_vulnerable(0.5, PILLAR_STUN)
		go(&"dizzy")
		return Vector2.ZERO
	_charge_left -= step
	if echo:
		_trail_d += step
		if _trail_d >= ECHO_TRAIL_STEP:
			_trail_d = 0.0
			echo_trail(global_position)
	for f in combat.friends():
		if not _charge_hit.has(f) and dist_to(f) <= radius + f.radius + 4.0:
			_charge_hit[f] = true
			hit_player(f, float(prm("charge_damage", 0.35)), TILE * 1.5, _dir)
	if _charge_left <= 0.0:
		anim.pose_lean = 0.0
		go(&"idle")
		return Vector2.ZERO
	return _dir * tiles("charge_speed", 14.0)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	if state != &"scream":
		go(&"idle")


func stun(seconds: float) -> void:
	if state in [&"scream", &"charge", &"dizzy"]:
		return
	super.stun(seconds)
