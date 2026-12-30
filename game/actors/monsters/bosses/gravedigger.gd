extends Boss


const SINK := 0.5
const HUG_TIME := 2.0

var _bolt_cd := 0.0
var _raise_cd := 0.0
var _burrow_cd := 0.0
var _hug := 0.0
var _dir := Vector2.RIGHT
var _burrowed := false
var _escort_done := false


func _setup() -> void:
	_bolt_cd = 1.5
	_raise_cd = float(prm("raise_cd", 12.0)) * 0.5
	_burrow_cd = float(prm("burrow_cd", 10.0))
	_hug = 0.0
	_set_burrowed(false)
	_escort_done = false


func _on_notice() -> void:
	combat.feedback.play(&"gravedigger_laugh")
	if not _escort_done:
		_escort_done = true
		for i in 2:
			call_minion(&"skeleton", global_position + Vector2(-20.0 + 40.0 * i, 16.0))


func targetable() -> bool:
	return super.targetable() and not _burrowed


func _fight(delta: float, p: Actor) -> Vector2:
	_bolt_cd -= delta
	_raise_cd -= delta
	_burrow_cd -= delta
	match state:
		&"bolt":
			if state_t >= float(prm("bolt_windup", 0.4)):
				_bolt(p)
			return Vector2.ZERO
		&"shovel":
			anim.pose_lean = -3.0
			if state_t >= float(prm("shovel_windup", 0.5)):
				_shovel(p)
			return Vector2.ZERO
		&"chant":
			anim.jitter(1.0, 0.05)
			if int(state_t * 8.0) % 2 == 0:
				FxLib.glow(combat.feedback, hand_pos(), 10.0, Color(0.4, 1.0, 0.5))
			if state_t >= float(prm("chant", 1.5)):
				_raise()
			return Vector2.ZERO
		&"sink":
			if state_t >= SINK:
				_set_burrowed(true)
				combat.feedback.play(&"burrow_move")
				go(&"tunnel")
			return Vector2.ZERO
		&"tunnel":
			if p == null:
				return Vector2.ZERO
			if int(state_t * 10.0) % 3 == 0:
				FxLib.dust(combat.feedback, global_position, 2, 4.0)
			if state_t >= float(prm("burrow_chase", 3.0)) or dist_to(p) < TILE * 0.5:
				_dir = p.global_position
				telegraph_circle(p.global_position, tiles("burrow_radius", 1.5), float(prm("burrow_warn", 1.0)))
				big_warning("burrow")
				go(&"rise_warn")
				return Vector2.ZERO
			return dir_to(p.global_position) * tiles("burrow_speed", 3.5)
		&"rise_warn":

			global_position = global_position.move_toward(_dir, 60.0 * delta)
			if state_t >= float(prm("burrow_warn", 1.0)):
				_burst(p)
			return Vector2.ZERO
		&"daze":
			if state_t >= float(prm("daze", 1.5)):
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	var d := dist_to(p)
	_hug = _hug + delta if d < tiles("shovel_reach", 1.5) + radius else 0.0
	if _burrow_cd <= 0.0 or _hug >= HUG_TIME:
		_burrow_cd = float(prm("burrow_cd", 10.0))
		_hug = 0.0
		combat.feedback.play(&"burrow_down")
		FxLib.dust_ring(combat.feedback, global_position, 10, radius, 40.0)
		go(&"sink")
		return Vector2.ZERO
	if _raise_cd <= 0.0:
		go(&"chant")
		combat.feedback.play(&"chant")
		part_raise(0.3, -150.0)
		return Vector2.ZERO
	if in_reach(p, tiles("shovel_reach", 1.5)):
		face(p.global_position)
		_dir = (p.global_position - global_position).normalized()
		telegraph_cone(_dir, tiles("shovel_reach", 1.5) + radius, PI / 4.0, float(prm("shovel_windup", 0.5)))
		part_raise(0.3)
		go(&"shovel")
		return Vector2.ZERO
	if _bolt_cd <= 0.0 and on_screen():
		face(p.global_position)
		part_aim(p.global_position - global_position)
		go(&"bolt")
		return Vector2.ZERO
	face(p.global_position)
	return keep_distance(p, tiles("keep_near", 4.0), tiles("keep_far", 6.0))


func _bolt(p: Actor) -> void:
	_bolt_cd = float(prm("bolt_cd", 2.5))
	go(&"idle")
	if p == null:
		return
	combat.feedback.play(&"bone_bolt")
	var aim := p.global_position - global_position
	var spread := deg_to_rad(float(prm("bolt_spread", 15.0)))
	for i in [-1, 0, 1]:
		shoot(Projectile.Kind.BONE, aim.rotated(spread * i), float(prm("bolt_speed", 5.0)), float(prm("bolt_range", 8.0)), float(prm("damage", 0.05)), 30.0, &"bolt")


func _shovel(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -2.0)
	part_swing(70.0)
	combat.feedback.play(&"shovel_swing")
	var r := tiles("shovel_reach", 1.5) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, PI / 4.0)
	go(&"idle")
	hit_cone(_dir, r, PI / 4.0 + 0.15, float(prm("shovel_damage", 0.07)), 16.0)


func _raise() -> void:
	_raise_cd = float(prm("raise_cd", 12.0))
	go(&"idle")
	combat.feedback.play(&"revive")
	combat.feedback.flash(Color(0.4, 1.0, 0.5), 0.12)
	for i in randi_range(int(prm("raise_min", 3)), int(prm("raise_max", 4))):
		var at := arena_point(randf() * TAU, randf_range(0.4, 0.9))
		FxLib.glow(combat.feedback, at, 12.0, Color(0.4, 1.0, 0.5), true)
		call_minion(&"zombie", at, int(prm("raise_cap", 6)))
	for m in nearby_monsters(tiles("raise_range", 6.0), true):
		if m.can_revive():
			m.revive()


func _on_hurt(_dmg: float) -> void:
	if state == &"chant":
		_raise_cd = float(prm("raise_retry", 4.0))
		anim.flash(0.15, Color(0.5, 1.0, 0.5))
		FxLib.sparks(combat.feedback, center(), Vector2.UP, 8)
		combat.damage_text(global_position + Vector2(0, - body_height - 8), "打断", Color(0.6, 1.0, 0.6))
		go(&"idle")


func _burst(p: Actor) -> void:
	_set_burrowed(false)
	combat.feedback.play(&"burrow_burst")
	combat.feedback.shake(0.6)
	var r := tiles("burrow_radius", 1.5)
	FxLib.enemy_slam(combat.feedback, global_position, r)
	FxBoss.grave_burst(combat.feedback, global_position, r)
	for f in friends_in(global_position, r):
		hit_player(f, float(prm("burrow_damage", 0.2)), 12.0)
		f.launch(160.0)
	apply_vulnerable(0.5, float(prm("daze", 1.5)))
	go(&"daze")


func _set_burrowed(on: bool) -> void:
	_burrowed = on
	invulnerable = on
	visual.visible = not on
	shadow.visible = not on
	collision_layer = 0 if on else LAYER_ENEMY


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	if _burrowed:
		_set_burrowed(false)
	go(&"idle")


func stun(seconds: float) -> void:
	if _burrowed or state in [&"sink", &"rise_warn"]:
		return
	super.stun(seconds)


func _draw_overlay(o: Node2D) -> void:
	if not _burrowed or dead:
		return
	var bump := float(int(_clock * 8.0) % 2)
	o.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	o.draw_circle(Vector2(0, -2.0 - bump), 9.0, Color(0.32, 0.24, 0.16))
	o.draw_circle(Vector2(-2, -4.0 - bump), 5.0, Color(0.45, 0.35, 0.24))
	o.draw_set_transform(Vector2.ZERO)
