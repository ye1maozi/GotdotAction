class_name Slam
extends Skill


const WINDUP := 0.18
const STRIKE := 0.07
const TOTAL := 0.55
const SLOW_TIME := 2.0
const GAP := 6.0

var _radius := 112.0


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	resource_cost = SkillDefs.value(id, "cost", 1)
	cooldown = SkillDefs.value(id, "cd", 1)
	glow_ready = true


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return shape_self(radius_px())


func _begin(_aim_vec: Variant) -> void:
	_radius = radius_px()
	player.rig.play([[WINDUP, -150.0, Vector2(-1, -4)], [WINDUP + STRIKE, 90.0, Vector2(4, 4)]])
	player.anim.pose_lean = -1.0
	player.anim.pose_stretch = 2.0
	player.set_pose(&"windup")


func full_time() -> float:
	return TOTAL


func _update(_delta: float) -> void:
	if not recovering and time >= WINDUP + STRIKE:
		recovering = true
		player.anim.pose_lean = 0.0
		player.anim.pose_stretch = 0.0
		player.anim.kick(3.0, -3.0)
		player.set_pose(&"crouch", 0.3)
		_strike()
	if time >= TOTAL:
		finish()


func _strike() -> void:
	var at := player.global_position
	player.combat.feedback.play(&"slam_pull", 0.0, 0.05)
	player.combat.feedback.play(&"rock_spikes", -3.0)
	player.combat.feedback.flash(Color(1, 0.95, 0.85), 0.1)
	FxArt.ground_smash(player.combat.feedback, at, _radius, false, true)
	var targets := player.combat.in_circle(at, _radius)
	player.combat.smash_circle(at, _radius * 0.5)
	var mult := val("dmg") / 100.0
	var slow := val("slow") / 100.0
	for t in targets:
		var to := at - t.global_position
		var d := to.length()
		var dir := to / d if d > 0.5 else Vector2.from_angle(randf() * TAU)
		player.deal_damage(t, mult, 0.0, - dir, 90.0 if not t.heavy() else 0.0)
		if t.dead:
			continue
		t.apply_slow(slow, SLOW_TIME)
		if not t.heavy():
			t.yank(dir, maxf(d - (t.radius + player.radius + GAP), 0.0))

	trigger(&"slam_hit", at)
	player.combat.feedback.shake(0.55)
	player.combat.feedback.hit_stop(stop_frames(2 if not targets.is_empty() else 0))


func _burn(at: Vector2) -> void:
	var dmg_range: Vector2 = player.weapon["dmg"]
	for k in 3:
		var g := BurningGround.new()
		g.src = "sk:" + id
		g.source = player
		g.art = "fire"
		g.damage = (dmg_range.x + dmg_range.y) * 0.5 * 0.15
		player.combat.add_ground(g, at + Vector2.from_angle(TAU * k / 3.0 + 0.5) * 22.0)


func register_effects(rules: Triggers) -> void:
	rules.register(&"slam_hit", "slam_burning_ground", player.effect_level, _burn.unbind(2))
