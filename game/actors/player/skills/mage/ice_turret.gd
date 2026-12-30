class_name IceTurretSkill
extends Spell


const RANGE := 5.0
const MAX_TURRETS := 2

var _turrets: Array = []


func aim_shape(aim_vec: Variant) -> Dictionary:
	return point_shape(aim_vec, RANGE * TILE, 8.0)

func _release(aim_vec: Variant) -> void:
	var at := aim_point(aim_vec, RANGE * TILE)
	_turrets = _turrets.filter( func(t): return is_instance_valid(t) and not t.is_queued_for_deletion())
	var most := MAX_TURRETS + (1 if player.has_effect("turret_three") else 0)
	while _turrets.size() >= most:
		var old: IceTurret = _turrets.pop_front()
		old.melt()
	var t := IceTurret.new()
	t.skill = self
	t.duration = dur()
	t.interval = val("rate")
	t.reach = val("range") * TILE
	player.combat.add_ground(t, at)
	_turrets.append(t)
	FxSpell.sigil(player.combat.feedback, at, 16.0, "cold", 0.5)
	FxArt.ring(player.combat.feedback, at, "cold", 22.0, 4.0, 0.0, 18.0)
	FxArt.icebits(player.combat.feedback, at, 4.0, 6, Vector2(30.0, 70.0))
	FxArt.flash(player.combat.feedback, at, "cold", 56.0, 0.9, 0.4)
	FxAtmos.mist(player.combat.feedback, at, 20.0, 5, FxAtmos.FROST, 0.3, 2.0)
	FxAtmos.glints(player.combat.feedback, at, 16.0, 8, "cold", 0.8, 24.0)
	player.combat.feedback.play(&"ice_turret", -3.0, 0.08)


func fire_shard(from: Vector2, target: Actor) -> void:
	var dir := (target.global_position - from).normalized()
	var pr := shoot(Projectile.Kind.ICE, dir, 9.0, val("range") + 1.0, _shard_hit, null, from + dir * 4.0, "p_ice_s")
	pr.pierce = player.has_effect("turret_three")
	player.combat.feedback.play(&"ice_shard", -10.0, 0.15)


func _shard_hit(e: Actor, _at: Vector2) -> void:
	hit(e, dmg())
	if not e.dead and e is Monster:
		player.try_freeze(e, val("chance"), val("freeze"))
