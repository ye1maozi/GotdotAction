extends RefCounted

const Level = preload("res://game/world/level.gd")

var host: World


func _init(world: World) -> void:
	host = world


func _place_cave(lv: Level, g: MapGrid, n: int, lr: Array) -> void:
	var at: Array[Vector2] = []
	var route: Array = g.route.filter( func(c): return g.layout.get(c) != "boss")
	for k in n:
		if route.is_empty():
			break
		var c: Vector2i = route[mini(int(round(float(k) * (route.size() - 1) / maxf(n - 1, 1))), route.size() - 1)]
		var p := host._block_spot(g, c) + Vector2(20, 12)
		var cell := MapGrid.cell_of(g.nearest_walkable(p))
		if at.any( func(q): return q.distance_to(MapGrid.center(cell)) < 3.0 * MapGrid.TILE):
			continue
		var f := Campfire.new()
		f.position = MapGrid.center(cell)
		f.make_spring()
		LightSource.attach(f, Color(1.0, 0.8, 0.5), 90.0, 0.55, 0.08, Vector2(0, -8))
		lv.actors.add_child(f)
		g.block(cell)
		if g.astar != null:
			g.astar.set_point_solid(cell)
		at.append(f.position)
	lv.set_meta(&"cave_springs", at)
	var rain := IcicleRain.new()
	rain.player = host.player
	rain.springs = at
	rain.fx_parent = lv
	rain.attacker_level = int(lr[1]) if not lr.is_empty() else 1
	lv.add_child(rain)
	lv.move_child(rain, lv.painter.get_index() + 1)
	host.after_delay(1.2, func():
		host.hud.show_toast("洞里很暖，光圈不缩 · 小心头顶掉冰凌：温泉的热气里掉不下来", 3.4, Color(1.0, 0.85, 0.6)), lv)


func _signpost_pillar(lv: Level) -> void:
	if lv.region != &"wind_gap" or lv.frost == null:
		return
	for n in lv.loot.get_children():
		var q := n as QuestItem
		if q != null and q.has_meta(&"chain") and q.get_meta(&"chain") == &"signposts":
			lv.frost.add_pillar(MapGrid.cell_of(q.position) + Vector2i(0, -1))


func _place_shelter(lv: Level, g: MapGrid, rect: Rect2i) -> void:
	var door := Vector2i(-1, -1)
	for m in g.markers:
		if String(m.type) == "Door":
			door = m.cell
	var walls: Array[Vector2i] = []
	var inside: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var c := Vector2i(x, y)
			if c == door:
				continue
			if x == rect.position.x or y == rect.position.y or x == rect.end.x - 1 or y == rect.end.y - 1:
				walls.append(c)
				g.block(c)
				if g.astar != null:
					g.astar.set_point_solid(c)
			else:
				inside.append(c)
	var room := Cabin.new()
	room.atlas = "res://assets/tiles/shared/shelter.png"
	room.with_lamp = false
	room.setup(walls, inside, door, door, "empty")
	lv.add_child(room)
	lv.move_child(room, lv.frost.get_index() + 1)
	if host._session.tier() == 0 and not host._session.quests.done(&"the_dawn"):
		for m in g.markers:
			if String(m.type) == "Grisha":
				var gr := Sprite2D.new()
				gr.texture = load("res://assets/placeholder/characters/npc_grisha.png")
				gr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				gr.centered = false
				gr.offset = Vector2( - gr.texture.get_width() * 0.5, - gr.texture.get_height() + 4.0)
				gr.position = MapGrid.center(m.cell)
				gr.add_to_group(&"shelter_grisha")
				lv.actors.add_child(gr)


func _place_statues(lv: Level, lr: Array, diff: int, rng: RandomNumberGenerator) -> void:
	var kinds: Array = []
	for p in RegionDefs.get_def(lv.region).get("packs", []):
		for k in p[1]:
			if not kinds.has(k[0]):
				kinds.append(k[0])
	if kinds.is_empty():
		return
	for f in lv.frost.fires:
		if f.spring:
			continue
		var n := f.statue_n if f.statue_n >= 0 else rng.randi_range(Frost.STATUES.x, Frost.STATUES.y)
		var r := Vector2(2.6, 3.6) if f.big else Vector2(1.8, 2.6)
		for i in n:
			var at := lv.grid.nearest_walkable(f.position + Vector2.from_angle(TAU * i / n + rng.randf_range(-0.3, 0.3)) * rng.randf_range(r.x, r.y) * MapGrid.TILE)
			var m := MonsterDefs.create(kinds[rng.randi_range(0, kinds.size() - 1)])
			m.position = at
			m.set_meta(&"zone", lv.grid.zone_at(at))
			m.set_meta(&"block", MapGrid.cell_of(at) / MapGenerator.BLOCK)
			lv.actors.add_child(m)
			host._setup_mob(lv, m, lr, diff, rng)
			m.make_statue()
			lv.frost.add_statue(f, m)
	_place_coffins(lv, lr, diff, rng)


func _place_coffins(lv: Level, lr: Array, diff: int, rng: RandomNumberGenerator) -> void:
	var n := int(RegionDefs.get_def(lv.region).get("coffins", 0))
	if n <= 0:
		return
	var pool: Array = []
	for f in lv.frost.fires:
		if not f.spring and not f.has_meta(&"cabin"):
			pool.append(f)
	for i in mini(n, pool.size()):
		var f: Campfire = pool[Frost._spread(pool.size() + 1, n)[i] - 1] if pool.size() > n else pool[i]
		var at := lv.grid.nearest_walkable(f.position + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(3.0, 4.0) * MapGrid.TILE)
		var m := MonsterDefs.create(&"ice_coffin")
		m.position = at
		m.set_meta(&"zone", lv.grid.zone_at(at))
		m.set_meta(&"block", MapGrid.cell_of(at) / MapGenerator.BLOCK)
		lv.actors.add_child(m)
		host._setup_mob(lv, m, lr, diff, rng)


func _free_ice_person(i: int) -> void:
	if host._session.quests.flag("ice_saved_%d" % i):
		return
	host._session.quests.set_flag("ice_saved_%d" % i)
	host._session.quests.add_item("ice_saved")
	var last := -1
	if host.level != null and host.level.frost != null:
		for r: Dictionary in host.level.frost.rescues:
			last = maxi(last, int(r.i))
	if i == last:
		host._session.quests.set_flag("ice_brother")
	var at := Vector2.INF
	for n in host.level.actors.get_children():
		var o := n as QuestObject
		if o != null and o.kind == "ice_person" and int(o.get_meta(&"rescue", -1)) == i:
			o.use()
			at = o.global_position
	if at != Vector2.INF:
		host.combat.feedback.play(&"ice_shatter", -2.0, 0.05)
		FxLib.ice_shatter(host.combat.feedback, at + Vector2(0, -18), false, 10.0)
		FxLib.dust(host.combat.feedback, at + Vector2(0, -10), 10, 8.0, Vector2.UP)
	var n_saved := host._session.quests.item_count("ice_saved")
	if i == last:
		host.open_dialog("冰里的年轻人", "赶骡子的", QuestDefs.ICE_BROTHER, "", Color(0.36, 0.42, 0.5))
		host.hud.show_toast("冰化开了 · 他说完话，化成一阵雪散了（%d/5）" % n_saved, 3.0, Color(0.75, 0.88, 1.0))
	else:
		host.hud.show_toast("冰化开了 · 他还活着，自己往山下的驿站走了（%d/5）" % n_saved, 3.0, Color(1.0, 0.75, 0.45))
	host._quest_update()


func _on_fire_owned(f: Campfire) -> void:
	if f.has_meta(&"rescue"):
		_free_ice_person(int(f.get_meta(&"rescue")))
		return
	if not f.has_meta(&"cabin") or host._session.quests.flag("cabin_thaw"):
		return
	host._session.quests.set_flag("cabin_thaw")
	var at := host.level.frost.cabin_at if host.level != null and host.level.frost != null else f.global_position
	for n in host.level.actors.get_children():
		var o := n as QuestObject
		if o != null and o.kind == "hunter_cabin":
			o.set_look("hunter_cabin_thawed")
	host.combat.feedback.play(&"ice_shatter", -2.0, 0.05)
	host.combat.feedback.shake(0.3)
	FxLib.ice_shatter(host.combat.feedback, at + Vector2(0, -18), false, 10.0)
	FxLib.dust(host.combat.feedback, at + Vector2(0, -6), 8, 8.0, Vector2.DOWN)
	host.hud.show_toast("门上的冰化开了 · 推门进去看看", 2.8, Color(1.0, 0.75, 0.45))


func _on_fire_lit(f: Campfire) -> void:
	host.combat.feedback.play(&"fire_burst", -4.0, 0.05)
	if f.has_meta(&"quiet"):
		return
	if f.times_lit == 1 and f.big:
		host.hud.show_toast("大窑烧起来了！窑门口的冰雕醒了，取火人会一波波来 · 守住它", 2.8, Color(1.0, 0.7, 0.4))
	elif f.times_lit == 1:
		host.hud.show_toast("火点着了！冰里的东西醒了 · 守住这堆火", 2.4, Color(1.0, 0.7, 0.4))
	else:
		host.hud.show_toast("火重新点着了 · 别再让它被抢走", 2.0, Color(1.0, 0.7, 0.4))
	for m in f.statues:
		if is_instance_valid(m) and not (m as Monster).dead:
			(m as Monster).wake_statue()


func _spawn_taker(f: Campfire, lv: Level, lr: Array, diff: int) -> void:
	if lv != host.level or not is_instance_valid(f):
		return
	var away := (f.global_position - host.player.global_position).normalized() if host.player != null else Vector2.RIGHT
	if away == Vector2.ZERO:
		away = Vector2.RIGHT
	var at := lv.grid.nearest_walkable(f.position + away.rotated(randf_range(-1.0, 1.0)) * randf_range(6.0, 8.0) * MapGrid.TILE)
	var m := MonsterDefs.create(&"fire_taker")
	m.position = at
	m.set_meta(&"zone", lv.grid.zone_at(at))
	m.set_meta(&"block", MapGrid.cell_of(at) / MapGenerator.BLOCK)
	lv.actors.add_child(m)
	host._setup_mob(lv, m, lr, diff, host._loot_rng)
	lv.frost.add_statue(f, m)
	FxLib.dust_ring(host.combat.feedback, at, 8, 4.0, 40.0)
	if lv.frost.tutorial and not lv.frost.taker_hinted:
		lv.frost.taker_hinted = true
		host.hud.show_toast("取火人来了：它会把火装进灯笼拿走 · 先打它", 3.0, Color(1.0, 0.65, 0.4))

func _tick_frost(delta: float, pos: Vector2) -> void:
	var f := host.level.frost
	f.tick(delta, pos)
	_tick_frost_label(f)


func _tick_frost_label(f: Frost) -> void:
	if f.storm_off:
		host.hud.set_tide("", Color.WHITE)
		return
	match f.state:
		&"warn":
			host.hud.set_tide("暴风雪 %d 秒" % ceili(f.timer), Color(0.75, 0.9, 1.0))
		&"gust":
			host.hud.set_tide("起风了！躲好", Color(1.0, 1.0, 1.0))
		_:
			host.hud.set_tide("下一阵暴风雪 %d 秒" % ceili(f.timer) if f.timer < 10.0 else "", Color(0.7, 0.8, 0.9))
