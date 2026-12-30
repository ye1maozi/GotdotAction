class_name WorldNavigation
extends MapGrid

const Level = preload("res://game/world/level.gd")

var levels: Dictionary[StringName, Level] = {}
var open_roads: Dictionary[StringName, bool] = {}


func level_at(at: Vector2) -> Level:
	for id in levels:
		var lv := levels[id]
		if lv.world_rect().has_point(at):
			return lv
	return null


func road_open(a: Level, b: Level, hostile := false) -> bool:
	if a == null or b == null or a == b:
		return false
	if hostile and (a.region == &"town" or b.region == &"town"):
		return false
	return a.grid.roads.has(b.region) and open_roads.get(a.grid.roads[b.region].id, false)


func walkable(c: Vector2i) -> bool:
	var lv := level_at(center(c))
	return lv != null and lv.grid.walkable(c - cell_of(lv.position))


func opaque(c: Vector2i) -> bool:
	var lv := level_at(center(c))
	return lv == null or lv.grid.opaque(c - cell_of(lv.position))


func nearest_walkable(p: Vector2) -> Vector2:
	var lv := level_at(p)
	return lv.nearest_world(p) if lv != null else p


func line_clear(a: Vector2, b: Vector2, walk: bool) -> bool:
	return clear_segment(a, b, walk)


func clear_segment(a: Vector2, b: Vector2, walk: bool, hostile := false) -> bool:
	var prev := level_at(a)
	if prev == null:
		return false
	if prev.world_rect().has_point(b):
		return prev.grid.line_clear(a - prev.position, b - prev.position, walk)
	var steps := maxi(1, ceili(a.distance_to(b) / (TILE * 0.25)))
	for i in steps + 1:
		var p := a.lerp(b, float(i) / steps)
		var lv := level_at(p)
		if lv == null or (lv != prev and not road_open(prev, lv, hostile)):
			return false
		var cell := cell_of(p - lv.position)
		if (walk and not lv.grid.walkable(cell)) or (not walk and lv.grid.opaque(cell)):
			return false
		prev = lv
	return true


func clamp_walk(a: Vector2, b: Vector2) -> Vector2:
	var prev := level_at(a)
	if prev != null and prev.world_rect().has_point(b):
		return prev.grid.clamp_walk(a - prev.position, b - prev.position) + prev.position
	var steps := maxi(1, ceili(a.distance_to(b) / 8.0))
	var last := a
	for i in range(1, steps + 1):
		var p := a.lerp(b, float(i) / steps)
		var lv := level_at(p)
		if lv == null or (lv != prev and not road_open(prev, lv)) or not lv.grid.walkable_at(p - lv.position):
			break
		last = p
		prev = lv
	return last


func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var lv := level_at(from)
	var dest := level_at(to)
	if lv == null or dest == null:
		return PackedVector2Array()
	var out := PackedVector2Array()
	var route := _route_between(lv, dest)
	if lv != dest and route.is_empty():
		return PackedVector2Array()
	for other: Level in route:
		var road := lv.road_world(other.region)
		var margin := Vector2(lv.grid.roads[other.region].normal) * (TILE * 0.5)
		if not _append_path(out, lv, from, road - margin, true):
			return PackedVector2Array()
		from = road + margin
		out.append(from)
		lv = other
	if not _append_path(out, lv, from, to):
		return PackedVector2Array()
	return out


func _route_between(start: Level, target: Level) -> Array[Level]:
	var route: Array[Level] = []
	var queued: Array[Level] = [start]
	var from := {start: null}
	var i := 0
	while i < queued.size():
		var lv := queued[i]
		i += 1
		if lv == target:
			while lv != start:
				route.push_front(lv)
				lv = from[lv]
			return route
		for id: StringName in lv.grid.roads:
			var next := levels.get(id) as Level
			if road_open(lv, next) and not from.has(next):
				from[next] = lv
				queued.append(next)
	return route


func _append_path(out: PackedVector2Array, lv: Level, from: Vector2, to: Vector2, must_reach := false) -> bool:
	var path := lv.grid.find_path(from - lv.position, to - lv.position)
	if path.is_empty():
		return from.distance_squared_to(to) < 1.0
	if must_reach and cell_of(path[-1] + lv.position) != cell_of(to):
		return false
	for point in path:
		out.append(point + lv.position)
	return true


func breakables_near(at: Vector2, radius: float) -> Array:
	var out: Array = []
	var area := Rect2(at, Vector2.ZERO).grow(radius + SMASH_PAD)
	var source := level_at(at)
	for lv: Level in levels.values():
		if lv.world_rect().intersects(area) and (source == lv or road_open(source, lv)):
			out.append_array(lv.grid.breakables_near(at - lv.position, radius))
	return out
