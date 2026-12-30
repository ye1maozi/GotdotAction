class_name FrostNova
extends Spell


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	cast_big = true


func _windup(_aim_vec: Variant) -> void:
	var ct := cast_time()
	player.rig.play([[ct, -150.0, Vector2(-1, -3)], [ct + 0.06, 60.0, Vector2(2, 3)]])
	player.anim.pose_stretch = 1.0
	player.set_pose(&"raise")


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return shape_self(radius_px())


func _release(_aim_vec: Variant) -> void:
	var at := player.global_position
	var r := radius_px()
	FxArt.explode(player.combat.feedback, at, r, "cold", 1)
	FxArt.nova(player.combat.feedback, at, r)
	FxSpell.feel(player.combat.feedback, 1, Vector2.ZERO, "cold")
	player.combat.feedback.play(&"frost_nova", -2.0, 0.08)
	player.combat.smash_circle(at, r)
	for e in player.combat.in_circle(at, r):
		hit(e, dmg())
		if not e.dead and e is Monster:
			player.try_freeze(e, val("chance"), val("freeze"))
