class_name Sacrifice
extends Spell


const RANGE := 6.0
const PACT_HEAL := 0.25


func affordable() -> bool:
	return super.affordable() and not _skeletons().is_empty()


func _skeletons() -> Array:
	return player.combat.allies.filter( func(a): return a is Minion and not a.dead and a.kind != "golem")


func _pick(aim_vec: Variant) -> Minion:
	var at := player.global_position
	if aim_vec is Vector2:
		at += (aim_vec as Vector2) * RANGE * TILE
	var best: Minion = null
	var best_d := INF
	for m: Minion in _skeletons():
		var d := at.distance_to(m.global_position)
		if d < best_d:
			best = m
			best_d = d
	return best


func aim_shape(aim_vec: Variant) -> Dictionary:
	var m := _pick(aim_vec)
	return shape_ring(m.global_position, radius_px()) if m != null else {}

func _release(aim_vec: Variant) -> void:
	var m := _pick(aim_vec)
	if m == null:
		return
	var at := m.global_position
	var amount := m.max_life * val("dmg") / 100.0
	var pile := BonePile.new()
	pile.corpse_life = m.max_life * 0.5
	m.collapse()
	player.combat.add_ground(pile, at)
	var r := radius_px()
	FxArt.explode(player.combat.feedback, at, r, "blood", 1)
	FxArt.chunks(player.combat.feedback, at, "bone", 8, Vector2(40.0, 120.0), Vector2(90.0, 170.0))
	FxArt.chunks(player.combat.feedback, at, "gore", 5, Vector2(40.0, 110.0), Vector2(80.0, 150.0))
	FxSpell.feel(player.combat.feedback, 1, Vector2.DOWN, "spirit")
	player.combat.feedback.play(&"sacrifice", -2.0, 0.08)
	player.combat.smash_circle(at, r)
	for e in player.combat.in_circle(at, r):
		hit(e, amount, 10.0)
	if not player.dead:
		trigger(&"sacrificed", pile, m.max_life)



func _heal(pile: BonePile, sacrificed_life: float) -> void:
	var got := minf(sacrificed_life * PACT_HEAL, player.max_life - player.life)
	player.life += got
	FxBolt.link(player.combat.feedback, pile, Vector2(0, -4), player, 0.25, "blood")
	FxArt.flash(player.combat.feedback, player.global_position, "blood", 40.0, 0.8, 0.3)
	if got >= 1.0:
		player.combat.damage_text(player.center() + Vector2(0, -18), "+%d" % roundi(got), Color(0.5, 1.0, 0.5))


func register_effects(rules: Triggers) -> void:
	rules.register(&"sacrificed", "sacrifice_heal", player.effect_level, _heal.unbind(1))
