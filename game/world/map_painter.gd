class_name MapPainter
extends Node2D


const TILE := 32
const COLS := 8
const ROW_A := 0
const ROW_B := 1
const ROW_AB := 2
const ROW_TOP := 6
const ROW_TOP_EXTRA := 10
const ROW_FACE_UP := 11
const ROW_FACE_LOW := 12
const ROW_SHADOW := 13
const ROW_LOW := 14
const FACE_LEFT := 0
const FACE_MID := 1
const FACE_RIGHT := 5
const FACE_SINGLE := 6
const SHADOW_LEFT := 0
const SHADOW_MID := 1
const SHADOW_RIGHT := 3
const SHADOW_SINGLE := 4
const TRANS_VARIANTS := 2
const TOP_EXTRA := 8
const TOP_EXTRA_CHANCE := 0.6
const OUTDOOR_MARGIN := 12
const DECAL_MIN_DIST := 24.0

const WATER_SHADER := "\nshader_type canvas_item;\nvarying vec2 world;\nvoid vertex() {\n\tworld = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;\n}\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tif (c.b > c.r + 0.03 && c.a > 0.5) {\n\t\tvec2 p = floor(world / 2.0);\n\t\tfloat a = sin(p.x * 0.31 + p.y * 1.3 + TIME * 1.1) + sin(p.y * 0.73 - p.x * 0.17 - TIME * 0.7);\n\t\tif (a > 1.45) {\n\t\t\tc.rgb += vec3(0.1, 0.2, 0.22);\n\t\t} else if (a < -1.3) {\n\t\t\tc.rgb *= 0.78;\n\t\t}\n\t}\n\tCOLOR = c * COLOR;\n}\n"


const LAVA_SHADER := "\nshader_type canvas_item;\nvarying vec2 world;\nvoid vertex() {\n\tworld = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;\n}\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tif (c.r > c.b + 0.15 && c.a > 0.5) {\n\t\tvec2 p = floor(world / 3.0);\n\t\tfloat a = sin(p.x * 0.19 + p.y * 0.43 + TIME * 0.5) + sin(p.y * 0.31 - p.x * 0.23 - TIME * 0.37) + sin((p.x + p.y) * 0.11 + TIME * 0.2);\n\t\tif (a > 1.7) {\n\t\t\tc.rgb = mix(c.rgb, vec3(1.0, 0.72, 0.2), 0.8);\n\t\t} else if (a > 0.8) {\n\t\t\tc.rgb += vec3(0.3, 0.1, 0.0);\n\t\t} else if (a < -1.2) {\n\t\t\tc.rgb *= 0.72;\n\t\t}\n\t}\n\tCOLOR = c * COLOR;\n}\n"


const ABYSS_SHADER := "\nshader_type canvas_item;\nvarying vec2 world;\nvoid vertex() {\n\tworld = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;\n}\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tif (c.b >= c.r && c.a > 0.5) {\n\t\tvec2 p = floor(world / 4.0);\n\t\tfloat a = sin(p.x * 0.23 + p.y * 0.37 + TIME * 0.3) + sin(p.y * 0.19 - p.x * 0.41 - TIME * 0.21);\n\t\tfloat star = fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);\n\t\tif (a > 1.4) {\n\t\t\tc.rgb += vec3(0.04, 0.03, 0.09);\n\t\t}\n\t\tif (star > 0.996) {\n\t\t\tc.rgb += vec3(0.3, 0.24, 0.5) * (0.5 + 0.5 * sin(TIME * 1.5 + star * 80.0));\n\t\t}\n\t\tfloat flash = step(0.992, sin(TIME * 0.41 + sin(TIME * 0.13) * 4.0));\n\t\tc.rgb += vec3(0.1, 0.06, 0.2) * flash * (0.6 + 0.2 * a);\n\t}\n\tCOLOR = c * COLOR;\n}\n"


var grid: MapGrid
var meta: Dictionary
var void_color := Color.BLACK
var ground: TileMapLayer
var top: TileMapLayer
var face: TileMapLayer
var shadow: TileMapLayer
var low: TileMapLayer
var decals: Node2D
var body: StaticBody2D
var road_gates: Dictionary[StringName, CollisionShape2D] = {}
var _road_barriers: Dictionary[StringName, Node2D] = {}

var _rng := RandomNumberGenerator.new()
var _tileset: TileSet
var _margin := 1
var _vertical_margin := 1
var _flat_water := false
var _paint_phase := 0
var _paint_row := 0
const ROWS_PER_STEP := 12


class RoadBarrier extends Node2D:
	var width: float

	func _draw() -> void:
		for x in range(0, int(width) + 1, 32):
			draw_rect(Rect2(x - width * 0.5 - 3, -21, 6, 23), Color("422b20"))
			draw_rect(Rect2(x - width * 0.5 - 2, -20, 2, 20), Color("9a724a"))
		for y in [-17, -8]:
			draw_rect(Rect2(-width * 0.5, y, width, 5), Color("65432d"))
			draw_rect(Rect2(-width * 0.5, y, width, 1), Color("bc9260"))


func paint(p_grid: MapGrid, standing: Node2D, glows: Node2D) -> void:
	begin_paint(p_grid, standing, glows)
	while not paint_step():
		pass


func begin_paint(p_grid: MapGrid, standing: Node2D, glows: Node2D) -> void:
	grid = p_grid
	meta = MapProps.read_meta(grid.tiles)
	_flat_water = meta.get("flat_water", false)
	grid.flat_water = _flat_water
	void_color = Color(String(meta.get("void", "#000000")))
	_rng.seed = hash([grid.seed, "paint", String(grid.region)])
	_margin = 0 if grid.has_roads() else (OUTDOOR_MARGIN if grid.outdoor else 1)
	_vertical_margin = 0 if grid.has_roads() else _margin
	_paint_phase = 0
	_paint_row = -_vertical_margin
	_tileset = _make_tileset(load(MapProps.ROOT + grid.tiles + "/" + grid.tiles + "_tiles.png"))

	ground = _layer("Ground", true)
	_add_shade()
	decals = Node2D.new()
	decals.name = "Decals"
	add_child(decals)
	top = _layer("WallTop", true)
	face = _layer("WallFace", false)
	shadow = _layer("WallShadow", false)
	low = TileMapLayer.new()
	low.name = "Low"
	low.tile_set = _tileset
	low.y_sort_enabled = true
	low.modulate = modulate
	standing.add_child(low)
	if meta.get("water", false) or meta.get("water_low", false):
		var sh := Shader.new()
		sh.code = ABYSS_SHADER if meta.get("abyss", false) else (LAVA_SHADER if meta.get("lava", false) else WATER_SHADER)
		var mat := ShaderMaterial.new()
		mat.shader = sh
		if meta.get("water", false):
			top.material = mat
			face.material = mat
		if meta.get("water_low", false):
			low.material = mat

	MapProps.place(grid, _rng, standing, decals, glows)


func paint_step() -> bool:
	var end := grid.size.y + _vertical_margin + 1
	var next := mini(_paint_row + ROWS_PER_STEP, end)
	match _paint_phase:
		0:
			_paint_ground(_paint_row, next)
			_paint_row = next
			if next == end:
				_paint_phase = 1
				_paint_row = -_vertical_margin
		1:
			_scatter_decals()
			_paint_phase = 2
		2:
			_paint_wall_tops(_paint_row, next)
			_paint_row = next
			if next == end:
				_paint_phase = 3
				_paint_row = 0 if grid.has_roads() else -1
		3:
			end = grid.size.y if grid.has_roads() else grid.size.y + 1
			next = mini(_paint_row + ROWS_PER_STEP, end)
			_paint_wall_faces(_paint_row, next)
			_paint_row = next
			if next == end:
				_paint_phase = 4
		4:
			_paint_low()
			_build_collision()
			_paint_phase = 5
		5:
			grid.build_nav()
			queue_redraw()
			_paint_phase = 6
	return _paint_phase == 6


func _draw() -> void:
	if grid.has_roads():
		draw_rect(Rect2(Vector2.ZERO, grid.size_px()), void_color)
		return
	var m := float(_margin + 30) * TILE
	draw_rect(Rect2(Vector2( - m, - m), grid.size_px() + Vector2(m, m) * 2.0), void_color)


func dim_water() -> void:
	for l: TileMapLayer in [top, face, low]:
		if l.material != null:
			l.modulate *= Color(0.68, 0.7, 0.76)


func _make_tileset(tex: Texture2D) -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(TILE, TILE)
	ts.add_source(src, 0)
	for y in 16:
		for x in COLS:
			src.create_tile(Vector2i(x, y))
			if y >= ROW_LOW:
				src.get_tile_data(Vector2i(x, y), 0).y_sort_origin = TILE / 2
	return ts


func _layer(layer_name: String, half_offset: bool) -> TileMapLayer:
	var l := TileMapLayer.new()
	l.name = layer_name
	l.tile_set = _tileset
	if half_offset:
		l.position = Vector2( - TILE, - TILE) * 0.5
	add_child(l)
	return l


static func _atlas(index: int) -> Vector2i:
	return Vector2i(index % COLS, index / COLS)


func _weighted(weights: Array) -> int:
	var total := 0.0
	for w in weights:
		total += float(w)
	var r := _rng.randf() * total
	for i in weights.size():
		r -= float(weights[i])
		if r <= 0.0:
			return i
	return 0


func _corners(i: int, j: int) -> Array[int]:
	return [grid.paint_at(Vector2i(i - 1, j - 1)), grid.paint_at(Vector2i(i, j - 1)), grid.paint_at(Vector2i(i - 1, j)), grid.paint_at(Vector2i(i, j))]


func _paint_ground(first: int, end: int) -> void:
	var has_b: bool = meta.get("has_b", false)
	var flip: bool = meta.get("flip_ground", true)
	var wa: Array = meta.get("ground_weights_a", [38, 30, 12, 10, 5, 5])
	var wb: Array = meta.get("ground_weights_b", [38, 30, 12, 10, 5, 5])
	for j in range(first, end):
		for i in range( - _margin, grid.size.x + _margin + 1):
			var ks := _corners(i, j)
			if MapGrid.VOID in ks:
				continue

			if _is_top(Vector2i(i - 1, j - 1)) and _is_top(Vector2i(i, j - 1)) and _is_top(Vector2i(i - 1, j)) and _is_top(Vector2i(i, j)):
				continue
			var m := 0
			if has_b:
				for b in 4:
					if ks[b] == MapGrid.GROUND_B:
						m |= 1 << b
			var alt := 0
			var idx: int
			if m == 0:
				idx = ROW_A * COLS + _weighted(wa)
			elif m == 15:
				idx = ROW_B * COLS + _weighted(wb)
			else:
				idx = ROW_AB * COLS + _rng.randi_range(0, TRANS_VARIANTS - 1) * 16 + m
			if flip and (m == 0 or m == 15):
				if _rng.randf() < 0.5:
					alt |= TileSetAtlasSource.TRANSFORM_FLIP_H
				if _rng.randf() < 0.5:
					alt |= TileSetAtlasSource.TRANSFORM_FLIP_V
			ground.set_cell(Vector2i(i, j), 0, _atlas(idx), alt)


func _add_shade() -> void:
	var tex: Texture2D = load(MapProps.ROOT + grid.tiles + "/shade.png")
	if tex == null:
		return
	var s := Sprite2D.new()
	s.name = "Shade"
	s.texture = tex
	s.centered = false
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	var margin := Vector2(_margin, _vertical_margin) * TILE
	s.position = -margin
	s.region_rect = Rect2(Vector2.ZERO, grid.size_px() + margin * 2.0)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	s.material = mat
	add_child(s)


func _scatter_decals() -> void:
	var list: Array = meta.get("decals", [])
	if list.is_empty():
		return
	var textures: Array[Texture2D] = []
	for d in list:
		textures.append(load(MapProps.ROOT + grid.tiles + "/" + String(d.file)))
	var floor_cells: Array[Vector2i] = []
	for y in grid.size.y:
		for x in grid.size.x:
			if grid.walkable(Vector2i(x, y)):
				floor_cells.append(Vector2i(x, y))
	if floor_cells.is_empty():
		return
	var count := int(floor_cells.size() * float(meta.get("decal_density", 0.05)))
	var placed: Array[Vector2] = []
	for n in count:
		var c := floor_cells[_rng.randi() % floor_cells.size()]
		var p := Vector2(c) * TILE + Vector2(_rng.randf() * TILE, _rng.randf() * TILE)
		var ok := true
		for q in placed:
			if q.distance_squared_to(p) < DECAL_MIN_DIST * DECAL_MIN_DIST:
				ok = false
				break
		if not ok:
			continue
		placed.append(p)
		var s := Sprite2D.new()
		s.texture = textures[_rng.randi() % textures.size()]
		s.position = p.round()
		s.flip_h = _rng.randf() < 0.5
		decals.add_child(s)


func _is_ground_or_low(k: int) -> bool:
	return k == MapGrid.GROUND_A or k == MapGrid.GROUND_B or k == MapGrid.LOW


func _face_kind(c: Vector2i) -> String:
	if _flat_water or grid.paint_at(c) != MapGrid.WALL:
		return ""
	var below := grid.paint_at(c + Vector2i.DOWN)
	if _is_ground_or_low(below):
		return "low"
	if below == MapGrid.WALL and _is_ground_or_low(grid.paint_at(c + Vector2i(0, 2))):
		return "up"
	return ""


func _is_top(c: Vector2i) -> bool:
	return grid.paint_at(c) == MapGrid.WALL and _face_kind(c) == ""


func _paint_wall_tops(first: int, end: int) -> void:
	for j in range(first, end):
		for i in range( - _margin, grid.size.x + _margin + 1):
			var m := 0
			if _is_top(Vector2i(i - 1, j - 1)): m |= 1
			if _is_top(Vector2i(i, j - 1)): m |= 2
			if _is_top(Vector2i(i - 1, j)): m |= 4
			if _is_top(Vector2i(i, j)): m |= 8
			if m == 0:
				continue
			var idx: int
			if m == 15 and _rng.randf() < TOP_EXTRA_CHANCE:
				idx = ROW_TOP_EXTRA * COLS + _rng.randi_range(0, TOP_EXTRA - 1)
			else:
				idx = ROW_TOP * COLS + _rng.randi_range(0, TRANS_VARIANTS - 1) * 16 + m
			top.set_cell(Vector2i(i, j), 0, _atlas(idx))


func _paint_wall_faces(first: int, end: int) -> void:
	for y in range(first, end):
		for x in range(-1, grid.size.x + 1):
			var c := Vector2i(x, y)
			var fk := _face_kind(c)
			if fk == "":
				continue
			var l := _face_kind(c + Vector2i.LEFT) == fk
			var r := _face_kind(c + Vector2i.RIGHT) == fk
			var col := (FACE_MID + _rng.randi_range(0, 3)) if (l and r) else (FACE_RIGHT if l else (FACE_LEFT if r else FACE_SINGLE))
			face.set_cell(c, 0, Vector2i(col, ROW_FACE_UP if fk == "up" else ROW_FACE_LOW))
			if fk == "low":
				var scol := (SHADOW_MID + _rng.randi_range(0, 1)) if (l and r) else (SHADOW_RIGHT if l else (SHADOW_LEFT if r else SHADOW_SINGLE))
				shadow.set_cell(c + Vector2i.DOWN, 0, Vector2i(scol, ROW_SHADOW))


func _paint_low() -> void:
	for y in grid.size.y:
		for x in grid.size.x:
			var c := Vector2i(x, y)
			if grid.at(c) != MapGrid.LOW:
				continue
			var m := 0
			if grid.at(c + Vector2i.UP) == MapGrid.LOW: m |= 1
			if grid.at(c + Vector2i.RIGHT) == MapGrid.LOW: m |= 2
			if grid.at(c + Vector2i.DOWN) == MapGrid.LOW: m |= 4
			if grid.at(c + Vector2i.LEFT) == MapGrid.LOW: m |= 8
			low.set_cell(c, 0, _atlas(ROW_LOW * COLS + m))


func _build_collision() -> void:
	body = StaticBody2D.new()
	body.name = "Collision"
	body.collision_layer = Actor.LAYER_WORLD
	body.collision_mask = 0
	add_child(body)
	var open := {}
	var rects: Array[Rect2i] = []
	for y in grid.size.y + 1:
		var runs := {}
		if y < grid.size.y:
			var x := 0
			while x < grid.size.x:
				if grid.walkable(Vector2i(x, y)):
					x += 1
					continue
				var x0 := x
				while x < grid.size.x and not grid.walkable(Vector2i(x, y)):
					x += 1
				runs[Vector2i(x0, x)] = true
		for key in open.keys():
			if runs.has(key):
				var r: Rect2i = open[key]
				r.size.y += 1
				open[key] = r
				runs.erase(key)
			else:
				rects.append(open[key])
				open.erase(key)
		for key in runs:
			open[key] = Rect2i(key.x, y, key.y - key.x, 1)
	for r in open.values():
		rects.append(r)

	var w := grid.size.x
	var h := grid.size.y
	if grid.has_roads():
		for neighbor: StringName in grid.roads:
			var road := grid.roads[neighbor]
			var width := float((MapGrid.ROAD_HALF_WIDTH * 2 + 1) * TILE)
			var vertical: bool = road.normal.x != 0
			var size := Vector2(4, width) if vertical else Vector2(width, 4)
			var center := grid.road_center(neighbor)
			road_gates[neighbor] = _collision_rect(Rect2(center - size * 0.5, size))
			var barrier := RoadBarrier.new()
			barrier.width = width
			barrier.position = center
			barrier.rotation = PI * 0.5 if vertical else 0.0
			barrier.z_index = 2
			add_child(barrier)
			_road_barriers[neighbor] = barrier
	else:
		rects.append_array([Rect2i(-4, -4, w + 8, 4), Rect2i(-4, h, w + 8, 4), Rect2i(-4, 0, 4, h), Rect2i(w, 0, 4, h)])
	for r in rects:
		_collision_rect(Rect2(Vector2(r.position) * TILE, Vector2(r.size) * TILE))


func _collision_rect(rect: Rect2) -> CollisionShape2D:
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = rect.get_center()
	body.add_child(col)
	return col


func set_road_open(neighbor: StringName, open: bool) -> void:
	var barrier := _road_barriers[neighbor]
	if barrier.visible == open:
		barrier.visible = not open
		road_gates[neighbor].set_deferred("disabled", open)
