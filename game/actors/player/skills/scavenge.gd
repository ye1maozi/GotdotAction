class_name Scavenge
extends Skill


const SHOUT_AT := 0.1
const TOTAL := 0.35

var _shouted := false


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	cooldown = SkillDefs.value(id, "cd", 1)


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return shape_self(radius_px())


func _begin(_aim_vec: Variant) -> void:
	_shouted = false
	player.rig.play([[SHOUT_AT, 75.0, Vector2(2, 2)]])


func _update(_delta: float) -> void:
	if not _shouted and time >= SHOUT_AT:
		_shouted = true
		recovering = true
		player.set_pose(&"stoop", 0.3)
		_search()
	if time >= TOTAL:
		finish()


func _search() -> void:
	var r := radius_px()
	var list := player.combat.fresh_corpses(player.global_position, r)
	player.combat.feedback.play(&"warcry", -8.0, 0.15)
	FxArt.scavenge_call(player.combat.feedback, player, r)
	if list.is_empty():
		player.combat.damage_text(player.global_position + Vector2(0, - player.body_height - 6), "没有能搜的", Color(0.8, 0.75, 0.65))
		return
	var chance := val("chance") / 100.0
	for c in list:
		c.searched = true
		var found := randf() < chance
		FxArt.scavenge_corpse(player.combat.feedback, c.pos, found)
		if found:
			if player.combat.on_search.is_valid():
				player.combat.on_search.call(c)
			else:
				player.combat.damage_text(c.pos + Vector2(0, -16), "搜到了", Color(1.0, 0.85, 0.4))
