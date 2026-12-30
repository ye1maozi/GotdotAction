class_name Teleport
extends Spell


const FROST_RADIUS := 2.2
const FROST_PUSH := 36.0

func can_use() -> bool:
	return super.can_use() and not player.caged


func cast_time() -> float:
	return 0.08 / player.cast_speed()


func recover_time() -> float:
	return 0.08 / player.cast_speed()


func aim_shape(aim_vec: Variant) -> Dictionary:
	return point_shape(aim_vec, val("range") * TILE, 7.0)


func aim_point(aim_vec: Variant, max_px: float) -> Vector2:
	var from := player.global_position
	var to := from + ((aim_vec as Vector2) * max_px if aim_vec is Vector2 else player.facing_dir() * max_px)
	return player.combat.clamp_walkable(from, to)


func _release(aim_vec: Variant) -> void:
	var to := aim_point(aim_vec, val("range") * TILE)
	FxAfterimage.snapshot(player.combat.feedback, player, FxSpell.main("light"))
	FxArt.blink(player.combat.feedback, player.global_position)
	player.global_position = to
	player.stop_knock()
	FxArt.blink(player.combat.feedback, to, true)
	FxArt.ring(player.combat.feedback, to, "magic", 22.0, 4.0, 0.05, 18.0)
	player.anim.flash(0.12, Color(0.8, 0.7, 1.0))
	player.combat.feedback.kick(Vector2.DOWN, 2.0)
	player.combat.feedback.play(&"teleport", -3.0, 0.08)
	trigger(&"teleported", to)


func _frost(at: Vector2) -> void:
	var r := FROST_RADIUS * TILE
	FxArt.explode(player.combat.feedback, at, r, "cold", 2)
	FxArt.nova(player.combat.feedback, at, r * 0.7)
	player.combat.feedback.play(&"freeze", -5.0, 0.1)
	player.combat.feedback.shake(0.2)
	for e in player.combat.in_circle(at, r):
		if e.dead:
			continue
		e.knockback(e.global_position - at, FROST_PUSH)
		if e is Monster:
			(e as Monster).chill(Player.CHILL_SLOW, player.chill_time())
			FxSpell.hit(player.combat.feedback, e, "cold", (e.global_position - at).normalized())


func register_effects(rules: Triggers) -> void:
	rules.register(&"teleported", "teleport_frost", player.effect_level, _frost.unbind(2))
