extends Node

var checks := 0
var scripts := 0


class AudioProbe extends GameAudio:
	var played: Array[StringName] = []

	func play(sound: StringName, _db := 0.0, _pitch := 0.08) -> void:
		played.append(sound)


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
	checks += 1


func _load_scripts(path: String) -> void:
	for file in DirAccess.get_files_at(path):
		if file.ends_with(".gd"):
			var script := load(path.path_join(file)) as GDScript
			if script == null or not script.can_instantiate():
				push_error("Script failed to load " + file)
			scripts += 1
	for folder in DirAccess.get_directories_at(path):
		_load_scripts(path.path_join(folder))


func _ready() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("Kit-Campaign-Test-"):
		get_tree().quit(1)
		return
	run.call_deferred()


func run() -> void:
	_load_scripts("res://game")
	_check_theme_audio()
	var a := CharacterSession.new(SaveManager.make_character("Left", "mage", true), {})
	var b := CharacterSession.new(SaveManager.make_character("Right", "necro", true), {})
	var left := AudioProbe.new()
	var right := AudioProbe.new()
	add_child(left)
	add_child(right)
	var x := World.new(a, left)
	var y := World.new(b, right)
	add_child(x)
	add_child(y)
	x.go_to(&"town")
	y.go_to(&"town")
	check(x.player.session == a and y.player.session == b, "World session injection")
	check(SaveManager.current.is_empty(), "No ambient character")
	check(x.player.skill("fireball") != null and y.player.skill("bone_spear") != null, "Independent skills")
	check(x.combat.lighting == x.lighting and y.combat.lighting == y.lighting, "Own lights")
	check(x.combat.dummy != y.combat.dummy, "Own training targets")
	check(Combat.scoped_nodes(x.hud, &"npcs").size() == x.level.npcs.size(), "Own NPC labels")
	a.options.set_value(&"button_scale", 1.25)
	a.options.preferences["brightness"] = 25
	check(x.combat.feedback.controls.radius(&"attack") > y.combat.feedback.controls.radius(&"attack"), "Independent control layout")
	check(x.combat.options.value("brightness") == 25 and not b.options.preferences.has("brightness"), "Independent settings")
	check(a.offers != b.offers, "Separate reward callbacks")
	var size := Vector2(640, 360)
	var center := Vector2(330, 280)
	var alternate := ButtonLayout.new(a.options)
	x.combat.feedback.controls.save({&"attack": center}, size)
	check(alternate.center(&"attack", size) == center and not y.combat.feedback.controls.is_custom(), "Shared owner, separate sessions")
	alternate.reset()
	check(not x.combat.feedback.controls.is_custom(), "Layout reset visible to existing menu")
	check(not FileAccess.file_exists(GameOptions.CFG), "Isolated preferences stay in memory")
	var f := Frost.new()
	var other := Frost.new()
	x.level.add_child(f)
	y.level.add_child(other)
	check(x.combat.frost == f and y.combat.frost == other, "Cold scoped to level")
	x.level.remove_child(f)
	check(x.combat.frost == null and y.combat.frost == other, "Detached climate")
	x.level.add_child(f)
	check(x.combat.frost == f, "Restored climate")
	f.free()
	other.free()
	var cloud := Node2D.new()
	FxLib.place(x.combat.feedback, cloud, Vector2.ONE)
	check(cloud.get_parent() == x.combat.fx_air and x.combat.fx_air != y.combat.fx_air, "Visual routing")
	check(FxAtmos.layer(x.combat.feedback, true, false) != FxAtmos.layer(y.combat.feedback, true, false), "Different particle buffers")
	var panel := SkillScreen.new()
	x.ui.add_child(panel)
	check(panel._session == a, "Menu session")
	left.played.clear()
	right.played.clear()
	SceneFeedback.of(panel).play(&"left")
	y.combat.feedback.play(&"right")
	check(left.played == [&"left"] and right.played == [&"right"], "Separate audio")
	a.quests.add_item("ring")
	a.add_material("rune_ember", 2)
	a.activate_waypoint(&"tusk_den")
	a.add_power(5.0)
	Items.write_back(a)
	check(b.quests.item_count("ring") == 0 and a.quests.item_count("ring") == 1, "Separate quests")
	check(b.material_count("rune_ember") == 0 and a.material_count("rune_ember") == 2, "Separate inventory")
	check(not b.waypoint_active(&"tusk_den") and b.power_free() == 0, "Separate progress")
	a.loot.tier = 3
	a.loot.key_affixes = true
	check(b.loot.tier == 0 and not b.loot.key_affixes, "Separate loot rules")
	var gear := Items.make("gauntlets_2", 3, 72, Items.rng(), {"unique_id": "u_sleepless"}, a)
	check(gear.stats.has("击中获得法力") and not gear.stats.has("击中获得怒气"), "Character resource label")
	check(not x.combat.awake(y.player), "Foreign targets excluded")
	check(x.combat.hit_as("test", y.player, 10, false, Vector2.ZERO) == 0.0, "Foreign hit rejected")
	var hp := y.player.life
	x.combat.hurt_friend(y.player, 0.75, 10, Vector2.ZERO)
	check(y.player.life == hp, "Foreign friendly target protected")
	await _encounter_queue(x, a)
	x.free()
	check(is_instance_valid(y.combat.dummy) and y.combat.lighting == y.lighting, "Surviving world")
	y.free()
	left.free()
	right.free()
	a.close()
	b.close()
	# Only the disposable test profile may exercise the disk-backed adapters.
	var app := GameOptions.new()
	app.load_all()
	app.preferences["brightness"] = 64
	app.save_all()
	ButtonLayout.new(app).save({&"attack": center}, size)
	var restored := GameOptions.new()
	restored.load_all()
	check(restored.value("brightness") == 64 and ButtonLayout.new(restored).center(&"attack", size) == center, "Layout and settings round trip")
	await get_tree().process_frame
	print("SCOPE_PASS checks=", checks, " scripts=", scripts)
	get_tree().quit()

func _encounter_queue(world: World, session: CharacterSession) -> void:
	var room := World.Level.new()
	room.grid = MapGrid.new()
	room.grid.region = &"wilds"
	room.grid.route.append(Vector2i.ZERO)
	room.build_layers()
	add_child(room)
	var encounter := room.encounter
	var group := {"block": Vector2i.ZERO, "spawned": false, "seed": 8, "at": Vector2.ZERO,
		"kinds": [], "champion": false, "deep": false, "zone": 1}
	var wave := {"block": Vector2i.ZERO, "style": &"reinforce", "fired": false, "done": false,
		"at": [Vector2.ZERO], "kinds": [], "champion": false, "zone": 1}
	room.grid.pending.append(group)
	room.grid.waves.append(wave)
	var rng := RandomNumberGenerator.new()
	var on_death := func(_actor): pass
	var clears := [0]
	var updates: Array[StringName] = []
	encounter.completed.connect(func(_actor): clears[0] += 1)
	encounter.progressed.connect(func(kind): updates.append(kind))
	encounter.activate(session, world.player, rng, on_death, false)

	check(encounter.fire_all_waves() and group.spawned and wave.fired and encounter.final_waves_left(),
		"Deferred final group prevents early exit")
	encounter.check_clear()
	check(not encounter.cleared, "Clear waits for deferred work")
	remove_child(room)
	check(not group.spawned and not wave.fired, "Leaving cancels reservations")
	add_child(room)
	encounter.activate(session, world.player, rng, on_death, false)
	check(encounter.fire_all_waves(), "Returning reschedules cancelled wave")
	await get_tree().process_frame
	await get_tree().process_frame
	check(wave.done and group.spawned and updates == [&"targets", &"wave"],
		"Old deferred calls cannot duplicate new work")
	check(encounter.cleared and clears[0] == 1 and session.map_cleared(&"wilds"),
		"Last empty wave releases the pending clear")
	encounter.check_clear()
	check(clears[0] == 1, "Clear emits once")
	room.free()


func _check_theme_audio() -> void:
	var effects := GameAudio.new()
	add_child(effects)
	var index: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/music/tracks.json"))
	var all_playable: bool = index is Dictionary and index.size() == 26
	if all_playable:
		for id: String in index:
			var stream := effects.soundtrack._load(StringName(id)) as AudioStreamOggVorbis
			all_playable = all_playable and stream != null and stream.loop and stream.get_length() > 40.0
	check(all_playable, "Every score event resolves to a looping imported cue")
	check(effects.has(&"ui_click") and effects.has(&"hit_heavy") and effects.has(&"item_drop_legend")
		and effects.has(&"water_lord_death") and effects.has(&"heartbeat"),
		"Replacement effects are available through existing event IDs")
	effects.free()
