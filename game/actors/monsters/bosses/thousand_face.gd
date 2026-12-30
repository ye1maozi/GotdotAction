extends Boss


const SWING_HALF := 0.87
const FAN := 0.3
const SPLIT_TIME := 0.7

var _cd := 0.0
var _bolt_cd := 0.0
var _split_cd := 0.0
var _called := false
var _dir := Vector2.RIGHT
var _decoys: Array[Monster] = []


func _setup() -> void:
	_cd = 0.5
	_bolt_cd = 2.0
	_split_cd = float(prm("split_cd", 11.0)) * 0.4
	_called = false
	_clear_decoys()


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_bolt_cd -= delta
	_split_cd -= delta
	match state:
		&"claw":
			anim.pose_lean = -3.0
			if state_t >= float(prm("windup", 0.5)):
				_claw(p)
			return Vector2.ZERO
		&"bolt":
			if state_t >= float(prm("bolt_windup", 0.5)):
				_bolts(p)
			return Vector2.ZERO
		&"split":
			anim.jitter(2.0, 0.05)
			if state_t >= SPLIT_TIME:
				_split(p)
			return Vector2.ZERO
		&"pant":
			anim.pose_stretch = -2.0 if int(state_t * 3.0) % 2 == 0 else -1.0
			if state_t >= float(prm("pant", 2.0)):
				anim.pose_stretch = 0.0
				go(&"idle")
			return Vector2.ZERO
		&"roar":
			anim.jitter(2.0, 0.05)
			if state_t >= 0.8:
				for i in int(prm("call_count", 2)):
					call_minion(&"hollow_watcher", arena_point(randf() * TAU, 0.7), int(prm("call_cap", 4)) + int(prm("copies", 3)) + 1)
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	if not _called and life / max_life <= 0.5:
		_called = true
		combat.feedback.play(StringName(prm("sfx_notice", "")))
		FxLib.rally(combat.feedback, self, arena_radius * 0.6, Color(0.6, 0.45, 1.0))
		go(&"roar")
		return Vector2.ZERO
	if _split_cd <= 0.0:
		_split_cd = float(prm("split_cd", 11.0))
		big_warning("split")
		combat.feedback.play(&"shade_split", 0.0, 0.0)
		go(&"split")
		return Vector2.ZERO
	if in_reach(p, tiles("reach", 1.6)):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			telegraph_cone(_dir, tiles("reach", 1.6) + radius, SWING_HALF, float(prm("windup", 0.5)))
			go(&"claw")
		return Vector2.ZERO
	if _bolt_cd <= 0.0 and on_screen():
		_dir = (p.global_position - global_position).normalized()
		face(p.global_position)
		go(&"bolt")
		return Vector2.ZERO
	return chase(p)


func _claw(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -2.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	var r := tiles("reach", 1.6) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	_cd = float(prm("cooldown", 1.6))
	go(&"idle")
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.08)), 12.0)


func _bolts(p: Actor) -> void:
	_bolt_cd = float(prm("bolt_cd", 4.0))
	anim.kick(4.0)
	combat.feedback.play(&"spark_crack", -2.0)
	if p != null:
		_dir = (p.global_position - global_position).normalized()
	for a in [ - FAN, 0.0, FAN]:
		shoot(Projectile.Kind.SPARK, _dir.rotated(a), float(prm("bolt_speed", 6.0)), float(prm("bolt_range", 9.0)), float(prm("bolt_damage", 0.07)), 12.0, &"bolt")
	go(&"idle")


func _split(_p: Actor) -> void:
	_clear_decoys()
	var n := int(prm("copies", 3)) + (1 if _called else 0)
	var start := randf() * TAU
	var mine := randi_range(0, n)
	for i in n + 1:
		var at := arena_point(start + TAU * i / float(n + 1), 0.75)
		FxLib.void_puff(combat.feedback, at + Vector2(0, -30), 14)
		FxBoss.face_split(combat.feedback, at)
		if i == mine:
			global_position = at
		else:
			var d := call_minion(&"face_decoy", at)
			d.global_position = at
			d.set(&"lord", self)
			_decoys.append(d)
	clear_telegraphs()
	go(&"idle")


func _clear_decoys() -> void:
	for d in _decoys:
		if is_instance_valid(d) and not d.dead:
			d.call(&"vanish")
	_decoys.clear()


func _on_damaged(dmg: float, crit: bool, from: Vector2) -> void:
	super._on_damaged(dmg, crit, from)
	if not _decoys.is_empty() and not dead:
		_clear_decoys()
		apply_vulnerable(0.5, float(prm("pant", 2.0)))
		anim.flash(0.2, Color(0.8, 0.7, 1.0))
		_split_cd = maxf(_split_cd, float(prm("split_cd", 11.0)) * 0.6)
		clear_telegraphs()
		go(&"pant")


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")


func stun(seconds: float) -> void:
	if state in [&"split", &"roar"]:
		return
	super.stun(seconds)
