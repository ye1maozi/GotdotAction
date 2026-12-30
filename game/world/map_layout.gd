extends RefCounted

const STACK_CELLS := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
const CABIN_SIZE := 4


static func _place_salt_stacks(g: MapGrid) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var taken := {}
	var avoid := {}
	for m in g.markers:
		avoid[m.cell] = true
	if g.boss_pos != Vector2.INF:
		_try_stack(g, MapGrid.cell_of(g.boss_pos), out, taken, {})
	var covered := {}
	for s in out:
		_cover(g, s, covered)
	for y in g.size.y:
		for x in g.size.x:
			var c := Vector2i(x, y)
			if covered.has(c) or not g.walkable(c):
				continue
			var placed := false
			for r in 4:
				for dy in range( - r, r + 1):
					for dx in range( - r, r + 1):
						if not placed and (absi(dx) == r or absi(dy) == r):
							placed = _try_stack(g, c + Vector2i(dx, dy), out, taken, avoid)
				if placed:
					break
			if placed:
				_cover(g, out[-1], covered)
			else:
				covered[c] = true
	for s in out:
		for d: Vector2i in STACK_CELLS:
			g.markers.append({"type": &"SaltStack", "cell": s + d, "arg": &""})
	return out


static func _try_stack(g: MapGrid, t: Vector2i, out: Array[Vector2i], taken: Dictionary, avoid: Dictionary) -> bool:
	for d: Vector2i in STACK_CELLS:
		var c := t + d
		if not g.walkable(c) or taken.has(c):
			return false
		for n in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if avoid.has(c + n):
				return false
	for dy in range(-1, 3):
		for dx in range(-1, 3):
			taken[t + Vector2i(dx, dy)] = true
	out.append(t)
	return true


static func _cover(g: MapGrid, t: Vector2i, covered: Dictionary) -> void:
	var mid := Vector2(t) + Vector2.ONE
	var r := TideFront.SAFE_REACH
	for dy in range( - r - 1, r + 2):
		for dx in range( - r - 1, r + 2):
			var c := t + Vector2i(dx, dy)
			if g.inside(c) and (Vector2(c) + Vector2(0.5, 0.5)).distance_to(mid) <= r:
				covered[c] = true


static func _cut_canals(g: MapGrid, frac: float) -> Array:
	var links: Array = g.tide_links.duplicate()
	if links.size() < 2:
		return []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([g.seed, "ferries"])
	MapGenerator._shuffle(links, rng)
	var n := clampi(roundi(links.size() * frac), 1, links.size() - 1)
	var out := []
	for link: Array in links:
		if out.size() >= n:
			break
		var dock := _canal(g, link)
		if dock.is_empty():
			continue
		g.tide_links.erase(link)
		out.append(dock)
	if out.is_empty():
		return out
	for k in g.doors:
		if not g.walkable_at(g.doors[k]):
			g.doors[k] = g.nearest_walkable(g.doors[k])
	g.build_nav()
	return out


static func _canal(g: MapGrid, link: Array) -> Dictionary:
	var c: Vector2i = link[0]
	var di: int = link[1]
	var half := int(link[2]) / 2 + 1
	var bl := MapGenerator.BLOCK
	var along := Vector2i(1, 0) if di == 1 else Vector2i(0, 1)
	var across := Vector2i(0, 1) if di == 1 else Vector2i(1, 0)
	var edge := Vector2i((c.x + 1) * bl, c.y * bl + bl / 2) if di == 1 else Vector2i(c.x * bl + bl / 2, (c.y + 1) * bl)
	var la := edge - along * 3
	var lb := edge + along * 2
	if not g.walkable(la) or not g.walkable(lb):
		return {}
	for a in range( - half, half):
		for b in range(-2, 2):
			var cell := edge + across * a + along * b
			if g.walkable(cell):
				g.put(cell, MapGrid.WALL)
	return {"a": MapGrid.center(edge - along * 2), "b": MapGrid.center(edge + along), "la": MapGrid.center(la), "lb": MapGrid.center(lb)}


static func _plan_cabins(g: MapGrid, depth: int) -> Array:
	var out: Array = []
	var bl := MapGenerator.BLOCK
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([g.seed, "cabins"])
	var ambush_first := rng.randi() % 2 == 0
	for link: Array in g.tide_links:
		var c: Vector2i = link[0]
		var di: int = link[1]
		var along := Vector2i(1, 0) if di == 1 else Vector2i(0, 1)
		var across := Vector2i(0, 1) if di == 1 else Vector2i(1, 0)
		var edge := Vector2i((c.x + 1) * bl, c.y * bl + bl / 2) if di == 1 else Vector2i(c.x * bl + bl / 2, (c.y + 1) * bl)
		for side: int in [1, -1]:
			var cells: Array[Vector2i] = []
			for a in CABIN_SIZE:
				for b in CABIN_SIZE:
					cells.append(edge + across * (side * (1 + a)) + along * (b - CABIN_SIZE / 2))
			if not cells.all( func(x): return g.walkable(x)):
				continue
			var walls: Array[Vector2i] = []
			var inside: Array[Vector2i] = []
			var door := edge + across * side + along * (-1)
			var lamp := edge + across * side + along * 0
			for a in CABIN_SIZE:
				for b in CABIN_SIZE:
					var x := edge + across * (side * (1 + a)) + along * (b - CABIN_SIZE / 2)
					if x == door:
						continue
					if a in [1, 2] and b in [1, 2]:
						inside.append(x)
					else:
						walls.append(x)
			for w in walls:
				g.block(w)
			var kind := "ambush" if (out.size() % 2 == 0) == ambush_first else "chest"
			out.append({"walls": walls, "inside": inside, "door": door, "lamp": lamp, "kind": kind})
			break
	if out.is_empty():
		return out
	for m in g.markers:
		if not g.walkable(m.cell):
			m.cell = MapGrid.cell_of(g.nearest_walkable(MapGrid.center(m.cell)))
	for k in g.doors:
		if not g.walkable_at(g.doors[k]):
			g.doors[k] = g.nearest_walkable(g.doors[k])
	g.build_nav()
	return out


static func _spot_near_great(g: MapGrid, off: Vector2) -> Vector2:
	for m in g.markers:
		if String(m.type) == "GreatChest":
			return g.nearest_walkable(MapGrid.center(m.cell) + off)
	return _spot_far(g, off)


static func _spot_nth(g: MapGrid, n: int) -> Vector2:
	var spots: Array = g.markers.filter( func(m): return String(m.type) == "Prop" and String(m.arg) == "chest")
	if spots.is_empty():
		return _spot_far(g, Vector2.ZERO)
	var start := g.start
	spots.sort_custom( func(a, b): return MapGrid.center(a.cell).distance_to(start) > MapGrid.center(b.cell).distance_to(start))
	return g.nearest_walkable(MapGrid.center(spots[mini(n, spots.size() - 1)].cell) + Vector2(0, 24))


static func _spots_apart(g: MapGrid, n: int) -> Array[Vector2]:
	var pool: Array[Vector2] = []
	for pass_i in 2:
		for m in g.markers:
			var ok := String(m.type) == "Prop" and String(m.arg) == "chest" if pass_i == 0 else String(m.type) in ["Spawn", "Elite"]
			if ok:
				pool.append(MapGrid.center(m.cell))
		if pool.size() >= n * 2:
			break
	var out: Array[Vector2] = []
	var start := g.start
	while out.size() < n and not pool.is_empty():
		var best := pool[0]
		var best_d := -1.0
		for p in pool:
			var d := p.distance_to(start)
			for o in out:
				d = minf(d, p.distance_to(o)) if not out.is_empty() else d
			if d > best_d:
				best_d = d
				best = p
		pool.erase(best)
		out.append(best)
	var placed: Array[Vector2] = []
	for p in out:
		placed.append(g.nearest_walkable(p + Vector2(0, 24)))
	return placed


static func _spot_far(g: MapGrid, off: Vector2) -> Vector2:
	var start := g.start
	var best := Vector2.INF
	for pass_i in 2:
		for m in g.markers:
			var ok := String(m.type) == "Prop" and String(m.arg) == "chest" if pass_i == 0 else String(m.type) in ["Spawn", "Elite"]
			if not ok:
				continue
			var p := MapGrid.center(m.cell)
			if best == Vector2.INF or p.distance_to(start) > best.distance_to(start):
				best = p
		if best != Vector2.INF:
			break
	if best == Vector2.INF:
		best = start
	return g.nearest_walkable(best + off)
