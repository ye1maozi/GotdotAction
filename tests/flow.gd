extends Node

var main
var world: World
# Keep the same assertions and seeds for both engines. Only adapt their call signatures.
var legacy := not ResourceLoader.exists("res://game/core/character_session.gd")
var _items: Variant = Items
var _active: Variant:
	get: return null if legacy else SaveManager.get("session")
var quest_api: Variant:
	get:
		if legacy:
			return Quests
		return _active.quests


func _slot_at(index: int) -> String:
	var api: Variant = SkillSlots
	if "baseline" in OS.get_cmdline_user_args():
		return api.at(index)
	return api.at(SaveManager.get("session"), index)


func _inventory() -> Dictionary:
	return _items.state() if legacy else _active.inventory()


func _count_material(id: String) -> int:
	return _items.material_count(id) if legacy else _active.material_count(id)


func _give_material(id: String, n: int, to: Variant = null) -> void:
	if legacy or to != null:
		_items.add_material(id, n, to)
	else:
		_active.add_material(id, n)


func _socket(item: Dictionary, rune: String) -> bool:
	return _items.socket(item, rune) if legacy else _items.socket(item, rune, _inventory(), _active.class_id())


func _stats(equipped: Dictionary, level: int) -> StatBlock:
	var stats: Variant = StatBlock
	return stats.compute(equipped, level) if legacy else stats.compute_for(_active, equipped, level)


func _ready() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("Kit-Campaign-Test-"):
		push_error("Use tests/campaign.ps1 with an isolated profile.")
		get_tree().quit(1)
		return
	run.call_deferred()


func frames(count := 3) -> void:
	for _i in count:
		await get_tree().process_frame


func shot(label: String) -> void:
	await frames()
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://%s.png" % label)
	print("CHECK ", label)


func check(ok: bool, msg: String) -> void:
	if not ok:
		push_error(msg)
		get_tree().quit(1)


func click(root: Control, title: String) -> void:
	for b in root.find_children("*", "Button", true, false):
		if b.text == title and b.is_visible_in_tree() and not b.disabled:
			b.pressed.emit()
			return
	check(false, "Missing button " + title)


func key(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	await frames()
	var release := ev.duplicate() as InputEventKey
	release.pressed = false
	Input.parse_input_event(release)
	await frames()


func run() -> void:
	main = load("res://game/main/main.tscn").instantiate()
	main.process_mode = PROCESS_MODE_PAUSABLE
	add_child(main)
	if "crypt" in OS.get_cmdline_user_args():
		var hero := SaveManager.make_character("Crypt challenger", "mage")
		hero.intro_done = true
		hero.level = 12
		main._enter(hero, false)
		world = main._screen
		await watch_crypt_challenge()
		await finish()
		return
	if "map-view" in OS.get_cmdline_user_args():
		var hero := SaveManager.make_character("Map view", "mage")
		hero.intro_done = true
		main._enter(hero, false)
		world = main._screen
		await seamless_route()
		await death_keeps_fog()
		await surface_shortcuts()
		await fog_autosave()
		await legacy_surface_fog()
		await finish()
		return
	await shot("01_title")
	click(main._screen, "开始游戏")
	await frames()
	for cls in ["mage", "necro", "berserker"]:
		var select: CharSelect = main._screen
		click(select, "+ 新建角色")
		await frames()
		select._heroes[cls].root.pressed.emit()
		await shot("02_" + cls)
		click(select, "进入游戏")
		await frames()
		world = main._screen
		check(world._popup is IntroNarration and SaveManager.current["class"] == cls, "Creation " + cls)
		world._popup._finish()
		await frames(62)
		check(world._intro._left == 6, "Intro spawn")
		var definitions := SkillDefs.all_ids(true, cls)
		for id in definitions:
			check(not SkillDefs.info(id).is_empty(), "Missing skill data " + id)
			if not SkillDefs.is_passive(id):
				var skill := world.player.skill(id)
				check(skill != null and skill.id == id, "Missing skill script " + id)
			if id == "attack":
				check(world.hud.attack_btn.label == SkillDefs.display_name(id), "Basic attack uses its text label")
			else:
				check(Skill.icon_for(id) != null, "Missing skill icon " + id)
		print("CHECK Skills ", cls, " definitions=", definitions.size(), " active=", world.player.skills.size())
		await shot("03_" + cls)
		if "maps" in OS.get_cmdline_user_args():
			await maps()
			return
		seed(48271)
		Items.rng().seed = 48271
		Input.action_press("attack")
		for n in 1650:
			if not world.in_intro_fight():
				break
			await get_tree().process_frame
		Input.action_release("attack")
		print("Fight ", cls, " done=", SaveManager.current.intro_done)
		check(SaveManager.current.intro_done, "Intro battle " + cls)
		for n in 1500:
			if world._popup is DialogBox:
				break
			await get_tree().process_frame
		check(world._popup is DialogBox, "Lia not found for %s at %s, popup=%s" % [cls, world.player.position, world._popup])
		await shot("04_" + cls)
		var d: DialogBox = world._popup
		for i in 6:
			if world._popup == null or not d._speaking:
				break
			d._show_end()
		if world._popup is DialogBox:
			world._popup.finished.emit("离开")
		await frames()
		print("Quest ", quest_api.current(), " ", SaveManager.progress().get("quests"))
		if cls == "mage":
			await adventure()
		await key(KEY_ESCAPE)
		check(world._popup is PauseMenu, "Pause shortcut")
		world._popup.to_char_select.emit()
		await frames(5)
		check(main._screen is CharSelect, "Return to selection")
	SaveManager.reload()
	var saved := SaveManager.list_characters()
	check(saved.size() == 3, "Save count")
	for entry: Dictionary in saved:
		if entry["class"] == "mage":
			check(entry.skills.size() > 0 and entry.progress["0"].quests.tusk == "done", "Persist progression")
	main.show_select()
	await frames()
	click(main._screen, "进入游戏")
	await frames()
	world = main._screen
	check(world.level.region == &"town" and world._intro == null and SaveManager.current.intro_done, "Resume")
	await shot("09_resume")
	await ending()
	await finish()


func adventure() -> void:
	check_content()
	gear_snapshot()
	rules_snapshot()
	if not "baseline" in OS.get_cmdline_user_args():
		load("res://tests/game_rules.gd").run(world.player, check)
	await key(KEY_B)
	check(world._popup is InventoryScreen, "Inventory")
	var gear := _inventory()
	var weapon: Dictionary = gear.equipped.weapon
	world._popup._unequip("weapon")
	check(gear.backpack.has(weapon), "Unequip")
	world._popup._equip(weapon)
	check(gear.equipped.weapon == weapon, "Re-equip")
	await shot("05_inventory")
	await key(KEY_ESCAPE)
	await key(KEY_N)
	check(world._popup is SkillScreen, "Skills")
	var skills := world._popup as SkillScreen
	skills._add_point()
	check(skills.points_of(skills._sel) == 1 and _slot_at(1) == skills._sel, "Learn and slot a spell")
	await frames(140)
	await shot("06_skills")
	skills._place(0, skills._sel)
	check(_slot_at(0) == skills._sel and _slot_at(1) == "", "Replace attack")
	skills._place(1, skills._sel)
	check(_slot_at(0) == SkillDefs.basic_id(String(SaveManager.current["class"])) and _slot_at(1) == skills._sel, "Restore basic")
	await key(KEY_ESCAPE)
	await interfaces()
	gear_checks()
	for facility in [&"merchant", &"stash", &"alchemy", &"gamble", &"waypoint"]:
		world.open_facility(facility)
		await frames()
		check(world._popup is UiScreen or world._popup is WaypointList, "Facility " + facility)
		if facility == &"merchant":
			var old_gold := int(SaveManager.current.gold)
			var count := int(SaveManager.current.potions)
			SaveManager.current.gold = old_gold + world._popup.potion_price()
			world._popup._buy_potions(1)
			check(SaveManager.current.gold == old_gold and SaveManager.current.potions == count + 1, "Merchant payment")
		if facility == &"gamble":
			var old_count: int = gear.backpack.size()
			var initial_gold := int(SaveManager.current.gold)
			var free: int = world._popup._free()
			if free == 0:
				SaveManager.current.gold = initial_gold + world._popup.part_price(0)
			await world._popup._gamble(0)
			check(gear.backpack.size() == old_count + 1 and SaveManager.current.gold == initial_gold, "Gamble")
		if facility == &"alchemy":
			var item: Dictionary = gear.backpack.back()
			var material := Items.salvage_result(item)
			var initial_count := _count_material(material)
			world._popup._items.append(item)
			world._popup._execute()
			check(not gear.backpack.has(item) and _count_material(material) > initial_count, "Salvage")
		if facility == &"stash":
			var test_item := Items.make("sword_1", 1, 5, Items.rng())
			gear.backpack.append(test_item)
			world._popup._store(test_item)
			check(gear.stash[0].has(test_item) and not gear.backpack.has(test_item), "Stash store")
			world._popup._take(test_item)
			check(not gear.stash[0].has(test_item) and gear.backpack.has(test_item), "Stash take")
			var expected := _count_material("rune_ember") + 3
			for stack in gear.stash_mats:
				if stack.id == "rune_ember":
					expected += int(stack.count)
			print("CHECK Stash rune baseline=", expected - 3)
			_give_material("rune_ember", 2)
			_give_material("rune_ember", 1, gear.stash_mats)
			world._popup._store_all_mats()
			check(gear.materials.is_empty(), "Bulk deposit")
			var stored: Dictionary = gear.stash_mats.filter(func(m): return m.id == "rune_ember")[0]
			check(int(stored.count) == expected, "Stored stacks merge")
			world._popup._move_mat(stored, gear.stash_mats, gear.materials)
			check(_count_material("rune_ember") == expected, "Withdraw materials")
		await shot("ui_" + facility)
		world._popup.close()
		await frames()
	var before_potion := world.player.potions
	world.player.life = world.player.max_life * 0.5
	await key(KEY_SPACE)
	check(world.player.potions == before_potion - 1 and world.player.life > world.player.max_life * 0.5, "Drink potion")
	if "baseline" in OS.get_cmdline_user_args():
		world._leave_town()
		await frames()
	else:
		await seamless_route()
	check(world.level.region == &"wilds", "Exit village")
	await shot("07_wilds")
	check(not world.level.block_mobs.is_empty() or not world.level.grid.pending.is_empty(), "Wilds enemies")
	await death_keeps_fog()
	# Jump to the boss to exercise the kill hooks without grinding in a test profile.
	world.go_to(&"tusk_den")
	await frames()
	var boss := world.level.boss
	check(boss != null and boss.kind == &"tusk", "Tusk spawn")
	world.player.global_position = boss.global_position + Vector2(38, 0)
	world.camera.global_position = world.player.global_position
	await frames(10)
	await shot("10_boss")
	boss.die()
	await frames()
	check(world.boss_killed(&"tusk") and world.level.cleared, "Tusk kill and exit portal")
	check(world.level.loot.get_child_count() > 0, "Loot")
	await frames(35)
	await shot("11_drops")
	for obj in world.level.actors.get_children():
		if obj is QuestObject and obj.kind == "corpse_villager":
			world.player.global_position = obj.global_position
			world._check_quest_objects()
			break
	for item in world.level.loot.get_children():
		if item is QuestItem:
			world.player.global_position = item.global_position
			world._pickup_quest_items()
			break
	check(quest_api.item_count("ring") > 0, "Ring pickup")
	if not "baseline" in OS.get_cmdline_user_args():
		check(world.get("_quest_completion").pending == true, "Pickup queues quest update")
		await frames(2)
		check(world.get("_quest_completion").pending == false and quest_api.objective_met(&"tusk"), "Deferred quest update")
		check(world.hud.bars.quest_text == world._quest_text(world.level.region), "HUD follows quest event")
		print("CHECK Deferred quest event and HUD")
	world.go_to(&"town")
	await frames()
	world.open_npc(&"bella")
	await frames()
	world._popup._show_end()
	check(quest_api.done(&"tusk") and SaveManager.current.gold >= 300, "Quest reward")
	world._popup.finished.emit("离开")
	await frames()
	var paid := int(SaveManager.current.gold)
	world._complete_quest(&"tusk")
	check(int(SaveManager.current.gold) == paid, "Duplicate quest payout")
	print("CHECK Quest reward")


func seamless_route() -> void:
	var was_invulnerable := world.player.invulnerable
	world.player.invulnerable = true
	var town := world.level
	var nav := world.combat.streamed_map
	check(town.grid.roads.size() == 4, "Greystone has four physical outlets")
	check(not world._stream._unlocked(&"east_gate") and not world._stream._unlocked(&"west_gate") and not world._stream._unlocked(&"north_gate"), "Town shortcuts start locked")
	await frames()
	var north_gate := town.road_world(&"cloister")
	check(north_gate.distance_to(town.position + town.grid.start) < 20 * MapGrid.TILE,
		"The closed north gate is close to the village square")
	world.player.global_position = north_gate + Vector2(0, 52)
	await wait_for_region(&"cloister")
	Input.action_press(&"move_up")
	await frames(35)
	Input.action_release(&"move_up")
	check(world.level == town and world.player.global_position.y > north_gate.y, "The north gate blocks walking before Catacombs III")
	await shot("seam_north_locked")
	var village_gate := town.road_world(&"wilds")
	world.player.global_position = village_gate - Vector2(0, 56)
	await wait_for_region(&"wilds")
	var wilds := nav.levels[&"wilds"]
	check(world.level == town, "Preloading preserves the current region")
	check(not nav.find_path(town.grid.start + town.position, wilds.grid.start + wilds.position).is_empty(), "Open road connects both navigation grids")
	var minimap := world.hud.minimap
	var destination := village_gate + Vector2(0, MapGrid.TILE * 1.5)
	await frames()
	var neighbor_view := minimap.region_at(destination)
	check(neighbor_view != null and neighbor_view.grid == wilds.grid and neighbor_view.is_seen(MapGrid.cell_of(destination - wilds.position)),
		"Minimap reveals the walkable road across the open seam")
	var overview := world.hud.big_map
	world.hud.toggle_big_map()
	await shot("seam_overview_unvisited")
	check(overview._visible_regions().size() == 1 and overview._visible_regions()[0].grid == town.grid,
		"Overview hides unvisited regions even when the minimap sees the open seam")
	check(not overview._is_explored(destination), "The preloaded neighbor stays under fog on the overview")
	var zoom_before := overview._scale
	overview._zoom_at(overview.size * 0.5, 1.35)
	await frames()
	check(overview._scale > zoom_before, "Overview zooms in without changing world coordinates")
	overview._pick(overview._to_screen(destination))
	check(minimap.auto_target == Vector2.INF and overview.visible, "Overview cannot target an unvisited region")
	world.hud.toggle_big_map()
	await shot("seam_town_wilds")
	await walk_across(&"wilds", &"move_down")
	check(world.level == wilds and world.player.get_parent() == wilds.actors, "Walk into preloaded Wilds")
	var started := world.session_time
	Input.action_press(&"move_down")
	for i in 170:
		if wilds.encounter.living_monsters().any(func(m: Monster) -> bool: return m.kind == &"imp" and m.aware):
			break
		await frames(1)
	Input.action_release(&"move_down")
	check(wilds.encounter.living_monsters().any(func(m: Monster) -> bool: return m.kind == &"imp" and m.aware) and world.session_time - started < 3.0,
		"The first three-imp patrol responds within three seconds on foot from the south gate")
	print("CHECK First Wilds encounter seconds=", snappedf(world.session_time - started, 0.01))
	await shot("seam_wilds_first_patrol")
	var approach := world.player.global_position
	var field_center := village_gate + Vector2(0, 10.5 * MapGrid.TILE)
	for direction: StringName in [&"move_left", &"move_right"]:
		var side := -1.0 if direction == &"move_left" else 1.0
		world.player.global_position = field_center
		await frames(1)
		Input.action_press(direction)
		for i in 300:
			if side * (world.player.global_position.x - field_center.x) >= 16 * MapGrid.TILE:
				break
			await frames(1)
		Input.action_release(direction)
		check(world.level == wilds and side * (world.player.global_position.x - field_center.x) >= 16 * MapGrid.TILE,
			"The field just past the south gate opens at least 16 walkable tiles on each side (%s)" % direction)
		await shot("seam_wilds_open_field_" + String(direction))
	world.player.global_position = approach
	await walk_across(&"town", &"move_up")
	check(world.level == town, "Walk back into the same town")
	world.hud.toggle_big_map()
	await shot("seam_overview_visited")
	check(neighbor_view.entered and overview._visible_regions().size() == 2, "Overview shows an area after crossing")
	check(not overview._is_explored(wilds.grid.exit_pos + wilds.position), "Entering an area preserves fog over unexplored terrain")
	overview._pick(overview._to_screen(destination))
	check(minimap.auto_target == destination and not overview.visible, "Overview selects a discovered destination in a visited region")
	world.hud.stop_auto_walk()
	await walk_across(&"wilds", &"move_down")
	var wilds_exit := wilds.road_world(&"tusk_den")
	world.player.global_position = wilds_exit - Vector2(48, 0)
	await wait_for_region(&"tusk_den")
	var den := nav.levels[&"tusk_den"]
	check(not town.is_inside_tree(), "Distant region leaves the scene tree")
	var parked_view := minimap.region_at(village_gate - Vector2(0, 48))
	check(parked_view != null and not parked_view.mounted and parked_view.is_seen(MapGrid.cell_of(village_gate - Vector2(0, 48) - town.position)),
		"Overview keeps fog data from the parked town")
	var den_view := minimap.region_at(wilds_exit + Vector2(16, 0))
	check(den_view != null and not den_view.is_seen(MapGrid.cell_of(wilds_exit + Vector2(16, 0) - den.position)),
		"Preloading a locked neighbor does not reveal it")
	check(not nav.road_open(wilds, den), "Wilds exit locked before clear")
	check(nav.clamp_walk(wilds_exit - Vector2(20, 0), wilds_exit + Vector2(40, 0)).x < wilds_exit.x, "Locked road blocks teleport")
	check(nav.find_path(wilds_exit - Vector2(48, 0), wilds_exit + Vector2(48, 0)).is_empty(), "Locked road blocks pathfinding")
	Input.action_press(&"move_right")
	await frames(48)
	Input.action_release(&"move_right")
	check(world.level == wilds and world.player.global_position.x < wilds_exit.x, "Locked road blocks walking")
	world._session.mark_cleared(&"wilds")
	await frames()
	await shot("seam_wilds_tusk")
	var speed := world.player.speed_mult
	world.player.speed_mult *= 2.0
	await walk_across(&"tusk_den", &"move_right")
	world.player.speed_mult = speed
	check(world.level == den, "Walk into preloaded Tusk Den")
	check(not nav.road_open(town, wilds, true), "Town is closed to hostile travel")
	# Isolate the pursuit from the mercenary hired earlier in the campaign test.
	world._free_merc()
	await walk_across(&"wilds", &"move_left")
	world.player.global_position = wilds_exit - Vector2(92, 0)
	var imp := MonsterDefs.create(&"imp")
	imp.invulnerable = true
	imp.position = wilds_exit - den.position + Vector2(40, 0)
	imp.set_meta(&"block", den.grid.route.back())
	den.actors.add_child(imp)
	world._setup_mob(den, imp, [7, 8], 0, RandomNumberGenerator.new())
	imp.notice(false)
	for i in 150:
		if nav.level_at(imp.global_position) == wilds:
			break
		await frames(1)
	check(nav.level_at(imp.global_position) == wilds and imp.get_parent() == den.actors,
		"Monster pursues across the road without changing ownership (monster=%s, player=%s, state=%s)" % [
			imp.global_position, world.player.global_position, imp.state])
	world.player.global_position = wilds_exit - Vector2(820, 0)
	for i in 120:
		if nav.level_at(imp.global_position) == den:
			break
		await frames(1)
	check(nav.level_at(imp.global_position) == den and not imp.dead, "Crossing monster returns after disengaging")
	world.player.global_position = wilds_exit - Vector2(92, 0)
	for i in 120:
		if not imp.returning_home and nav.level_at(imp.global_position) == wilds:
			break
		await frames(1)
	check(nav.level_at(imp.global_position) == wilds, "Returned monster can resume pursuit")
	imp.die()
	check(not den.mobs.has(imp), "Cross-region kill updates the owning encounter")
	world.drop_loot([{ "type": "gold", "amount": 1 }], imp.global_position)
	check(wilds.loot.get_children().any(func(loot): return loot is GroundLoot), "Drops use the region at the point of death")
	world._sync_merc()
	world.player.global_position = wilds.position + Vector2(64, 2300)
	await frames()
	world.player.global_position = village_gate + Vector2(0, 48)
	await wait_for_region(&"town")
	check(nav.levels[&"town"] == town, "Walking back remounts the parked instance")
	check(not den.is_inside_tree(), "Far northern region unloads")
	world._finish_cast()
	await frames()
	check(world.level.region == &"town" and world._stash == wilds, "Town portal preserves the departure region")
	check(not is_instance_valid(den), "Explicit travel frees parked regions")
	world._return_through_portal()
	await frames()
	check(world.level == wilds and world.player.global_position.y > village_gate.y, "Town portal restores the original world position")
	for i in 100:
		if world._stream._draft != null:
			break
		await frames(1)
	var draft := world._stream._draft
	check(draft != null, "Town preload starts again after portal return")
	world.go_to(&"imp_burrow")
	await frames()
	check(not is_instance_valid(draft) and nav.levels.is_empty(), "Entering a side area cancels unfinished preload")
	check(minimap.regions().size() == 1 and minimap.grid.region == &"imp_burrow", "An independent dungeon displays its own map")
	check(overview._visible_regions().size() == 1 and overview._visible_regions()[0].grid.region == &"imp_burrow",
		"Dungeon overview displays only its own map")
	world._leave_side()
	await frames()
	check(world.level == wilds and nav.levels[&"wilds"] == wilds, "Returning from a side area resumes streaming")
	world._on_travel(&"wilds", 0)
	await frames()
	check(world.level.region == &"wilds" and not is_instance_valid(wilds), "Waypoint travel replaces the old exploration session")
	world.player.invulnerable = was_invulnerable
	print("CHECK Seamless travel, road locks, monster ownership, unloading and explicit travel")


func death_keeps_fog() -> void:
	var original := world.level
	var cells := original.grid.cells.duplicate()
	var origin := original.position
	var far := original.road_world(&"tusk_den") - Vector2(48, 0)
	world.player.global_position = far
	await frames()
	var point := MapGrid.cell_of(far - origin)
	check(world.hud.minimap.is_seen(point), "Distant area explored before death")
	world.player.die()
	await frames(135)
	check(world._popup is DeathScreen, "Death")
	await shot("08_death")
	world._popup.revive_pressed.emit()
	await frames()
	check(not world.player.dead and world.level.region == &"town", "Respawn")
	var known := world.hud.minimap.region_at(far)
	check(known != null and known.entered and known.is_seen(point), "Chapter overview preserves visited areas and fog after death")
	var saved := SaveManager.load_character(String(world._session.hero.id))
	var restored := CharacterSession.new(saved, {})
	check(restored.has_surface_visit(&"wilds") and restored.has_surface_visit(&"tusk_den") and not restored.has_surface_visit(&"bone_hills"),
		"The character save tracks actual visits separately from fog and preloads")
	var saved_fog := restored.map_fog(known.grid)
	check(saved_fog.size() == known.grid.cells.size() and saved_fog[point.y * known.grid.size.x + point.x] == 1,
		"Exploration is restored from the character save")
	world.go_to(&"wilds")
	await frames()
	check(world.level.position == origin and world.level.grid.cells == cells, "Surface geometry is fixed across visits")
	check(world.hud.minimap.is_seen(point), "Local fog is restored on arrival")
	world.go_to(&"town")
	await frames()
	print("CHECK Chapter map layout and exploration survive death")


func surface_shortcuts() -> void:
	var was_invulnerable := world.player.invulnerable
	world.player.invulnerable = true
	world.go_to(&"tusk_den")
	for step in [[&"bone_hills", &"move_up"], [&"graveyard", &"move_up"],
			[&"gravedigger_yard", &"move_left"], [&"fog_marsh", &"move_left"]]:
		var lv := world.level
		var id: StringName = step[0]
		world._session.mark_cleared(lv.region)
		world.player.global_position = lv.road_world(id) - Vector2(lv.grid.roads[id].normal) * 48.0
		await wait_for_region(id)
		await walk_across(id, step[1])
	for id in [&"fog_marsh", &"bone_hills"]:
		if world.level.region != id:
			world.go_to(id)
		var lv := world.level
		var link := lv.grid.roads[&"town"]
		world.player.global_position = lv.road_world(&"town") - Vector2(link.normal) * 48
		await wait_for_region(&"town")
		check(world._stream._unlocked(link.id), "Approach from the wild opens " + String(link.id))
		await walk_across(&"town", &"move_left" if id == &"bone_hills" else &"move_right")
	world._session.mark_cleared(&"catacombs_3")
	world.player.global_position = world.level.road_world(&"cloister") + Vector2(0, 48)
	await wait_for_region(&"cloister")
	await walk_across(&"cloister", &"move_up")
	world.player.invulnerable = was_invulnerable
	print("CHECK East and west shortcuts and the monastery gate")


func fog_autosave() -> void:
	var lv := world.level
	var point := MapGrid.cell_of(lv.grid.start)
	check(not world.hud.minimap.is_seen(point), "The cloister interior is still unexplored on arrival")
	world.player.global_position = lv.grid.start + lv.position
	await frames()
	check(world.hud.minimap.is_seen(point), "Walking reveals the cloister interior")
	SaveManager._since_save = SaveManager.AUTOSAVE
	await frames()
	var saved := SaveManager.load_character(String(world._session.hero.id))
	var restored := CharacterSession.new(saved, {})
	var fog := restored.map_fog(lv.grid)
	check(fog.size() == lv.grid.cells.size() and fog[point.y * lv.grid.size.x + point.x] == 1,
		"Autosave writes exploration without a death or a map change")
	print("CHECK Exploration is included in autosave")


func legacy_surface_fog() -> void:
	SaveManager.deselect()
	var hero := SaveManager.make_character("Older map save", "mage")
	hero.intro_done = true
	var legacy_save := CharacterSession.new(hero, {})
	var wild_interior := Vector2.INF
	for id: StringName in [&"wilds", &"bone_hills"]:
		var grid := ActOneSurface.preview(id)
		var old_bounds := ActOneSurface.previous_bounds(grid)
		var old_grid := MapGrid.new(old_bounds.size.x, old_bounds.size.y)
		old_grid.region = id
		old_grid.seed = grid.seed
		old_grid.layout_revision = ActOneSurface.PREVIOUS_REVISION
		var seen := PackedByteArray()
		seen.resize(old_grid.cells.size())
		var cell: Vector2i = old_grid.size / 2 if id == &"wilds" else grid.roads[&"town"].cell
		seen[cell.y * old_grid.size.x + cell.x] = 1
		legacy_save.remember_map_fog(old_grid, seen)
		if id == &"wilds":
			wild_interior = MapGrid.center(old_bounds.position + cell)
	main._enter(hero, false)
	world = main._screen
	await frames()
	check(world.hud.big_map._visible_regions().size() == 2 and world._session.has_surface_visit(&"wilds"),
		"Older saves recover areas with interior exploration and hide areas with only border fog")
	var restored := world.hud.minimap.region_at(wild_interior)
	check(restored != null and restored.is_seen(MapGrid.cell_of(wild_interior - restored.origin)),
		"Older fog is migrated by world position after moving the south gate")
	print("CHECK Legacy fog migration")


func wait_for_region(id: StringName) -> void:
	for i in 150:
		if world.combat.streamed_map.levels.has(id):
			return
		await frames(1)
	check(false, "Region did not preload: %s from %s at %s (dead=%s, failed=%s, pending=%s)" % [
		id, world.level.region, world.player.global_position, world.player.dead,
		world._stream._failed.has(id), world._stream._target])


func walk_across(id: StringName, input: StringName) -> void:
	await frames(2)
	var last := world.player.global_position
	var camera_at := world.camera.get_screen_center_position()
	var samples: Array[float] = []
	var frame_at := Time.get_ticks_usec()
	Input.action_press(input)
	for i in 160:
		await frames(1)
		var now := Time.get_ticks_usec()
		samples.append((now - frame_at) / 1000.0)
		frame_at = now
		var at := world.player.global_position
		check(at.distance_to(last) < 25.0, "Player stays in continuous world coordinates")
		var camera_now := world.camera.get_screen_center_position()
		check(camera_now.distance_to(camera_at) < 32.0, "Camera stays continuous at the seam")
		last = at
		camera_at = camera_now
		if world.level.region == id:
			break
	Input.action_release(input)
	check(world.level.region == id, "Walk into " + id)
	if DisplayServer.get_name() != "headless":
		samples.sort()
		print("SEAM_FRAME_TIME ", id, " p95_ms=", samples[ceili(samples.size() * 0.95) - 1], " max_ms=", samples.back())


func ending() -> void:
	# Prepare the final story checkpoint in the disposable test profile.
	for id in QuestDefs.ORDER:
		if id == &"walk_in":
			break
		quest_api.set_state(id, "done")
	quest_api.set_state(&"walk_in", "active")
	world.go_to(&"gate_inside")
	await frames()
	check(world.level.boss.kind == &"dark_god", "Final boss")
	world.level.boss.die()
	await frames(210)
	check(SaveManager.tier_open() == 1 and world._popup is DialogBox, "Ending and nightmare unlock")
	await shot("12_ending")
	for i in 720:
		if world._popup is CreditsScreen:
			break
		if world._popup is DialogBox:
			world._popup.finished.emit("离开")
		await get_tree().process_frame
	check(world.level.region == &"wangmen" and world._popup is CreditsScreen, "Credits")
	click(world._popup, "结束")
	await frames()
	check(world._popup == null and not get_tree().paused, "Return from credits")
	print("CHECK Credits and nightmare unlock")
	world.open_npc(World.RECORDER)
	await frames()
	var dialog := world._popup as DialogBox
	check(dialog != null and dialog.menu.call().has("排行榜"), "Recorder options")
	dialog._show_end()
	await frames()
	if "baseline" in OS.get_cmdline_user_args():
		check(not dialog.menu.call().has("本机排名"), "Baseline ranking availability changed")
		click(dialog, "离开")
	else:
		click(dialog, "本机排名")
		await frames()
		var board := world._popup as LeaderboardScreen
		check(board != null and board._list.get_child_count() == 3,
			"Local leaderboard popup=%s rows=%d" % [world._popup, board._list.get_child_count() if board != null else 0])
		await shot("ui_leaderboard")
		board.close()
	await frames()
	check(world._popup == null and not get_tree().paused, "Close recorder")
	var c := SaveManager.current
	Progression.add_exp(c, 100000000)
	check(c.level == Progression.MAX_LEVEL and SaveManager.level_open_abyss(), "Abyss level unlock")
	SaveManager.add_power(4.5)
	var panel := BossPowerPanel.new()
	world.ui.add_child(panel)
	panel._alloc(&"dark_god", 3)
	check(SaveManager.boss_power(&"dark_god") == 3 and SaveManager.power_free() == 1, "Power spend")
	await shot("ui_boss_power")
	check(SaveManager.reset_power() == 3 and SaveManager.power_free_exact() == 4.5, "Power refund")
	panel.queue_free()
	c.tier = Tiers.ABYSS
	world.go_to(&"gate_inside")
	await frames()
	check(world.level.tier == Tiers.ABYSS and world.level.boss != null, "Abyss encounter")
	print("CHECK Abyss and boss power")


func watch_crypt_challenge() -> void:
	world.go_to(&"graveyard")
	var graveyard := world.level
	var entrance: Vector2 = graveyard.position + graveyard.grid.side_entries[&"watch_crypt"]
	var original := graveyard.position + graveyard.grid.side_pos
	check(entrance.distance_to(original) > 5.0 * MapGrid.TILE, "Both cemetery dungeons have separate entrances")
	check(not graveyard.grid.find_path(graveyard.grid.start, entrance - graveyard.position).is_empty(), "The crypt entrance is reachable")
	world.player.global_position = entrance
	world.camera.global_position = entrance
	await shot("watch_crypt_entrance")
	world._on_talk_pressed()
	await frames()
	var first := world.level
	check(first.region == &"watch_crypt" and world.hud.minimap.regions().size() == 1, "Enter a separate crypt map")
	world.player.global_position = first.grid.back_pos
	world._on_talk_pressed()
	await frames()
	check(world.level == graveyard and world.player.global_position.distance_to(entrance) < 65.0, "Retreat returns to the same cemetery entrance")
	world.player.global_position = entrance
	world._on_talk_pressed()
	await frames()
	var lv := world.level
	var boss := lv.boss
	check(not is_instance_valid(first) and boss != null and boss.kind == &"watch_warden", "Reentry starts a fresh crypt instance")
	check(lv.grid.pending.size() == 2 and lv.grid.pending[0].kinds.size() + lv.grid.pending[1].kinds.size() == 7,
		"The crypt has two fixed groups with seven guards")
	var started := world.session_time
	for row in [44, 31]:
		await crypt_walk_to(Vector2i(14, row))
		for i in 280:
			var target := world.combat.auto_target(world.player.global_position, 210.0)
			if target == null or world.player.dead:
				break
			if world.player.life < world.player.max_life * 0.7:
				world.player.request_potion()
			world.player.locked_target = target
			world.player.request_skill("magic_bolt")
			await frames(6)
		check(not world.player.dead, "A level 12 mage survives the guard room at row %d" % row)
	check(lv.encounter.living_monsters().size() == 1, "Both guard groups are defeated")
	if world.player.life < world.player.max_life * 0.8:
		world.player.request_potion()
	await crypt_walk_to(Vector2i(14, 15))
	for i in 360:
		if boss.state == &"shock":
			break
		await frames(1)
	check(boss.state == &"shock", "The warden telegraphs a targeted shockwave")
	await shot("watch_crypt_shockwave")
	var dodge_life := world.player.life
	await crypt_walk_to(Vector2i(11, 15))
	for i in 120:
		if boss.state == &"recover":
			break
		await frames(1)
	check(boss.state == &"recover" and is_equal_approx(world.player.life, dodge_life), "Walking out of the red circle avoids its damage")
	check(boss.is_vulnerable(), "The shockwave leaves a punish window")
	var raised := false
	var stick := world.hud.joystick
	stick.touch_down(stick.home)
	for i in 1800:
		if lv.cleared or world.player.dead or world.session_time - started >= 285.0:
			break
		if world.player.life < world.player.max_life * 0.6:
			world.player.request_potion()
		if boss.minions.size() == 2:
			raised = true
		var at := world.player.global_position
		var move := Vector2.ZERO
		if boss.state == &"shock":
			var impact: Vector2 = boss.get("_shock_at")
			if at.distance_to(impact) < 78.0:
				move = Vector2.RIGHT if impact.x <= boss.home.x else Vector2.LEFT
		elif boss.state == &"sweep" and at.distance_to(boss.global_position) < 99.0:
			move = boss.global_position.direction_to(at)
		else:
			var target: Monster = boss
			for minion in boss.minions:
				if is_instance_valid(minion) and not minion.dead:
					target = minion
					break
			if at.distance_to(target.global_position) > 168.0:
				move = at.direction_to(target.global_position)
			elif boss.state != &"raise":
				world.player.locked_target = target
				world.player.request_skill("magic_bolt")
		stick.value = move
		await frames(8)
	stick.touch_up()
	check(lv.cleared and not world.player.dead and raised, "The level 12 mage defeats the warden after its two summons")
	if not lv.cleared or lv.clear_portal == null:
		return
	check(world.boss_killed(&"watch_warden") and world._session.map_cleared(&"watch_crypt") and not World.side_done(&"graveyard", world._session),
		"Clearing the crypt opens its return portal and keeps the old tomb's progress independent")
	await frames(30)
	var reward: GroundLoot
	for n in lv.loot.get_children():
		if n is GroundLoot and int(n.item().get("quality", 0)) >= 2:
			reward = n
			break
	check(reward != null, "The warden drops at least one rare item")
	if reward != null:
		world._on_loot_tapped(reward)
		for i in 240:
			if not is_instance_valid(reward):
				break
			await frames(1)
		check(not is_instance_valid(reward), "The rare reward can be collected")
	world.player.locked_target = null
	world._on_world_tapped(lv.clear_portal.global_position)
	for i in 240:
		if world.level == graveyard:
			break
		await frames(1)
	check(world.level == graveyard and world.player.global_position.distance_to(entrance) < 65.0, "Clear portal returns to the crypt entrance")
	check(world.session_time - started < 300.0, "Combat, reward collection and exit fit within five minutes")
	print("CHECK Watch Crypt combat (level 12 mage, basic attack) seconds=", snappedf(world.session_time - started, 0.1))


func crypt_walk_to(cell: Vector2i) -> void:
	var at := MapGrid.center(cell)
	var stick := world.hud.joystick
	stick.touch_down(stick.home)
	for i in 400:
		var pos := world.player.global_position
		if pos.distance_to(at) < 8.0 or world.player.dead:
			break
		stick.touch_move(stick.home + pos.direction_to(at) * stick.base_radius)
		await frames(1)
	stick.touch_up()
	await frames()
	check(world.player.global_position.distance_to(at) < 24.0,
		"Walk through the crypt to %s from %s (dead=%s)" % [cell, world.player.global_position, world.player.dead])


func maps() -> void:
	for m in world._intro._imps:
		m.die()
	world._intro._finish()
	await frames()
	var visited := {}
	for id in RegionDefs.ORDER + RegionDefs.SIDES:
		world.go_to(id)
		await frames(2)
		check(world.level.region == id, "Cannot enter " + id)
		print("MAP ", id, " blocks=", world.level.block_mobs.size())
		if not legacy and DisplayServer.get_name() != "headless" and id in [
			&"town", &"wilds", &"duanqiao", &"snow_line", &"act7_scorched", &"act7_icelake"
		]:
			await shot("tiles_" + String(id))
		check(not visited.has(id), "Duplicate map " + id)
		visited[id] = true
	for door in EchoGate.DOORS:
		var before := _count_material(door.key)
		_give_material(door.key, 1)
		world.enter_echo(door.id)
		await frames(2)
		check(_count_material(door.key) == before, "Echo key " + door.id)
		var id: StringName = door.first
		while true:
			check(world.level.region == id and RegionDefs.is_echo(id), "Echo " + id)
			check(not visited.has(id), "Duplicate echo " + id)
			visited[id] = true
			print("MAP ", id)
			var next: StringName = RegionDefs.get_def(id).get("next", &"")
			if next == &"":
				check(world.level.boss != null and world.level.boss.kind == door.boss, "Echo boss " + door.id)
				break
			id = next
			world.go_to(id)
			await frames(2)
	check(visited.size() == RegionDefs.REGIONS.size() and visited.has_all(RegionDefs.REGIONS.keys()), "Unvisited regions")
	print("Maps visited ", visited.size())
	await finish()


func finish() -> void:
	SaveManager.deselect()
	main.show_select()
	await frames(240)
	main.queue_free()
	await frames(5)
	await preload("res://tests/test_cleanup.gd").drain_audio(get_tree())
	print("FLOW_PASS")
	get_tree().quit()


func interfaces() -> void:
	for action in InputActions.MAP:
		for keycode in InputActions.MAP[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			check(InputMap.event_is_action(event, action), "Missing key for " + action)
	var stick := world.hud.joystick
	stick.touch_down(stick.home)
	stick.touch_move(stick.home + Vector2.RIGHT * stick.base_radius)
	check(stick.active and stick.value.x > 0.99, "Joystick drag")
	stick.touch_up()
	check(not stick.active and stick.value == Vector2.ZERO, "Joystick release")
	await key(KEY_M)
	check(world.hud.big_map.visible, "Map shortcut")
	await shot("ui_map")
	await key(KEY_M)
	check(not world.hud.big_map.visible, "Close map")
	world.open_settings()
	await frames()
	var settings := world._popup as SettingsScreen
	check(settings != null, "Settings")
	for page in SettingsScreen.PAGES:
		settings._page = page
		settings._refresh()
		await frames(2)
		check(settings._list.get_child_count() > 0, "Settings page " + page)
	settings._button("edit_layout")
	await shot("ui_layout")
	var editor := settings.get_child(-1) as ButtonLayoutEditor
	check(editor != null, "Layout editor")
	editor._close()
	settings.close()
	await frames()
	world.open_codex()
	await frames()
	var codex := world._popup as CodexScreen
	for i in CodexScreen.TAB_NAMES.size():
		codex._tab = i
		codex._sel = 0
		codex._refresh()
		check(not codex._lists[i].is_empty(), "Empty codex")
		await shot("ui_codex_%d" % i)
	codex.close()
	await frames()
	world._open_screen(MercScreen.new())
	await shot("ui_merc")
	var cost := MercDefs.hire_cost(int(SaveManager.current.level))
	var gold := int(SaveManager.current.gold)
	SaveManager.current.gold = gold + cost
	world._popup._hire(MercDefs.ORDER[0], cost)
	await frames()
	click(world._popup, "雇佣")
	await frames()
	check(SaveManager.current.get("merc", {}).get("kind") == MercDefs.ORDER[0] and SaveManager.current.gold == gold and _inventory().merc.has("weapon"), "Merc hire")
	await frames()
	world.open_echo_gate()
	await shot("ui_echo")
	world._popup.close()
	await frames()
	check(world._popup == null and not get_tree().paused, "Menus release pause")
	print("CHECK UI and controls")


func gear_checks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 710
	var pieces := 0
	var effects := 0
	for unique in Items.table("uniques"):
		var it := Items.make(unique.base, 3, 70, rng, {"unique_id": unique.id})
		var saved := Items.from_save(Items.to_save(it))
		check(saved.unique_id == unique.id and saved.mods == it.mods, "Unique restore " + unique.id)
		if unique.get("effect") != null:
			var stats := _stats({"test": saved}, 70)
			check(stats.effects.get(unique.effect) == StatBlock.FULL, "Unique effect " + unique.id)
			effects += 1
	for definition in Items.table("sets"):
		var equipment := {}
		for piece in definition.pieces:
			var it := Items.make(piece.base, 4, 70, rng, {"set_piece": piece.id})
			var saved := Items.from_save(Items.to_save(it))
			check(saved.set_piece == piece.id and saved.mods == it.mods, "Set restore " + piece.id)
			equipment[piece.id] = saved
			pieces += 1
			var stats := _stats(equipment, 70)
			for bonus in definition.bonuses:
				if bonus.get("effect") != null and equipment.size() >= int(bonus.count):
					check(int(stats.effects.get(bonus.effect, 0)) >= int(bonus.get("effect_level", StatBlock.FULL)), "Set effect " + definition.id)
	for word in Items.table("runewords"):
		var found := false
		for base in Items.table("bases"):
			if not base.get("tags", []).has(word.tags[0]):
				continue
			var it := Items.make(base.id, 0, 70, rng)
			it.socket_ids = []
			it.socket_ids.resize(int(word.sockets))
			it.socket_ids.fill("")
			for rune in word.runes:
				_give_material(rune, 1)
				check(_socket(it, rune), "Rune socket")
			check(Items.runeword_of(it).get("id") == word.id, "Runeword " + word.id)
			found = true
			break
		check(found, "No matched base for " + word.id)
	print("CHECK Gear unique=", Items.table("uniques").size(), " effects=", effects, " sets=", Items.table("sets").size(), " pieces=", pieces, " runewords=", Items.table("runewords").size())


func check_content() -> void:
	for kind in MonsterDefs.DEFS:
		var mob := MonsterDefs.create(kind)
		check(mob != null and mob.kind == kind, "AI factory " + kind)
		check(ResourceLoader.exists(MonsterDefs.texture_path(kind)), "Monster art " + kind)
		mob.free()
	var ids := QuestDefs.ORDER + QuestDefs.SIDES
	check(ids.size() == QuestDefs.QUESTS.size(), "Quest count")
	for id in ids:
		var quest: Dictionary = quest_api.def(id)
		check(not quest.is_empty(), "Missing quest " + id)
		var need: Array = quest.get("need", [])
		var expected := not need.is_empty()
		for rule in need:
			match String(rule[0]):
				"boss": expected = expected and world.boss_killed(rule[1])
				"item": expected = expected and quest_api.item_count(String(rule[1])) >= (int(rule[2]) if rule.size() > 2 else 1)
				"flag": expected = expected and quest_api.flag(String(rule[1]))
				_: check(false, "Unrecognized objective " + str(rule))
		check(quest_api.objective_met(id) == expected, "Objective condition " + id)
	print("CHECK Content monsters=", MonsterDefs.DEFS.size(), " quests=", ids.size())


# Same input in both projects. Ignore time-based instance IDs, retain RNG state.
func gear_snapshot() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 92147
	var rows := []
	var affixes: Variant = Items if legacy else _active.loot
	var drops_api: Variant = Loot if legacy else _active.loot
	var old_key_affixes: bool = affixes.key_affixes
	for base in Items.table("bases"):
		for level in [1, 35, 70]:
			affixes.key_affixes = level == 70
			for quality in [1, 2]:
				var item: Dictionary = _items.make(base.id, quality, level, rng) if legacy else _items.make(base.id, quality, level, rng, {}, _active)
				var initial := item.rolls.duplicate(true) as Array
				if not item.rolls.is_empty():
					if legacy:
						_items.enchant(item, 0, rng)
					else:
						_items.enchant(item, 0, rng, _active)
				var enchanted := item.rolls.duplicate(true) as Array
				if legacy:
					_items.reforge(item, rng)
				else:
					_items.reforge(item, rng, _active)
				rows.append([base.id, level, quality, initial, enchanted, item.rolls, item.name_seed])
	affixes.key_affixes = old_key_affixes
	var count := rows.size()
	var archive := {}
	for i in 50:
		var drops := []
		if i % 7 == 0:
			drops.append({"type": "item", "item": {"quality": 3}})
		drops_api.boss_pity(drops, 70, rng, archive)
		if i % 4 == 0:
			drops.append_array(drops_api.pity_bump(70, rng, archive))
		for drop in drops:
			drop.item.erase("uid")
		rows.append([Loot.drop_ilvl(40, rng), archive.duplicate(true), drops])
	rows.append(str(rng.state))
	var digest := JSON.stringify(rows).sha256_text()
	print("GEAR_SNAPSHOT ", count, " ", digest)
	# Captured from the offline reference with Godot 4.8. Recheck before accepting data changes.
	check(digest == "d2a560bb42f778b69a0210621d133f0c4f6f8cb2c3e916e762f6d3510141c074", "Affix or pity result drift")


# Compare computed results, not item IDs, display formatting or clock values.
func rules_snapshot() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 712
	var rows := []
	for definition in Items.table("sets"):
		var equipment := {}
		for piece in definition.pieces:
			equipment[piece.id] = Items.make(piece.base, 4, 70, rng, {"set_piece": piece.id})
			for level in [1, 35, 70]:
				var stats := _stats(equipment, level)
				rows.append([stats.sum, stats.effects, stats.life, stats.armor, stats.dmg_min, stats.dmg_max,
					stats.res, stats.crit, stats.skill_bonus])
	for lv in [1, 20, 70, 99]:
		for armor in [0.0, 50.0, 500.0, 50000.0]:
			rows.append([Progression.armor_reduction(armor, lv), Progression.monster_hit(0.1, lv, 20)])
	var mob := MonsterDefs.create(&"imp")
	mob.ignite(2, 11.0, 3.0)
	mob._tick_elements(0.25)
	mob.ignite(4, 8.0, 1.0)
	mob.chill(0.25, 2.0)
	mob.shock(1.0)
	rows.append([mob.burn_stacks, mob.burn_left, mob.burn_dps, mob.element_count(), mob.slow_factor()])
	rows.append(mob.consume_burn())
	mob.free()
	var hero := Player.new()
	hero.life = 10.0
	for i in 5:
		hero._leech(40.0, 50.0)
		rows.append(hero.life)
	check(hero.life == 40.0, "Leech cap and per-frame limit")
	hero.free()
	var digest := JSON.stringify(rows).sha256_text()
	print("RULES_SNAPSHOT ", rows.size(), " ", digest)
	check(digest == "80bba52643c74d8f34c75801772faf3ce5f547195d0c7fc6182af069089386e1", "Combat or modifier result drift")
