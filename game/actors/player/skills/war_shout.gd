class_name WarShout
extends Skill


const SHOUT_AT := 0.16
const TOTAL := 0.45

var _shouted := false


func current_cooldown() -> float:
	return val("cd")


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return shape_self(radius_px())


func _begin(_aim_vec: Variant) -> void:
	_shouted = false
	player.rig.play([[SHOUT_AT, -110.0, Vector2(-1, -4)]])
	player.anim.pose_lean = -1.0
	player.anim.pose_stretch = 1.0


func _update(_delta: float) -> void:
	if not _shouted and time >= SHOUT_AT:
		_shouted = true
		recovering = true
		player.anim.pose_lean = 0.0
		player.anim.pose_stretch = 3.0
		player.set_pose(&"shout")
		var r := radius_px()
		var at := player.global_position
		player.combat.feedback.play(&"warcry", -3.0, 0.03)
		player.combat.feedback.play(&"war_shout_blast", 0.0, 0.04)
		player.combat.feedback.flash(Color(1, 0.95, 0.85), 0.14)
		FxArt.shout(player.combat.feedback, player, "phys", r * 1.1, 2)
		FxArt.cracks(player.combat.feedback, at, "stone", r * 0.7, 8)
		FxArt.chunks(player.combat.feedback, at, "rockbit", 8, Vector2(40.0, 100.0), Vector2(70.0, 130.0))
		FxArt.dust_ring(player.combat.feedback, at, 7, r * 0.5)
		var targets := player.combat.in_circle(at, r)
		for t in targets:
			var dir := (t.global_position - at).normalized() if t.global_position.distance_to(at) > 0.5 else Vector2.RIGHT
			player.deal_damage(t, val("dmg") / 100.0, 6.0, dir, 50.0)
			if not t.dead:
				t.stun(val("stun") * player.shout_mult())
		player.combat.feedback.hit_stop(stop_frames(2 if not targets.is_empty() else 1))
		player.combat.feedback.shake(0.55)
	if time >= TOTAL:
		finish()
