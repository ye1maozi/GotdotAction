class_name KnockSlam
extends Node


const MAX_TIME := 0.7
const STOP_SPEED := 45.0
const OTHER_PUSH := 56.0

var source: Player
var dir := Vector2.RIGHT
var damage := 0.0
var stun_time := 1.0
var chain := 2
var wall_only := false
var trail := Color(0, 0, 0, 0)
var _trail_t := 0.0
var _cands: Array = []
var _hit: Array = []
var src := ""
var _t := 0.0


static func launch(target: Actor, p: Player, p_dir: Vector2, distance: float, p_damage: float, p_stun: float,
		p_chain := 2, p_wall_only := false) -> KnockSlam:
	if target == null or target.dead or target.heavy() or p_dir == Vector2.ZERO:
		return null
	for c in target.get_children():
		if c is KnockSlam:
			c.queue_free()
	if not p_wall_only and distance > 0.0:
		target.yank(p_dir, distance)
	var k := KnockSlam.new()
	k.src = "sk:" + p.action.id if p.action != null else ""
	k.source = p
	k.dir = p_dir.normalized()
	k.damage = p_damage
	k.stun_time = p_stun
	k.chain = p_chain
	k.wall_only = p_wall_only
	if not p_wall_only:
		for e in target.combat.in_circle(target.global_position, maxf(distance, 48.0) + 48.0):
			if e != target:
				k._cands.append(e)
	k._hit.append(target)
	target.add_child(k)
	return k


func _physics_process(delta: float) -> void:
	var a := get_parent() as Actor
	if a == null or a.dead:
		queue_free()
		return
	_t += delta
	if _t > MAX_TIME or (_t > 0.06 and a.knock_speed() < STOP_SPEED):
		queue_free()
		return
	var ahead := a.global_position + dir * (a.radius + 5.0)
	if not Combat.of(self).is_walkable(ahead):
		_slam_wall(a)
		queue_free()
		return
	if trail.a > 0.0:
		_trail_t -= delta
		if _trail_t <= 0.0:
			_trail_t = 0.045
			FxAfterimage.snapshot(SceneFeedback.of(self), a, trail)
			if FxAtmos.spare(SceneFeedback.of(self)):
				FxAtmos.dust(SceneFeedback.of(self), a.global_position, 6.0, 2, false, - dir * 0.6)
	if wall_only:
		return
	for e in _cands:


		if not is_instance_valid(e):
			continue
		var o := e as Actor
		if o == null or o.dead or o in _hit:
			continue
		if a.global_position.distance_to(o.global_position) <= a.radius + o.radius + 3.0:
			_hit.append(o)
			_slam_other(a, o)
			queue_free()
			return


func _slam_wall(a: Actor) -> void:
	a.stop_knock()
	var dmg := damage * (1.5 if source != null and source.has_effect("bash_knockback_collision") else 1.0)
	_hurt(a, dmg)
	a.stun(stun_time)
	FxArt.bump(SceneFeedback.of(self), a.center() + dir * a.radius * 0.6, a.global_position + dir * a.radius, - dir)
	SceneFeedback.of(self).play(&"body_thud", 0.0, 0.1)
	SceneFeedback.of(self).shake(0.3)
	SceneFeedback.of(self).hit_stop(2)


func _slam_other(a: Actor, o: Actor) -> void:
	a.stop_knock()
	_hurt(a, damage)
	_hurt(o, damage)
	a.stun(stun_time)
	o.stun(stun_time)
	var push := (o.global_position - a.global_position).normalized().lerp(dir, 0.5).normalized()
	FxArt.bump(SceneFeedback.of(self), (a.center() + o.center()) * 0.5, (a.global_position + o.global_position) * 0.5, push)
	SceneFeedback.of(self).play(&"body_thud", 0.0, 0.1)
	SceneFeedback.of(self).shake(0.25)
	SceneFeedback.of(self).hit_stop(2)
	if chain > 0 and not o.heavy():
		var k := KnockSlam.launch(o, source, push, OTHER_PUSH, damage, stun_time, chain - 1)
		if k != null:
			k._hit.append(a)


func _hurt(t: Actor, amount: float) -> void:
	if t != null and not t.dead and amount > 0.0:
		Combat.of(self).hit_as(src, t, amount, false, t.global_position - dir * 10.0)
