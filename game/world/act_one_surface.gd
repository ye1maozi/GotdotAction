class_name ActOneSurface
extends RefCounted

const LAYOUT := "res://data/act_one_surface.json"
const REVISION := 2
const PREVIOUS_REVISION := 1
const PREVIOUS_BOUNDS := {
	&"town": Rect2i(144, 128, 96, 96),
	&"wilds": Rect2i(0, 224, 224, 128),
	&"fog_marsh": Rect2i(0, 0, 144, 160),
	&"cloister": Rect2i(144, 64, 144, 64),
}
const LINKS := {
	&"south_gate": {"a": &"town", "b": &"wilds", "at": Vector2i(192, 208), "normal": Vector2i.DOWN},
	&"hunting_trail": {"a": &"wilds", "b": &"tusk_den", "at": Vector2i(224, 286), "normal": Vector2i.RIGHT},
	&"ridge_pass": {"a": &"tusk_den", "b": &"bone_hills", "at": Vector2i(320, 224), "normal": Vector2i.UP},
	&"grave_road": {"a": &"bone_hills", "b": &"graveyard", "at": Vector2i(324, 128), "normal": Vector2i.UP},
	&"grave_gate": {"a": &"graveyard", "b": &"gravedigger_yard", "at": Vector2i(288, 44), "normal": Vector2i.LEFT},
	&"marsh_pass": {"a": &"gravedigger_yard", "b": &"fog_marsh", "at": Vector2i(144, 24), "normal": Vector2i.LEFT},
	&"east_gate": {"a": &"town", "b": &"bone_hills", "at": Vector2i(240, 176), "normal": Vector2i.RIGHT},
	&"west_gate": {"a": &"town", "b": &"fog_marsh", "at": Vector2i(144, 169), "normal": Vector2i.LEFT},
	&"north_gate": {"a": &"town", "b": &"cloister", "at": Vector2i(192, 160), "normal": Vector2i.UP},
}

static var _layout := {}
static var _previews: Dictionary[StringName, MapGrid] = {}


static func has_region(id: StringName) -> bool:
	return id in RegionDefs.WALK_ROUTE


static func previous_bounds(grid: MapGrid) -> Rect2i:
	return PREVIOUS_BOUNDS.get(grid.region, Rect2i(grid.origin_cell, grid.size))


static func link_between(a: StringName, b: StringName) -> StringName:
	for key: StringName in LINKS:
		var link: Dictionary = LINKS[key]
		if (link.a == a and link.b == b) or (link.b == a and link.a == b):
			return key
	return &""


static func preview(id: StringName) -> MapGrid:
	if not _previews.has(id):
		var grid := make_grid(id)
		if grid != null:
			_previews[id] = grid
	return _previews.get(id)


static func make_grid(id: StringName) -> MapGrid:
	if _layout.is_empty():
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT))
		if not data is Dictionary:
			return null
		_layout = data
	if not _layout.has(String(id)):
		return null
	var row: Dictionary = _layout[String(id)]
	var size := _cell(row.size)
	var g := MapGrid.new(size.x, size.y)
	g.cells = Marshalls.base64_to_raw(row.cells)
	if g.cells.size() != size.x * size.y:
		return null
	g.origin_cell = _cell(row.origin)
	g.region = id
	g.tiles = row.tiles
	g.seed = int(row.seed)
	g.layout_revision = REVISION
	g.start = _point(row.start)
	g.waypoint_pos = _point(row.waypoint)
	g.exit_pos = _point(row.exit)
	g.side_pos = _point(row.side)
	g.boss_pos = _point(row.boss)
	if id in [&"fog_marsh", &"cloister"]:
		g.chapter_entrance = g.exit_pos
		g.markers.append({"type": &"Prop", "cell": MapGrid.cell_of(g.chapter_entrance) - Vector2i.ONE, "arg": "stairs_down"})
	for mark: Array in row.markers:
		g.markers.append({"type": StringName(mark[0]), "cell": Vector2i(int(mark[1]), int(mark[2])), "arg": String(mark[3])})
	if id == &"graveyard":
		var entrance := Vector2i(10, 68)
		g.side_entries[&"watch_crypt"] = MapGrid.center(entrance)
		g.markers.append({"type": &"Prop", "cell": entrance, "arg": "stairs_down"})
	for pocket: Array in row.get("pockets", []):
		var kinds: Array[StringName] = []
		for kind: String in pocket[3]:
			kinds.append(StringName(kind))
		g.encounter_pockets.append({"cell": _cell(pocket), "zone": int(pocket[2]), "kinds": kinds})
	for block: Array in row.route:
		g.route.append(_cell(block))
	for block: Array in row.forks:
		g.forks.append(_cell(block))
	for block: Array in row.blocks:
		var c := _cell(block)
		g.layout[c] = String(block[2])
		g.depth[c] = float(block[3])
	for door: Array in row.doors:
		g.doors[_cell(door)] = Vector2(door[2], door[3])
	for key: StringName in LINKS:
		var link: Dictionary = LINKS[key]
		if id != link.a and id != link.b:
			continue
		var normal: Vector2i = link.normal if id == link.a else -link.normal
		var neighbor: StringName = link.b if id == link.a else link.a
		var inside: Vector2i = link.at - g.origin_cell - Vector2i(maxi(normal.x, 0), maxi(normal.y, 0))
		g.roads[neighbor] = {"cell": inside, "normal": normal, "id": key}
		var tangent := Vector2i(-normal.y, normal.x) * MapGrid.ROAD_HALF_WIDTH
		g.road_cells.append(Rect2i((inside - tangent).min(inside + tangent), tangent.abs() * 2 + Vector2i.ONE))
	return g


static func _cell(data: Array) -> Vector2i:
	return Vector2i(int(data[0]), int(data[1]))


static func _point(data: Array) -> Vector2:
	return Vector2(data[0], data[1]) if data.size() == 2 else Vector2.INF
