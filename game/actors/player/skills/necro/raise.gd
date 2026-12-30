class_name NecroRaise
extends Spell


const KIND := {"raise_skeleton": "warrior", "raise_archer": "archer", "bone_golem": "golem"}
const STAGGER := 0.08
const RING := 26.0

var kind := "warrior"
var _cd_total := 0.0


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	kind = KIND.get(id, "warrior")


func current_cooldown() -> float:
	return 1.0 if kind == "golem" else 0.0


func begin(aim_vec: Variant) -> void:
	super (aim_vec)
	_cd_total = cd_left


func cooldown_ratio() -> float:
	return cd_left / _cd_total if _cd_total > 0.0 and cd_left > 0.0 else 0.0


func _windup(_aim_vec: Variant) -> void:
	var ct := cast_time()
	player.rig.play([[ct, -140.0, Vector2(-1, -3)], [ct + 0.06, 50.0, Vector2(3, 3)]])
	player.anim.pose_stretch = 1.0
	player.set_pose(&"summon" if player.anim.poses.has(&"summon") else &"raise")


func _release(_aim_vec: Variant) -> void:
	if kind == "golem":
		summon(player.global_position + Vector2(player.facing * 22.0, 4.0))
		return
	var room := maxi(max_count() - mine().size(), 1)
	var home := player.get_parent().get_instance_id()
	for i in room:
		if i > 0:
			var cost := mana_cost()
			if not player.combat.options.b(&"infinite_rage") and player.resource < cost * player.cost_mult():
				break
			player.spend_resource(cost)
		var at := _spot(i, room)
		if i == 0:
			summon(at)
			continue
		player.get_tree().create_timer(STAGGER * i, false).timeout.connect( func():
			if is_instance_valid(player) and not player.dead and player.is_inside_tree() and player.get_parent().get_instance_id() == home:
				summon(at))


func _spot(i: int, n: int) -> Vector2:
	var front := 0.0 if kind == "warrior" else PI
	var step := PI / maxf(float(n), 2.0)
	var k := (i + 1) / 2 * (1 if i % 2 == 1 else -1)
	var a := front + k * step
	var dir := Vector2(cos(a) * player.facing, sin(a) * 0.6)
	return player.global_position + dir * RING + Vector2(0, 4)


func mine() -> Array:
	var out: Array = player.combat.allies.filter( func(a): return a is Minion and not a.dead and a.kind == kind)
	out.sort_custom( func(a, b): return a.born < b.born)
	return out


func max_count() -> int:
	if kind == "golem":
		return 1
	var n := int(val("count")) + (1 if kind == "warrior" and player.has_effect("skel_shield") else 0)
	n += int(player.mstat("minion_count"))
	if player.has_effect("legion_count") and (kind == "warrior" or player.effect_level("legion_count") >= StatBlock.FULL):
		n += 1
	return n + (1 if player.has_effect("bone_robe") else 0)


func minion_stats() -> Dictionary:
	var mastery := player.passive("minion_mastery")
	var life_pct := player.mstat("minion_life") + (player.pval("minion_mastery", "life") if mastery > 0 else 0.0)
	var dmg_pct := player.mstat("minion_dmg") + (player.pval("minion_mastery", "dmg") if mastery > 0 else 0.0)
	return {
		"life": Progression.ref_life(player.level) * val("life") / 100.0 * (1.0 + life_pct / 100.0),
		"dmg": player.spell_avg() * val("dmg") / 100.0 * (1.0 + dmg_pct / 100.0),
	}


func summon(at: Vector2) -> Minion:
	var have := mine()
	while have.size() >= max_count():
		(have.pop_front() as Minion).collapse()
	var st := minion_stats()
	var m := Minion.new().setup(kind, self, st.life, st.dmg)
	var parent := player.get_parent() as Node2D
	at = player.combat.navigation.nearest_walkable(at) if player.combat.navigation != null else at
	m.position = parent.to_local(at)
	parent.add_child(m)
	if kind == "golem":
		m.died.connect(_on_golem_died)
		player.combat.feedback.play(&"golem_rise", -3.0, 0.05)
		FxSpell.sigil(player.combat.feedback, at, 30.0, "bone", 0.8)
		FxArt.golem_rise(player.combat.feedback, at)
		FxSpell.feel(player.combat.feedback, 1, Vector2.DOWN, "spirit")
	else:
		player.combat.feedback.play(&"raise_skeleton", -4.0, 0.1)
		FxSpell.sigil(player.combat.feedback, at, 14.0, "spirit", 0.6)
		FxArt.raise(player.combat.feedback, at)
		player.combat.feedback.kick(Vector2.DOWN, 1.5)
	return m


func refresh_minions() -> void:
	var st := minion_stats()
	for m: Minion in mine():
		m.apply(st.life, st.dmg)


func _on_golem_died(_a: Actor) -> void:
	cd_left = val("cd") * player.cd_mult()
	_cd_total = cd_left
