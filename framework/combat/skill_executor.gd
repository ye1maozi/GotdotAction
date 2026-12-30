extends RefCounted

const Ability = preload("res://framework/combat/timed_skill.gd")

class Request:
	var id: String
	var aim: Variant
	var left: float

var current: Ability
var _pending: Array[Request] = []
var _generation := 0


func request(id: String, aim: Variant, buffer: float) -> void:
	for entry in _pending:
		if entry.id == id:
			entry.aim = aim
			entry.left = buffer
			return
	var entry := Request.new()
	entry.id = id
	entry.aim = aim
	entry.left = buffer
	_pending.append(entry)


func clear_requests() -> void:
	_generation += 1
	_pending.clear()


func tick_cooldowns(skills: Dictionary, delta: float) -> void:
	for id in skills:
		var ability: Ability = skills[id]
		ability.tick_cooldown(delta)


func held_skill(skills: Dictionary, held: Array, kind: int, repeat_only := false) -> Ability:
	for id in held:
		var ability: Ability = skills.get(id)
		if ability != null and ability.aim == kind and (not repeat_only or ability.current_cooldown() <= 0.0):
			return ability
	return null


func dispatch(skills: Dictionary, delta: float, try_start: Callable) -> void:
	if _pending.is_empty():
		return
	var generation := _generation
	var batch := _pending
	_pending = []
	for entry in batch:
		var busy := current != null and not current.recovering
		var ability: Ability = skills.get(entry.id)
		var waiting := ability != null and ability.free_cast() and (
			ability.reuse_blocked() or (current != null and current.recovering))
		var started := ability != null and not busy and not waiting and bool(try_start.call(ability, entry.aim))
		if generation != _generation:
			return
		if not started:
			if not waiting:
				entry.left -= delta
			if entry.left > 0.0 and not _pending.any(func(r): return r.id == entry.id):
				_pending.append(entry)


func start(ability: Ability, aim: Variant, before_begin := Callable()) -> bool:
	if not ability.can_use() or ability.reuse_blocked():
		return false
	cancel()
	current = ability
	if before_begin.is_valid():
		before_begin.call(ability, aim)
	if current != ability:
		return false
	ability.begin(aim)
	return true


func update(delta: float) -> void:
	var running := current
	if running == null:
		return
	running.update(delta)
	if current == running and not running.active:
		current = null


func cancel() -> void:
	var running := current
	current = null
	if running != null:
		running.finish()
