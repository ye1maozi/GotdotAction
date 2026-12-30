extends RefCounted

# Each effect owns its quota and cadence. The caller supplies the simulation key.
var _key := Vector2i(-1, -1)
var _used := 0
var _progress := 0


func allow(key: Vector2i, limit := 1, every := 1) -> bool:
	if _key != key:
		_key = key
		_used = 0
	if _used >= limit:
		return false
	_used += 1
	if every <= 1:
		return true
	_progress += 1
	if _progress < every:
		return false
	_progress = 0
	return true
