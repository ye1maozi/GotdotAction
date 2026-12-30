extends RefCounted

# Per-step broad phase. Keep source order even when a unit crosses a cell mid-step.
# The caller supplies the maximum interaction distance and applies exact shape tests.
var _side := 32.0
var _reach := 0.0
var _all: Array = []
var _cells := {}
var _rank := {}
var _neighbors := {}
var _indexed := false
var invalidated := false


func rebuild(units: Array, reach: float, threshold := 48) -> void:
	invalidated = false
	_all = units
	_reach = reach
	_side = maxf(16.0, reach)
	_cells.clear()
	_rank.clear()
	_neighbors.clear()
	_indexed = units.size() >= threshold
	if not _indexed:
		return
	for i in units.size():
		var unit: Node2D = units[i]
		var cell := _cell(unit.global_position)
		_rank[unit] = i
		_cells[unit] = cell
		var members: Array = _neighbors.get_or_add(cell, [])
		members.append(i)


func _cell(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / _side), floori(at.y / _side))


func moved(unit: Node2D) -> void:
	if not _indexed or not _cells.has(unit):
		return
	var next := _cell(unit.global_position)
	var previous: Vector2i = _cells[unit]
	if next == previous:
		return
	var index := int(_rank[unit])
	_neighbors[previous].erase(index)
	_cells[unit] = next
	_neighbors.get_or_add(next, []).append(index)


func invalidate() -> void:
	# Fall back to a scan until the caller rebuilds with the new reach.
	invalidated = true
	_indexed = false


# Bounds are conservative. Narrow-phase tests retain original collision radii.
func candidates(at: Vector2, reach := -1.0) -> Array:
	if not _indexed:
		return _all
	if reach < 0.0:
		reach = _reach
	if not is_finite(reach) or reach > _side * sqrt(float(_all.size())):
		return _all
	var low := _cell(at - Vector2.ONE * reach)
	var high := _cell(at + Vector2.ONE * reach)
	if (high.x - low.x + 1) * (high.y - low.y + 1) > _all.size():
		return _all
	var nearby := []
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			var bucket: Variant = _neighbors.get(Vector2i(x, y))
			if bucket != null:
				nearby.append_array(bucket)
	if nearby.size() > _all.size() * 0.65:
		return _all
	nearby.sort()
	for i in nearby.size():
		nearby[i] = _all[nearby[i]]
	return nearby
