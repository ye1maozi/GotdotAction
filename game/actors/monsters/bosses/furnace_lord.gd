extends Boss


const OPEN_TIME := 2.5
const SUCK_SOUND := 2.2
const PACE := 1.3
const CHAIN_SPOTS := [Vector2(-10.0, 3.0), Vector2(10.0, 3.0), Vector2(-10.0, 12.0), Vector2(10.0, 12.0)]

var phase := 1
var _sweep_cd := 0.0
var _pour_cd := 0.0
var _mark_cd := 0.0
var _dir := Vector2.RIGHT
var _mark_at := Vector2.ZERO
var _room := Rect2()
var _rest := 0.0
var _chains_left := 0
var _heat_t := 0.0
var _suck_fx_t := 0.0
var _suck_sfx_t := 0.0
var _mark_at2 := Vector2.INF
var _fire_t := 0.0


func _setup() -> void:
	phase = 1
	_sweep_cd = 1.0
	_pour_cd = 2.5
	_mark_cd = 5.0
	_rest = 0.0
	_chains_left = 0
	invulnerable = false
	anim.tint = Color.WHITE
	walks = false
	_room = Rect2(home + Vector2(-12.5, -1.5) * TILE, Vector2(25.0, 16.0) * TILE)
	arena_center = _room.get_center()
	arena_radius = 7.5 * TILE


func player_in_arena() -> bool:
	var p := _player()
	return p != null and _room.has_point(p.global_position)


func _fight(delta: float, p: Actor) -> Vector2:
	var k := delta * (PACE if phase == 2 else 1.0)
	_sweep_cd -= k
	_pour_cd -= k
	_mark_cd -= k
	_rest -= delta
	if phase == 2 and p != null:
		_suck(delta, p)
	match state:
		&"sweep":
			anim.pose_lean = -3.0
			if state_t >= float(prm("sweep_warn", 0.8)):
				_sweep(p)
			return Vector2.ZERO
		&"pour":
			anim.pose_stretch = 2.0
			if state_t >= float(prm("pour_windup", 0.5)):
				_pour(p)
			return Vector2.ZERO
		&"mark":
			if state_t >= float(prm("mark_warn", 1.0)):
				_mark_hit(p)
			return Vector2.ZERO
		&"open":
			anim.jitter(2.0, 0.05)
			if state_t >= OPEN_TIME:
				invulnerable = false
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	face(p.global_position)
	if phase == 1 and life / max_life <= 0.5:
		_change_phase()
		return Vector2.ZERO
	if _mark_cd <= 0.0:
		_mark_cd = float(prm("mark_cd", 7.0))
		_mark_at = p.global_position
		telegraph_circle(_mark_at, tiles("mark_radius", 1.6), float(prm("mark_warn", 1.0)))
		_mark_at2 = Vector2.INF
		if echo:
			_mark_at2 = arena_point(randf() * TAU, randf_range(0.3, 0.8))
			telegraph_circle(_mark_at2, tiles("mark_radius", 1.6), float(prm("mark_warn", 1.0)))
		big_warning("mark")
		go(&"mark")
		return Vector2.ZERO
	if _pour_cd <= 0.0:
		_pour_cd = float(prm("pour_cd", 6.0))
		go(&"pour")
		return Vector2.ZERO
	var reach := tiles("sweep_radius", 3.0)
	if dist_to(p) <= reach + radius and _sweep_cd <= 0.0:
		_dir = (p.global_position - global_position).normalized()
		telegraph_cone(_dir, reach + radius, deg_to_rad(float(prm("sweep_angle", 120.0)) * 0.5), float(prm("sweep_warn", 0.8)))
		go(&"sweep")
	return Vector2.ZERO


func _sweep(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -2.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	_sweep_cd = float(prm("sweep_cd", 3.0))
	var r := tiles("sweep_radius", 3.0) + radius
	var half := deg_to_rad(float(prm("sweep_angle", 120.0)) * 0.5)
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, half)
	go(&"idle")
	hit_cone(_dir, r, half + 0.15, float(prm("damage", 0.11)), 20.0)


func _pour(p: Actor) -> void:
	anim.pose_stretch = 0.0
	anim.kick(0.0, -4.0)
	combat.feedback.play(&"fire_whoosh", 0.0, 0.05)
	go(&"idle")
	var once := {}
	for i in int(prm("pour_count", 5)):
		var at := arena_point(randf() * TAU, sqrt(randf()) * 0.95)
		if i == 0 and p != null:
			at = p.global_position
		var b := DelayedBlast.new()
		b.level = level
		b.radius = tiles("pour_radius", 1.1)
		b.delay = float(prm("pour_warn", 0.9)) + randf() * 0.3
		b.damage_ratio = float(prm("pour_damage", 0.14)) * damage_mult
		b.style = "fire"
		b.once = once
		combat.add_ground(b, at)


func _mark_hit(p: Actor) -> void:
	go(&"idle")
	if _mark_at2 != Vector2.INF:
		_mark_fire(_mark_at2)
		_mark_at2 = Vector2.INF
	_mark_fire(_mark_at)


func _mark_fire(at: Vector2) -> void:
	_mark_at = at
	var r := tiles("mark_radius", 1.6)
	FxLib.fire_burst(combat.feedback, _mark_at, r)
	FxBoss.molten_pour(combat.feedback, _mark_at, r)
	var pool := BloodPool.new()
	pool.fire = true
	pool.level = level
	pool.radius = r * 0.8
	pool.duration = 4.0
	pool.damage_ratio = float(prm("burn_damage", 0.02)) * damage_mult
	combat.add_ground(pool, _mark_at)
	hit_circle(_mark_at, r, float(prm("mark_damage", 0.16)), 0.0, &"mark")


func _change_phase() -> void:
	phase = 2
	invulnerable = true
	clear_telegraphs()
	go(&"open")
	anim.tint = Color(1.0, 0.82, 0.7)
	combat.feedback.play(StringName(prm("sfx_notice", "")))
	combat.feedback.shake(1.0)
	combat.feedback.flash(Color(1.0, 0.5, 0.15), 0.3)
	FxLib.rally(combat.feedback, self, 4.0 * TILE, Color(1.0, 0.5, 0.15))
	big_warning("suck")
	_chains_left = CHAIN_SPOTS.size()
	_rest = OPEN_TIME
	for off: Vector2 in CHAIN_SPOTS:
		var c := call_minion(&"bellows_chain", home + off * TILE)
		c.set(&"lord", self)
		FxLib.dust_ring(combat.feedback, c.global_position, 8, 6.0, 40.0)


func sucking() -> bool:
	return phase == 2 and _chains_left > 0 and _rest <= 0.0


func _suck(delta: float, p: Actor) -> void:
	if not sucking():
		return
	for f in combat.friends():
		f.knockback(global_position - f.global_position, tiles("suck_speed", 1.6) * delta)
	_suck_sfx_t -= delta
	if _suck_sfx_t <= 0.0:
		_suck_sfx_t = SUCK_SOUND
		combat.feedback.play(&"furnace_suck", -5.0, 0.0)
	_suck_fx_t -= delta
	if _suck_fx_t <= 0.0:
		_suck_fx_t = 0.15
		FxLib.ember_puff(combat.feedback, p.global_position + Vector2(randf_range(-24.0, 24.0), randf_range(-24.0, 8.0)), 2)
	if echo:
		_fire_t -= delta
		if _fire_t <= 0.0:
			_fire_t = ECHO_FIRE_EVERY
			echo_fire(p.global_position + Vector2.from_angle(randf() * TAU) * randf_range(1.0, 2.5) * TILE)
	_heat_t -= delta
	if _heat_t <= 0.0:
		_heat_t = 0.5
		for f in friends_in(global_position, tiles("mouth_radius", 3.0)):
			hit_player(f, float(prm("mouth_damage", 0.04)), 0.0, Vector2.ZERO, &"mouth")


func chain_broken() -> void:
	_chains_left -= 1
	_rest = float(prm("chain_rest", 6.0))
	combat.feedback.play(&"chain_snap", 0.0, 0.08)
	combat.feedback.shake(0.5)
	if _chains_left <= 0:
		apply_vulnerable(0.5, 9999.0)
		anim.flash(0.3, Color(1.0, 0.9, 0.7))


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	if state != &"open":
		go(&"idle")


func stun(seconds: float) -> void:
	if state == &"open":
		return
	super.stun(seconds)
