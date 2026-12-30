class_name BoneSpirit
extends Spell


const RANGE := 9.0
const SPEED := 3.6
const SCORCH_RADIUS := 1.4
const SPLIT_DMG := 0.5
const SPLIT_RADIUS := 0.6


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	hit_heavy = true


func aims_by_drag() -> bool:
	return true


func aim_shape(aim_vec: Variant) -> Dictionary:
	var r := radius_px() * (SCORCH_RADIUS if player.has_effect("spirit_split") else 1.0)
	return shape_target(RANGE * TILE, r, RANGE * TILE * 0.5, 6.0, aim_vec)


func _release(aim_vec: Variant) -> void:
	var dd := drag_dir(aim_vec)
	var t := target_in_dir(dd, RANGE * TILE) if dd != Vector2.ZERO else player.current_target(RANGE * TILE)
	var dir := (t.global_position - player.global_position).normalized() if t != null else (dd if dd != Vector2.ZERO else player.aim_dir())
	if dir == Vector2.ZERO:
		dir = Vector2(player.facing, 0)
	player.combat.feedback.play(&"bone_spirit", -4.0, 0.08)
	for d in volley(dir):
		var pr := shoot(Projectile.Kind.SPIRIT, d, SPEED, RANGE, _boom, t)
		pr.rehome = true
		pr.turn_rate = 3.5


func _boom(e: Actor, at: Vector2) -> void:
	var scorch := player.has_effect("spirit_split")
	var r := radius_px() * (SCORCH_RADIUS if scorch else 1.0)
	FxArt.explode(player.combat.feedback, at, r, "spirit", 1)
	FxSpell.feel(player.combat.feedback, 1, (at - player.global_position).normalized(), "spirit")
	player.combat.smash_circle(at, r)
	var hit_list := player.combat.in_circle(at, r)
	if not e in hit_list:
		hit_list.append(e)
	for o in hit_list:
		hit(o, dmg(), 12.0)
	trigger(&"spirit_burst", [e, at])


func _split(from_e: Actor, at: Vector2) -> void:
	var near := player.combat.in_circle(at, RANGE * TILE * 0.5).filter( func(o): return o != from_e and not o.dead and player.combat.awake(o))
	near.sort_custom( func(a, b): return at.distance_to(a.global_position) < at.distance_to(b.global_position))
	var base := (at - player.global_position).normalized()
	if base == Vector2.ZERO:
		base = Vector2(player.facing, 0)
	for k in 2:
		var home: Actor = near[k] if k < near.size() else null
		var d := (home.global_position - at).normalized() if home != null else base.rotated((k * 2 - 1) * 1.0)
		var pr := shoot(Projectile.Kind.SPIRIT, d, SPEED * 1.3, RANGE * 0.5, _small_boom, home, at + d * 6.0)
		pr.rehome = true
		pr.turn_rate = 4.5
		pr.big = false


func _small_boom(e: Actor, at: Vector2) -> void:
	var r := radius_px() * SPLIT_RADIUS
	FxArt.explode(player.combat.feedback, at, r, "spirit", 0)
	player.combat.smash_circle(at, r)
	var hit_list := player.combat.in_circle(at, r)
	if not e in hit_list:
		hit_list.append(e)
	for o in hit_list:
		hit(o, dmg() * SPLIT_DMG, 6.0)


func _split_on_hit(payload: Array) -> void:
	_split(payload[0], payload[1])


func register_effects(rules: Triggers) -> void:
	rules.register(&"spirit_burst", "spirit_split", player.effect_level, _split_on_hit.unbind(2))
