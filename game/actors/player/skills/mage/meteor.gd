class_name Meteor
extends Spell


const RANGE := 6.0
const DELAY := 1.2
const BURN_STACKS := 1
const FALLEN_SIZE := 1.4
const FALLEN_TIME := 1.6


const KNOCK_STUN := 0.6
const HEAVY_STUN := 0.15


const EXTRA := 5
const SCATTER := 3.0
const EXTRA_FIRST := 1.45
const EXTRA_GAP := 0.28


func aim_shape(aim_vec: Variant) -> Dictionary:
	return point_shape(aim_vec, RANGE * TILE, radius_px())

func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	cast_big = true
	hit_heavy = true


func _release(aim_vec: Variant) -> void:
	var at := aim_point(aim_vec, RANGE * TILE)
	FxSpell.sigil(player.combat.feedback, at, radius_px(), "fire", DELAY + 0.1)
	_drop(at, DELAY)
	var order := range(EXTRA)
	order.shuffle()
	for i in EXTRA:
		var a := TAU * (float(order[i]) + randf_range(0.1, 0.9)) / float(EXTRA)
		var d := randf_range(0.35, 1.0) * SCATTER * TILE * player.area_mult()
		var p := player.combat.clamp_walkable(at, at + Vector2(cos(a), sin(a) * 0.75) * d)
		_drop(p, EXTRA_FIRST + EXTRA_GAP * i + randf_range(-0.08, 0.08))
	player.combat.feedback.play(&"meteor_fall", -3.0, 0.05)


func _drop(at: Vector2, delay: float) -> void:
	var m := MeteorStrike.new()
	m.delay = delay
	m.radius = radius_px()
	m.on_land = _land
	player.combat.add_ground(m, at)


func _land(at: Vector2, r: float) -> void:
	for e in player.combat.in_circle(at, r):
		var away := e.global_position - at
		hit(e, dmg(), 14.0 if away.length() > 1.0 else 0.0)
		player.ignite(e, BURN_STACKS)
		if not e.dead:
			e.stun(HEAVY_STUN if e.heavy() else KNOCK_STUN)
	var g := BurningGround.new()
	g.src = "sk:" + id
	g.source = player
	g.art = "fire"
	var fallen := player.has_effect("meteor_big_fire")
	g.radius = r * 0.8 * (FALLEN_SIZE if fallen else 1.0)
	g.duration = dur() * (FALLEN_TIME if fallen else 1.0)
	var ticks := {}
	g.deal = func(e: Actor):
		player.spell_hit(e, dmg("fire") * BurningGround.TICK, "fire", ["地面", "持续"], self)
		var n := int(ticks.get(e, 0)) + 1
		ticks[e] = n
		if n % 2 == 1 and not e.dead:
			player.ignite(e, 1)
	player.combat.add_ground(g, at)
