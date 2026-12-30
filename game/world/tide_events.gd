extends RefCounted

const Level = preload("res://game/world/level.gd")

var host: World


func _init(world: World) -> void:
	host = world


func _tick_tide(pos: Vector2) -> void:
	var t := host.level.tide
	if t == null:
		if is_instance_valid(host.level.boss) and host.level.boss.has_method(&"tide_text"):
			var bl: Array = host.level.boss.call(&"tide_text")
			host.hud.set_tide(String(bl[0]), bl[1])
		elif host.level.front == null:
			host.hud.set_tide("")
		return
	var line: Array = t.hud_text()
	host.hud.set_tide(String(line[0]), line[1])
	var cell := MapGrid.cell_of(pos)
	if t.is_flooded() and t.drowns(cell):
		host.player.death_cause = "被潮水淹没"
		FxLib.splash(host.combat.feedback, pos, 1.4)
		host.player.life = 0.0
		host.player.die()
		return
	if t.is_mire(cell):
		host.player.apply_slow(MIRE_SLOW, 0.2)
		if _mire_toast <= 0.0:
			_mire_toast = 4.0
			host.hud.show_toast("浮桥陷在泥里 · 涨潮才浮起来", 1.8, Color(0.75, 0.7, 0.55))
	_mire_toast = maxf(_mire_toast - host.get_process_delta_time(), 0.0)
	if host.hud.auto_walking() and not t.has_cell(cell):
		for p in host.hud.auto_path_ahead(3):
			var pc := MapGrid.cell_of(p)
			if (t.is_warning() or t.is_flooded()) and t.drowns(pc):
				host.hud.stop_auto_walk()
				host.hud.show_toast("潮要来了 · 等退潮再过去", 1.8, Color(0.55, 0.85, 1.0))
				break
			if not t.is_flooded() and t.is_mire(pc):
				host.hud.stop_auto_walk()
				host.hud.show_toast("浮桥陷在泥里 · 等涨潮再过去", 1.8, Color(0.75, 0.7, 0.55))
				break
	if t.is_flooded() and RegionDefs.get_def(host.level.region).get("tide_waves", false):
		for i in t.links.size():
			if host.level.tide_waved.has(i) or t.links[i].pontoon:
				continue
			if pos.distance_to(t.links[i].center) <= WAVE_NEAR * MapGrid.TILE:
				host.level.tide_waved[i] = true
				_tide_wave(t.links[i])


const MIRE_SLOW := 0.85
const WAVE_NEAR := 6.0
var _mire_toast := 0.0


const RIDE_TOAST_MS := 1200
var _ride_toast_at := -10000

func _place_small_bells(lv: Level) -> void:
	var g := lv.grid
	var bl := MapGenerator.BLOCK
	var avoid: Array[Vector2i] = []
	for m in g.markers:
		avoid.append(m.cell)
	for i in range(1, g.route.size() - 1):
		var mid: Vector2i = g.route[i] * bl + Vector2i(bl / 2, bl / 2)
		var at := Vector2i(-1, -1)
		for r in 6:
			for dy in range( - r, r + 1):
				for dx in range( - r, r + 1):
					var c := mid + Vector2i(dx, dy)
					if at.x < 0 and (absi(dx) == r or absi(dy) == r) and g.walkable(c) and not lv.tide.has_cell(c)\
					and not MapBreakables._near(c, avoid, 1):
						at = c
			if at.x >= 0:
				break
		if at.x < 0:
			continue
		var b := TideBell.make(false)
		b.tide = lv.tide
		b.position = (MapGrid.center(at) + Vector2(0, MapGrid.TILE * 0.3)).round()
		g.add_breakable(b)
		lv.actors.add_child(b)
		lv.bells.append(b)


func _place_great_bells(lv: Level) -> Array[TideBell]:
	var out: Array[TideBell] = []
	for m in lv.grid.markers:
		if String(m.type) != "Bell":
			continue
		var b := TideBell.make(true)
		b.side = int(String(m.arg))
		b.position = (MapGrid.center(m.cell) + Vector2(0, MapGrid.TILE * 0.3)).round()
		lv.grid.add_breakable(b)
		lv.actors.add_child(b)
		lv.bells.append(b)
		out.append(b)
	return out


func _place_jellies(lv: Level, n: int, lr: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([lv.grid.seed, "jellies"])
	var pool: Array[Vector2i] = []
	for c: Vector2i in lv.tide.cells:
		if lv.grid.walkable(c):
			pool.append(c)
	MapGenerator._shuffle(pool, rng)
	var used: Array[Vector2i] = []
	for c in pool:
		if used.size() >= n:
			break
		if not MapBreakables._far(c, used, 4.0):
			continue
		var m := MonsterDefs.create(&"jellyfish")
		if m == null:
			return
		used.append(c)
		m.position = MapGrid.center(c)
		lv.actors.add_child(m)
		if not lr.is_empty():
			m.set_level(int(lr[0]))
		m.died.connect(host._on_monster_died)


func _tick_front(pos: Vector2) -> void:
	var f := host.level.front
	if f == null:
		return
	var c := MapGrid.cell_of(pos)
	var line: Array = f.hud_text(c)
	host.hud.set_tide(String(line[0]), line[1])
	if f.drowns(c):
		host.player.death_cause = "被潮头卷走"
		FxLib.splash(host.combat.feedback, pos, 1.4)
		host.player.life = 0.0
		host.player.die()


func _on_front_warned() -> void:
	host.combat.feedback.play(&"bell_toll", -6.0, 0.0)
	if host.player.dead or host.level.front == null:
		return
	if not host.level.front.safe.has(MapGrid.cell_of(host.player.global_position)):
		host.hud.show_toast("潮头要来了！站上盐垛", 1.8, Color(1.0, 0.55, 0.35))
		if host.hud.auto_walking():
			host.hud.stop_auto_walk()


func _on_front_swept() -> void:
	host.combat.feedback.play(&"sluice_open", -6.0, 0.05)


func _on_ride_refused(skill_name: String) -> void:
	var now := Time.get_ticks_msec()
	if now - _ride_toast_at < RIDE_TOAST_MS:
		return
	_ride_toast_at = now
	host.hud.show_toast("船上不能用「%s」" % skill_name, 1.4, Color(1.0, 0.75, 0.5))


func _tide_wave(link: Dictionary) -> void:
	var cs: Array = link.cells
	var n := 2 + mini(host.level.route_i / 3, 2)
	var lr := RegionDefs.level_range(host.level.region, host._session.tier())
	host.combat.feedback.play(&"water_splash", -2.0, 0.1)
	for k in n:
		var c: Vector2i = cs[host._loot_rng.randi() % cs.size()]
		FxLib.splash(host.combat.feedback, MapGrid.center(c), 1.2)
		host._ambush(&"tide_drowned", MapGrid.center(c), false, lr)
	host.hud.show_toast("水里有东西爬出来了！", 1.4, Color(0.55, 0.85, 1.0))

const STAKE_GAP := Vector2(30, 0)
func _place_stakes(lv: Level) -> void:
	var g := lv.grid
	for i in range(1, g.route.size() - 1):
		var s := BoundStake.new()
		s.position = host._dry_spot(lv, host._block_spot(g, g.route[i]) + STAKE_GAP)
		s.setup(2 + i / 2, g.start)
		lv.actors.add_child(s)
		lv.stakes.append(s)
		s.freed.connect(_on_stake_freed)
		s.drowned.connect(_on_stake_drowned)
	var e := host._place_object(lv, "stake_empty", host._dry_spot(lv, host._block_spot(g, g.route[-1]) + STAKE_GAP))
	if host._session.quests.flag("causeway_end"):
		e.use()
	_stake_line(lv)


func _stake_line(lv: Level) -> void:
	if lv.tide == null or lv.stakes.is_empty():
		return
	var saved := lv.stakes.filter( func(s): return s.state == "freed").size()
	lv.tide.extra = "救下 %d / %d 人" % [saved, lv.stakes.size()]


func _on_stake_freed(_s: BoundStake) -> void:
	host.combat.feedback.play(&"coffin_open", -10.0, 0.1)
	host.hud.show_toast("解开了 · 他往岸上跑了", 1.6, Color(0.6, 1.0, 0.6))
	_stake_line(host.level)
	var saved := host.level.stakes.filter( func(s): return s.state == "freed").size()
	if host._session.tier() == 0:
		var p := host._session.progress()
		p["causeway_saved"] = maxi(int(p.get("causeway_saved", 0)), saved)


func _on_stake_drowned(_s: BoundStake) -> void:
	host.hud.show_toast("木桩上的人没撑住……", 1.8, Color(0.6, 0.75, 0.9))
	_stake_line(host.level)

func _on_cabin_opened(cab: Cabin) -> void:
	var lr := RegionDefs.level_range(host.level.region, host._session.tier())
	host.combat.feedback.play(&"water_splash", -4.0, 0.1)
	for k in 3 + mini(host.level.route_i / 3, 2):
		host._ambush(&"tide_drowned", MapGrid.center(cab.cells_in[k % cab.cells_in.size()]), false, lr)
	host.hud.show_toast("船舱里有人！", 1.4, Color(0.55, 0.85, 1.0))


func _place_stranded(lv: Level, lr: Array) -> void:
	var st: Array = RegionDefs.get_def(lv.region).stranded
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([lv.grid.seed, "stranded"])
	var pool: Array[Vector2i] = []
	for c: Vector2i in lv.tide.cells:
		if lv.tide.drowns(c) and lv.grid.walkable(c):
			pool.append(c)
	MapGenerator._shuffle(pool, rng)
	var used: Array[Vector2i] = []
	for c in pool:
		if used.size() >= int(st[1]):
			break
		if not MapBreakables._far(c, used, 3.0):
			continue
		var m := MonsterDefs.create(StringName(st[0]))
		if m == null:
			return
		used.append(c)
		m.position = MapGrid.center(c)
		lv.actors.add_child(m)
		m.strand()
		if not lr.is_empty():
			m.set_level(int(lr[0]))
		m.died.connect(host._on_monster_died)


func _place_stranded_chest(lv: Level) -> void:
	var links: Array = lv.tide.links
	if links.is_empty():
		return
	var pick: Dictionary = links[-1]
	for l: Dictionary in links:
		if l.pontoon:
			continue
		if not (l.blocks[0] in lv.grid.route and l.blocks[1] in lv.grid.route):
			pick = l
			break
	var best := Vector2i(-1, -1)
	var best_d := INF
	for c: Vector2i in pick.cells:
		if not lv.tide.drowns(c) or not lv.grid.walkable(c):
			continue
		var d := MapGrid.center(c).distance_to(pick.center)
		if d < best_d:
			best_d = d
			best = c
	if best.x < 0:
		return
	var out: Array[Breakable] = []
	MapBreakables._put(lv.grid, MapProps.catalog(lv.grid.tiles), &"chest", best, lv.actors, out)


func _on_tide_warned() -> void:
	host.combat.feedback.play(&"bell_toll", -6.0, 0.0)
	if host.level.tide.teaching:
		host.hud.show_toast("潮要来了！湿沙上涨潮会淹死，快站到干的地方", 3.0, Color(1.0, 0.55, 0.35))
	elif not host.player.dead and host.level.tide.drowns(MapGrid.cell_of(host.player.global_position)):
		host.hud.show_toast("潮要来了！离开低处", 1.6, Color(1.0, 0.55, 0.35))


func _on_tide_flooded() -> void:
	host.combat.feedback.play(&"sluice_open", -8.0, 0.05)
	host.level.tide_waved.clear()
	for s in host.level.stakes:
		s.flood()


func _on_tide_ebbed() -> void:
	host.combat.feedback.play(&"water_jet", -12.0, 0.1)
	for b in host.level.bells:
		if not b.big:
			b.rearm()
