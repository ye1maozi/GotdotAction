extends Node2D

const Encounter = preload("res://game/world/level_encounter.gd")
var encounter := Encounter.new()
var grid: MapGrid:
	set(value):
		grid = value
		encounter.grid = value
var painter: MapPainter
var region: StringName
var actors: Node2D
var quest_objects: Array[QuestObject] = []
var glows: Node2D
var loot: Node2D
var portal: TownPortal
var seen := PackedByteArray()
var exit_found := false
var boss: Boss
var npcs := {}
var shrines: Array[Shrine] = []
var altar: AdAltar
var sealed: SealedChest
var tide_waved := {}
var tide: Tide
var front: TideFront
var ferries: Array[Ferry] = []
var cabins: Array[Cabin] = []
var currents: Currents
var stakes: Array[BoundStake] = []
var beacon: Beacon
var frost: Frost
var bells: Array[TideBell] = []
var clear_portal: TownPortal
var cleared: bool:
	get: return encounter.cleared
var mobs: Dictionary:
	get: return encounter.mobs
var block_mobs: Dictionary:
	get: return encounter.block_mobs
var route_i: int:
	get: return encounter.route_i
var stage: BossStage
var stage_boss: Monster
var tier := 0
var mob_count := 0
var salt_stacks: Array[Vector2i] = []
var canal_layout: Array = []
var cabin_layout: Array = []


func world_rect() -> Rect2:
	return Rect2(position, grid.size_px())


func nearest_world(at: Vector2) -> Vector2:
	return grid.nearest_walkable(at - position) + position


func road_world(neighbor: StringName) -> Vector2:
	return grid.road_center(neighbor) + position


func _exit_tree() -> void:
	encounter.deactivate()


func build_layers() -> void:
	loot = Node2D.new()
	loot.name = "Loot"
	add_child(loot)
	actors = Node2D.new()
	encounter.actors = actors
	actors.y_sort_enabled = true
	actors.z_index = 1
	add_child(actors)
	glows = Node2D.new()
	glows.z_index = Lighting.OVERLAY_Z + 1
	add_child(glows)


func build_stage(rdef: Dictionary, hud: Hud, boss_bonus: int, has_hero: bool) -> bool:
	var id := region
	stage = BossStage.new()
	stage.name = "Stage"
	stage.tiles_dir = "res://assets/tiles/" + String(rdef.stage)
	add_child(stage)
	if stage.grid == null:
		queue_free()
		return false
	grid = stage.grid
	grid.region = id
	grid.seed = RegionDefs.map_seed(id)
	build_layers()
	if rdef.get("shallows", false):
		Shallows.attach(stage, actors, self)
	if rdef.get("portals", false):
		WarPortals.attach(stage)
	if rdef.get("snow", false):
		IceLake.attach(stage, hud)
	if rdef.get("plague", false):
		PlagueLand.attach(stage, hud)
	if rdef.get("bone_palace", false):
		BonePalace.attach(stage, actors)
	var start_at: Vector2 = stage.spots.get(String(rdef.get("start_spot", "")), stage.point(rdef.get("player_at", Vector2(0.3, 0.5))))
	grid.start = grid.nearest_walkable(start_at)
	var kind: StringName = rdef.get("stage_boss", &"")
	if MonsterDefs.DEFS.has(kind):
		var b := MonsterDefs.create(kind)
		var at: Vector2 = stage.spots.get(String(rdef.get("boss_spot", "")), stage.point(rdef.get("boss_at", Vector2(0.7, 0.5))))
		b.position = grid.nearest_walkable(at)
		b.set_meta(&"stage_boss", true)
		actors.add_child(b)
		var lr := RegionDefs.level_range(id, tier)
		if not lr.is_empty():
			b.set_level(int(lr[1]) + boss_bonus)
		var bm := Tiers.boss_mult(Tiers.eff(tier, id) if has_hero else 0, false)
		b.max_life *= float(bm.life)
		b.life = b.max_life
		b.damage_mult *= float(bm.dmg)
		stage_boss = b
		encounter.track_boss(b)
	return true
