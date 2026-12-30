extends RefCounted

const Level = preload("res://game/world/level.gd")

var host: World


func _init(world: World) -> void:
	host = world


func _make_level(id: StringName, roads := true) -> Level:
	if RegionDefs.is_stage(id):
		return _make_stage(id)
	var g := make_grid(id, roads)
	if g == null and roads and id in RegionDefs.WALK_ROUTE:
		g = make_grid(id, false)
	if g == null:
		return null
	var lv := begin_level(g, Vector2(g.origin_cell * MapGrid.TILE))
	while not lv.painter.paint_step():
		pass
	if g.has_roads() and not g.roads_connected():
		lv.free()
		return _make_level(id, false)
	attach(lv)
	finish_level(lv)
	return lv


func make_grid(id: StringName, roads := true) -> MapGrid:
	if roads and host._session.tier() == 0 and ActOneSurface.has_region(id):
		return ActOneSurface.make_grid(id)
	var map_seed := RegionDefs.map_seed(id)
	if host._session.tier() > 0 and not RegionDefs.is_town(id) and not RegionDefs.is_anthology(id):
		map_seed = randi() % 1000000
	return MapGenerator.generate(id, map_seed)


func begin_level(g: MapGrid, origin: Vector2) -> Level:
	var id := g.region
	var lv := Level.new()
	lv.name = "Level_" + String(id)
	lv.grid = g
	lv.region = id
	lv.tier = host._session.tier()
	lv.position = origin
	lv.painter = MapPainter.new()
	lv.painter.modulate = RegionDefs.get_def(id).get("tint", Color.WHITE)
	lv.add_child(lv.painter)
	lv.build_layers()
	if RegionDefs.is_town(id):
		host._relocate_stash(g)
	var rdef := RegionDefs.get_def(id)
	if TideFront.wanted(id):
		lv.salt_stacks = host._place_salt_stacks(g)
	if float(rdef.get("ferries", 0.0)) > 0.0 and Tide.wanted(id, g):
		lv.canal_layout = host._cut_canals(g, float(rdef.ferries))
	if rdef.get("cabins", false) and Tide.wanted(id, g):
		lv.cabin_layout = host._plan_cabins(g, int(rdef.get("tide_depth", Tide.DEPTH)))
	lv.painter.begin_paint(g, lv.actors, lv.glows)
	return lv


func attach(lv: Level) -> void:
	host.view.add_child(lv)
	host.view.move_child(lv, 0)


func finish_level(lv: Level) -> void:
	var id := lv.region
	var g := lv.grid
	var painter := lv.painter
	var rdef := RegionDefs.get_def(id)
	var previous_mult := host.combat.mob_mult
	Tiers.set_mob_mults(host.combat, lv.tier, id)
	if Tide.wanted(id, g):
		lv.tide = Tide.new()
		lv.tide.player = host.player
		lv.add_child(lv.tide)
		lv.move_child(lv.tide, painter.get_index() + 1)
		for plan: Dictionary in lv.cabin_layout:
			for c: Vector2i in plan.inside:
				lv.tide.safe[c] = true
			lv.tide.safe[plan.door] = true
		lv.tide.setup(g, RegionDefs.get_def(id))
		if float(rdef.get("currents", 0.0)) > 0.0:
			lv.currents = Currents.new()
			lv.add_child(lv.currents)
			lv.move_child(lv.currents, lv.tide.get_index() + 1)
			lv.currents.setup(g, lv.tide, float(rdef.currents))
		for plan: Dictionary in lv.cabin_layout:
			var cab := Cabin.new()
			cab.player = host.player
			cab.setup(plan.walls, plan.inside, plan.door, plan.lamp, plan.kind)
			lv.add_child(cab)
			lv.move_child(cab, lv.tide.get_index() + 1)
			lv.cabins.append(cab)
			cab.opened.connect(host._on_cabin_opened)
		lv.tide.warned.connect(host._on_tide_warned)
		lv.tide.flooded.connect(host._on_tide_flooded)
		lv.tide.ebbed.connect(host._on_tide_ebbed)
	if TideFront.wanted(id):
		lv.front = TideFront.new()
		lv.front.player = host.player
		lv.add_child(lv.front)
		lv.move_child(lv.front, painter.get_index() + 1)
		lv.front.setup(g)
		for s in lv.salt_stacks:
			lv.front.add_stack(s)
		lv.front.set_ground(g)
		lv.front.warned.connect(host._on_front_warned)
		lv.front.swept.connect(host._on_front_swept)
	for d: Dictionary in lv.canal_layout:
		var f := Ferry.new()
		f.player = host.player
		f.setup(d.a, d.b, d.la, d.lb)
		lv.actors.add_child(f)
		lv.ferries.append(f)
	if rdef.get("beacon", false):
		var lamps: Array[Vector2] = []
		for i in range(0, g.route.size(), 2):
			lamps.append(host._block_spot(g, g.route[i]))
		lv.beacon = Beacon.new()
		lv.add_child(lv.beacon)
		lv.beacon.setup(g, lamps)
	var drained := String(RegionDefs.get_def(id).get("drained_by", ""))
	if drained != "" and host._session.quests.flag(drained):
		painter.dim_water()
	if RegionDefs.get_def(id).get("ash", false) and not host._session.quests.done(&"furnace_lord"):
		var ash := AshFall.new()
		ash.cam = host.camera
		lv.add_child(ash)
	if id == &"wangmen":
		host._bell_works = BellWorks.new()
		lv.actors.add_child(host._bell_works)
		host._bell_works.setup(lv.actors)
	if id == &"xuantie":
		host._works = BellowsWorks.new()
		lv.actors.add_child(host._works)
		host._works.setup(lv.actors)
	if id == &"hearth":
		host._hearth_town = HearthTown.new()
		lv.actors.add_child(host._hearth_town)
		host._hearth_town.setup(lv.actors, host.hud)
	if id == &"night_tavern":
		var tavern := NightTavern.new()
		lv.actors.add_child(tavern)
		tavern.setup(lv.actors, g)
	if id == &"roofs":
		host._cradle = null
		host._cradle_level = lv
		host._boat_cradle()
	if id == &"duanqiao" and host._session.quests.stage() >= 10:
		var lanterns := RiverLanterns.new()
		lanterns.setup(g)
		lv.add_child(lanterns)
	var brng := RandomNumberGenerator.new()
	brng.seed = hash([g.seed, "breakables"])
	MapBreakables.place(g, lv.actors, brng)
	if lv.tide != null and RegionDefs.get_def(id).get("stranded_chest", false):
		host._place_stranded_chest(lv)
	for cab in lv.cabins:
		if cab.kind == "chest":
			var got: Array[Breakable] = []
			MapBreakables._put(lv.grid, MapProps.catalog(lv.grid.tiles), &"chest", cab.cells_in[-1], lv.actors, got)
	if lv.tide != null and rdef.get("bells", false):
		host._place_small_bells(lv)
	var greats := host._place_great_bells(lv)
	for n in lv.actors.get_children():
		if n is Breakable:
			n.opened.connect(host._on_breakable_opened)
	for mk in g.markers:
		if String(mk.type) == "Prop" and String(mk.arg) == "shrine":
			var sh := Shrine.new()
			sh.position = Vector2((mk.cell.x + 0.5) * MapGrid.TILE, (mk.cell.y + 1) * MapGrid.TILE + 1.0)
			lv.actors.add_child(sh)
			lv.shrines.append(sh)
	for m in g.markers:
		if String(m.type) == "Npc":
			var hm := host._npc_home(StringName(m.arg), id, g)
			var npc := TownNpc.new(StringName(m.arg), MapGrid.center(hm[0]) if not hm.is_empty() else MapGrid.center(m.cell), g)
			npc.still = ( not hm.is_empty() and hm[1]) or DemonAvatars.has(npc.id)
			npc.face_left = bool(DemonAvatars.info(npc.id).get("face_left", false))
			var info := host._npc_info(npc.id)
			var fid := host._facility_of(npc.id, id)
			if fid != &"":
				info = host.facility(fid, id)
			npc.title = String(info.get("who", ""))
			npc.role = String(info.get("tag", info.get("role", "")))
			npc.visible = host._npc_shown(npc.id, id)
			lv.npcs[npc.id] = npc
			lv.actors.add_child(npc)
	if id == &"wangmen" and EchoGate.shown(host._session):
		host._place_echo_gate(lv)
	if id in World.RECORDER_TOWNS:
		host._place_recorder(lv)
	if RegionDefs.is_town(id):
		host._place_dummy(lv)


	var diff := Tiers.eff(host._session.tier(), id)
	var lr := RegionDefs.level_range(id, host._session.tier())
	var arng := RandomNumberGenerator.new()
	arng.seed = hash([g.seed, "affix"])

	lv.mob_count = host._session.options.value("monster_count")
	for m in MapSpawner.new().populate(g, RegionDefs.get_def(id), lv.actors, true, lv.mob_count):
		host._setup_mob(lv, m, lr, diff, arng)
	host._spawn_boss(lv, lr)
	if lv.boss != null and lv.boss.has_method(&"setup_arena"):
		lv.boss.call(&"setup_arena", g, greats)
	if id == &"tide_altar" and host._session.tier() == 0 and not host._session.quests.done(&"ebb"):
		for m in g.markers:
			if String(m.type) == "Mira":
				var mira := Sprite2D.new()
				mira.texture = load("res://assets/placeholder/characters/npc_mira.png")
				mira.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				mira.centered = false
				mira.offset = Vector2( - mira.texture.get_width() * 0.5, - mira.texture.get_height() + 4.0)
				mira.position = MapGrid.center(m.cell)
				mira.flip_h = true
				lv.actors.add_child(mira)
	if lv.tide != null and int(rdef.get("jellies", 0)) > 0:
		host._place_jellies(lv, int(rdef.jellies), lr)
	if rdef.get("icicles", false):
		host._place_cave(lv, g, int(rdef.get("cave_springs", 0)), lr)
	host._spawn_quest_things(lv, lr, arng)
	host._spawn_unique(lv, lr, arng)
	if lv.tide != null and RegionDefs.get_def(id).has("stranded"):
		host._place_stranded(lv, lr)
	if Frost.wanted(id, g):
		lv.frost = Frost.new()
		lv.add_child(lv.frost)
		lv.move_child(lv.frost, painter.get_index() + 1)
		lv.frost.hud = host.hud
		lv.frost.setup(g, lv.actors, host.player)
		lv.frost.fire_lit.connect(host._on_fire_lit)
		lv.frost.taker_wanted.connect(host._spawn_taker.bind(lv, lr, diff))
		lv.frost.fire_owned.connect(host._on_fire_owned)
		if lv.frost.cabin_at != Vector2.INF:
			var cab := host._place_object(lv, "hunter_cabin", lv.frost.cabin_at)
			if host._session.quests.flag("cabin_thaw"):
				cab.set_look("hunter_cabin_thawed")
			if host._session.quests.flag("cabin_open") or host._session.quests.item_count("cabin_firewood") > 0 or host._session.quests.done(&"hunter_cabin"):
				cab.use()
		for r: Dictionary in lv.frost.rescues:
			var ip := host._place_object(lv, "ice_person", r.at)
			ip.set_meta(&"rescue", r.i)
			if host._session.quests.flag("ice_saved_%d" % r.i):
				ip.use()
		if lv.frost.window_at != Vector2.INF:
			var win := host._place_object(lv, "shelter_window", lv.frost.window_at)
			LightSource.attach(win, Color(1.0, 0.6, 0.3), 110.0, 0.8, 0.1, Vector2(0, -24))
			if host._session.quests.flag("shelter_window"):
				win.use()
		if rdef.has("shelter_room"):
			host._place_shelter(lv, g, rdef.shelter_room)
		host._place_statues(lv, lr, diff, arng)
		host._signpost_pillar(lv)
	host._count_mobs(lv)
	lv.salt_stacks.clear()
	lv.canal_layout.clear()
	lv.cabin_layout.clear()
	host.combat.mob_mult = previous_mult


func _make_stage(id: StringName) -> Level:
	var rdef := RegionDefs.get_def(id)
	Tiers.set_mob_mults(host.combat, host._session.tier(), id)
	var lv := Level.new()
	lv.name = "Level_" + String(id)
	lv.region = id
	lv.tier = host._session.tier()
	host.view.add_child(lv)
	host.view.move_child(lv, 0)
	if not lv.build_stage(rdef, host.hud, World.BOSS_LEVEL_BONUS, not host._session.hero.is_empty()):
		return null
	if lv.stage_boss != null:
		lv.stage_boss.died.connect(host._on_monster_died)
		lv.stage_boss.died.connect(host._on_stage_boss_died)
		lv.stage_boss.damaged.connect(host._on_boss_hurt.bind(lv), CONNECT_ONE_SHOT)
	return lv
