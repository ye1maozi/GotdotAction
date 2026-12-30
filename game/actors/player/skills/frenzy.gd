class_name Frenzy
extends Skill


const SPEED := 0.75
const HALF_ANGLE := 0.85
const STEP := 10.0
const KNOCKBACK := 4.0
const PHANTOM_MULT := 0.5
const PHANTOM_BACK := 18.0
const PHANTOM_ALPHAS := [0.85, 0.8, 0.7, 0.6, 0.45, 0.3, 0.15]
const DANCE_EVERY := 2
const DANCE_EVERY_WEAK := 4
const WAVE_RANGE := 5.0 * 32.0
const WAVE_HALF := 0.26
const WAVE_MULT := 1.5

var _interval := 0.4
var _hit_at := 0.15
var _dir := Vector2.RIGHT
var _flip := false
var _step := Vector2.ZERO
var _dance_n := 0


func aims_by_drag() -> bool:
	return true


func aim_shape(aim_vec: Variant) -> Dictionary:
	var dd := drag_dir(aim_vec)
	return shape_cone(dd, float(player.weapon["reach"]) + STEP, HALF_ANGLE) if dd != Vector2.ZERO else {}


func _begin(aim_vec: Variant) -> void:
	_interval = float(player.weapon["interval"]) * SPEED / maxf(player.attack_speed_factor(), 0.1)
	_hit_at = _interval * 0.42
	var dd := drag_dir(aim_vec)
	var reach := float(player.weapon["reach"]) + 20.0
	var t := target_in_dir(dd, reach) if dd != Vector2.ZERO else player.current_target(reach)
	_dir = dd if dd != Vector2.ZERO else player.aim_dir()
	if dd != Vector2.ZERO and t != null:
		_dir = (t.global_position - player.global_position).normalized()
	player.set_facing(_dir.x)
	_flip = not _flip
	var room := STEP
	if t != null:
		room = clampf(player.global_position.distance_to(t.global_position) - float(player.weapon["reach"]) * 0.7, 0.0, STEP)
	_step = _dir * room / _hit_at
	if _flip:
		player.rig.play([[_hit_at * 0.7, -150.0, Vector2(-2, -1)], [_hit_at, 50.0, Vector2(3, 1)]])
	else:
		player.rig.play([[_hit_at * 0.7, 40.0, Vector2(1, 1)], [_hit_at, -120.0, Vector2(3, -1)]])
	player.anim.pose_lean = -1.0
	player.set_pose(&"windup")


func full_time() -> float:
	return _interval


func _update(_delta: float) -> void:
	move_velocity = Vector2.ZERO
	if not recovering:
		move_velocity = _step
		if time >= _hit_at:
			recovering = true
			move_velocity = Vector2.ZERO
			player.anim.pose_lean = 0.0
			player.anim.kick(2.0, -1.0)
			player.set_pose(&"strike" if _flip else &"backhand", 0.12)
			_strike()
	if time >= _interval:
		finish()


func _strike() -> void:
	var reach: float = player.weapon["reach"]
	player.combat.feedback.play(&"swing_light", 0.0, 0.15)
	var aim := _dir.rotated(0.35 if _flip else -0.35)
	FxArt.slash(player.combat.feedback, player.global_position + Vector2(0, -10), aim, false, player.frenzy_stacks >= 3, _flip)
	var targets := player.combat.in_cone(player.global_position, _dir, reach + 4.0, HALF_ANGLE)
	player.combat.smash_cone(player.global_position, _dir, reach, HALF_ANGLE)
	if targets.is_empty():
		return
	for t in targets:
		player.deal_damage(t, val("dmg") / 100.0, KNOCKBACK)
		FxArt.melee_hit(player.combat.feedback, t, _dir, false, "rage" if player.frenzy_stacks >= 3 else "phys")
	player.add_frenzy()
	player.gain_resource(val("rage"))
	player.sword_swing(targets, val("dmg") / 100.0, _dir)
	if player.frenzy_stacks >= player.frenzy_max():
		FxAfterimage.snapshot(player.combat.feedback, player, FxLib.AFTERIMAGE_RAGE)
		trigger(&"frenzy_hit", targets)
		trigger(&"frenzy_dance")
	player.combat.feedback.hit_stop(stop_frames(-1))
	player.combat.feedback.kick(_dir, 2.0)


func _phantom(targets: Array) -> void:
	var dmg_range: Vector2 = player.weapon["dmg"]
	var back := player.global_position - _dir * PHANTOM_BACK + Vector2(0, -3)
	var ghost := FxAfterimage.snapshot(player.combat.feedback, player, Color(0.62, 0.5, 1.0))
	ghost.global_position = back
	ghost.alphas = PHANTOM_ALPHAS
	ghost.frames = PHANTOM_ALPHAS.size()
	ghost.fps = 12.0
	FxArt.slash(player.combat.feedback, back + Vector2(0, -10), _dir.rotated(-0.35 if _flip else 0.35), false, true, not _flip)
	FxArt.flash(player.combat.feedback, back + Vector2(0, -12), "magic", 18.0, 0.5, 0.15)
	for t in targets:
		if is_instance_valid(t) and not t.dead:
			player.effect_damage(t, (dmg_range.x + dmg_range.y) * 0.5 * val("dmg") / 100.0 * PHANTOM_MULT, "fx:frenzy_phantom")


func _sword_wave() -> void:
	var dmg_range: Vector2 = player.weapon["dmg"]
	var from := player.global_position
	FxArt.slash(player.combat.feedback, from + Vector2(0, -10), _dir, true, true)
	var g := FxArt.ring(player.combat.feedback, from, "rage", WAVE_RANGE, 10.0, 0.0, 16.0)
	var a := FxRingSheet.flat_angle(_dir)
	g.arc_from = a - WAVE_HALF
	g.arc_to = a + WAVE_HALF
	FxArt.flash(player.combat.feedback, from + _dir * WAVE_RANGE * 0.5, "rage", WAVE_RANGE * 0.8, 0.8, 0.3)
	player.combat.feedback.play(&"swing_heavy", -4.0, 0.1)
	player.combat.feedback.shake(0.2)
	for e in player.combat.in_cone(from, _dir, WAVE_RANGE, WAVE_HALF):
		if not e.dead:
			player.effect_damage(e, (dmg_range.x + dmg_range.y) * 0.5 * WAVE_MULT, "fx:frenzy_more")
			FxArt.melee_hit(player.combat.feedback, e, _dir, false, "rage")


func _dance(_targets: Variant, _amount: float, rank: int) -> void:
	_dance_n += 1
	if _dance_n % (DANCE_EVERY if rank >= StatBlock.FULL else DANCE_EVERY_WEAK) == 0:
		_sword_wave()


func register_effects(rules: Triggers) -> void:
	rules.register(&"frenzy_hit", "frenzy_phantom", player.effect_level, _phantom.unbind(2))
	rules.register(&"frenzy_dance", "frenzy_more", player.effect_level, _dance)
