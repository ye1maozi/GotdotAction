class_name Whirlwind
extends Skill


const TICK := 0.25
const RADIUS := 40.0
const COST_PER_TICK := 5.0
const KNOCKBACK := 4.0

var _tick_left := 0.0
var _fx: FxSheet = null


func multiplier() -> float:
	return val("dmg") / 100.0 * rage_factor()


func rage_factor() -> float:
	var r := player.resource_cap() if player.combat.options.b(&"infinite_rage") else player.resource
	return (val("low") + val("per") * r) / 100.0


func _tick() -> float:
	return TICK


func affordable() -> bool:
	if level() <= 0:
		return false
	return player.combat.options.b(&"infinite_rage") or player.resource >= COST_PER_TICK


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return shape_self(RADIUS * player.area_mult())


func _begin(_aim_vec: Variant) -> void:
	_tick_left = 0.0
	player.rig.start_spin()
	_fx = FxArt.whirl(player.combat.feedback, player, player.enraged())
	player.collision_mask = Actor.LAYER_WORLD


func _update(delta: float) -> void:
	if not player.is_held(id):
		finish()
		return
	_tick_left -= delta
	if _tick_left > 0.0:
		return
	if not affordable():
		finish()
		return
	var tick := _tick()
	var mult := multiplier()
	player.spend_resource(COST_PER_TICK * tick / TICK)
	_tick_left += tick
	player.combat.feedback.play(&"whirl_whoosh", -2.0, 0.1)
	var targets := player.combat.in_circle(player.global_position, (RADIUS * player.area_mult()))
	player.combat.smash_circle(player.global_position, (RADIUS * player.area_mult()))
	for t in targets:
		var dir := (t.global_position - player.global_position).normalized()
		player.deal_damage(t, mult, KNOCKBACK, dir)
		FxArt.melee_hit(player.combat.feedback, t, dir.orthogonal() * - float(player.facing), false, "rage" if player.enraged() else "phys")
	if not targets.is_empty():
		player.combat.feedback.hit_stop(stop_frames(-2))
		player.combat.feedback.shake(0.18)
	FxAfterimage.snapshot(player.combat.feedback, player, FxLib.AFTERIMAGE_RAGE if player.enraged() else FxLib.AFTERIMAGE)
	FxArt.dust(player.combat.feedback, player.global_position, 1, 12.0)


func _end() -> void:
	player.rig.stop_spin()
	if is_instance_valid(_fx):
		_fx.queue_free()
	_fx = null
	player.collision_mask = Actor.LAYER_WORLD | Actor.LAYER_ENEMY
