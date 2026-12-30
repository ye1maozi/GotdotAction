extends RefCounted

const Gate = preload("res://framework/combat/trigger_gate.gd")

# Registration order is execution order. Resolve rank on every dispatch so
# changes in equipment and passives take effect without reconnecting signals.
class Rule:
	var id: String
	var rank: Callable
	var condition: Callable
	var apply: Callable
	var quota: Gate
	var limit: int
	var every: int
	var interval_by_rank: Callable
	var progress := 0
	var busy := false

	func attempt(subject: Variant, amount: float, frame: Vector2i) -> bool:
		if busy or (not apply.is_null() and not apply.is_valid()) or not rank.is_valid():
			return false
		var level := int(rank.call(id))
		if level <= 0 or (not condition.is_null() and (not condition.is_valid() or not condition.call(subject))):
			return false
		if quota != null and not quota.allow(frame, limit):
			return false
		var interval := every
		if interval_by_rank.is_valid():
			interval = maxi(1, int(interval_by_rank.call(level)))
		progress += 1
		if progress < interval:
			return false
		if apply.is_null():
			progress = 0
			return true
		busy = true
		var success: Variant = apply.call(subject, amount, level)
		busy = false
		# A failed search retains a ready trigger until the next eligible event.
		var failed: bool = success is bool and not success
		progress = interval - 1 if failed else 0
		return not failed


var _events := {}


func register(event: StringName, id: String, rank: Callable, apply: Callable,
		condition := Callable(), limit := 0, every := 1, interval_by_rank := Callable()) -> void:
	var rule := Rule.new()
	rule.id = id
	rule.rank = rank
	rule.condition = condition
	rule.apply = apply
	rule.interval_by_rank = interval_by_rank
	rule.limit = limit
	rule.every = maxi(every, 1)
	if limit > 0:
		rule.quota = Gate.new()
	_events.get_or_add(event, []).append(rule)


func dispatch(event: StringName, subject: Variant = null, amount := 0.0, frame := Vector2i.ZERO) -> int:
	var applied := 0
	if _events.has(event):
		for rule: Rule in _events[event]:
			if rule.attempt(subject, amount, frame):
				applied += 1
	return applied
