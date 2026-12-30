class_name MapGenerator
extends RefCounted


const BLOCK := 16
const DIRS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const DIR_NAMES := ["n", "e", "s", "w"]
const DIR_ROOT := "res://game/world/blocks/"


const SIZES := {
	"outdoor": {
		"s": [Vector2i(4, 3), [6, 7], [1, 1]],
		"m": [Vector2i(5, 4), [8, 9], [2, 2]],
		"l": [Vector2i(6, 4), [10, 11], [2, 2]],
	},
	"dungeon": {
		"s": [Vector2i(4, 3), [6, 7], [1, 1]],
		"m": [Vector2i(5, 4), [8, 9], [2, 2]],
		"l": [Vector2i(6, 4), [10, 11], [2, 2]],
	},
}
const DEFAULT_SIZE := {"outdoor": "m", "dungeon": "m"}

const DENSITY := {
	"outdoor": {"s": 5.5, "m": 6.0, "l": 6.0},
	"dungeon": {"s": 5.5, "m": 6.0, "l": 6.0},
}
const WIDE := {"outdoor": 8, "dungeon": 6}
const WIDE_DEPTH := 4
const RANDOM_ELITES := {"s": 0, "m": 1, "l": 2}


static func density_of(def: Dictionary) -> float:
	if def.has("density"):
		return float(def.density)
	var kind := "outdoor" if def.get("kind") == "outdoor" else "dungeon"
	return float(DENSITY[kind][String(def.get("size", DEFAULT_SIZE[kind]))])

static var _library := {}


static func generate(region_id: StringName, map_seed: int) -> MapGrid:
	var def := RegionDefs.get_def(region_id)
	if def.get("kind") == "stage":
		return null
	if def.get("kind") in ["town", "fixed"]:
		return _town(region_id, def)
	for attempt in 30:
		var g := _try(region_id, def, map_seed + attempt * 7919)
		if g != null:
			g.seed = map_seed
			if def.get("ice_lake", false):
				_lake(g, float(def.get("ice_from", 0.4)))
			return g
	push_error("地图生成失败：%s %d" % [region_id, map_seed])
	return null


static func _lake(g: MapGrid, from: float) -> void:
	for y in g.size.y:
		for x in g.size.x:
			var cell := Vector2i(x, y)
			var k := g.at(cell)
			if k != MapGrid.GROUND_A and k != MapGrid.GROUND_B:
				continue
			var c := cell / BLOCK
			var lake: bool = float(g.depth.get(c, 0.0)) >= from or g.layout.get(c) == "boss"
			g.put(cell, MapGrid.GROUND_B if lake else MapGrid.GROUND_A)


static func templates(dir: String) -> Array:
	if _library.has(dir):
		return _library[dir]
	var out: Array = []
	var path := DIR_ROOT + dir + "/"
	for filename in DirAccess.get_files_at(path):
		var f := filename.trim_suffix(".remap")
		if not f.ends_with(".tscn"):
			continue
		var scene := load(path + f) as PackedScene
		if scene == null:
			continue
		var node := scene.instantiate()
		if node is BlockTemplate:
			var data: Dictionary = node.read()
			data.name = f.get_basename()
			out.append(data)
		node.free()
	_library[dir] = out
	return out


static func _pick(dir: String, role: String, tag: String, rng: RandomNumberGenerator) -> Dictionary:
	var pool: Array = []
	for t in templates(dir):
		if t.role == role and (tag == "" or t.tag == tag):
			pool.append(t)
	if pool.is_empty() and role != "normal":
		return _pick(dir, "normal", "", rng)
	var total := 0
	for t in pool:
		total += maxi(1, int(t.weight))
	var r := rng.randi_range(1, maxi(total, 1))
	for t in pool:
		r -= maxi(1, int(t.weight))
		if r <= 0:
			return t
	return pool[0] if not pool.is_empty() else {}


static func _seal(dir: String, d: String) -> Dictionary:
	for t in templates(dir):
		if t.role == "seal" and t.seal_dir == d:
			return t
	return {}


static func _try(region_id: StringName, def: Dictionary, s: int) -> MapGrid:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([s, "layout", String(region_id)])
	var dir: String = def.get("blocks", def.kind)
	var outdoor: bool = def.kind == "outdoor"
	var kind := "outdoor" if outdoor else "dungeon"
	var size_key := String(def.get("size", DEFAULT_SIZE[kind]))
	var spec: Array = SIZES[kind][size_key]
	if def.has("layout"):
		spec = def.layout
	var gs: Vector2i = spec[0]
	var path := _walk(gs, rng.randi_range(spec[1][0], spec[1][1]), rng)
	if path.is_empty():
		return null
	var roles := {}
	var links := {}
	for c in path:
		roles[c] = "normal"
		links[c] = []
	for i in path.size() - 1:
		_link(links, path[i], path[i + 1])
	roles[path[0]] = "entry"
	var has_boss := def.has("boss")
	roles[path[-1]] = "boss" if has_boss else "exit"


	var forks: Array[Vector2i] = []
	var want_forks := rng.randi_range(spec[2][0], spec[2][1])
	var junctions: Array = range(1, path.size() - 1)
	_shuffle(junctions, rng)
	for i in junctions:
		if forks.size() >= want_forks:
			break
		var dirs := DIRS.duplicate()
		_shuffle(dirs, rng)
		for d in dirs:
			var n: Vector2i = path[i] + d
			if n.x >= 0 and n.y >= 0 and n.x < gs.x and n.y < gs.y and not roles.has(n):
				roles[n] = "normal"
				links[n] = []
				_link(links, path[i], n)
				forks.append(n)
				break
	if forks.is_empty():
		return null


	var spots: Array = forks.duplicate()
	spots.sort_custom( func(a, b): return _dist(path[0], a) > _dist(path[0], b))
	var road: Array = path.slice(1, path.size() - 1)
	_shuffle(road, rng)
	spots.append_array(road)
	var wanted: Array = []
	if def.has("quest"):
		wanted.append("quest")
	if def.has("great_chest"):
		wanted.append("great")
	if def.has("side"):
		wanted.append("side")
	wanted.append_array(["chest", "shrine"])
	for role in wanted:
		if not spots.is_empty():
			roles[spots.pop_front()] = role


	var g := MapGrid.new(gs.x * BLOCK, gs.y * BLOCK, MapGrid.WALL if outdoor else MapGrid.VOID)
	g.outdoor = outdoor
	g.region = region_id
	g.tiles = def.tiles
	g.route = path
	g.forks = forks
	var tag_of := {"boss": String(def.get("boss", "")), "quest": String(def.get("quest", ""))}
	g.depth = _depths(path, links)

	var elite_blocks: Array = []
	for c in roles:
		if roles[c] in ["normal", "chest", "shrine"] and float(g.depth.get(c, 0.0)) >= 1.0 / 3.0:
			elite_blocks.append(c)
	_shuffle(elite_blocks, rng)
	var elite_n := mini(rng.randi_range(def.get("elites", [1, 1])[0], def.get("elites", [1, 1])[1]), RANDOM_ELITES[size_key])
	elite_blocks = elite_blocks.slice(0, elite_n)

	var guard_block: Vector2i = path[-2]
	for c in roles:
		var role: String = roles[c]
		var pick_role := role if role in ["entry", "exit", "boss", "quest"] else "normal"
		var t := _pick(dir, pick_role, tag_of.get(role, ""), rng)
		if t.is_empty():
			return null
		var origin: Vector2i = c * BLOCK
		_stamp(g, t, origin)
		for di in 4:
			if not links[c].has(di):
				var seal := _seal(dir, DIR_NAMES[di])
				if not seal.is_empty():
					_stamp(g, seal, origin)
		g.layout[c] = role

		if c == guard_block or (role == "chest" and forks.has(c)):
			var gc := g.nearest_walkable_cell(origin + Vector2i(BLOCK / 2, BLOCK / 2 + 2), 6)
			g.markers.append({"type": &"Elite", "cell": gc, "arg": "deep" if c == guard_block else ""})
		if role == "side" or role == "great":
			var at := g.nearest_walkable_cell(origin + Vector2i(BLOCK / 2, BLOCK / 2), 6)
			if role == "side":
				g.markers.append({"type": &"Side", "cell": at, "arg": String(def.side)})
				g.side_pos = MapGrid.center(at)
			else:
				g.markers.append({"type": &"GreatChest", "cell": at, "arg": String(def.great_chest)})
		for m in t.markers:
			var mk: Dictionary = m.duplicate()
			mk.cell = origin + Vector2i(m.cell)
			if g.at(mk.cell) == MapGrid.WALL and t.cells[m.cell.y * t.size.x + m.cell.x] != MapGrid.WALL:
				continue
			match String(m.type):
				"Spawn":
					if role == "boss":
						continue
				"Elite":
					if not elite_blocks.has(c):
						continue
				"Chest":
					if role == "chest":
						mk.type = &"Prop"
						mk.arg = "chest"
					elif role == "shrine":
						mk.type = &"Prop"
						mk.arg = "shrine"
					else:
						continue
				"Waypoint":
					var wp := Vector2(mk.cell + Vector2i.ONE) * MapGrid.TILE
					g.start = wp + Vector2(0, MapGrid.TILE * 1.5)
					if RegionDefs.is_side(region_id):
						g.back_pos = wp
						g.markers.append({"type": &"Back", "cell": mk.cell, "arg": ""})
					if not def.get("waypoint", true):
						continue
					g.waypoint_pos = wp
				"Exit":
					g.exit_pos = Vector2(mk.cell + Vector2i.ONE) * MapGrid.TILE
				"Boss":
					g.boss_pos = MapGrid.center(mk.cell)
			g.markers.append(mk)

	for c in links:
		for di in links[c]:
			if di == 1 or di == 2:
				_widen(g, c, di, WIDE[kind])
				g.tide_links.append([c, di, WIDE[kind]])
	_find_doors(g, links)
	if has_boss:
		g.exit_pos = g.boss_pos
	if g.exit_pos == Vector2.INF or not _connected(g, MapGrid.cell_of(g.start), MapGrid.cell_of(g.exit_pos)):
		return null
	return g


static func _widen(g: MapGrid, c: Vector2i, di: int, wide: int) -> void:
	var dug: Array[Vector2i] = []
	for a in range( - wide / 2, wide / 2):
		for b in range( - WIDE_DEPTH, WIDE_DEPTH):
			var cell: Vector2i
			if di == 1:
				cell = Vector2i((c.x + 1) * BLOCK + b, c.y * BLOCK + BLOCK / 2 + a)
			else:
				cell = Vector2i(c.x * BLOCK + BLOCK / 2 + a, (c.y + 1) * BLOCK + b)
			if g.inside(cell) and g.at(cell) in [MapGrid.WALL, MapGrid.VOID]:
				g.put(cell, MapGrid.GROUND_A)
				dug.append(cell)
	if g.outdoor:
		return
	for cell in dug:
		for rim: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP, Vector2i(0, -2), Vector2i(0, -3)]:
			var r := cell + rim
			if g.inside(r) and g.at(r) == MapGrid.VOID:
				g.put(r, MapGrid.WALL)


static func _find_doors(g: MapGrid, links: Dictionary) -> void:
	var from := {}
	for i in range(1, g.route.size()):
		from[g.route[i]] = g.route[i - 1]
	for c in g.forks:
		for di in links[c]:
			from[c] = c + DIRS[di]
	for c in from:
		var d: Vector2i = c - from[c]
		var cell: Vector2i = c * BLOCK + Vector2i(BLOCK / 2, BLOCK / 2) - d * (BLOCK / 2 - 3)
		g.doors[c] = g.nearest_walkable(MapGrid.center(cell))


static func _depths(path: Array[Vector2i], links: Dictionary) -> Dictionary:
	var out := {}
	var n := maxi(path.size() - 1, 1)
	var queue: Array[Vector2i] = []
	for i in path.size():
		out[path[i]] = float(i) / n
		queue.append(path[i])
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		for di in links.get(c, []):
			var nb: Vector2i = c + DIRS[di]
			if not out.has(nb):
				out[nb] = out[c]
				queue.append(nb)
	return out


static func _walk(gs: Vector2i, length: int, rng: RandomNumberGenerator) -> Array[Vector2i]:
	for attempt in 40:
		var start := Vector2i(0, rng.randi_range(0, gs.y - 1)) if rng.randf() < 0.5 else Vector2i(rng.randi_range(0, gs.x - 1), 0)
		var path: Array[Vector2i] = [start]
		if _dfs(path, gs, length, rng):
			return path
	return []


static func _dfs(path: Array[Vector2i], gs: Vector2i, length: int, rng: RandomNumberGenerator) -> bool:
	if path.size() >= length:
		return true
	var dirs := DIRS.duplicate()
	_shuffle(dirs, rng)

	if rng.randf() < 0.6:
		dirs.sort_custom( func(a, b): return _dist(path[0], path[-1] + a) > _dist(path[0], path[-1] + b))
	for d in dirs:
		var n: Vector2i = path[-1] + d
		if n.x < 0 or n.y < 0 or n.x >= gs.x or n.y >= gs.y or path.has(n):
			continue
		path.append(n)
		if _dfs(path, gs, length, rng):
			return true
		path.pop_back()
	return false


static func _shuffle(arr: Array, rng: RandomNumberGenerator) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


static func _dist(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


static func _link(links: Dictionary, a: Vector2i, b: Vector2i) -> void:
	var di := DIRS.find(b - a)
	if not links[a].has(di):
		links[a].append(di)
	if not links[b].has((di + 2) % 4):
		links[b].append((di + 2) % 4)


static func _stamp(g: MapGrid, t: Dictionary, origin: Vector2i) -> void:
	var sz: Vector2i = t.size
	var cells: PackedInt32Array = t.cells
	for y in sz.y:
		for x in sz.x:
			var k := cells[y * sz.x + x]
			if k >= 0:
				g.put(origin + Vector2i(x, y), k)
			elif t.role != "seal" and not g.outdoor:
				g.put(origin + Vector2i(x, y), MapGrid.VOID)


static func _connected(g: MapGrid, a: Vector2i, b: Vector2i) -> bool:
	if not g.walkable(a):
		return false
	var seen := {a: true}
	var todo: Array[Vector2i] = [a]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if c == b:
			return true
		for d in DIRS:
			var n := c + d
			if not seen.has(n) and g.walkable(n):
				seen[n] = true
				todo.append(n)
	return seen.has(b)


static func _town(region_id: StringName, def: Dictionary) -> MapGrid:
	var dir: String = String(def.template).get_base_dir()
	var name: String = String(def.template).get_file()
	var t: Dictionary = {}
	for x in templates(dir):
		if x.name == name:
			t = x
	if t.is_empty():
		push_error("找不到城镇场景：" + def.template)
		return null
	var outdoor: bool = def.kind == "town"
	var g := MapGrid.new(t.size.x, t.size.y, MapGrid.WALL if outdoor else MapGrid.VOID)
	g.outdoor = outdoor
	g.region = region_id
	g.tiles = def.tiles
	_stamp(g, t, Vector2i.ZERO)
	for m in t.markers:
		var mk: Dictionary = m.duplicate()
		match String(m.type):
			"Waypoint":
				var wp := Vector2(mk.cell + Vector2i.ONE) * MapGrid.TILE
				g.start = wp + Vector2(0, MapGrid.TILE * 1.5)
				if not def.get("waypoint", true):
					continue
				g.waypoint_pos = wp
			"Exit":
				g.exit_pos = Vector2(mk.cell + Vector2i.ONE) * MapGrid.TILE
			"Boss":
				g.boss_pos = MapGrid.center(mk.cell)
			"Back":
				g.back_pos = MapGrid.center(mk.cell)
		g.markers.append(mk)
	return g
