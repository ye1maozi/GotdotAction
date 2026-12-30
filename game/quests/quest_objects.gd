extends RefCounted

const Level = preload("res://game/world/level.gd")

var host: World


func _init(world: World) -> void:
	host = world


func _spawn_quest_things(lv: Level, lr: Array, rng: RandomNumberGenerator) -> void:
	if host._session.hero.is_empty():
		return
	var g := lv.grid
	var def := RegionDefs.get_def(lv.region)
	if def.get("quest", &"") == &"notes" and not host._session.quests.done(&"notes") and host._session.quests.item_count("notes") == 0:
		for m in g.markers:
			if String(m.type) == "Quest":
				var it := QuestItem.new("notes")
				it.position = MapGrid.center(m.cell)
				lv.loot.add_child(it)
				break
	if def.has("sigil_guards") and not host._session.quests.done(&"sigil"):
		var got: Dictionary = host._session.quests.items().get("sigil_got", {})
		var need := int(def.sigil_guards) - int(got.get(String(lv.region), 0))
		var base := 0
		for r in RegionDefs.ORDER:
			if r == lv.region:
				break
			base += int(RegionDefs.get_def(r).get("sigil_guards", 0))
		var start := Vector2(MapGrid.cell_of(g.start))
		var cands: Array = g.markers.filter( func(m): return String(m.type) in ["Spawn", "Elite"])
		cands.sort_custom( func(a, b): return Vector2(a.cell).distance_to(start) > Vector2(b.cell).distance_to(start))
		var spots: Array[Vector2i] = []
		for m in cands:
			if spots.size() >= need:
				break
			if spots.all( func(c): return Vector2(c).distance_to(Vector2(m.cell)) >= World.SIGIL_GUARD_GAP):
				spots.append(m.cell)
		for i in spots.size():
			var at := MapGrid.center(spots[i])
			var guard := MonsterDefs.create(&"nun_matron")
			guard.position = at
			lv.actors.add_child(guard)
			if not lr.is_empty():
				guard.set_level(int(lr[1]) + World.ELITE_LEVEL_BONUS)
			guard.affixes.assign(World.SIGIL_GUARDS[(base + int(def.sigil_guards) - need + i) % World.SIGIL_GUARDS.size()])
			MonsterAffixes.apply(guard)
			guard.ensure_ring()
			guard.set_meta(&"sigil", String(lv.region))
			guard.add_to_group(&"quest_targets")
			guard.died.connect(host._on_monster_died)
			for k in 2:
				var z := MonsterDefs.create(&"zealot")
				z.position = g.nearest_walkable(at + Vector2.from_angle(rng.randf() * TAU) * 24.0)
				lv.actors.add_child(z)
				if not lr.is_empty():
					z.set_level(rng.randi_range(int(lr[0]), int(lr[1])))
				z.died.connect(host._on_monster_died)
	_spawn_quest_objects(lv)

	if World.SLUICE_GUARDS.has(lv.region):
		var sg: Array = World.SLUICE_GUARDS[lv.region]
		for o in lv.quest_objects:
			if is_instance_valid(o) and o.kind in ["sluice", "damper"] and not o.used:
				_spawn_sluice_guard(lv, lr, rng, sg, o.global_position)


func _spawn_quest_objects(lv: Level) -> void:
	var g := lv.grid
	match lv.region:
		&"tusk_den":
			if not host._session.quests.done(&"tusk") and host._session.quests.item_count("ring") == 0 and is_instance_valid(lv.boss):
				_place_object(lv, "corpse_villager", g.nearest_walkable(lv.boss.arena_center - lv.position + Vector2(-70, 50)))
		&"imp_burrow":
			if not host._session.quests.flag("apprentice"):
				_place_object(lv, "cage", host._spot_near_great(g, Vector2(-56, 0)))
		&"robber_tunnel":
			if not host._session.quests.done(&"ledger") and host._session.quests.item_count("ledger") == 0:
				_place_object(lv, "corpse_robber", host._spot_near_great(g, Vector2(-56, 8)))
		&"old_tomb_1":
			if not host._session.quests.done(&"oath") and host._session.quests.item_count("oath_sword") == 0:
				_place_object(lv, "remains_captain", host._spot_far(g, Vector2(40, 0)))
		&"old_tomb_2":
			if (host._session.quests.item_count("ledger") > 0 or host._session.quests.done(&"ledger")) and not host._session.quests.has_page(1):
				_place_object(lv, "sealed_coffin", host._spot_near_great(g, Vector2(64, 0)))
		&"sunken_chapel":
			if not host._session.quests.flag("nun") or not host._session.quests.has_page(0):
				_place_object(lv, "corpse_nun", host._spot_near_great(g, Vector2(-56, 8)))
		&"bell_tower_3":
			var at := host._spot_near_great(g, Vector2(0, -56))
			if not host._session.quests.flag("bell"):
				_place_object(lv, "bell", at)
			else:
				var o := _place_object(lv, "bell", at)
				o.use()
				if not host._session.quests.has_page(2):
					_place_page(lv, 2, at + Vector2(24, 12))
		&"monastery_2":
			if not host._session.quests.has_page(3):
				_place_page(lv, 3, host._spot_far(g, Vector2(0, 0)))

		&"old_sluice":
			var base: Vector2 = lv.boss.arena_center if is_instance_valid(lv.boss) else host._spot_far(g, Vector2.ZERO)
			_place_sluice(lv, 1, g.nearest_walkable(base + Vector2(5.0, -3.0) * MapGrid.TILE))
		&"canal_ward":
			_place_sluice(lv, 2, host._spot_far(g, Vector2(40, 0)))
		&"royal_drains":
			_place_sluice(lv, 3, host._spot_far(g, Vector2(40, 0)))
		&"inner_city":
			var o := _place_object(lv, "archive_chest", host._spot_far(g, Vector2(40, 0)))
			if host._session.quests.item_count("royal_writ") > 0:
				o.use()
		&"wreck_yard":
			var o := _place_object(lv, "sunk_crate", host._spot_near_great(g, Vector2(-56, 8)))
			if host._session.quests.item_count("family_box") > 0:
				o.use()
		&"ice_cellar":
			var o := _place_object(lv, "ice_block", host._spot_near_great(g, Vector2(-56, 0)))
			if host._session.quests.flag("biao"):
				o.use()
		&"royal_library":
			var o := _place_object(lv, "annals_stand", host._spot_near_great(g, Vector2(64, 0)))
			if host._session.quests.item_count("annals") > 0:
				o.use()

		&"xuantie":
			if host._session.quests.state(&"lot_day") != "" and not host._session.quests.done(&"furnace_lord"):
				_place_object(lv, "tuck_clothes", g.nearest_walkable(MapGrid.center(Vector2i(27, 25)))).use()
		&"old_mine":
			var o := _place_object(lv, "tag_wall", host._spot_far(g, Vector2(40, 0)))
			if host._session.quests.item_count("copper_tag") > 0:
				o.use()
		&"foundry_hall":
			var spots := host._spots_apart(g, 3)
			for i in spots.size():
				var o := _place_object(lv, "damper", spots[i])
				o.set_meta(&"n", i + 1)
				if host._session.quests.flag("damper_%d" % (i + 1)):
					o.use()
		&"tag_vault":
			var o := _place_object(lv, "brother_remains", host._spot_near_great(g, Vector2(-56, 8)))
			if host._session.quests.item_count("brother_lamp") > 0:
				o.use()
		&"obsidian_cave":
			var o := _place_object(lv, "singing_obsidian", host._spot_near_great(g, Vector2(64, 0)))
			if host._session.quests.flag("obsidian_song"):
				o.use()
		&"slag_sea":
			var o := _place_object(lv, "old_dog", host._spot_far(g, Vector2(40, 0)))
			if host._session.quests.flag("dog"):
				o.use()

		&"whisper_hall":
			var spots := host._spots_apart(g, 3)
			for i in spots.size():
				var o := _place_object(lv, "stele", spots[i])
				o.set_meta(&"n", i + 1)
				if host._session.quests.flag("stele_%d" % (i + 1)):
					o.use()
		&"gate_front":
			var o := _place_object(lv, "gate_wheel", host._spot_far(g, Vector2(40, 0)))
			if host._session.quests.flag("gate_wheel"):
				o.use()
		&"watcher_tomb":
			var o := _place_object(lv, "roster_stand", host._spot_near_great(g, Vector2(64, 0)))
			if host._session.quests.item_count("roster") > 0:
				o.use()

		&"pier_docks":
			var o := _place_object(lv, "notice_board", _dry_spot(lv, host._spot_far(g, Vector2(40, 0))))
			if host._session.quests.item_count("lot_list") > 0:
				o.use()
		&"fish_market":
			var o := _place_object(lv, "ledger_desk", _dry_spot(lv, host._spot_far(g, Vector2(40, 0))))
			if host._session.quests.item_count("tide_roll") > 0:
				o.use()
		&"causeway":
			host._place_stakes(lv)
			if not g.forks.is_empty():
				var hs := _place_object(lv, "stake_strip", _dry_spot(lv, host._block_spot(g, g.forks[0]) + Vector2(30, 0)))
				if host._session.quests.item_count("cloth_strip") > 0 or host._session.quests.done(&"cloth_strip"):
					hs.use()
		&"seabed_city":
			var mid: Vector2i = g.route[g.route.size() / 2]
			var o := _place_object(lv, "name_stele", _dry_spot(lv, host._block_spot(g, mid)))
			if host._session.quests.flag("old_stele"):
				o.use()

		&"frozen_lake":
			if host._session.quests.item_count("guide_bell") == 0 and not host._session.quests.done(&"guide_bell"):
				var it := QuestItem.new("guide_bell")
				it.position = g.nearest_walkable(host._block_spot(g, g.route[mini(1, g.route.size() - 1)]) + Vector2(40, 18))
				lv.loot.add_child(it)
		&"ice_cave":
			var sp: Array = lv.get_meta(&"cave_springs", [])
			if not sp.is_empty() and host._session.quests.item_count("snare") == 0 and not host._session.quests.done(&"snare"):
				var it := QuestItem.new("snare")
				it.position = g.nearest_walkable(sp[sp.size() / 2] + Vector2(34, 10))
				lv.loot.add_child(it)
		&"kiln_slope":
			var o := _place_object(lv, "empty_kiln", host._spot_far(g, Vector2(40, 0)))
			if host._session.quests.flag("kiln_empty") or host._session.quests.item_count("kiln_fire") > 0 or host._session.quests.done(&"embers"):
				o.use()
		&"manor_3":
			var o := _place_object(lv, "hidden_nook", _dry_spot(lv, host._block_spot(g, g.route[-1])))
			if host._session.quests.item_count("shuttle") > 0 or host._session.quests.done(&"older_city"):
				o.use()

	for chain: StringName in QuestDefs.PART_CHAINS:
		var c: Dictionary = QuestDefs.PART_CHAINS[chain]
		for i in (c.list as Array).size():
			if c.list[i].region == lv.region and not host._session.quests.has_part(chain, i):
				var it := QuestItem.new(String(c.item))
				it.set_meta(&"chain", chain)
				it.set_meta(&"part", i)
				it.position = host._part_spot(lv, String(c.list[i].get("spot", "")))
				lv.loot.add_child(it)

	if QuestDefs.BOTTLES.has(lv.region) and lv.tide != null and not host._session.quests.flag("bottle_" + String(lv.region)) and not lv.tide.links.is_empty():
		var link: Dictionary = lv.tide.links[lv.tide.links.size() / 2]
		var cs: Array = link.cells
		var bt := QuestItem.new("bottle")
		bt.set_meta(&"region", String(lv.region))
		bt.position = MapGrid.center(cs[cs.size() / 2])
		lv.loot.add_child(bt)
	if lv.region == &"lighthouse_2" and host._session.quests.item_count("keeper_log") == 0 and not host._session.quests.done(&"keeper_log"):
		var lg := QuestItem.new("keeper_log")
		lg.position = host._spot_nth(g, 0)
		lv.loot.add_child(lg)

	for i in QuestDefs.LETTERS.size():
		if QuestDefs.LETTERS[i].region == lv.region and not host._session.quests.has_letter(i):
			var it := QuestItem.new("letter")
			it.set_meta(&"letter", i)
			it.position = host._spot_nth(g, 1)
			lv.loot.add_child(it)


func _dry_spot(lv: Level, at: Vector2) -> Vector2:
	if lv.tide == null or not lv.tide.has_cell(MapGrid.cell_of(at)):
		return at
	var c0 := MapGrid.cell_of(at)
	for r in range(1, 12):
		for y in range( - r, r + 1):
			for x in range( - r, r + 1):
				var c := c0 + Vector2i(x, y)
				if (absi(x) == r or absi(y) == r) and lv.grid.walkable(c) and not lv.tide.has_cell(c):
					return MapGrid.center(c)
	return at


func _place_sluice(lv: Level, n: int, at: Vector2) -> void:
	var o := _place_object(lv, "sluice", at)
	o.set_meta(&"n", n)
	if host._session.quests.flag("sluice_%d" % n):
		o.use()


func _spawn_sluice_guard(lv: Level, lr: Array, rng: RandomNumberGenerator, sg: Array, at: Vector2) -> void:
	var g := lv.grid
	var guard := MonsterDefs.create(sg[0])
	guard.position = g.nearest_walkable(at + Vector2(-32, 32))
	lv.actors.add_child(guard)
	if not lr.is_empty():
		guard.set_level(int(lr[1]) + World.ELITE_LEVEL_BONUS)
	guard.affixes.assign([&"tough"])
	MonsterAffixes.apply(guard)
	guard.ensure_ring()
	guard.add_to_group(&"quest_targets")
	guard.died.connect(host._on_monster_died)
	for k in int(sg[2]):
		var f := MonsterDefs.create(sg[1])
		f.position = g.nearest_walkable(at + Vector2.from_angle(rng.randf() * TAU) * 40.0)
		lv.actors.add_child(f)
		if not lr.is_empty():
			f.set_level(rng.randi_range(int(lr[0]), int(lr[1])))
		f.died.connect(host._on_monster_died)


func _place_object(lv: Level, kind: String, at: Vector2) -> QuestObject:
	var o := QuestObject.new(kind)
	o.position = at
	lv.actors.add_child(o)
	lv.quest_objects.append(o)
	return o


func _place_page(lv: Level, page: int, at: Vector2, fly := false) -> void:
	var it := QuestItem.new("diary")
	it.set_meta(&"page", page)
	it.position = lv.grid.nearest_walkable(at)
	if fly:
		it.fly_to = host.player
	lv.loot.add_child(it)

func _check_quest_objects() -> void:
	for o in host.level.quest_objects:
		if not is_instance_valid(o) or o.used or o.get_parent() != host.level.actors or o.is_queued_for_deletion():
			continue
		if o.global_position.distance_to(host.player.global_position) > QuestObject.RANGE:
			continue
		var locked := _object_locked(o)
		if locked != "":
			if Time.get_ticks_msec() > host._locked_toast_ms:
				host._locked_toast_ms = Time.get_ticks_msec() + 4000
				host.hud.show_toast(locked, 2.2)
			continue
		o.use()
		var at := o.global_position + Vector2(18, 10)
		match o.kind:
			"corpse_villager":
				_drop_quest_item("ring", at)
			"corpse_robber":
				_drop_quest_item("ledger", at)
			"remains_captain":
				_drop_quest_item("oath_sword", at)
			"corpse_nun":
				host._session.quests.set_flag("nun")
				host.hud.show_toast("安娜修女靠在祭坛边，怀里紧紧抱着几页纸", 2.6)
				_place_page(host.level, 0, at, true)
			"sealed_coffin":
				FxLib.dust(host.combat.feedback, o.global_position, 12, 14.0)
				host.combat.feedback.play(&"coffin_open", -2.0)
				host.hud.show_toast("石棺的盖子被撬开了：里面除了骨头，还有一页纸", 2.6)
				_place_page(host.level, 1, at, true)
				host.drop_loot(host._session.loot.roll("relic", host._area_level(), host._mf(), host._loot_rng), o.global_position)
			"cage":
				host._session.quests.set_flag("apprentice")
				FxLib.dust(host.combat.feedback, o.global_position, 10, 12.0)
				host.combat.feedback.play(&"cage_break", -2.0)
				host.hud.show_toast("笼子砸开了 · 提姆一溜烟跑回村去了", 2.6)
			"bell":
				host._session.quests.set_flag("bell")
				host.combat.feedback.play(&"bell_toll", 0.0, 0.0)
				host.combat.feedback.shake(0.4)
				var t: Dictionary = QuestDefs.BELL_PHANTOM
				var page_at := at
				host.after_delay(0.8, func():
					if host._session.quests.auto_mode() or host._popup != null:
						_place_page(host.level, 2, page_at, true)
						return
					host.open_dialog(t.who, t.role, t.lines, "", t.color, func(_c): _place_page(host.level, 2, page_at, true)), host.level)
			"sluice":
				_open_sluice(int(o.get_meta(&"n", 1)))
			"archive_chest":
				host.combat.feedback.play(&"coffin_open", -2.0)
				_drop_quest_item("royal_writ", at)
			"sunk_crate":
				FxLib.splash(host.combat.feedback, o.global_position, 1.0)
				host.combat.feedback.play(&"coffin_open", -2.0)
				_drop_quest_item("family_box", at)
			"ice_block":
				host._session.quests.set_flag("biao")
				host.combat.feedback.play(&"cage_break", -2.0)
				FxLib.sparks(host.combat.feedback, o.global_position + Vector2(0, -16), Vector2.UP, 12, PI)
				host.hud.show_toast("冰裂开了 · 小鳔打着哆嗦，一溜烟跑回断桥渡去了", 2.6)
			"annals_stand":
				_drop_quest_item("annals", at)
			"tag_wall":
				host.combat.feedback.play(&"coffin_open", -4.0)
				_drop_quest_item("copper_tag", at)
			"damper":
				_open_damper(int(o.get_meta(&"n", 1)))
			"brother_remains":
				_drop_quest_item("brother_lamp", at)
			"singing_obsidian":
				host._session.quests.set_flag("obsidian_song")
				host.combat.feedback.play(&"bell_toll", -10.0, 0.0)
				host.hud.show_toast("风吹过黑曜石：没有词，只有一个调子，一直往下走", 3.0)
			"old_dog":
				host._session.quests.set_flag("dog")
				host.combat.feedback.play(&"quest_new", -6.0, 0.0)
				host.hud.show_toast("老狗闻了闻绳子，慢慢站了起来 · 它自己往悬铁镇走了", 2.8)
			"stele":
				var sn := int(o.get_meta(&"n", 1))
				host._session.quests.set_flag("stele_%d" % sn)
				host._session.quests.add_item("stele")
				host.combat.feedback.play(&"coffin_open", -8.0)
				if host._session.quests.auto_mode():
					host.hud.show_toast("读完了第 %d 块碑（%d/3）" % [sn, host._session.quests.item_count("stele")], 2.2)
				else:
					host.open_dialog("碑文", "第 %d 块" % sn, QuestDefs.STELES[sn - 1], "", Color(0.3, 0.26, 0.42))
			"gate_wheel":
				host._session.quests.set_flag("gate_wheel")
				host.combat.feedback.play(&"sluice_open", -3.0, 0.0)
				host.combat.feedback.shake(0.6)
				host.hud.show_toast("轮盘转到底了 · 低语小了一点", 2.6)
			"roster_stand":
				_drop_quest_item("roster", at)
			"notice_board":
				host.combat.feedback.play(&"coffin_open", -8.0)
				_drop_quest_item("lot_list", at)
			"ledger_desk":
				_drop_quest_item("tide_roll", at)
			"empty_kiln":
				host._session.quests.set_flag("kiln_empty")
				host.combat.feedback.play(&"fire_whoosh", -10.0, 0.0)
				host.hud.show_toast("窑口是空的 · 雪地上一串脚印和灯笼光，往冻河那边去了", 3.0, Color(1.0, 0.7, 0.4))
			"stake_empty":
				host._session.quests.set_flag("causeway_end")
				host.combat.feedback.play(&"bell_toll", -10.0, 0.0)
				host.open_dialog("最后一根木桩", "长堤尽头", QuestDefs.EMPTY_STAKE, "", Color(0.3, 0.36, 0.42))
			"stake_strip":
				_drop_quest_item("cloth_strip", at)
			"name_stele":
				host._session.quests.set_flag("old_stele")
				host.open_dialog("老名碑", "海床老城", QuestDefs.OLD_STELE, "", Color(0.32, 0.38, 0.36))
			"hidden_nook":
				_drop_quest_item("shuttle", at)
				host.open_dialog("暗格", "城主府书房", QuestDefs.HIDDEN_NOOK, "", Color(0.4, 0.3, 0.26))
			"shelter_window":
				host._session.quests.set_flag("shelter_window")
				host.combat.feedback.play(&"freeze", -8.0, 0.0)
				host.open_dialog("避风屋", "半山雪坳", QuestDefs.WINDOW_SCENE, "", Color(0.32, 0.36, 0.46))
			"hunter_cabin":
				host._session.quests.set_flag("cabin_open")
				host.combat.feedback.play(&"coffin_open", -6.0, 0.0)
				_drop_quest_item("cabin_firewood", at)
				host.open_dialog("猎人小屋", "风口", QuestDefs.CABIN_INSIDE, "", Color(0.4, 0.32, 0.24))
		host._quest_update()


func _object_locked(o: QuestObject) -> String:
	match o.kind:
		"sluice":
			if host._session.quests.item_count("sluice_key") == 0:
				return "闸门锁着 · 要有闸钥匙才转得动"
		"damper":
			if host._session.quests.state(&"lot_day") == "":
				return "风门上了炉长的锁 · " + host._main_step_text(&"lot_day")
		"old_dog":
			if host._session.quests.state(&"stubborn_dog") != "active":
				return "一条老狗趴在这里，怎么叫都不动 · 也许镇上有人认识它"
		"ice_person":
			return "冰里的人还活着 · 把旁边那堆火点着、守住，冰就化了"
		"hunter_cabin":
			if not host._session.quests.flag("cabin_thaw"):
				return "门整个冻在冰里，推不动 · 在门边那堆火点着、守住，冰就化了"
	return ""


func _open_damper(n: int) -> void:
	host._session.quests.set_flag("damper_%d" % n)
	host._session.quests.add_item("damper")
	host.combat.feedback.play(&"damper_open", 0.0, 0.0)
	host.combat.feedback.shake(0.8)
	host.combat.feedback.flash(Color(1.0, 0.5, 0.15), 0.2)
	host.hud.show_toast("第 %d 道风门打开了 · 风灌进炉心（%d/3）" % [n, host._session.quests.item_count("damper")], 3.0)


func _open_sluice(n: int) -> void:
	host._session.quests.set_flag("sluice_%d" % n)
	host._session.quests.add_item("sluice")
	host.combat.feedback.play(&"sluice_open", 0.0, 0.0)
	host.combat.feedback.shake(1.0)
	host.combat.feedback.flash(Color(0.35, 0.6, 0.7), 0.25)
	if host.level.painter != null:
		host.level.painter.dim_water()
	host.hud.show_toast("第 %d 道水闸打开了 · 远处传来轰隆的水声（%d/3）" % [n, host._session.quests.item_count("sluice")], 3.0)


func _drop_quest_item(kind: String, at: Vector2, owner: World.Level = null) -> void:
	if owner == null:
		owner = host.level
	var it := QuestItem.new(kind)
	var bounds := owner.grid.size_px() - Vector2.ONE
	it.position = owner.grid.nearest_walkable((at - owner.position).clamp(Vector2.ZERO, bounds))
	if owner == host.level:
		it.fly_to = host.player
	owner.loot.add_child(it)
	var info: Dictionary = QuestDefs.ITEMS.get(kind, {})
	if String(info.get("toast", "")) != "":
		host.hud.show_toast(String(info.toast), 2.4)
