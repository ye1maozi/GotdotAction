extends RefCounted

const TILE := 32
const VOID := 0
const GROUND_A := 1
const GROUND_B := 2
const WALL := 3
const LOW := 4

var size := Vector2i.ZERO
var cells := PackedByteArray()
var blocked := PackedByteArray()
var outdoor := true
var flat_water := false
var astar: AStarGrid2D


func _init(w := 0, h := 0, fill := VOID) -> void:
	size = Vector2i(w, h)
	cells.resize(w * h)
	cells.fill(fill)
	blocked.resize(w * h)


func inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < size.x and c.y < size.y


func at(c: Vector2i) -> int:
	if not inside(c):
		return WALL if outdoor else VOID
	return cells[c.y * size.x + c.x]


func put(c: Vector2i, kind: int) -> void:
	if inside(c):
		cells[c.y * size.x + c.x] = kind


func block(c: Vector2i) -> void:
	if inside(c):
		blocked[c.y * size.x + c.x] = 1


func unblock(c: Vector2i) -> void:
	if inside(c):
		blocked[c.y * size.x + c.x] = 0
		if astar != null:
			astar.set_point_solid(c, false)


func is_ground(kind: int) -> bool:
	return kind == GROUND_A or kind == GROUND_B or kind == LOW


func walkable(c: Vector2i) -> bool:
	return inside(c) and is_ground(cells[c.y * size.x + c.x]) and blocked[c.y * size.x + c.x] == 0


func opaque(c: Vector2i) -> bool:
	var k := at(c)
	if flat_water and k == WALL:
		return false
	return k == WALL or k == VOID


func is_water(c: Vector2i) -> bool:
	return flat_water and inside(c) and at(c) == WALL


static func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


static func center(c: Vector2i) -> Vector2:
	return Vector2(c) * TILE + Vector2(TILE, TILE) * 0.5


func walkable_at(p: Vector2) -> bool:
	return walkable(cell_of(p))


func size_px() -> Vector2:
	return Vector2(size * TILE)


func build_nav() -> void:
	astar = AStarGrid2D.new()
	astar.region = Rect2i(Vector2i.ZERO, size)
	astar.cell_size = Vector2(TILE, TILE)
	astar.offset = Vector2(TILE, TILE) * 0.5
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()
	for y in size.y:
		for x in size.x:
			if not walkable(Vector2i(x, y)):
				astar.set_point_solid(Vector2i(x, y))


func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	if astar == null:
		return PackedVector2Array()
	var a := nearest_walkable_cell(cell_of(from))
	var b := nearest_walkable_cell(cell_of(to))
	if a.x < 0 or b.x < 0:
		return PackedVector2Array()
	return astar.get_point_path(a, b, true)


func nearest_walkable_cell(c: Vector2i, max_r := 4) -> Vector2i:
	if walkable(c):
		return c
	for r in range(1, max_r + 1):
		for dy in range( - r, r + 1):
			for dx in range( - r, r + 1):
				if maxi(absi(dx), absi(dy)) == r and walkable(c + Vector2i(dx, dy)):
					return c + Vector2i(dx, dy)
	return Vector2i(-1, -1)


func nearest_walkable(p: Vector2) -> Vector2:
	if walkable_at(p):
		return p
	var c := nearest_walkable_cell(cell_of(p), 8)
	return center(c) if c.x >= 0 else p


func line_clear(a: Vector2, b: Vector2, walk: bool) -> bool:
	var d := b - a
	var steps := maxi(1, ceili(d.length() / (TILE * 0.5)))
	for i in steps + 1:
		var c := cell_of(a + d * (float(i) / steps))
		if walk:
			if c.x < 0 or c.y < 0 or c.x >= size.x or c.y >= size.y:
				return false
			var index := c.y * size.x + c.x
			var kind := cells[index]
			if blocked[index] != 0 or (kind != GROUND_A and kind != GROUND_B and kind != LOW):
				return false
		elif opaque(c):
			return false
	return true


func clamp_walk(a: Vector2, b: Vector2) -> Vector2:
	var d := b - a
	var steps := maxi(1, ceili(d.length() / 8.0))
	var last := a
	for i in range(1, steps + 1):
		var p := a + d * (float(i) / steps)
		if not walkable_at(p):
			break
		last = p
	return last
