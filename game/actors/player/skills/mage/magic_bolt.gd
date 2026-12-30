class_name MagicBolt
extends Spell


const RANGE := 7.0
const SPEED := 8.5


func cast_time() -> float:
	return 0.12 / player.cast_speed()


func recover_time() -> float:
	return 0.3 / player.cast_speed()


func aim_shape(aim_vec: Variant) -> Dictionary:
	if aim_vec is Vector2 and (aim_vec as Vector2).length() > 0.1:
		return dir_shape(aim_vec, RANGE * TILE)
	return shape_target(RANGE * TILE, 0.0, RANGE * TILE)


func _release(aim_vec: Variant) -> void:
	var t: Actor = null
	var dir := Vector2.ZERO
	if aim_vec is Vector2 and (aim_vec as Vector2).length() > 0.1:
		dir = (aim_vec as Vector2).normalized()
		t = _nearest_in(dir)
	else:
		t = player.current_target(RANGE * TILE)
		dir = (t.global_position - player.global_position).normalized() if t != null else player.aim_dir()
	if dir == Vector2.ZERO:
		dir = Vector2(player.facing, 0)
	player.combat.feedback.play(&"magic_bolt", -6.0, 0.12)
	for d in volley(dir):
		shoot(Projectile.Kind.MAGIC, d, SPEED, RANGE, _on_hit, t)


func _nearest_in(dir: Vector2) -> Actor:
	var best: Actor = null
	var best_d := INF
	for e in player.combat.in_cone(player.global_position, dir, RANGE * TILE, 0.6):
		var d := player.global_position.distance_to(e.global_position)
		if d < best_d and not e.dead:
			best = e
			best_d = d
	return best


func _on_hit(e: Actor, _at: Vector2) -> void:
	if hit(e, dmg(), 3.0) > 0.0:
		player.gain_resource(player.mana_points(val("mana")))
		trigger(&"bolt_hit", e)
		FxSpell.feel(player.combat.feedback, 0, (e.global_position - player.global_position).normalized())


func _ignite(e: Actor) -> void:
	player.ignite(e, 1)


func register_effects(rules: Triggers) -> void:
	rules.register(&"bolt_hit", "bolt_ignite", player.effect_level, _ignite.unbind(2))
