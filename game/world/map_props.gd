class_name MapProps
extends RefCounted


const TILE := 32
const ROOT := "res://assets/tiles/"
const DECO_SKIP := 0.15

static var _catalogs := {}


static func catalog(tiles: String) -> Dictionary:
	if _catalogs.has(tiles):
		return _catalogs[tiles]
	var out := {}
	for dir in ["shared", tiles]:
		var meta := read_meta(dir)
		for p in meta.get("props", []):
			var e: Dictionary = p.duplicate()
			e.path = ROOT + dir + "/" + String(p.file)
			out[String(p.name)] = e
	_catalogs[tiles] = out
	return out


static func read_meta(dir: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(ROOT + dir + "/tileset.json")
	var data: Variant = JSON.parse_string(text) if text != "" else null
	return data if data is Dictionary else {}


static func place(grid: MapGrid, rng: RandomNumberGenerator, standing: Node2D, flat: Node2D, glows: Node2D) -> void:
	var cat := catalog(grid.tiles)
	var pools := {"large": [], "small": []}
	var deco: Array = RegionDefs.get_def(grid.region).get("deco", [])
	for e in cat.values():
		var use: bool = String(e.name) in deco if not deco.is_empty() else int(e.get("weight", 0)) > 0
		if use and not e.get("flat", false) and pools.has(e.get("size")):
			pools[e.size].append(e)
	var town := RegionDefs.is_town(grid.region)
	for m in grid.markers:
		var e: Dictionary = {}
		var type := String(m.type)
		match type:
			"Deco":
				var pool: Array = pools.get(m.arg, [])
				if pool.is_empty() or rng.randf() < DECO_SKIP:
					continue
				e = _weighted(pool, rng)
			"Prop":
				e = cat.get(m.arg, {})
			"Waypoint":
				e = cat.get("waypoint", {})
			"Exit":
				if not town:
					continue
				e = cat.get("gate" if grid.outdoor else "stairs_down", {})
			"Side":
				e = cat.get("burrow" if grid.outdoor else "ladder_hole", {})
			"Back":
				e = cat.get("gate" if grid.outdoor else "ladder_hole", {})
		if e.is_empty():
			continue
		if not town and type == "Prop" and String(m.arg) == "chest":
			_put_breakable(grid, &"chest", e, cat.get("chest_open", {}), m.cell, rng, standing)
		elif not town and type in ["Deco", "Prop"] and _smashable(e):
			_put_breakable(grid, &"scenery", e, {}, m.cell, rng, standing)
		else:
			put(grid, e, m.cell, rng, standing, flat, glows, _solid(grid, e, type))
	_wall_torches(grid, cat, rng, standing, flat, glows)


static func _wall_torches(grid: MapGrid, cat: Dictionary, rng: RandomNumberGenerator, standing: Node2D, flat: Node2D, glows: Node2D) -> void:
	var def := RegionDefs.get_def(grid.region)
	var spacing := int(def.get("torches", 0))
	var e: Dictionary = cat.get(String(def.get("torch_prop", "torch")), {})
	if spacing <= 0 or e.is_empty():
		return
	var open := String(def.get("torch_at", "wall")) == "open"
	var taken: Array[Vector2i] = []
	for m in grid.markers:
		taken.append(m.cell)
	var cands: Array[Vector2i] = []
	for y in range(1, grid.size.y - 1):
		for x in range(1, grid.size.x - 1):
			var c := Vector2i(x, y)
			if open:
				if _open_cell(grid, c):
					cands.append(c)
			elif grid.at(c + Vector2i.UP) == MapGrid.WALL and grid.walkable(c) and grid.walkable(c + Vector2i.LEFT)\
			and grid.walkable(c + Vector2i.RIGHT) and grid.walkable(c + Vector2i.DOWN):
				cands.append(c)
	MapGenerator._shuffle(cands, rng)
	var lit: Array[Vector2i] = []
	for c in cands:
		var ok := true
		for t in taken:
			if absi(t.x - c.x) <= 2 and absi(t.y - c.y) <= 2:
				ok = false
				break
		if ok:
			for t in lit:
				if Vector2(t - c).length() < spacing:
					ok = false
					break
		if ok and grid.walkable(c):
			lit.append(c)
			put(grid, e, c, rng, standing, flat, glows, false)


static func _open_cell(grid: MapGrid, c: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if not grid.walkable(c + Vector2i(dx, dy)):
				return false
	return true


static func _solid(grid: MapGrid, e: Dictionary, marker_type: String) -> bool:
	if String(e.get("size", "")) == "building" or e.get("on_water", false):
		return true
	if e.get("pass", false):
		return false
	return RegionDefs.is_town(grid.region) and marker_type == "Prop"


static func _smashable(e: Dictionary) -> bool:
	return String(e.get("size", "")) in ["small", "large"] and not e.get("flat", false) and not e.get("on_water", false)\
	and not e.has("glow") and not e.has("light")


static func _foot(cell: Vector2i, bw: int) -> Vector2:
	if bw <= 0:
		return Vector2(cell + Vector2i.ONE) * TILE
	return Vector2((cell.x + bw * 0.5) * TILE, (cell.y + 1) * TILE)


static func _put_breakable(grid: MapGrid, kind: StringName, e: Dictionary, open_e: Dictionary, cell: Vector2i, rng: RandomNumberGenerator, standing: Node2D) -> void:
	var b := Breakable.new(kind, e, open_e)
	var bw := int(e.get("base", [1, 1])[0])
	b.fade = e.get("fade", false)
	b.flip = kind == &"scenery" and bw <= 1 and not b.fade and rng.randf() < 0.5
	b.position = _foot(cell, bw)
	grid.add_breakable(b)
	standing.add_child(b)


static func put(grid: MapGrid, e: Dictionary, cell: Vector2i, rng: RandomNumberGenerator, standing: Node2D, flat: Node2D, glows: Node2D, solid := false) -> Node2D:
	var tex: Texture2D = load(e.path)
	if tex == null:
		return null
	var base: Array = e.get("base", [1, 1])
	var bw := int(base[0])
	var bh := int(base[1])
	var foot := _foot(cell, bw)
	if solid and not grid.road_cells.is_empty():
		var footprint := Rect2i(cell.x, cell.y - bh + 1, bw, bh)
		for road in grid.road_cells:
			if road.intersects(footprint):
				solid = false
				break
	if bw > 0:
		if e.get("on_water", false):
			grid.put(cell, MapGrid.WALL)
		if solid:
			for y in range(cell.y - bh + 1, cell.y + 1):
				for x in range(cell.x, cell.x + bw):
					grid.block(Vector2i(x, y))
	var node: Node2D
	if e.get("flat", false):
		var s := Sprite2D.new()
		s.texture = tex
		s.position = foot
		flat.add_child(s)
		node = s
	else:
		var s := PropSprite.new()
		s.texture = tex
		s.centered = false
		s.offset = Vector2( - roundf(tex.get_width() * 0.5), - tex.get_height())
		s.position = foot
		s.fade = e.get("fade", false)
		s.half_w = tex.get_width() * 0.5
		s.height = tex.get_height()

		if bw <= 1 and not e.get("fade", false) and rng.randf() < 0.5 and e.get("size") != "building":
			s.flip_h = true
			s.offset.x = - tex.get_width() - s.offset.x
		standing.add_child(s)
		node = s
	if e.has("glow"):
		var g := PropGlow.new()
		g.color = Color(String(e.glow))
		g.position = foot - Vector2(0, float(e.get("glow_y", 16)) if not e.get("flat", false) else 0.0)
		g.phase = rng.randf() * TAU
		glows.add_child(g)

		LightSource.attach(glows, g.color, float(e.get("light_radius", 130.0)), 1.0, 0.15 if e.get("flicker", false) else 0.0, g.position)
	elif e.has("light"):
		LightSource.attach(glows, Color(String(e.light)), float(e.get("light_radius", 130.0)), 1.0, 0.0,
			foot - Vector2(0, float(e.get("light_y", 16))))
	return node


static func _weighted(pool: Array, rng: RandomNumberGenerator) -> Dictionary:
	var total := 0
	for e in pool:
		total += maxi(1, int(e.weight))
	var r := rng.randi_range(1, total)
	for e in pool:
		r -= maxi(1, int(e.weight))
		if r <= 0:
			return e
	return pool[0]


class PropSprite extends Sprite2D:
	var fade := false
	var half_w := 16.0
	var height := 32.0

	func _ready() -> void:
		set_process(fade and Combat.of(self) != null)

	func _process(delta: float) -> void:
		var p := Combat.of(self).player
		var behind := false
		if p != null:
			var d := p.global_position - global_position
			behind = d.y < -2.0 and d.y > - height + 6.0 and absf(d.x) < half_w - 2.0
		modulate.a = move_toward(modulate.a, 0.45 if behind else 1.0, delta * 4.0)


class PropGlow extends Node2D:
	const PEAK := 0.34
	const SIZE := 1.15
	var color := Color(1.0, 0.6, 0.2)
	var radius := 30.0
	var phase := 0.0
	var _t := 0.0

	func _ready() -> void:
		material = SoftGlow.material_shared()

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var k := 1.0 + sin(_t * 7.0 + phase) * 0.05 + sin(_t * 13.0 + phase * 2.0) * 0.03
		SoftGlow.paint(self, Vector2.ZERO, radius * SIZE * k, 0.6, color, PEAK * k)
