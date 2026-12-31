class_name MapGrid
extends "res://framework/world/tile_grid.gd"

const SMASH_BUCKET := 64
const SMASH_PAD := 40.0
const ROAD_HALF_WIDTH := 2

var region: StringName
var tiles := ""
var seed := 0
var markers: Array = []
var start := Vector2.ZERO
var waypoint_pos := Vector2.INF
var exit_pos := Vector2.INF
var chapter_entrance := Vector2.INF
var side_pos := Vector2.INF
var side_entries: Dictionary[StringName, Vector2] = {}
var back_pos := Vector2.INF
var depth := {}
var boss_pos := Vector2.INF
var layout := {}
var route: Array[Vector2i] = []
var forks: Array[Vector2i] = []
var doors := {}
var tide_links: Array = []
var waves: Array = []
var pending: Array = []
var smash_buckets := {}
var origin_cell := Vector2i.ZERO
var layout_revision := 0
var roads: Dictionary[StringName, Dictionary] = {}
var road_cells: Array[Rect2i] = []
var encounter_pockets: Array[Dictionary] = []


func has_roads() -> bool:
	return not roads.is_empty()


func road_center(neighbor: StringName) -> Vector2:
	var road := roads[neighbor]
	return center(road.cell) + Vector2(road.normal) * (TILE * 0.5)


func roads_connected() -> bool:
	var entry := nearest_walkable_cell(cell_of(start))
	for road: Dictionary in roads.values():
		if not inside(entry) or not walkable(road.cell) or astar.get_id_path(entry, road.cell).is_empty():
			return false
	return true


func paint_at(c: Vector2i) -> int:
	if not inside(c) and has_roads():
		for road: Dictionary in roads.values():
			var normal: Vector2i = road.normal
			var delta: Vector2i = c - road.cell
			if delta.x * normal.x + delta.y * normal.y > 0 and absi(delta.x * normal.y - delta.y * normal.x) <= ROAD_HALF_WIDTH:
				return GROUND_A
		return VOID
	return at(c)


func zone_at(p: Vector2) -> int:
	if depth.is_empty():
		return 1
	var d: float = depth.get(Vector2i(p / TILE) / 16, 0.5)
	return 0 if d < 1.0 / 3.0 else (1 if d < 2.0 / 3.0 else 2)


func add_breakable(b: Breakable) -> void:
	(smash_buckets.get_or_add(Vector2i(b.position / SMASH_BUCKET), []) as Array).append(b)


func remove_breakable(b: Breakable) -> void:
	(smash_buckets.get(Vector2i(b.position / SMASH_BUCKET), []) as Array).erase(b)


func breakables_near(center: Vector2, r: float) -> Array:
	var out: Array = []
	var pad := Vector2.ONE * (r + SMASH_PAD)
	var from := Vector2i((center - pad) / SMASH_BUCKET)
	var to := Vector2i((center + pad) / SMASH_BUCKET)
	for y in range(from.y, to.y + 1):
		for x in range(from.x, to.x + 1):
			out.append_array(smash_buckets.get(Vector2i(x, y), []))
	return out
