class_name MapBreakables
extends RefCounted


const MARKER_GAP := 2
const BOSS_GAP := 7
const CLUSTER_GAP := 6.0
const SPECIAL_GAP := 9.0


static func place(grid: MapGrid, parent: Node2D, rng: RandomNumberGenerator) -> Array[Breakable]:
	var out: Array[Breakable] = []
	var cfg: Dictionary = RegionDefs.get_def(grid.region).get("breakables", {})
	if cfg.is_empty():
		return out
	var cat := MapProps.catalog(grid.tiles)
	var taken := {}
	var avoid: Array[Vector2i] = []
	var boss := Vector2i(-99, -99)
	for m in grid.markers:
		avoid.append(m.cell)
		if String(m.type) == "Boss":
			boss = m.cell


	var specials: Array[Vector2i] = []
	for m in grid.markers:
		if String(m.type) == "Chest" and specials.size() < int(cfg.get("special", 0)) and grid.walkable(m.cell):
			specials.append(m.cell)
	var open_cells: Array[Vector2i] = []
	var wall_cells: Array[Vector2i] = []
	for y in range(1, grid.size.y - 1):
		for x in range(1, grid.size.x - 1):
			var c := Vector2i(x, y)
			if not grid.walkable(c) or _near(c, avoid, MARKER_GAP) or Vector2(c - boss).length() < BOSS_GAP:
				continue
			if MapProps._open_cell(grid, c):
				open_cells.append(c)
			elif _by_wall(grid, c):
				wall_cells.append(c)
	MapGenerator._shuffle(open_cells, rng)
	MapGenerator._shuffle(wall_cells, rng)
	for c in open_cells:
		if specials.size() >= int(cfg.get("special", 0)):
			break
		if _far(c, specials, SPECIAL_GAP):
			specials.append(c)
	for c in specials:
		taken[c] = true
		_put(grid, cat, _weighted(cfg.get("specials", []), rng), c, parent, out)
	for m in grid.markers:
		if String(m.type) == "GreatChest":
			taken[m.cell] = true
			_put(grid, cat, StringName(m.arg), m.cell, parent, out)


	var centers: Array[Vector2i] = []
	for c in wall_cells:
		if centers.size() >= int(cfg.get("clusters", 0)):
			break
		if not _far(c, centers, CLUSTER_GAP) or not _far(c, specials, 3.0):
			continue
		centers.append(c)
		var n := rng.randi_range(2, 4)
		var near: Array[Vector2i] = [c]
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(2, 0), Vector2i(-2, 0)]:
			near.append(c + d)
		for k in near:
			if n <= 0:
				break
			if taken.has(k) or not grid.walkable(k) or _near(k, avoid, MARKER_GAP):
				continue
			taken[k] = true
			n -= 1
			_put(grid, cat, _weighted(cfg.get("common", []), rng), k, parent, out, rng)
	return out


static func _put(grid: MapGrid, cat: Dictionary, kind: StringName, c: Vector2i, parent: Node2D, out: Array[Breakable], jitter_rng: RandomNumberGenerator = null) -> void:
	var sprite := String(BreakableDefs.get_def(kind).get("sprite", kind))
	var e: Dictionary = cat.get(sprite, {})
	if e.is_empty():
		return
	var b := Breakable.new(kind, e, cat.get(sprite + "_open", {}))
	var pos := MapGrid.center(c) + Vector2(0, MapGrid.TILE * 0.3)
	if jitter_rng != null:
		pos += Vector2(jitter_rng.randf_range(-6, 6), jitter_rng.randf_range(-4, 4))
	b.position = pos.round()
	grid.add_breakable(b)
	parent.add_child(b)
	out.append(b)


static func _by_wall(grid: MapGrid, c: Vector2i) -> bool:
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var k := grid.at(c + d)
		if k == MapGrid.WALL or k == MapGrid.VOID:
			return true
	return false


static func _near(c: Vector2i, list: Array[Vector2i], gap: int) -> bool:
	for t in list:
		if absi(t.x - c.x) <= gap and absi(t.y - c.y) <= gap:
			return true
	return false


static func _far(c: Vector2i, list: Array[Vector2i], gap: float) -> bool:
	for t in list:
		if Vector2(t - c).length() < gap:
			return false
	return true


static func _weighted(list: Array, rng: RandomNumberGenerator) -> StringName:
	var total := 0
	for x in list:
		total += int(x[1])
	var r := rng.randi_range(1, maxi(total, 1))
	for x in list:
		r -= int(x[1])
		if r <= 0:
			return x[0]
	return &""
