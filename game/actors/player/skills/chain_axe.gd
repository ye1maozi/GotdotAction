class_name ChainAxe
extends Skill


const WINDUP := 0.12
const FLY_SPEED := 620.0
const BACK_SPEED := 900.0
const HIT_WIDTH := 8.0
const PULL_SPEED := 520.0
const GAP := 8.0
const RECOVER := 0.12
const HOOK_NEAR := 2.5 * 32.0

enum Phase{WINDUP, FLY, BACK, PULL, DONE}

var _phase := Phase.WINDUP
var _dir := Vector2.RIGHT
var _range := 192.0
var _head := 0.0
var _cands: Array = []
var _hooked: Actor = null
var _fx: FxChainAxe = null
var _done_t := 0.0
var _back_t := 0.0


func current_cooldown() -> float:
	return val("cd")


func aim_shape(aim_vec: Variant) -> Dictionary:
	return shape_lane([_aim_dir(aim_vec)], val("range") * 32.0, HIT_WIDTH * 2.0)


func _aim_dir(aim_vec: Variant) -> Vector2:
	var dir := aim_direction(aim_vec)
	if not (aim_vec is Vector2):
		var t := player.current_target(val("range") * 32.0)
		if t != null and t.global_position.distance_to(player.global_position) > 1.0:
			dir = (t.global_position - player.global_position).normalized()
	return dir

func _begin(aim_vec: Variant) -> void:
	_range = val("range") * 32.0
	_dir = _aim_dir(aim_vec)
	player.set_facing(_dir.x)
	_phase = Phase.WINDUP
	_head = 0.0
	_back_t = 0.0
	_hooked = null
	_cands = player.combat.in_circle(player.global_position, _range + 16.0)
	player.rig.play([[WINDUP, -140.0, Vector2(-3, -2)], [WINDUP + 0.06, 40.0, Vector2(4, 0)]])
	player.anim.pose_lean = -1.0
	player.set_pose(&"windup")


func _update(delta: float) -> void:
	move_velocity = Vector2.ZERO
	match _phase:
		Phase.WINDUP:
			if time >= WINDUP:
				_phase = Phase.FLY
				player.set_pose(&"throw", 0.3)
				player.combat.feedback.play(&"hook_throw", -2.0, 0.1)
				_fx = FxChainAxe.new()
				_fx.player = player
				_fx.dir = _dir
				player.combat.add_air(_fx, player.global_position)
		Phase.FLY:
			_head = minf(_head + FLY_SPEED * delta, _range)
			var tip := player.global_position + _dir * _head
			if not player.combat.is_walkable(tip) and _head > 12.0:
				FxArt.bits(player.combat.feedback, tip + Vector2(0, -10), "phys", "spark", 4, Vector2(80.0, 180.0), Vector2(0.12, 0.25), 0.0, 1.6, ( - _dir).angle())
				_phase = Phase.BACK
			else:
				var hit := _first_hit(tip)
				if hit != null:
					_hook(hit)
				elif _head >= _range:
					_phase = Phase.BACK
		Phase.BACK:
			_back_t += delta
			if _hooked != null and is_instance_valid(_hooked) and not _hooked.dead:
				_head = player.global_position.distance_to(_hooked.global_position)
				if _head <= _hooked.radius + player.radius + GAP + 6.0 or _back_t > 0.45:
					_finish_throw()
			else:
				_head = maxf(_head - BACK_SPEED * delta, 0.0)
				if _head <= 14.0:
					_finish_throw()
		Phase.PULL:
			if _hooked == null or not is_instance_valid(_hooked) or _hooked.dead:
				_finish_throw()
			else:
				var to := _hooked.global_position - player.global_position
				var stop := _hooked.radius + player.radius + GAP
				if to.length() <= stop + 2.0 or time > 1.2:
					_finish_throw()
				else:
					move_velocity = to.normalized() * PULL_SPEED
					_head = to.length()
					FxAfterimage.snapshot(player.combat.feedback, player, FxLib.AFTERIMAGE)
		Phase.DONE:
			_done_t += delta
			if _done_t >= RECOVER:
				finish()
	if _fx != null and is_instance_valid(_fx):
		_fx.length = _head
		if _hooked != null and is_instance_valid(_hooked):
			_fx.dir = (_hooked.center() - player.center()).normalized()


func _first_hit(tip: Vector2) -> Actor:
	var best: Actor = null
	var best_d := INF
	for e in _cands:
		if not is_instance_valid(e):
			continue
		var a := e as Actor
		if a == null or a.dead or not a.targetable():
			continue
		if tip.distance_to(a.global_position) <= a.radius + HIT_WIDTH:
			var d := player.global_position.distance_to(a.global_position)
			if d < best_d:
				best = a
				best_d = d
	return best


func _hook(t: Actor) -> void:
	_hooked = t
	var to := player.global_position - t.global_position
	var d := to.length()
	player.deal_damage(t, val("dmg") / 100.0, 0.0, - to.normalized())
	player.gain_resource(val("rage"))
	FxArt.melee_hit(player.combat.feedback, t, - _dir)
	FxArt.flash(player.combat.feedback, t.global_position, "phys", 36.0, 0.7, 0.25)
	player.combat.feedback.play(&"hook_hit", -2.0, 0.1)
	player.combat.feedback.hit_stop(stop_frames(1))
	player.combat.feedback.kick( - _dir, 3.0)
	if t.dead:
		_phase = Phase.BACK
		_hooked = null
		return
	if t.heavy():
		player.set_pose(&"pull", 0.6)
		_phase = Phase.PULL
		player.collision_mask = Actor.LAYER_WORLD
		return
	player.set_pose(&"pull", 0.3)
	t.interrupt()
	t.yank(to / d if d > 0.5 else - _dir, maxf(d - (t.radius + player.radius + GAP), 0.0))
	t.stun(val("stun"))
	trigger(&"hooked", t)
	_phase = Phase.BACK


func _drag_second(t: Actor) -> void:
	var best: Actor = null
	var best_d := HOOK_NEAR
	for e in player.combat.in_circle(t.global_position, HOOK_NEAR):
		if e == t or e.dead or e.heavy() or not player.combat.awake(e):
			continue
		var dd := t.global_position.distance_to(e.global_position)
		if dd < best_d:
			best = e
			best_d = dd
	if best == null:
		return
	var to := player.global_position - best.global_position
	var d := to.length()
	FxChainAxe.lash(player.combat.feedback, t, best, 0.3)
	player.deal_damage(best, val("dmg") / 100.0, 0.0, - to.normalized())
	player.gain_resource(val("rage"))
	FxArt.melee_hit(player.combat.feedback, best, to.normalized())
	if best.dead:
		return
	best.interrupt()
	best.yank(to / d if d > 0.5 else - _dir, maxf(d - (best.radius + player.radius + GAP + 10.0), 0.0))
	best.stun(val("stun"))


func _finish_throw() -> void:
	player.collision_mask = Actor.LAYER_WORLD | Actor.LAYER_ENEMY
	_phase = Phase.DONE
	recovering = true
	_done_t = 0.0
	_hooked = null
	if _fx != null and is_instance_valid(_fx):
		_fx.queue_free()
	_fx = null


func _end() -> void:
	player.collision_mask = Actor.LAYER_WORLD | Actor.LAYER_ENEMY
	if _fx != null and is_instance_valid(_fx):
		_fx.queue_free()
	_fx = null


func register_effects(rules: Triggers) -> void:
	rules.register(&"hooked", "hook_double", player.effect_level, _drag_second.unbind(2))
