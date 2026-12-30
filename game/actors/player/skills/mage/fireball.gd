class_name Fireball
extends Spell


const RANGE := 8.0
const SPEED := 7.5
const GIANT_EVERY := 5
const GIANT_SPEED := 5.5
const GIANT_SIZE := 2.0
const GIANT_BURN := 3
const HOT_STACKS := 2


func aim_shape(aim_vec: Variant) -> Dictionary:
	if not (aim_vec is Vector2):
		var t := player.current_target(Player.ACQUIRE_RANGE)
		if t != null:
			return shape_ring(t.global_position, radius_px())
	return dir_shape(aim_vec, RANGE * TILE)


func _release(aim_vec: Variant) -> void:
	var dir := aim_direction(aim_vec)
	var giant := trigger(&"fireball_cast") > 0
	player.combat.feedback.play(&"fireball_cast", -3.0 if not giant else 2.0, 0.1)
	if giant:
		player.combat.feedback.play(&"demon_fireball_cast", -4.0, 0.05)
		FxArt.flash(player.combat.feedback, player.global_position + Vector2(0, -14), "fire", 30.0, 0.9, 0.2)
	for d in volley(dir):
		var pr := shoot(Projectile.Kind.FIREBALL, d, GIANT_SPEED if giant else SPEED, RANGE, _explode.bind(giant))
		if giant:
			pr.scale = Vector2(2, 2)
			pr.hit_radius *= 2.5


func _explode(e: Actor, at: Vector2, giant := false) -> void:
	var r := radius_px() * (GIANT_SIZE if giant else 1.0)
	FxArt.explode(player.combat.feedback, at, r, "fire", 3 if giant else 1)
	FxSpell.feel(player.combat.feedback, 3 if giant else 1, (at - player.global_position).normalized(), "fire")
	if giant:
		player.combat.feedback.shake(0.5)
		FxArt.ring(player.combat.feedback, at, "fire", r * 1.4, 8.0, 0.08, 16.0)
	player.combat.smash_circle(at, r)
	var hit_list := player.combat.in_circle(at, r)
	if not e in hit_list:
		hit_list.append(e)
	for o in hit_list:
		var m := o as Monster
		var hot := m != null and m.burn_stacks > 0 and m.burn_left > 0.0
		hit(o, dmg() * (GIANT_SIZE if giant else 1.0), 18.0 if giant else 10.0)
		player.ignite(o, GIANT_BURN if giant else (HOT_STACKS if hot else 1))


func register_effects(rules: Triggers) -> void:
	rules.register(&"fireball_cast", "demon_fireball", player.effect_level, Callable(), Callable(), 0, GIANT_EVERY)
