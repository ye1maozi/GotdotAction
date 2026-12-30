class_name Warcry
extends Skill


const SHOUT_AT := 0.12
const TOTAL := 0.4

var _shouted := false


func current_cooldown() -> float:
	return val("cd")


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return shape_self(radius_px())


func _begin(_aim_vec: Variant) -> void:
	_shouted = false
	player.rig.play([[SHOUT_AT, -95.0, Vector2(-1, -4)]])
	player.anim.pose_lean = -1.0
	player.anim.pose_stretch = 1.0


func _update(_delta: float) -> void:
	if not _shouted and time >= SHOUT_AT:
		_shouted = true
		recovering = true
		player.anim.pose_stretch = 2.0
		player.set_pose(&"roar")
		shout()
		player.combat.feedback.hit_stop(stop_frames(1))
	if time >= TOTAL:
		finish()


func shout(auto := false) -> void:
	var r := radius_px()
	if not auto:
		player.gain_resource(val("rage"))
	for e in player.combat.in_circle(player.global_position, r):
		e.apply_vulnerable(val("vuln") / 100.0, val("time") * player.shout_mult())
		e.anim.kick(-3.0, -1.0)
		e.anim.jitter(1.0, 0.3)
		e.anim.flash(0.06, Color(1.0, 0.5, 0.3))
		FxArt.armor_break(player.combat.feedback, e)
	player.combat.feedback.play(&"warcry", 0.0, 0.03)
	player.combat.feedback.vignette(Color(1.0, 0.2, 0.05), 0.45)
	FxArt.shout(player.combat.feedback, player, "rage", r)
	FxArt.bits(player.combat.feedback, player.global_position + Vector2(0, -6), "rage", "ember", 18, Vector2(20.0, 60.0), Vector2(0.5, 0.9), 70.0)
	FxArt.bits(player.combat.feedback, player.center(), "rage", "spark", 14, Vector2(150.0, 260.0), Vector2(0.15, 0.3))
	FxArt.dust_ring(player.combat.feedback, player.global_position, 6, 12.0)
	player.combat.feedback.shake(0.4)
