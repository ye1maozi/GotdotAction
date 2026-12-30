extends CharacterBody2D

# Body physics and hit resolution. Subclasses provide environment and presentation.
const Hit = preload("res://framework/combat/hit_context.gd")
const Damage = preload("res://framework/combat/damage_rules.gd")
const NavigationGrid = preload("res://framework/world/tile_grid.gd")

signal damaged(amount: float)

const KNOCK_DAMP := 12.0
const GRAVITY := 600.0

var max_life := 100.0
var life := 100.0
var radius := 7.0
var body_height := 24.0
var facing := 1
var dead := false
var invulnerable := false
var hit_cap := 0.0
var knockback_resist := 0.0
var last_hit_dir := Vector2.ZERO

var _knock_vel := Vector2.ZERO
var _slow_left := 0.0
var _slow_amount := 0.0
var _vuln_left := 0.0
var _vuln_amount := 0.0
var _z := 0.0
var _vz := 0.0
var _path := PackedVector2Array()
var _path_goal := Vector2.INF
var _path_age := 0.0


func targetable() -> bool:
	return not dead


func center() -> Vector2:
	return global_position + Vector2(0, - body_height * 0.5 - _z)


func knockback(dir: Vector2, distance: float) -> void:
	if knockback_resist >= 1.0 or dir == Vector2.ZERO or distance <= 0.0:
		return
	_knock_vel += dir.normalized() * distance * KNOCK_DAMP * (1.0 - knockback_resist)


func yank(dir: Vector2, distance: float) -> void:
	if dir == Vector2.ZERO or distance <= 0.0:
		return
	_knock_vel = dir.normalized() * distance * KNOCK_DAMP


func knock_speed() -> float:
	return _knock_vel.length()


func stop_knock() -> void:
	_knock_vel = Vector2.ZERO


func heavy() -> bool:
	return knockback_resist >= 1.0


func launch(vz: float) -> void:
	if knockback_resist >= 1.0 or vz <= 0.0:
		return
	_vz = maxf(_vz, vz * (1.0 - knockback_resist))


func is_airborne() -> bool:
	return _z > 0.0 or _vz > 0.0


func apply_slow(amount: float, duration: float) -> void:
	_slow_amount = maxf(_slow_amount if _slow_left > 0.0 else 0.0, amount)
	_slow_left = maxf(_slow_left, duration)


func apply_vulnerable(amount: float, duration: float) -> void:
	_vuln_amount = maxf(_vuln_amount if _vuln_left > 0.0 else 0.0, amount)
	_vuln_left = maxf(_vuln_left, duration)


func is_vulnerable() -> bool:
	return _vuln_left > 0.0


func is_slowed() -> bool:
	return _slow_left > 0.0


func slow_factor() -> float:
	return 1.0 - _slow_amount if _slow_left > 0.0 else 1.0


func damage_taken_mult() -> float:
	return 1.0 + _vuln_amount if _vuln_left > 0.0 else 1.0


func _advance_motion(delta: float, damp: float) -> void:
	_knock_vel *= exp( - damp * delta)
	if _knock_vel.length() < 5.0:
		_knock_vel = Vector2.ZERO
	_tick_air(delta)
	_slow_left = maxf(_slow_left - delta, 0.0)
	_vuln_left = maxf(_vuln_left - delta, 0.0)


func _tick_air(delta: float) -> void:
	if not is_airborne() or delta <= 0.0:
		return
	_vz -= GRAVITY * delta
	_z += _vz * delta
	if _z <= 0.0:
		_z = 0.0
		if _vz < -120.0:
			_vz = - _vz * 0.3
			_on_bounce()
		else:
			_vz = 0.0
	_show_lift(_z)


func _on_bounce() -> void:
	pass


func _show_lift(_height: float) -> void:
	pass


func _navigation_grid() -> NavigationGrid:
	return null


func dir_to(target: Vector2) -> Vector2:
	var to := target - global_position
	var map := _navigation_grid()
	if map == null or _straight_clear(target):
		_path.clear()
		return to.normalized()
	_path_age += get_physics_process_delta_time()
	if _path.is_empty() or _path_age > 0.5 or _path_goal.distance_to(target) > NavigationGrid.TILE * 2.0:
		_path = map.find_path(global_position, target)
		_path_goal = target
		_path_age = 0.0
	while _path.size() > 1 and global_position.distance_to(_path[0]) < NavigationGrid.TILE * 0.4:
		_path.remove_at(0)
	if _path.is_empty():
		return to.normalized()
	return (_path[0] - global_position).normalized()


func _straight_clear(target: Vector2) -> bool:
	var map := _navigation_grid()
	var side := (target - global_position).normalized().orthogonal() * radius
	return map.line_clear(global_position + side, target + side, true) and map.line_clear(global_position - side, target - side, true)


# The original virtual damage path also handles specialized boss phases.
# Nested hits on this body restore the parent before its callbacks resume.
var incoming_hit: Hit


func receive_hit(hit: Hit, amount: float, crit: bool, from: Vector2) -> float:
	var parent_hit := incoming_hit
	incoming_hit = hit
	var result := take_damage(amount, crit, from)
	incoming_hit = parent_hit
	return result


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if dead or invulnerable:
		return 0.0
	var dmg := Damage.incoming(amount, damage_taken_mult(), max_life, hit_cap)
	if not _ignores_damage():
		life -= dmg
	last_hit_dir = (global_position - from).normalized()
	_hit_feedback(dmg, crit, from)
	_on_damaged(dmg, crit, from)
	damaged.emit(dmg)
	if life <= 0.0 and not dead:
		life = 0.0
		die()
	return dmg


func die() -> void:
	dead = true
	_on_died()


func _hit_feedback(_amount: float, _crit: bool, _from: Vector2) -> void:
	pass


func _ignores_damage() -> bool:
	return false


func _on_damaged(_dmg: float, _crit: bool, _from: Vector2) -> void:
	pass


func _on_died() -> void:
	pass
