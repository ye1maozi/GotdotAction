class_name Minimap
extends Control

signal exploration_changed

const REVEAL_RADIUS := 11
const VIEW_CELLS := Vector2i(48, 32)
const COL_GROUND := Color(0.55, 0.5, 0.45, 0.75)
const COL_LOW := Color(0.45, 0.4, 0.3, 0.75)
const COL_WALL := Color(0.25, 0.22, 0.2, 0.8)
const COL_BG := Color(0, 0, 0, 0.35)
const COL_PLAYER := Color(1.0, 0.9, 0.4)
const COL_EXIT := Color(0.4, 1.0, 0.5)
const COL_WAYPOINT := Color(0.45, 0.7, 1.0)
const COL_QUEST := Color(1.0, 0.5, 1.0)
const COL_MOB := Color(1.0, 0.3, 0.25)
const COL_SIDE := Color(0.35, 0.95, 0.95)
const COL_LOCKED := Color(0.97, 0.65, 0.32)
const INVALID_CELL := Vector2i(0x7FFFFFFF, 0x7FFFFFFF)

var grid: MapGrid
var player: Node2D
var world_viewport: SubViewport
var exit_found := false
var next_spot := Vector2.INF
var mob_dots: Array = []
var side_spot := Vector2.INF
var side_arrow := false
var auto_target := Vector2.INF
var quest_npc: Node2D = null
const COL_QUEST_ARROW := Color(1.0, 0.82, 0.3)
const QUEST_NPC_NEAR := 40.0

var regions_source := Callable()
var _regions: Dictionary[StringName, Region] = {}
var _current: Region
var _last_cell := INVALID_CELL
var _arrow: ExitArrow


var map_origin := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow = ExitArrow.new()
	_arrow.minimap = self
	_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow.top_level = true
	add_child(_arrow)


func set_map(p_grid: MapGrid, seen := PackedByteArray(), found := false, origin := Vector2.ZERO, walking := false) -> void:
	if not walking:
		_regions.clear()
	grid = p_grid
	map_origin = origin
	_last_cell = INVALID_CELL
	if grid == null:
		_current = null
		queue_redraw()
		return
	if not _regions.has(grid.region):
		_regions[grid.region] = Region.new(grid, origin, seen)
	_current = _regions[grid.region]
	_current.grid = grid
	exit_found = found or _current.exit_found
	_sync_regions()


func seen_state() -> PackedByteArray:
	return _current.seen.duplicate() if _current != null else PackedByteArray()


func is_seen(c: Vector2i) -> bool:
	return _current != null and _current.is_seen(c)


func regions() -> Array:
	return _regions.values()


func region_at(at: Vector2) -> Region:
	for m: Region in _regions.values():
		if m.bounds().has_point(at):
			return m
	return null


func _sync_regions() -> void:
	if not regions_source.is_valid():
		return
	for info: Dictionary in regions_source.call():
		var g: MapGrid = info.grid
		if not _regions.has(g.region):
			_regions[g.region] = Region.new(g, info.origin, info.seen)
			_last_cell = INVALID_CELL
		var m := _regions[g.region]
		m.grid = g
		if info.roads != m.roads or info.mounted != m.mounted:
			_last_cell = INVALID_CELL
		m.roads = info.roads
		m.mounted = info.mounted
		m.entered = info.entered
		m.exit_found = m.exit_found or info.exit_found


func _process(_delta: float) -> void:
	_arrow.size = get_viewport().get_visible_rect().size
	_arrow.queue_redraw()
	if grid == null or not is_instance_valid(player):
		return
	_sync_regions()
	var at := player.global_position
	var c := MapGrid.cell_of(at)
	if c != _last_cell:
		_last_cell = c
		_reveal_nearby(at)
	if grid.exit_pos != Vector2.INF and _current.is_seen(MapGrid.cell_of(grid.exit_pos)):
		exit_found = true
	_current.exit_found = exit_found
	queue_redraw()


func _reveal_nearby(at: Vector2) -> void:
	var changed := _current.reveal(at)
	var nav := Combat.of(self).streamed_map
	if nav != null:
		var here := nav.level_at(at)
		for m: Region in _regions.values():
			if m == _current or not m.mounted or not m.bounds().grow(REVEAL_RADIUS * MapGrid.TILE).has_point(at):
				continue
			var there = nav.levels.get(m.grid.region)
			if (there == here or nav.road_open(here, there)) and m.reveal(at):
				changed = true
	if changed:
		exploration_changed.emit()


func _draw() -> void:
	if _current == null or not is_instance_valid(player):
		return
	var scale := minf(size.x / VIEW_CELLS.x, size.y / VIEW_CELLS.y)
	draw_rect(Rect2(Vector2.ZERO, size), COL_BG)
	var origin := size * 0.5 - player.global_position / MapGrid.TILE * scale
	var to_mini := func(world: Vector2) -> Vector2: return origin + world / MapGrid.TILE * scale
	for m: Region in _regions.values():
		var top_left: Vector2 = to_mini.call(m.origin)
		var rect := Rect2(top_left, Vector2(m.grid.size) * scale)
		var clip := Rect2(Vector2.ZERO, size).intersection(rect)
		if not clip.has_area():
			continue
		var source := Rect2((clip.position - rect.position) / scale, clip.size / scale)
		draw_texture_rect_region(m.texture, clip, source)
		for mark in m.markers(m == _current):
			_dot(to_mini.call(mark.at), mark.color, mark.radius)
	if side_spot != Vector2.INF and (side_arrow or is_seen(MapGrid.cell_of(side_spot))):
		_dot(to_mini.call(side_spot + map_origin), COL_SIDE, 2.5)

	for n in Combat.scoped_nodes(self, &"quest_targets"):
		var t := n as Node2D
		if t == null or (t is Actor and (t as Actor).dead):
			continue
		_dot(to_mini.call(t.global_position), COL_QUEST, 2.0)
	for n in Combat.scoped_nodes(self, &"map_marks"):
		var t := n as Node2D
		if t != null and t.has_method("center"):
			_dot(to_mini.call(t.center()), t.get_meta(&"mark_color", Color.WHITE), 2.0)
	for a in mob_dots:
		if is_instance_valid(a) and not a.dead:
			_dot(to_mini.call(a.global_position), COL_MOB, 2.0)
	if auto_target != Vector2.INF and int(Time.get_ticks_msec() / 250) % 2 == 0:
		_dot(to_mini.call(auto_target), Color.WHITE, 1.5)
	_dot(size * 0.5, COL_PLAYER, 2.0)
	draw_style_box(UiKit.frame_box(), Rect2(Vector2.ZERO, size).grow(2.0))


func _dot(p: Vector2, c: Color, r: float) -> void:
	if Rect2(Vector2.ZERO, size).has_point(p):
		draw_rect(Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), c)


class Region extends RefCounted:
	var grid: MapGrid
	var origin: Vector2
	var seen := PackedByteArray()
	var fog_dirty := false
	var image: Image
	var texture: ImageTexture
	var roads: Array[Dictionary] = []
	var exit_found := false
	var mounted := true
	var entered := true

	func _init(g: MapGrid, at: Vector2, explored: PackedByteArray) -> void:
		grid = g
		origin = at
		image = Image.create(grid.size.x, grid.size.y, false, Image.FORMAT_RGBA8)
		seen.resize(grid.size.x * grid.size.y)
		if explored.size() == seen.size():
			seen = explored.duplicate()
			for i in seen.size():
				if seen[i]:
					var c := Vector2i(i % grid.size.x, i / grid.size.x)
					image.set_pixelv(c, _color_of(c))
		texture = ImageTexture.create_from_image(image)

	func bounds() -> Rect2:
		return Rect2(origin, grid.size_px())

	func is_seen(c: Vector2i) -> bool:
		return grid.inside(c) and seen[c.y * grid.size.x + c.x] == 1

	func reveal(at: Vector2) -> bool:
		var center := MapGrid.cell_of(at - origin)
		var r := REVEAL_RADIUS
		var changed := false
		for y in range(maxi(0, center.y - r), mini(grid.size.y, center.y + r + 1)):
			for x in range(maxi(0, center.x - r), mini(grid.size.x, center.x + r + 1)):
				var c := Vector2i(x, y)
				var i := y * grid.size.x + x
				if not seen[i] and (c - center).length_squared() <= r * r:
					seen[i] = 1
					image.set_pixelv(c, _color_of(c))
					changed = true
		if changed:
			fog_dirty = true
			texture.update(image)
		return changed

	func markers(current: bool, overview := false) -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		if grid.waypoint_pos != Vector2.INF and ((current and not overview) or is_seen(MapGrid.cell_of(grid.waypoint_pos))):
			out.append({"at": origin + grid.waypoint_pos, "color": COL_WAYPOINT, "radius": 2.0})
		if exit_found and grid.exit_pos != Vector2.INF and not (grid.has_roads() and RegionDefs.is_town(grid.region)):
			out.append({"at": origin + grid.exit_pos, "color": COL_EXIT, "radius": 2.5})
		for road in roads:
			if is_seen(MapGrid.cell_of(road.at - origin)):
				out.append({"at": road.at, "color": COL_EXIT if road.open else COL_LOCKED, "radius": 2.0,
					"label": road.get("label", "")})
		for side: StringName in grid.side_entries:
			var at := grid.side_entries[side]
			if is_seen(MapGrid.cell_of(at)):
				out.append({"at": origin + at, "color": COL_SIDE, "radius": 2.5,
					"label": RegionDefs.get_def(side).title})
		return out

	func _color_of(c: Vector2i) -> Color:
		match grid.at(c):
			MapGrid.GROUND_A, MapGrid.GROUND_B, MapGrid.LOW:
				return COL_GROUND if grid.walkable(c) else COL_LOW
			MapGrid.WALL:
				for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					if grid.is_ground(grid.at(c + d)):
						return COL_WALL
		return Color.TRANSPARENT


class ExitArrow extends Control:
	const MARGIN := 26.0
	var minimap: Minimap

	func _draw() -> void:
		var m := minimap
		if m.grid == null or m.world_viewport == null or not is_instance_valid(m.player):
			return
		var target := m.grid.exit_pos if m.exit_found else m.next_spot
		if target != Vector2.INF:
			target += m.map_origin
		var col := Minimap.COL_EXIT
		if target == Vector2.INF:
			var best := INF
			for a in m.mob_dots:
				if is_instance_valid(a) and not a.dead:
					var d: float = m.player.global_position.distance_squared_to(a.global_position)
					if d < best:
						best = d
						target = a.global_position
						col = Minimap.COL_MOB
		if size.x <= MARGIN * 2.0 or size.y <= MARGIN * 2.0:
			return
		if m.side_arrow and m.side_spot != Vector2.INF:
			_arrow(m.side_spot + m.map_origin, Minimap.COL_SIDE, 0.8)
		if target != Vector2.INF:
			_arrow(target, col, 1.0)
		var q := _quest_target()
		if q != Vector2.INF:
			var pulse := 0.7 + 0.3 * sin(Time.get_ticks_msec() / 200.0)
			_arrow(q, Color(Minimap.COL_QUEST_ARROW, pulse), 1.35)


	func _quest_target() -> Vector2:
		var m := minimap
		var me: Vector2 = m.player.global_position
		if is_instance_valid(m.quest_npc) and m.quest_npc.is_inside_tree() and m.quest_npc.visible:
			if me.distance_to(m.quest_npc.global_position) <= Minimap.QUEST_NPC_NEAR:
				m.quest_npc = null
			else:
				return m.quest_npc.global_position
		elif m.quest_npc != null:
			m.quest_npc = null
		var best := INF
		var out := Vector2.INF
		for n in Combat.scoped_nodes(self, &"quest_targets"):
			var t := n as Node2D
			if t == null or t.is_in_group(&"quest_loot") or (t is Actor and (t as Actor).dead):
				continue
			var d := me.distance_squared_to(t.global_position)
			if d < best:
				best = d
				out = t.global_position
		return out

	func _arrow(target: Vector2, col: Color, k: float) -> void:
		var m := minimap
		var screen := m.world_viewport.get_canvas_transform() * target
		var rect := Rect2(Vector2.ZERO, size)
		if rect.grow( - MARGIN * 0.5).has_point(screen):
			return
		var center := size * 0.5
		var dir := (screen - center).normalized()

		var half := size * 0.5 - Vector2(MARGIN, MARGIN)
		var t := minf(half.x / maxf(absf(dir.x), 0.001), half.y / maxf(absf(dir.y), 0.001))
		var tip := center + dir * t
		var side := dir.orthogonal()
		var pts := PackedVector2Array([tip + dir * 8.0 * k, tip - dir * 6.0 * k + side * 7.0 * k, tip - dir * 2.0 * k, tip - dir * 6.0 * k - side * 7.0 * k])
		draw_colored_polygon(pts, Color(col, 0.85))
		draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0, 0, 0, 0.6), 1.0)
