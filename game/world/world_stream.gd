extends RefCounted

const Level = preload("res://game/world/level.gd")
const PREFETCH_DISTANCE := 1050.0
const UNLOAD_DISTANCE := 1450.0
const ENTER_DISTANCE := 10.0

var host: World
var navigation := WorldNavigation.new()

var _levels: Dictionary[StringName, Level] = {}
var _visited: Dictionary[StringName, bool] = {}
var _failed: Dictionary[StringName, bool] = {}
var _source: Level
var _target: StringName
var _grid: MapGrid
var _draft: Level
var _map_fog: Dictionary[StringName, PackedByteArray] = {}


func _init(world: World) -> void:
	host = world


func reset(previous: Level = null, incoming: Level = null) -> void:
	_cancel_build()
	for lv in _levels.values():
		if lv != previous and lv != incoming and is_instance_valid(lv):
			if lv.get_parent() != null:
				lv.get_parent().remove_child(lv)
			lv.queue_free()
	_levels.clear()
	_visited.clear()
	_failed.clear()
	_map_fog.clear()
	navigation.levels.clear()
	navigation.open_roads.clear()


func start(lv: Level) -> void:
	host.combat.streamed_map = navigation if lv.grid.has_roads() else null
	if lv.grid.has_roads():
		_restore_surface_visits()
		_record_visit(lv)
		_levels[lv.region] = lv
		navigation.levels[lv.region] = lv
		lv.actors.process_mode = Node.PROCESS_MODE_INHERIT
		_update_roads()


func process() -> void:
	var current := host.level
	if current == null or not current.grid.has_roads() or host.player.dead:
		return
	if _source != null:
		if _source != current or not enabled(current) or host.player.global_position.distance_to(current.road_world(_target)) > UNLOAD_DISTANCE:
			_cancel_build()
		else:
			_build_step()
			return
	var at := host.player.global_position
	for lv: Level in navigation.levels.values():
		if lv != current and at.distance_to(at.clamp(lv.world_rect().position, lv.world_rect().end)) > UNLOAD_DISTANCE \
				and not _contains_crossing_monsters(lv):
			_park(lv)
	var next := &""
	var closest := PREFETCH_DISTANCE
	for id: StringName in current.grid.roads:
		if navigation.levels.has(id) or _failed.has(id):
			continue
		var distance := at.distance_to(current.road_world(id))
		if not _unlocked(current.grid.roads[id].id):
			distance += 450.0
		if distance < closest:
			next = id
			closest = distance
	if next != &"" and enabled(current):
		_request(current, next)


func enabled(lv: Level) -> bool:
	return lv != null and lv.grid.has_roads() and host._session.tier() == lv.tier


func map_regions() -> Array[Dictionary]:
	var regions: Array[Dictionary] = []
	if host.combat.streamed_map == null:
		return regions
	for id: StringName in RegionDefs.WALK_ROUTE:
		var lv := _levels.get(id) as Level
		var entered := _visited.has(id) or host._session.has_surface_visit(id)
		if lv == null and not entered:
			continue
		var grid := lv.grid if lv != null else ActOneSurface.preview(id)
		if grid == null:
			continue
		var origin := Vector2(grid.origin_cell * MapGrid.TILE)
		var roads: Array[Dictionary] = []
		for neighbor: StringName in grid.roads:
			var road := grid.roads[neighbor]
			roads.append({"at": origin + MapGrid.center(road.cell), "open": _unlocked(road.id),
				"label": _gate_name(road.id) if id == &"town" else ""})
		if not _map_fog.has(id):
			_map_fog[id] = host._session.map_fog(grid)
		regions.append({"grid": grid, "origin": origin, "seen": _map_fog[id], "entered": entered,
			"exit_found": lv != null and lv.exit_found, "mounted": navigation.levels.has(id), "roads": roads})
	return regions


func check_crossing() -> void:
	var current := host.level
	if not enabled(current):
		return
	_unlock_nearby_shortcut(current)
	_update_roads()
	var at := host.player.global_position
	var next := navigation.level_at(at)
	if next == null or next == current or not navigation.road_open(current, next):
		return
	var normal := Vector2(current.grid.roads[next.region].normal)
	if (at - current.road_world(next.region)).dot(normal) < ENTER_DISTANCE:
		return
	_record_visit(next)
	next.actors.process_mode = Node.PROCESS_MODE_INHERIT
	host._enter_walk_region(next)


func _record_visit(lv: Level) -> void:
	_visited[lv.region] = true
	host._session.remember_surface_visit(lv.region)


func _restore_surface_visits() -> void:
	var session := host._session
	if session.hero.is_empty() or session.progress().has("surface_visits"):
		return
	var old_fog: Dictionary = session.progress().get("map_fog", {})
	for id: StringName in RegionDefs.WALK_ROUTE:
		if not old_fog.has(String(id)):
			continue
		var grid := ActOneSurface.preview(id)
		if grid == null:
			continue
		var seen := session.map_fog(grid)
		if _has_interior_fog(grid, seen):
			session.remember_surface_visit(id)
			_map_fog[id] = seen


func _has_interior_fog(grid: MapGrid, seen: PackedByteArray) -> bool:
	if seen.is_empty():
		return false
	# Fog near an edge may come from a player who was still in the neighboring area.
	var margin := Minimap.REVEAL_RADIUS + 1
	var interior := Rect2i(grid.origin_cell, grid.size).grow(-margin)
	interior = interior.intersection(ActOneSurface.previous_bounds(grid).grow(-margin))
	interior.position -= grid.origin_cell
	for y in range(interior.position.y, interior.end.y):
		for x in range(interior.position.x, interior.end.x):
			if seen[y * grid.size.x + x]:
				return true
	return false


func tick_encounters(delta: float, at: Vector2) -> void:
	for lv: Level in navigation.levels.values():
		if _visited.has(lv.region):
			lv.encounter.tick_sleep(delta, at, host.combat, true)
			if lv.world_rect().has_point(at):
				lv.encounter.tick_waves(delta, at)


func request_town_exit() -> void:
	request_road(&"wilds")


func request_road(destination: StringName) -> void:
	var source := host.level
	if not enabled(source) or not source.grid.roads.has(destination):
		return
	var road := source.grid.roads[destination]
	if not _unlocked(road.id):
		host.hud.show_toast(_gate_hint(road.id), 2.0)
		return
	if navigation.levels.has(destination):
		_update_roads()
		host.hud.walk_to(source.road_world(destination) + Vector2(road.normal) * 48.0, Callable())
	elif _failed.has(destination):
		host.go_to(destination, false)
	else:
		_request(source, destination)
		host.hud.show_toast("道路正在准备", 1.4)


func camera_rect(current: Level) -> Rect2:
	var bounds := current.world_rect()
	for lv in _levels.values():
		bounds = bounds.merge(lv.world_rect())
	var margin := MapPainter.OUTDOOR_MARGIN * MapGrid.TILE
	return bounds.grow_individual(margin, 0, margin, 0)


func _request(source: Level, id: StringName) -> void:
	if _source == source and _target == id:
		return
	_cancel_build()
	if _levels.has(id):
		_mount(_levels[id])
		return
	_source = source
	_target = id


func _build_step() -> void:
	if _grid == null:
		_grid = host._regions.make_grid(_target)
		if _grid == null or not _grid.has_roads():
			_fail_build()
		return
	if _draft == null:
		_draft = host._regions.begin_level(_grid, Vector2(_grid.origin_cell * MapGrid.TILE))
		return
	if _draft.get_parent() == null:
		if not _draft.painter.paint_step():
			return
		if not _grid.roads_connected():
			_fail_build()
			return
		_draft.actors.process_mode = Node.PROCESS_MODE_DISABLED
		host._regions.attach(_draft)
		host._regions.finish_level(_draft)
		return
	var entry := _grid.road_center(_source.region)
	if not _draft.encounter.prepare_entry_pack(entry, _draft.tier, host._on_monster_died):
		return
	var ready := _draft
	_draft = null
	_cancel_build()
	_levels[ready.region] = ready
	_register_mounted(ready)


func _fail_build() -> void:
	_failed[_target] = true
	host.hud.show_toast("道路准备失败，可使用传送点", 2.5)
	_cancel_build()


func _cancel_build() -> void:
	if _draft != null:
		if _draft.get_parent() != null:
			_draft.get_parent().remove_child(_draft)
		_draft.queue_free()
	_draft = null
	_grid = null
	_source = null
	_target = &""


func _mount(lv: Level) -> void:
	host._regions.attach(lv)
	_register_mounted(lv)


func _register_mounted(lv: Level) -> void:
	navigation.levels[lv.region] = lv
	if _visited.has(lv.region):
		host._bind_encounter(lv)
	_update_roads()
	host._set_camera_limits()


func _park(lv: Level) -> void:
	navigation.levels.erase(lv.region)
	host.view.remove_child(lv)
	_update_roads()
	host._set_camera_limits()


func _contains_crossing_monsters(lv: Level) -> bool:
	for actor in host.combat.members():
		if actor is Monster and not actor.dead:
			var at := navigation.level_at(actor.global_position)
			if (at == lv) != (actor.get_parent() == lv.actors):
				return true
	return false


func _unlocked(key: StringName) -> bool:
	if key == &"south_gate":
		return bool(host._session.hero.get("intro_done", true)) and (host._intro == null or not host._intro.fighting)
	if key == &"north_gate":
		return host._session.map_cleared(&"catacombs_3")
	if key == &"east_gate" or key == &"west_gate":
		return not host._session.hero.is_empty() and String(key) in host._session.progress().get("surface_shortcuts", [])
	var source: StringName = ActOneSurface.LINKS[key].a
	return host._session.map_cleared(source) and host._gate_passed(source)


func _unlock_nearby_shortcut(lv: Level) -> void:
	if host._session.hero.is_empty() or lv.region not in [&"bone_hills", &"fog_marsh"]:
		return
	var key: StringName = lv.grid.roads[&"town"].id
	if _unlocked(key) or host.player.global_position.distance_to(lv.road_world(&"town")) > 66.0:
		return
	var shortcuts: Array = host._session.progress().get_or_add("surface_shortcuts", [])
	shortcuts.append(String(key))
	host._session.save()
	host.hud.show_toast("%s已开启 · 可步行回灰石村" % _gate_name(key), 2.2)


func _gate_name(key: StringName) -> String:
	return {&"south_gate": "南门", &"east_gate": "东门", &"west_gate": "西堤", &"north_gate": "北门"}.get(key, "")


func _gate_hint(key: StringName) -> String:
	return {&"south_gate": "先把村口的小鬼打退", &"east_gate": "从枯骨丘陵侧打开",
		&"west_gate": "从灰雾沼泽侧打开", &"north_gate": "清理地下墓穴第三层后开放"}.get(key, "先完成本区的关底战斗")


func town_gate_labels(lv: Level) -> Array[Dictionary]:
	var labels: Array[Dictionary] = []
	for neighbor: StringName in lv.grid.roads:
		var road := lv.grid.roads[neighbor]
		var destination: String = RegionDefs.get_def(neighbor).title
		var description := destination if road.id == &"south_gate" or _unlocked(road.id) else _gate_hint(road.id)
		labels.append({"pos": lv.road_world(neighbor) - Vector2(road.normal) * 32.0,
			"title": _gate_name(road.id), "role": description})
	return labels


func _update_roads() -> void:
	for key: StringName in ActOneSurface.LINKS:
		var road: Dictionary = ActOneSurface.LINKS[key]
		navigation.open_roads[key] = navigation.levels.has(road.a) and navigation.levels.has(road.b) and _unlocked(key)
	for lv: Level in navigation.levels.values():
		for neighbor: StringName in lv.painter.road_gates:
			lv.painter.set_road_open(neighbor, navigation.open_roads[lv.grid.roads[neighbor].id])
