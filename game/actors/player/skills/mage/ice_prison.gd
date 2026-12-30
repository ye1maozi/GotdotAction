class_name IcePrison
extends Spell


const RANGE := 5.0


func aim_shape(aim_vec: Variant) -> Dictionary:
	return point_shape(aim_vec, RANGE * TILE, radius_px())

func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	cast_big = true


func _release(aim_vec: Variant) -> void:
	var at := aim_point(aim_vec, RANGE * TILE)
	var r := radius_px()
	player.combat.feedback.shake(0.35)
	player.combat.feedback.flash(FxSpell.main("cold"), 0.08)
	player.combat.feedback.play(&"ice_prison", -2.0, 0.06)
	var n := 0
	var longest := 0.0
	for e in player.combat.in_circle(at, r):
		var m := e as Monster
		if m != null and m.imprison(dur()):
			n += 1
			longest = maxf(longest, m.prison_left)

	FxSpell.sigil(player.combat.feedback, at, r, "cold", 0.5)
	FxArt.pillars(player.combat.feedback, at, r, longest if n > 0 else 0.5)
	FxArt.explode(player.combat.feedback, at, r * 0.8, "cold", 0)
	if n == 0:
		player.combat.damage_text(at + Vector2(0, -20), "没关住", Color(0.7, 0.85, 1.0))
