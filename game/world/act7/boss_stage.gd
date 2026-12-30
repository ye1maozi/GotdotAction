class_name BossStage
extends Node2D


@export_dir var tiles_dir := "res://assets/tiles/scorched_land"

@export var shore_inset := 4.0

var tile := 32
var map_size := Vector2i.ZERO
var shore := PackedVector2Array()
var walkable := PackedVector2Array()
var playable := Rect2()
var spots := {}
var map_data := {}
var grid: MapGrid


func _ready() -> void:
	build()


func size_px() -> Vector2:
	return Vector2(map_size * tile)


func point(frac: Vector2) -> Vector2:
	var p := playable.position + playable.size * frac
	return grid.nearest_walkable(p) if grid != null else p


func build() -> void:
	for c in get_children():
		c.free()
	var path := tiles_dir.path_join("map.json")
	var text := FileAccess.get_file_as_string(path)
	var data = JSON.parse_string(text) if text != "" else null
	if not data is Dictionary:
		push_error("读不到 %s" % path)
		return
	map_data = data
	tile = int(data["tile"])
	map_size = Vector2i(int(data["size"][0]), int(data["size"][1]))
	_build_under(data.get("under", "lava.png"), data.get("wall", ""))
	if not (data["cells"] as Array).is_empty():
		_build_tiles(data["cells"])
	_build_decos(data["decos"])
	_build_shore(data["shore"])
	_build_grid()
	for l: Array in data.get("lights", []):
		LightSource.attach(self, Color(String(l[3])), float(l[2]), float(l[4]), 0.08, Vector2(float(l[0]), float(l[1])))
	spots = {}
	for k: String in data.get("spots", {}):
		var p: Array = data["spots"][k]
		spots[k] = Vector2(float(p[0]), float(p[1]))


func _build_under(file: String, wall: String) -> void:
	var under := Sprite2D.new()
	under.name = "Under"
	under.texture = load(tiles_dir.path_join(file))
	under.centered = false
	under.region_enabled = true
	under.region_rect = Rect2(Vector2.ZERO, size_px())
	under.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(under)
	if wall != "":
		var w := Sprite2D.new()
		w.name = "Wall"
		w.texture = load(tiles_dir.path_join(wall))
		w.centered = false
		add_child(w)


func _build_tiles(cells: Array) -> void:
	var source := TileSetAtlasSource.new()
	source.texture = load(tiles_dir.path_join(tiles_dir.get_file() + "_tiles.png"))
	source.texture_region_size = Vector2i(tile, tile)
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(tile, tile)
	tile_set.add_source(source, 0)
	var layer := TileMapLayer.new()
	layer.name = "Ground"
	layer.tile_set = tile_set
	add_child(layer)
	for c: Array in cells:
		var atlas := Vector2i(int(c[2]), int(c[3]))
		if not source.has_tile(atlas):
			source.create_tile(atlas)
		var flip := int(c[4])
		var alt := 0
		if flip & 1:
			alt |= TileSetAtlasSource.TRANSFORM_FLIP_H
		if flip & 2:
			alt |= TileSetAtlasSource.TRANSFORM_FLIP_V
		layer.set_cell(Vector2i(int(c[0]), int(c[1])), 0, atlas, alt)


func _build_decos(decos: Array) -> void:
	var root := Node2D.new()
	root.name = "Decos"
	add_child(root)
	var textures := {}
	for d: Array in decos:
		var name_: String = d[0]
		if not textures.has(name_):
			textures[name_] = load(tiles_dir.path_join("deco_%s.png" % name_))
		var s := Sprite2D.new()
		s.texture = textures[name_]
		s.centered = false
		s.position = Vector2(float(d[1]), float(d[2]))
		s.flip_h = int(d[3]) == 1
		root.add_child(s)


func _build_shore(loops: Array) -> void:
	var body := StaticBody2D.new()
	body.name = "Shore"
	body.collision_layer = Actor.LAYER_WORLD
	body.collision_mask = 0
	add_child(body)
	for i in loops.size():
		var pts := _points(loops[i])
		var grown := Geometry2D.offset_polygon(pts, - shore_inset if i == 0 else shore_inset, Geometry2D.JOIN_MITER)
		if grown.is_empty():
			continue
		var col := CollisionPolygon2D.new()
		col.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
		col.polygon = grown[0]
		body.add_child(col)
		if i == 0:
			shore = grown[0]
			var inner := Geometry2D.offset_polygon(pts, - shore_inset - 6.0, Geometry2D.JOIN_MITER)
			walkable = inner[0] if not inner.is_empty() else shore
			var r := Rect2(walkable[0], Vector2.ZERO)
			for p in walkable:
				r = r.expand(p)
			playable = r


func _build_grid() -> void:
	grid = MapGrid.new(map_size.x, map_size.y, MapGrid.WALL)
	grid.outdoor = true
	grid.flat_water = true
	grid.tiles = tiles_dir.get_file()
	var pits: Array[PackedVector2Array] = []
	var loops: Array = map_data["shore"]
	for i in range(1, loops.size()):
		var grown := Geometry2D.offset_polygon(_points(loops[i]), shore_inset + 6.0, Geometry2D.JOIN_MITER)
		if not grown.is_empty():
			pits.append(grown[0])
	for y in map_size.y:
		for x in map_size.x:
			var c := Vector2i(x, y)
			var at := MapGrid.center(c)
			if not Geometry2D.is_point_in_polygon(at, walkable):
				continue
			if pits.any( func(pit): return Geometry2D.is_point_in_polygon(at, pit)):
				continue
			grid.put(c, MapGrid.GROUND_A)
	grid.start = point(Vector2(0.3, 0.5))
	grid.build_nav()


static func _points(flat: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in range(0, flat.size(), 2):
		pts.append(Vector2(float(flat[k]), float(flat[k + 1])))
	return pts
