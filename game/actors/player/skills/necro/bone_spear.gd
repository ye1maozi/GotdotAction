class_name BoneSpear
extends Spell


const RANGE := 9.0
const SPEED := 12.0
const SUNKEN_MULT := 0.5
const SUNKEN_WIDTH := 12.0
const ECHO_CHANCE := 0.25
const ECHO_CHANCE_WEAK := 0.12
const ECHO_DELAY := 0.18


func aim_shape(aim_vec: Variant) -> Dictionary:
	return dir_shape(aim_vec, RANGE * TILE)

func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	hit_heavy = true


func _release(aim_vec: Variant) -> void:
	var dir := aim_direction(aim_vec)
	player.combat.feedback.play(&"bone_spear", -4.0, 0.1)
	for d in volley(dir):
		var pr := shoot(Projectile.Kind.BONE_SPEAR, d, SPEED, RANGE, _hit)
		pr.pierce = true
		trigger(&"spear_launched", d)
	trigger(&"spear_cast", dir)


func _echo(dir: Vector2, _amount: float, rank: int) -> void:
	if randf() < (ECHO_CHANCE if rank >= StatBlock.FULL else ECHO_CHANCE_WEAK):
		var room := player.get_parent().get_instance_id()
		player.get_tree().create_timer(ECHO_DELAY).timeout.connect( func():
			if is_instance_valid(player) and not player.dead and player.is_inside_tree() and player.get_parent().get_instance_id() == room:
				var pr2 := shoot(Projectile.Kind.BONE_SPEAR, dir, SPEED, RANGE, _hit)
				pr2.pierce = true
				player.combat.feedback.play(&"bone_spear", -8.0, 0.1))


func _blast_corpses(dir: Vector2) -> void:
	var ce := player.skills.get("corpse_explosion") as CorpseExplosion
	if ce == null:
		return
	var from := player.global_position + dir * 8.0
	var reach := RANGE * TILE
	var d := 0.0
	var world_map := player.combat.streamed_map
	while d < reach:
		var at := from + dir * d
		if player.combat.blocks_shot(at) or (world_map != null and not world_map.clear_segment(from, at, false)):
			reach = d
			break
		d += TILE * 0.5
	for c: Node2D in player.combat.corpses_near(from + dir * reach * 0.5, reach * 0.5 + SUNKEN_WIDTH):
		var rel := c.global_position - from
		var along := rel.dot(dir)
		if along < 0.0 or along > reach or absf(rel.cross(dir)) > SUNKEN_WIDTH:
			continue
		var corpse := c.get_instance_id()
		player.get_tree().create_timer(along / (SPEED * TILE)).timeout.connect(func():
			var target := instance_from_id(corpse) as Node2D
			if is_instance_valid(player) and not player.dead and target != null and target.is_inside_tree() and target.has_corpse():
				ce.explode(target, SUNKEN_MULT))


func _hit(e: Actor, _at: Vector2) -> void:
	hit(e, dmg(), 8.0, true)
	FxSpell.feel(player.combat.feedback, 0, (e.global_position - player.global_position).normalized())


func register_effects(rules: Triggers) -> void:
	rules.register(&"spear_launched", "spear_corpse_blast", player.effect_level, _blast_corpses.unbind(2))
	rules.register(&"spear_cast", "bone_echo", player.effect_level, _echo)
