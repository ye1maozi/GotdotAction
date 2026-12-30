class_name IceLance
extends Spell


const RANGE := 7.0
const SPEED := 11.0
const TIDE_FREEZE := 1.5


func aim_shape(aim_vec: Variant) -> Dictionary:
	return dir_shape(aim_vec, RANGE * TILE)

func _release(aim_vec: Variant) -> void:
	var dir := aim_direction(aim_vec)
	player.combat.feedback.play(&"ice_lance", -4.0, 0.1)
	for d in volley(dir):
		var pr := shoot(Projectile.Kind.ICE, d, SPEED, RANGE, _on_hit)
		pr.pierce = true


func _on_hit(e: Actor, _at: Vector2) -> void:
	var m := e as Monster
	if m != null and m.is_frozen():
		hit_heavy = true
		hit(e, dmg() * val("mult"), 6.0)
		hit_heavy = false
		FxArt.shatter(player.combat.feedback, e.center(), e.global_position, 14)
		FxArt.explode(player.combat.feedback, e.global_position, 16.0, "cold", 0)
		FxSpell.feel(player.combat.feedback, 1, (e.global_position - player.global_position).normalized(), "cold")
	elif m != null and m.chill_left > 0.0:
		hit(e, dmg() * val("chill"))
		if not m.dead:
			trigger(&"lance_chill", m)
	else:
		hit(e, dmg())


func _freeze(m: Monster) -> void:
	player.try_freeze(m, 100.0, TIDE_FREEZE)


func register_effects(rules: Triggers) -> void:
	rules.register(&"lance_chill", "lance_freeze", player.effect_level, _freeze.unbind(2))
