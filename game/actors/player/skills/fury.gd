class_name Fury
extends Skill


const WINDUP := 0.26
const STRIKE := 0.07
const TOTAL := 0.65
const HALF_ANGLE := 0.5
const EXTRA_REACH := 26.0
const MAX_LUNGE := 20.0
const THROAT_PATCHES := 4
const THROAT_TICK := 0.15
const THROAT_TIME := 2.0
const THROAT_MORE := 4.0

var _dir := Vector2.RIGHT
var _spent := 0.0
var _lunge := Vector2.ZERO


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	glow_ready = true
	resource_cost = SkillDefs.value(id, "min", 1)


func full_time() -> float:
	return TOTAL


func affordable() -> bool:
	if level() <= 0:
		return false
	return player.combat.options.b(&"infinite_rage") or player.resource >= val("min")


func begin(aim_vec: Variant) -> void:
	_spent = player.resource_cap() if player.combat.options.b(&"infinite_rage") else player.resource
	var keep := resource_cost
	resource_cost = 0.0
	super.begin(aim_vec)
	resource_cost = keep
	if not player.combat.options.b(&"infinite_rage"):
		player.resource = 0.0


func aim_shape(aim_vec: Variant) -> Dictionary:
	return shape_cone(aim_direction(aim_vec), float(player.weapon["reach"]) + EXTRA_REACH, HALF_ANGLE)

func _begin(aim_vec: Variant) -> void:
	_dir = aim_direction(aim_vec)
	var t := player.current_target(float(player.weapon["reach"]) + EXTRA_REACH + 20.0)
	var dist := 0.0
	if t != null and not (aim_vec is Vector2):
		var to := t.global_position - player.global_position
		if to.length() > 0.5:
			_dir = to.normalized()
		dist = clampf(to.length() - float(player.weapon["reach"]) * 0.7, 0.0, MAX_LUNGE)
	_lunge = _dir * dist / STRIKE
	player.set_facing(_dir.x)
	player.rig.play([[WINDUP, -185.0, Vector2(-3, -4)], [WINDUP + STRIKE, 95.0, Vector2(5, 4)]])
	player.anim.pose_lean = -3.0
	player.anim.pose_stretch = 3.0
	player.set_pose(&"raise")
	FxArt.follow(player.combat.feedback, player, "rage", 40.0 + _spent * 0.3, 0.9, 0.2, Vector2.ZERO, WINDUP + STRIKE + 0.1)


func _update(_delta: float) -> void:
	move_velocity = Vector2.ZERO
	if not recovering and time >= WINDUP:
		move_velocity = _lunge
		if time >= WINDUP + STRIKE:
			recovering = true
			move_velocity = Vector2.ZERO
			player.anim.pose_lean = 0.0
			player.anim.pose_stretch = 0.0
			player.anim.kick(4.0, -4.0)
			player.set_pose(&"chop", 0.35)
			_strike()
	if time >= TOTAL:
		finish()


func _strike() -> void:
	var reach: float = float(player.weapon["reach"]) + EXTRA_REACH
	var mult := (val("dmg") + val("per") * _spent) / 100.0
	var power := clampf(_spent / player.resource_cap(), 0.2, 1.0)
	FxArt.fury_cleave(player.combat.feedback, player.global_position, _dir, reach, HALF_ANGLE, power)
	var targets := player.combat.in_cone(player.global_position, _dir, reach, HALF_ANGLE)
	player.combat.smash_cone(player.global_position, _dir, reach, HALF_ANGLE)
	var killed := false
	for t in targets:
		var alive := not t.dead
		player.deal_damage(t, mult, 18.0, _dir, 90.0, true)
		FxArt.melee_hit(player.combat.feedback, t, _dir, true, "rage")
		killed = killed or (alive and t.dead)
	if killed and not player.combat.options.b(&"infinite_rage"):
		player.gain_resource(_spent * val("refund") / 100.0)
		FxArt.proc(player.combat.feedback, player, "rage")
	player.armor_break_left = val("break")
	trigger(&"fury_hit", reach, power)
	player.combat.feedback.hit_stop(stop_frames(3 + roundi(power * 3.0)))
	player.combat.feedback.shake(0.4 + power * 0.4)
	player.combat.feedback.kick(_dir, 4.0 + power * 4.0)


func _fire_trail(reach: float, power: float) -> void:
	var dmg_range: Vector2 = player.weapon["dmg"]
	for k in THROAT_PATCHES:
		var at := player.global_position + _dir * reach * (0.3 + 0.25 * k)
		if not player.combat.is_walkable(at):
			break
		var g := BurningGround.new()
		g.src = "sk:" + id
		g.source = player
		g.art = "fire"
		g.radius = 14.0
		g.duration = THROAT_TIME + THROAT_MORE * power
		g.damage = (dmg_range.x + dmg_range.y) * 0.5 * THROAT_TICK
		player.combat.add_ground(g, at)


func register_effects(rules: Triggers) -> void:
	rules.register(&"fury_hit", "fury_fire_trail", player.effect_level, _fire_trail.unbind(1))
