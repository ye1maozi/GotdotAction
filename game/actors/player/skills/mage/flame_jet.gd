class_name FlameJet
extends Spell


const TICK := 0.2
const HALF := 0.5
const FLAMER_REACH := 1.3


const RAMP_FROM := 0.8
const RAMP_TO := 1.6
const RAMP_TIME := 2.0

var _tick_left := 0.0
var _held_t := 0.0
var _dir := Vector2.RIGHT
var _light: FxLight = null


func affordable() -> bool:
	if level() <= 0:
		return false
	resource_cost = 0.0
	return player.combat.options.b(&"infinite_rage") or player.resource >= mana_cost() * TICK * player.cost_mult()


func aim_shape(_aim_vec: Variant) -> Dictionary:
	var dir := _dir if active else player.aim_dir()
	return shape_cone(dir, radius_px("range") * (FLAMER_REACH if player.has_effect("jet_walk") else 1.0), HALF)


func ramp() -> float:
	return lerpf(RAMP_FROM, RAMP_TO, clampf(_held_t / RAMP_TIME, 0.0, 1.0))


func _begin(aim_vec: Variant) -> void:
	_tick_left = 0.0
	_held_t = 0.0
	player.note_cast(self)
	var dd := drag_dir(aim_vec)
	_dir = dd if dd != Vector2.ZERO else player.aim_dir()
	player.set_pose(&"channel")
	player.rig.play([[0.08, -20.0, Vector2(3, 0)]])


func _update(delta: float) -> void:
	if not player.is_held(id):
		finish()
		return

	var want := drag_dir(player.held_aim.get(id))
	if want == Vector2.ZERO:
		var t := player.current_target(radius_px("range") * 1.5)
		if t != null and t.global_position.distance_to(player.global_position) > 0.5:
			want = (t.global_position - player.global_position).normalized()
	if want != Vector2.ZERO:
		_dir = Vector2.from_angle(rotate_toward(_dir.angle(), want.angle(), 8.0 * delta))
	if absf(_dir.x) > 0.1:
		player.set_facing(_dir.x)
	player.rig.angle = rad_to_deg(Vector2(absf(_dir.x), _dir.y).angle())
	_held_t += delta
	_tick_left -= delta
	if _tick_left > 0.0:
		return
	if not affordable():
		finish()
		return
	_tick_left += TICK
	player.spend_resource(mana_cost() * TICK)
	var reach := radius_px("range") * (FLAMER_REACH if player.has_effect("jet_walk") else 1.0)
	var from := player.global_position
	FxArt.flame_jet(player.combat.feedback, from + Vector2(0, -11) + _dir * 6.0, _dir, reach, HALF)
	if not is_instance_valid(_light):
		_light = FxArt.follow(player.combat.feedback, player, "fire", reach * 1.3, 1.1, 0.25)
	_light.follow_offset = _dir * reach * 0.5
	player.combat.feedback.shake(0.08 + 0.06 * (ramp() - RAMP_FROM) / (RAMP_TO - RAMP_FROM))
	player.combat.feedback.play(&"flame_jet", -6.0, 0.06)
	player.combat.smash_cone(from, _dir, reach, HALF)
	for e in player.combat.in_cone(from, _dir, reach, HALF):
		hit(e, dmg() * TICK * ramp())
		if not e.dead and randf() * 100.0 < val("burn"):
			player.ignite(e, 1)


func _end() -> void:
	player.set_pose(&"")
	if is_instance_valid(_light):
		_light.stop()
	_light = null
