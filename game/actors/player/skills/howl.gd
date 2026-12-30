class_name Howl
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
	player.rig.play([[SHOUT_AT, -100.0, Vector2(-1, -4)]])
	player.anim.pose_stretch = 1.0


func _update(_delta: float) -> void:
	if not _shouted and time >= SHOUT_AT:
		_shouted = true
		recovering = true
		player.anim.pose_stretch = 2.0
		player.set_pose(&"howl")
		var r := radius_px()
		var secs := val("time") * player.shout_mult()
		player.combat.feedback.play(&"warcry", -1.0, 0.03)
		player.combat.feedback.play(&"hellhound_howl", -8.0, 0.05)
		player.combat.feedback.vignette(Color(0.85, 0.3, 0.1), 0.3)
		FxArt.shout(player.combat.feedback, player, "rage", r)
		player.taunt_armor(val("armor"), secs)
		for e in player.combat.in_circle(player.global_position, r):
			var m := e as Monster
			if m == null or m.heavy():
				continue
			m.taunt(player, secs, true)
			FxArt.taunt_mark(player.combat.feedback, m)
			m.anim.jitter(1.5, 0.3)
		player.combat.feedback.hit_stop(stop_frames(1))
		player.combat.feedback.shake(0.35)
	if time >= TOTAL:
		finish()
