class_name Ally
extends Actor


const TILE := 32.0
const SEARCH_EVERY := 0.25
const SEARCH_RANGE := 6.0 * TILE
const LOSE_RANGE := 8.0 * TILE
const FIGHT_LEASH := 9.0 * TILE
const TELEPORT_DIST := 320.0
const STUCK_TIME := 1.5
const FOLLOW_START := 2.2 * TILE
const FOLLOW_STOP := 14.0
const SPEED := 110.0
const OUT_OF_COMBAT := 3.0
const REGEN := 0.05
const CLOSE_RANGE := 2.0 * TILE

const LEAD_MOVE := 20.0
const LEAD_DIST := 20.0
const LEAD_TURN := 8.0
const LEAD_CLOSE := 6.0
const LEAD_GAIN := 3.0
const LEAD_CATCH := 1.6

var level := 1
var peaceful := false
var target: Actor = null
var move_speed := SPEED
var follow_offset := Vector2(-22.0, 6.0)

var _search_t := 0.0
var _since_combat := 99.0
var _following := false
var _stuck_t := 0.0
var _near: Actor = null
var _near_d := INF
var _close := 0
var _lead_dir := Vector2.ZERO


func _enter_tree() -> void:
	super._enter_tree()
	if not self in combat.allies:
		combat.allies.append(self)


func _exit_tree() -> void:
	combat.allies.erase(self)


func heal_ratio(r: float) -> void:
	if not dead:
		life = minf(life + max_life * r, max_life)


func _physics_process(delta: float) -> void:
	_ally_tick(delta)


func src_key() -> String:
	return "ally:merc"


func _ally_tick(delta: float) -> void:
	if dead:
		return
	var hero := combat.player
	if hero == null or hero.dead:
		anim.move_ratio = 0.0
		move_with(Vector2.ZERO, delta)
		return
	if not is_instance_valid(target):
		target = null
	elif target.dead or not target.targetable():
		target = null
		_search_t = 0.0
	_tick_timers(delta)
	if dead:
		return
	if global_position.distance_to(hero.global_position) > TELEPORT_DIST:
		warp_to_hero()
	_search_t -= delta
	if _search_t <= 0.0:
		_search_t = SEARCH_EVERY
		_look_around(hero)
	var desired := Vector2.ZERO
	if _busy():
		pass
	elif target != null and global_position.distance_to(hero.global_position) <= FIGHT_LEASH:
		_following = false
		_since_combat = 0.0
		desired = _fight()
	else:
		desired = _follow(hero)
	var walk := desired.length()
	anim.move_ratio = clampf(walk / SPEED, 0.0, 1.2) if walk > 4.0 else 0.0
	if target == null and absf(desired.x) > 4.0:
		set_facing(desired.x)
	elif target != null and is_instance_valid(target):
		set_facing(target.global_position.x - global_position.x)
	move_with(desired, delta)
	if walk > 4.0 and get_real_velocity().length() < 8.0:
		_stuck_t += delta
		if _stuck_t > STUCK_TIME:
			warp_to_hero()
	else:
		_stuck_t = 0.0


func _fight() -> Vector2:
	return Vector2.ZERO


func _busy() -> bool:
	return false


func _leads() -> bool:
	return false


func _tick_timers(delta: float) -> void:
	_since_combat += delta
	if _since_combat > OUT_OF_COMBAT and life < max_life:
		life = minf(life + max_life * REGEN * delta, max_life)


func warp_to_hero() -> void:
	var hero := combat.player
	if hero == null:
		return
	var at := _stand_spot(hero)
	if combat.navigation != null:
		at = combat.navigation.nearest_walkable(at)
	FxArt.dust(combat.feedback, global_position, 2, 5.0)
	global_position = at
	FxArt.dust(combat.feedback, global_position, 2, 5.0)
	velocity = Vector2.ZERO
	stop_knock()
	_stuck_t = 0.0
	_path.clear()
	target = null


func _look_around(hero: Actor) -> void:
	_near = null
	_near_d = INF
	_close = 0
	if peaceful:
		var dm := combat.dummy
		var ok := is_instance_valid(dm) and dm.engaged() and combat.awake(dm)\
		and hero.global_position.distance_to(dm.global_position) <= SEARCH_RANGE
		target = dm if ok else null
		return
	var best: Actor = null
	var best_d := INF
	for e in combat.in_circle(hero.global_position, SEARCH_RANGE):
		var d := global_position.distance_to(e.global_position)
		if d < best_d:
			best = e
			best_d = d
		if d <= CLOSE_RANGE:
			_close += 1
	_near = best
	_near_d = best_d
	var locked: Actor = (hero as Player).locked_target if hero is Player else null
	if is_instance_valid(locked) and not locked.dead and locked.targetable()\
	and hero.global_position.distance_to(locked.global_position) <= LOSE_RANGE:
		target = locked
		return

	if is_instance_valid(target) and not target.dead and target.targetable()\
	and hero.global_position.distance_to(target.global_position) <= LOSE_RANGE:
		if best == null or best_d >= global_position.distance_to(target.global_position) * 0.7:
			return
	target = best


func _stand_spot(hero: Actor) -> Vector2:
	var x := absf(follow_offset.x) if _leads() else follow_offset.x
	return hero.global_position + Vector2(x * hero.facing, follow_offset.y)


func _lead_spot(hero: Actor) -> Vector2:
	var now := hero.velocity.normalized()
	var mixed := _lead_dir.lerp(now, 1.0 - exp( - LEAD_TURN * get_physics_process_delta_time()))
	_lead_dir = mixed.normalized() if _lead_dir != Vector2.ZERO and mixed.length() > 0.01 else now
	var spot := hero.global_position + _lead_dir * (LEAD_DIST + absf(follow_offset.x)) + _lead_dir.orthogonal() * follow_offset.y
	if combat.is_walkable(spot):
		return spot
	spot = hero.global_position + _lead_dir * LEAD_DIST
	return spot if combat.is_walkable(spot) else Vector2.INF


func _lead_to(spot: Vector2, hero_vel: Vector2) -> Vector2:
	_following = false
	var gap := global_position.distance_to(spot)
	if gap <= LEAD_CLOSE:
		return hero_vel
	var hs := hero_vel.length()
	return dir_to(spot) * clampf(hs + gap * LEAD_GAIN, hs, maxf(hs * LEAD_CATCH, move_speed))


func _follow(hero: Actor) -> Vector2:
	if _leads() and hero.velocity.length() > LEAD_MOVE:
		var lead := _lead_spot(hero)
		if lead != Vector2.INF:
			return _lead_to(lead, hero.velocity)
	else:
		_lead_dir = Vector2.ZERO
	var d := global_position.distance_to(hero.global_position)
	if d > FOLLOW_START:
		_following = true
	if not _following:
		return Vector2.ZERO
	var spot := _stand_spot(hero)
	if not combat.is_walkable(spot):
		spot = hero.global_position
	if global_position.distance_to(spot) <= FOLLOW_STOP:
		_following = false
		return Vector2.ZERO
	return dir_to(spot) * maxf(move_speed, hero.velocity.length() * 1.08)


func _ranged_move(range_tiles: float, keep_tiles: float) -> Vector2:
	var to := target.global_position - global_position
	var d := to.length()
	if d > range_tiles * TILE or not _line_clear(target.global_position):
		return dir_to(target.global_position) * move_speed
	if d < keep_tiles * TILE * 0.7:
		var away := global_position - to.normalized() * 24.0
		if combat.is_walkable(away):
			return - to.normalized() * move_speed * 0.8
	return Vector2.ZERO


func _line_clear(to: Vector2) -> bool:
	return combat.navigation == null or combat.navigation.line_clear(global_position, to, false)


func _aim_angle(dir: Vector2) -> float:
	return rad_to_deg(atan2(dir.y, absf(dir.x)))


func strike(e: Actor, amount: float, is_crit := false) -> float:
	var dealt := combat.hit_as(src_key(), e, amount, is_crit, global_position, self)
	combat.on_friend_hit(self, e, dealt)
	return dealt


func _on_damaged(_dmg: float, _crit: bool, _from: Vector2) -> void:
	_since_combat = 0.0
	anim.flash(0.08, Color(1.0, 0.5, 0.45))
