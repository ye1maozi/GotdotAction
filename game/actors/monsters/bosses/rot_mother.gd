extends Boss


const SWELL := 0.6
const PUSTULES := [Vector2(-22, -2), Vector2(24, 0), Vector2(-12, 4), Vector2(14, 5)]
const PUSTULE_LIFT := [30.0, 26.0, 16.0, 14.0]

var _slap_cd := 0.0
var _spew_cd := 0.0
var _birth_cd := 0.0
var _dir := Vector2.DOWN
var _target := Vector2.ZERO
var _pustules: Array[Monster] = []


func _setup() -> void:
	_slap_cd = 1.0
	_spew_cd = float(prm("spew_cd", 6.0)) * 0.6
	_birth_cd = 3.0
	move_speed = 0.0
	if _pustules.is_empty() or _pustules.all( func(x): return not is_instance_valid(x)):
		_grow_pustules.call_deferred()


func _grow_pustules() -> void:
	for q in _pustules:
		if is_instance_valid(q):
			q.queue_free()
	_pustules.clear()
	for i in PUSTULES.size():
		var q := MonsterDefs.create(&"pustule")
		q.set(&"mother", self)
		q.set(&"offset", PUSTULES[i])
		q.hover = PUSTULE_LIFT[i]
		q.position = global_position + PUSTULES[i]
		get_parent().add_child(q)
		q.set_level(level)
		q.max_life = Progression.monster_life(level) * 0.8 * combat.mob_mult.x
		q.life = q.max_life
		_pustules.append(q)


func _on_notice() -> void:
	combat.feedback.play(&"mother_groan")


func _after_move(_delta: float) -> void:
	global_position = home


func _fight(delta: float, p: Actor) -> Vector2:
	_slap_cd -= delta
	_spew_cd -= delta
	_birth_cd -= delta
	if p != null and state == &"idle":
		face(p.global_position)
	match state:
		&"slap":
			anim.pose_lean = -2.0
			if state_t >= float(prm("slap_warn", 0.6)):
				_slap(p)
			return Vector2.ZERO
		&"spew":
			anim.pose_stretch = roundf(3.0 * minf(state_t / float(prm("spew_warn", 0.8)), 1.0))
			if state_t >= float(prm("spew_warn", 0.8)):
				_spew(p)
			return Vector2.ZERO
		&"birth":
			anim.pose_stretch = - roundf(4.0 * minf(state_t / SWELL, 1.0))
			if state_t >= SWELL:
				_birth()
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	if _spew_cd <= 0.0:
		_spew_cd = float(prm("spew_cd", 6.0))
		_dir = (p.global_position - global_position).normalized()
		telegraph_cone(_dir, tiles("spew_radius", 4.0), deg_to_rad(float(prm("spew_angle", 100.0)) * 0.5), float(prm("spew_warn", 0.8)))
		big_warning("spew")
		go(&"spew")
	elif _birth_cd <= 0.0:
		_birth_cd = float(prm("birth_cd", 8.0))
		go(&"birth")
	elif _slap_cd <= 0.0 and dist_to(p) <= tiles("slap_range", 2.0) + radius:
		_slap_cd = float(prm("slap_cd", 2.0))
		_target = p.global_position
		telegraph_circle(_target, tiles("slap_radius", 1.5), float(prm("slap_warn", 0.6)))
		go(&"slap")
	return Vector2.ZERO


func _slap(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(6.0, -2.0)
	combat.feedback.play(&"mother_slam")
	var r := tiles("slap_radius", 1.5)
	FxLib.enemy_slam(combat.feedback, _target, r)
	go(&"idle")
	hit_circle(_target, r, float(prm("slap_damage", 0.1)), 16.0)


func _spew(p: Actor) -> void:
	anim.pose_stretch = 0.0
	anim.kick(4.0, 2.0)
	combat.feedback.play(&"mother_spew")
	var r := tiles("spew_radius", 4.0)
	var half := deg_to_rad(float(prm("spew_angle", 100.0)) * 0.5)
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, half)
	FxBoss.rot_spew(combat.feedback, global_position, _dir, r, half)
	go(&"idle")
	var pool := BloodPool.new()
	pool.radius = r * 0.4
	pool.duration = 3.0
	pool.damage_ratio = float(prm("spew_pool_damage", 0.02)) * damage_mult
	pool.heal_ratio = 0.0
	pool.level = level
	elem_into(pool, &"spew")
	pool.modulate = Color(0.75, 1.0, 0.45)
	combat.add_ground(pool, combat.map.nearest_walkable(global_position + _dir * r * 0.55) if combat.map != null else global_position + _dir * r * 0.55)
	hit_cone(_dir, r, half + 0.1, float(prm("spew_damage", 0.2)), 12.0, &"spew")


func _birth() -> void:
	anim.pose_stretch = 0.0
	anim.kick(0.0, 3.0)
	combat.feedback.play(&"mother_birth")
	FxLib.blood_mist(combat.feedback, center(), 10)
	for i in 2:
		var at := global_position + _dir.rotated((i - 0.5) * 0.8) * TILE * 2.0
		call_minion(&"corpse", at, int(prm("birth_cap", 6)))
	go(&"idle")


func pustule_popped(q: Monster) -> void:
	_pustules.erase(q)
	if dead:
		return
	take_damage(max_life * float(prm("pustule_cut", 0.08)), true, q.global_position)


func corpse_blast() -> void:
	take_damage(max_life * 0.05, false, global_position + Vector2(0, 10))


func reset_fight() -> void:
	super.reset_fight()
	_grow_pustules()


func _on_died() -> void:
	for q in _pustules:
		if is_instance_valid(q) and not q.dead:
			q.queue_free()
	_pustules.clear()
	super._on_died()


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")


func stun(_seconds: float) -> void:
	pass
