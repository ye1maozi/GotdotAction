extends RefCounted

signal tick(amount: float)

# One effect per instance. A refresh keeps the strongest rate, longest duration
# and existing tick phase. Use interval=0 for a buff with no periodic action.
var identity: StringName = &""
var count := 0
var remaining := 0.0
var rate := 0.0
var _carry_over: bool
var _interval: float
var _until_tick := 0.0


func _init(interval := 0.0, carry_over := true) -> void:
	_carry_over = carry_over
	_interval = interval


func periodic() -> bool:
	return _interval > 0.0


func apply(stacks: int, limit: int, seconds: float, per_second := 0.0) -> void:
	count = mini(count + stacks, limit)
	rate = maxf(rate if remaining > 0.0 else 0.0, per_second)
	remaining = maxf(remaining, seconds)
	if _until_tick <= 0.0:
		_until_tick = _interval


func advance(delta: float) -> void:
	if count <= 0:
		return
	remaining -= delta
	if _interval > 0.0:
		_until_tick -= delta
		# Resolve one tick per simulation step, including a due final tick.
		# The callback can kill the owner, consume the stacks or reapply them.
		if _until_tick <= 0.0:
			_until_tick = _until_tick + _interval if _carry_over else _interval
			tick.emit(count * rate * _interval)
	if remaining <= 0.0:
		count = 0


func consume() -> Array:
	var result := [count, count * rate * maxf(remaining, 0.0)]
	count = 0
	remaining = 0.0
	return result
