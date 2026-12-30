class_name StaticField
extends Spell


const BOSS_MULT := 0.5
const FLOOR := 0.5
const BOLTS := 8


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	cast_big = true
	hit_fx = false


func _windup(_aim_vec: Variant) -> void:
	var ct := cast_time()
	player.rig.play([[ct, -170.0, Vector2(0, -4)], [ct + 0.06, -150.0, Vector2(0, -3)]])
	player.anim.pose_stretch = 2.0
	player.set_pose(&"raise")


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return shape_self(radius_px())


func _release(_aim_vec: Variant) -> void:
	var at := player.global_position
	var r := radius_px()
	FxArt.static_field(player.combat.feedback, at, r)
	FxSpell.feel(player.combat.feedback, 2, Vector2.ZERO, "light")
	player.combat.feedback.play(&"static_field", -2.0, 0.06)
	var pct := val("pct") / 100.0
	var bolts := 0
	var zaps := FxArt.zaps(player.combat.feedback, at, "light", 0, 0.0)
	player.combat.smash_circle(at, r)
	for e in player.combat.in_circle(at, r):
		var amount := e.life * pct * (BOSS_MULT if e is Boss else 1.0)
		amount = minf(amount, e.life - 1.0)
		if e.heavy():
			amount = minf(amount, e.life - e.max_life * FLOOR)
		if amount > 0.0:
			player.spell_hit(e, amount, elem, tags, self, 0.0, true)
			FxArt.zaps_add(player.combat.feedback, zaps, e.center(), 2, 6.0)
			if bolts < BOLTS:
				bolts += 1
				FxBolt.link(player.combat.feedback, player, Vector2(0, -14), e, 0.16 + bolts * 0.02)
