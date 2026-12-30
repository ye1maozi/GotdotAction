class_name CorpseExplosion
extends Spell


const RANGE := 6.0
const PICK := 2.5
const POOL_TIME := 3.0
const POOL_TICK := 0.08
const POOL_SIZE := 0.8
const FEAST_RADIUS := 1.25
const LIFE_CAP := 2.0


func affordable() -> bool:
	return super.affordable() and not player.combat.corpses_near(player.global_position, RANGE * TILE).is_empty()


func aim_shape(aim_vec: Variant) -> Dictionary:
	var c := _pick(aim_vec)
	if c != null:
		return shape_ring(c.global_position, radius_px())
	return point_shape(aim_vec, RANGE * TILE, 6.0)

func _pick(aim_vec: Variant) -> Node2D:
	if aim_vec is Vector2:
		var at := player.global_position + (aim_vec as Vector2) * RANGE * TILE
		var near := player.combat.corpses_near(at, PICK * TILE)
		if not near.is_empty():
			return near[0]
	var list := player.combat.corpses_near(player.global_position, RANGE * TILE)
	return list[0] if not list.is_empty() else null


func _release(aim_vec: Variant) -> void:
	var c := _pick(aim_vec)
	if c == null:
		player.combat.damage_text(player.center() + Vector2(0, -16), "没有尸体", Color(0.8, 0.9, 0.75))
		return
	explode(c)


func explode(c: Node2D, mult := 1.0) -> void:
	var at := c.global_position
	var life := player.combat.corpse_life(c)
	if c is Monster:
		life = minf(life, Progression.monster_life((c as Monster).level) * LIFE_CAP)
	var amount := life * val("pct") / 100.0 * (1.0 + player.mstat("area_dmg") / 100.0) * mult
	c.consume_corpse()
	var r := radius_px() * (FEAST_RADIUS if player.has_effect("harvest_wide") else 1.0)
	FxArt.corpse_burst(player.combat.feedback, at, r)
	player.combat.feedback.play(&"corpse_explode", 0.0, 0.1)
	FxSpell.feel(player.combat.feedback, 2 if mult >= 1.0 else 1, (at - player.global_position).normalized(), "toxic")
	player.combat.smash_circle(at, r)
	for e in player.combat.in_circle(at, r):
		player.spell_hit(e, amount, elem, tags, self, 10.0, true)
	trigger(&"corpse_burst", [at, r], amount)



func _poison_pool(payload: Array, amount: float) -> void:
	var at: Vector2 = payload[0]
	var r: float = payload[1]
	var pool := BurningGround.new()
	pool.src = "sk:" + id
	pool.source = player
	pool.poison = true
	pool.art = "toxic"
	pool.radius = r * POOL_SIZE
	pool.duration = POOL_TIME
	var tick := amount * POOL_TICK
	var p := player
	var key := pool.src
	pool.deal = func(e: Actor): p.dot_hit(e, tick, "spirit", key)
	player.combat.add_ground(pool, at)


func register_effects(rules: Triggers) -> void:
	rules.register(&"corpse_burst", "corpse_pool", player.effect_level, _poison_pool.unbind(1))
