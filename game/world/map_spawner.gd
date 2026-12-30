class_name MapSpawner
extends RefCounted


const COUNT_MULTS := [[1.0, 1.0, 1.0], [2.0, 2.0, 1.0], [3.0, 2.0, 1.5]]


const XP_TOTAL := [1.0, 1.5, 2.1]
var _lazy := false
var _elite_groups: Array = []
var _mult: Array = [1.0, 1.0, 1.0]
static var xp_total: Array = XP_TOTAL.duplicate()


static func xp_mult(count: int, tier: String) -> float:
	var i: int = {"normal": 0, "champion": 1, "elite": 2}.get(tier, -1)
	if i < 0:
		return 1.0
	var c := clampi(count, 0, COUNT_MULTS.size() - 1)
	return minf(1.0, float(xp_total[c]) / float(COUNT_MULTS[c][i]))

const SCATTER_MIN := 14.0
const SCATTER_MAX := 34.0

const ZONE_MULT := [0.8, 1.0, 1.3]
const CHAMP_CHANCE := [0.04, 0.12, 0.22]
const HARD_WEIGHT := 2.0
const DEEP_FOLLOWERS := 2

const MAX_PACKS := 2
const ENOUGH := 1.5
const STYLES: Array[StringName] = [&"door", &"pincer", &"reinforce", &"stand"]
const START_GAP := 7.0 * MapGrid.TILE
const DOOR_TRIGGER := 5.0 * MapGrid.TILE
const DOOR_AHEAD := 3.0 * MapGrid.TILE
const PINCER_TRIGGER := 4.5 * MapGrid.TILE
const PINCER_SIDE := 6.0 * MapGrid.TILE


func populate(grid: MapGrid, def: Dictionary, parent: Node2D, lazy := false, count := 0) -> Array[Monster]:
	var out: Array[Monster] = []
	grid.waves = []
	grid.pending = []
	_mult = COUNT_MULTS[clampi(count, 0, COUNT_MULTS.size() - 1)]
	_lazy = lazy
	_elite_groups = []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([grid.seed, "spawn", String(grid.region)])
	if def.has("fixed_packs"):
		for mark: Dictionary in grid.markers:
			if mark.type == &"Spawn" and def.fixed_packs.has(mark.arg):
				_place(def.fixed_packs[mark.arg], false, false, MapGrid.center(mark.cell), 1,
					mark.cell / MapGenerator.BLOCK, grid, parent, rng, out)
		return out
	if not def.has("packs") or grid.route.is_empty():
		return out
	var last := &""
	for c: Vector2i in grid.route:
		last = _fill(grid, def, parent, rng, c, last, out)
	for c: Vector2i in grid.forks:
		_fill(grid, def, parent, rng, c, &"", out)
	_extra_elites(grid, def, parent, rng, out)
	for cell in grid.encounter_pockets:
		var at := MapGrid.center(cell)
		var zone := grid.zone_at(at)
		var pack := _pick_kinds(def, rng, zone)
		_place(pack.kinds, pack.champion, false, at, zone, cell / MapGenerator.BLOCK, grid, parent, rng, out)
	return out


func _place(kinds: Array, champion: bool, deep: bool, at: Vector2, zone: int, c: Vector2i, grid: MapGrid, parent: Node2D, rng: RandomNumberGenerator, out: Array[Monster]) -> void:
	if _lazy:
		grid.pending.append({"kinds": kinds, "champion": champion, "deep": deep, "at": at, "zone": zone, "block": c, "seed": rng.randi(), "spawned": false})
	else:
		out.append_array(_spawn(kinds, champion, deep, at, zone, c, grid, parent, rng))


static func spawn_pending(e: Dictionary, grid: MapGrid, parent: Node2D) -> Array[Monster]:
	e.spawned = true
	var rng := RandomNumberGenerator.new()
	rng.seed = int(e.seed)
	return _spawn(e.kinds, e.champion, e.deep, e.at, e.zone, e.block, grid, parent, rng)


func _extra_elites(grid: MapGrid, def: Dictionary, parent: Node2D, rng: RandomNumberGenerator, out: Array[Monster]) -> void:
	var n := _elite_groups.size()
	var extra := roundi(n * float(_mult[2])) - n
	if extra <= 0 or not def.has("elite"):
		return
	var free: Array = []
	var used: Array = []
	for c: Vector2i in grid.route:
		if c == grid.route[0] or grid.layout.get(c) == "boss":
			continue
		(used if c in _elite_groups else free).append(c)
	free.reverse()
	used.reverse()
	var picks: Array = free + used
	for i in mini(extra, picks.size()):
		var c: Vector2i = picks[i]
		var mid := _center(c)
		var z := grid.zone_at(mid)
		var deep: bool = z == 2
		var spots := _spots(grid, c, mid)
		var at: Vector2 = spots[spots.size() - 1] if c in _elite_groups and spots.size() > 1 else spots[0]
		var kinds := _elite_kinds(def, rng, deep)
		_place(kinds, false, deep, at, z, c, grid, parent, rng, out)


func _fill(grid: MapGrid, def: Dictionary, parent: Node2D, rng: RandomNumberGenerator, c: Vector2i, last: StringName, out: Array[Monster]) -> StringName:
	if grid.layout.get(c) == "boss":
		return last
	var mid := _center(c)
	var z := grid.zone_at(mid)
	var count := 0
	var elites := 0
	for m in grid.markers:
		if m.type == &"Elite" and m.cell / MapGenerator.BLOCK == c:
			var deep: bool = z == 2 or String(m.get("arg", "")) == "deep"
			var kinds := _elite_kinds(def, rng, deep)
			_place(kinds, false, deep, MapGrid.center(m.cell), z, c, grid, parent, rng, out)
			count += kinds.size()
			elites += 1
			_elite_groups.append(c)
	var target: float = MapGenerator.density_of(def) * ZONE_MULT[z]
	var packs: Array = []
	while packs.size() < MAX_PACKS and float(count) < target - ENOUGH:
		var p := _pick_kinds(def, rng, z)
		packs.append(p)
		count += int(p.base)
	var style := _style(rng, last, c == grid.route[0], c == grid.route[-1], packs.size(), elites)
	if style != &"stand" and not packs.is_empty():
		_plan_wave(grid, rng, c, style, packs.pop_back(), z)
	var spots := _spots(grid, c, mid)
	for i in packs.size():
		var p: Dictionary = packs[i]
		_place(p.kinds, p.champion, false, spots[i % spots.size()], z, c, grid, parent, rng, out)
	return style


static func _style(rng: RandomNumberGenerator, last: StringName, first: bool, final: bool, packs: int, elites: int) -> StringName:
	if first or packs == 0:
		return &"stand"
	var standing := packs - 1 + elites
	var opts: Array[StringName] = []
	for s in STYLES:
		if s == last:
			continue
		if s == &"reinforce" and standing == 0:
			continue
		if final and s != &"stand" and standing == 0:
			continue
		opts.append(s)
	return opts[rng.randi() % opts.size()] if not opts.is_empty() else &"stand"


static func _plan_wave(grid: MapGrid, rng: RandomNumberGenerator, c: Vector2i, style: StringName, pack: Dictionary, z: int) -> void:
	var mid := _center(c)
	var door: Vector2 = grid.doors.get(c, grid.start)
	var inward := (mid - door).normalized() if mid.distance_to(door) > 1.0 else Vector2.RIGHT
	var w := {"block": c, "style": style, "kinds": pack.kinds, "champion": pack.champion, "zone": z, "at": [], "trigger": mid, "radius": 0.0, "fired": false, "done": false}
	match style:
		&"door":
			w.trigger = door
			w.radius = DOOR_TRIGGER
			w.at = [grid.nearest_walkable(door + inward * DOOR_AHEAD)]
		&"pincer":
			w.trigger = mid
			w.radius = PINCER_TRIGGER
			var side := inward.orthogonal()
			w.at = [grid.nearest_walkable(mid + side * PINCER_SIDE), grid.nearest_walkable(mid - side * PINCER_SIDE)]
		_:
			var i := grid.route.find(c)
			var ahead: Vector2 = grid.doors[grid.route[i + 1]] if i >= 0 and i + 1 < grid.route.size() else mid + inward * PINCER_SIDE
			w.at = [grid.nearest_walkable(ahead)]
	grid.waves.append(w)


static func spawn_wave(w: Dictionary, grid: MapGrid, parent: Node2D, rng: RandomNumberGenerator) -> Array[Monster]:
	var out: Array[Monster] = []
	var points: Array = w.at
	var kinds: Array = w.kinds
	if points.size() == 1:
		return _spawn(kinds, w.champion, false, points[0], w.zone, w.block, grid, parent, rng)
	var half := kinds.size() / 2
	out.append_array(_spawn(kinds.slice(0, half), w.champion, false, points[0], w.zone, w.block, grid, parent, rng))
	out.append_array(_spawn(kinds.slice(half), w.champion, false, points[1], w.zone, w.block, grid, parent, rng))
	return out


static func _spawn(kinds: Array, champion: bool, deep: bool, at: Vector2, zone: int, c: Vector2i, grid: MapGrid, parent: Node2D, rng: RandomNumberGenerator) -> Array[Monster]:
	var out: Array[Monster] = []
	for i in kinds.size():
		var offset := Vector2.ZERO
		if kinds.size() > 1:
			offset = Vector2.from_angle(TAU * i / kinds.size() + rng.randf_range(-0.3, 0.3)) * rng.randf_range(SCATTER_MIN, SCATTER_MAX)
		var mon := MonsterDefs.create(kinds[i])
		mon.champion = champion
		mon.position = grid.nearest_walkable(at + offset)
		mon.set_meta(&"zone", zone)
		mon.set_meta(&"block", c)
		if deep:
			mon.set_meta(&"deep", true)
		parent.add_child(mon)
		out.append(mon)
	return out


static func _spots(grid: MapGrid, c: Vector2i, mid: Vector2) -> Array[Vector2]:
	var door: Vector2 = grid.doors.get(c, grid.start)
	var out: Array[Vector2] = []
	for m in grid.markers:
		if m.type == &"Spawn" and m.cell / MapGenerator.BLOCK == c:
			var p := MapGrid.center(m.cell)
			if p.distance_to(grid.start) >= START_GAP:
				out.append(p)
	out.sort_custom( func(a: Vector2, b: Vector2): return a.distance_to(door) > b.distance_to(door))
	if out.is_empty():
		var to := mid
		var i := grid.route.find(c)
		if i >= 0 and i + 1 < grid.route.size():
			to = grid.doors[grid.route[i + 1]]
		out.append(grid.nearest_walkable(grid.start.lerp(to, 0.75) if i == 0 else mid.lerp(to, 0.5)))
	return out


static func _center(c: Vector2i) -> Vector2:
	return MapGrid.center(c * MapGenerator.BLOCK + Vector2i(MapGenerator.BLOCK / 2, MapGenerator.BLOCK / 2))


static func _elite_kinds(def: Dictionary, rng: RandomNumberGenerator, deep: bool) -> Array:
	var pack: Array = def.get("deep_elite", def.elite) if deep else def.elite
	var kinds: Array = []
	for entry in pack:
		for i in rng.randi_range(int(entry[1]), int(entry[2])):
			kinds.append(entry[0])
	if deep:
		var follower: StringName = pack[-1][0] if pack.size() > 1 else def.packs[0][1][0][0]
		for i in DEEP_FOLLOWERS:
			kinds.append(follower)
	return kinds


func _pick_kinds(def: Dictionary, rng: RandomNumberGenerator, z: int) -> Dictionary:
	var pack := _pick_pack(def.packs, rng, z)
	var kinds: Array = []
	var base := 0
	var champion: bool = rng.randf() < CHAMP_CHANCE[z]
	if champion:
		base = rng.randi_range(2, 4)
		for i in roundi(base * float(_mult[1])):
			kinds.append(pack[0][0])
	else:
		for entry in pack:
			var n := rng.randi_range(int(entry[1]), int(entry[2]))
			base += n
			for i in roundi(n * float(_mult[0])):
				kinds.append(entry[0])
	return {"kinds": kinds, "champion": champion, "base": base}


static func _pick_pack(packs: Array, rng: RandomNumberGenerator, zone := 1) -> Array:

	var pool: Array = []
	var total := 0.0
	for p in packs:
		var from := int(p[2]) if p.size() > 2 else 0
		if from > zone:
			continue
		var w := float(p[0]) * (HARD_WEIGHT if zone == 2 and from > 0 else 1.0)
		pool.append([w, p[1]])
		total += w
	if pool.is_empty():
		return packs[0][1]
	var r := rng.randf() * total
	for p in pool:
		r -= p[0]
		if r <= 0.0:
			return p[1]
	return pool[-1][1]
