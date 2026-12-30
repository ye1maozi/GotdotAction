@tool
class_name BlockTemplate
extends Node2D


const SIZE := 16
const TILE := 32

@export_enum("outdoor", "dungeon", "town") var kind := "outdoor"
@export_enum("normal", "entry", "exit", "boss", "quest", "seal", "town") var role := "normal"
@export var weight := 10
@export var seal_dir := ""
@export var tag := ""


func read() -> Dictionary:
	var logic := get_node("Logic") as TileMapLayer
	var used := logic.get_used_rect()
	var size := Vector2i(maxi(used.end.x, SIZE), maxi(used.end.y, SIZE)) if role == "town" else Vector2i(SIZE, SIZE)
	var cells := PackedInt32Array()
	cells.resize(size.x * size.y)
	cells.fill(-1)
	for c in logic.get_used_cells():
		if c.x < 0 or c.y < 0 or c.x >= size.x or c.y >= size.y:
			continue
		var data := logic.get_cell_tile_data(c)
		cells[c.y * size.x + c.x] = int(data.get_custom_data("kind")) if data != null else -1
	var markers: Array = []
	for group in ["Markers", "Props"]:
		var parent := get_node_or_null(group)
		if parent == null:
			continue
		for m in parent.get_children():
			if m is BlockMarker:
				var cell := Vector2i((m.position / TILE).floor())
				markers.append({type = m.type, cell = cell, arg = m.arg})
	return {
		size = size, cells = cells, markers = markers,
		kind = kind, role = role, weight = weight, seal_dir = seal_dir, tag = tag,
	}
