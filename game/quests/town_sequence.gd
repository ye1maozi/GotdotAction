extends RefCounted

var spots := {}
var lines: Array = []
var town := &""
var completed: Callable
var generation := 0


func gather(region: StringName, npcs: Dictionary, view: Rect2, destinations: Dictionary, script_lines: Array,
		from: Array[Vector2i], speed: float, on_end: Callable) -> void:
	generation += 1
	spots = destinations
	lines = script_lines
	town = region
	completed = on_end
	var mid := (from[0].x + from[1].x) / 2
	for id: StringName in spots:
		var npc: TownNpc = npcs.get(id, null)
		if npc == null or not npc.visible:
			continue
		var cell: Vector2i = spots[id]
		if not view.has_point(npc.position):
			npc.position = MapGrid.center(from[0] if cell.x < mid else from[1])
		npc.walk_speed = speed
		npc.move_home(MapGrid.center(cell), true)


func finish(region: StringName, npcs: Dictionary) -> Callable:
	generation += 1
	if region == town:
		for id: StringName in spots:
			var npc: TownNpc = npcs.get(id)
			if npc != null:
				npc.walk_speed = TownNpc.RUN_SPEED
				npc.move_home(npc.base_home, false)
	var result := completed
	completed = Callable()
	spots = {}
	lines = []
	town = &""
	return result
