extends RefCounted

const Stacks = preload("res://framework/combat/timed_stacks.gd")

# Real-time buffs use a caller-provided monotonic clock even during pause.
# Keep them separate from simulation slots so they cannot tick twice.
class Deadlines:
	var _ends: Dictionary[StringName, int] = {}

	func refresh(key: StringName, now_ms: int, seconds: float) -> bool:
		var fresh := not active(key, now_ms)
		_ends[key] = now_ms + int(seconds * 1000.0)
		return fresh

	func active(key: StringName, now_ms: int) -> bool:
		return int(_ends.get(key, 0)) > now_ms

	func remaining(key: StringName, now_ms: int) -> float:
		return maxi(0, int(_ends.get(key, 0)) - now_ms) / 1000.0

	func snapshot(now_ms: int) -> Dictionary:
		var out := {}
		for key in _ends:
			if active(key, now_ms):
				out[key] = remaining(key, now_ms)
		return out

	func clear() -> void:
		_ends.clear()


# A slot has one owner. Replacement resets its duration and power. Refreshing
# a stack preserves its tick phase. The caller defines deterministic step order.
var _slots: Dictionary[StringName, Stacks] = {}


func is_empty() -> bool:
	return _slots.is_empty()


func remaining(slot: StringName) -> float:
	var effect: Stacks = _slots.get(slot)
	return effect.remaining if effect != null else 0.0


func identity(slot: StringName) -> StringName:
	var effect: Stacks = _slots.get(slot)
	return effect.identity if effect != null else &""


func power(slot: StringName) -> float:
	var effect: Stacks = _slots.get(slot)
	return effect.rate if effect != null else 0.0


func layers(slot: StringName) -> int:
	var effect: Stacks = _slots.get(slot)
	return effect.count if effect != null else 0


func replace(slot: StringName, seconds: float, id: StringName = &"", strength := 0.0) -> void:
	if seconds <= 0.0:
		_slots.erase(slot)
		return
	var active: Stacks = _slots.get(slot)
	if active != null and active.identity == slot and id == &"" and active.count == 1 and not active.periodic():
		active.remaining = seconds
		active.rate = strength
		return
	var effect := Stacks.new()
	effect.identity = id if id != &"" else slot
	effect.apply(1, 1, seconds)
	effect.rate = strength
	_slots[slot] = effect


func stack(slot: StringName, amount: int, limit: int, seconds: float, rate := 0.0,
		interval := 0.0, on_tick := Callable()) -> void:
	if amount <= 0 or limit <= 0 or seconds <= 0.0:
		return
	var effect: Stacks = _slots.get(slot)
	if effect == null:
		effect = Stacks.new(interval)
		effect.identity = slot
		if on_tick.is_valid():
			effect.tick.connect(on_tick)
		_slots[slot] = effect
	effect.apply(amount, limit, seconds, rate)


func consume(slot: StringName) -> Array:
	var effect: Stacks = _slots.get(slot)
	_slots.erase(slot)
	return effect.consume() if effect != null else [0, 0.0]


func clear() -> void:
	_slots.clear()


func advance(delta: float, order: Array) -> void:
	if _slots.is_empty():
		return
	for slot: StringName in order:
		var effect: Stacks = _slots.get(slot)
		if effect == null:
			continue
		effect.advance(delta)
		# A final tick can kill the host or replace this very slot.
		if effect.count <= 0 and _slots.get(slot) == effect:
			_slots.erase(slot)
