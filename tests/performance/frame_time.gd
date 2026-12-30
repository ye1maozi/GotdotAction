extends Node

# Same scene, input, population and seed for both builds. Run in a disposable profile.
func _ready() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("Kit-Campaign-Test-"):
		get_tree().quit(1)
		return
	run.call_deferred()


func run() -> void:
	seed(317)
	var main = load("res://game/main/main.tscn").instantiate()
	add_child(main)
	var c := SaveManager.make_character("Perf", "mage", true)
	c.intro_done = true
	main._enter(c, false)
	var world: World = main._screen
	var hero := world.player
	hero.invulnerable = true
	hero.max_life = 1000000
	hero.life = hero.max_life
	Engine.max_fps = 0
	var units := []
	for count in [32, 100, 128, 256]:
		var start := Time.get_ticks_usec()
		while units.size() < count:
			var i := units.size()
			var m := MonsterDefs.create(&"imp")
			var p := hero.position + Vector2.from_angle(i * 2.399963) * (65.0 + fmod(i * 11.9, 210.0))
			m.position = world.level.grid.nearest_walkable(p)
			world.level.actors.add_child(m)
			m.set_level(1)
			m.notice(false)
			units.append(m)
		var spawn_ms := (Time.get_ticks_usec() - start) / 1000.0
		for i in 40:
			await get_tree().process_frame
		var samples := []
		var last := Time.get_ticks_usec()
		for i in 180:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			samples.append((now - last) / 1000.0)
			last = now
		samples.sort()
		var alive := units.filter(func(m): return is_instance_valid(m) and not m.dead).size()
		if alive != count or hero.dead or get_tree().paused:
			push_error("Population changed")
			get_tree().quit(1)
			return
		print("FRAME_TIME ", JSON.stringify({"alive": alive, "frames": samples.size(),
			"p50_ms": samples[89], "p95_ms": samples[170], "max_ms": samples[-1],
			"spawn_ms": spawn_ms, "display": DisplayServer.get_name()}))
	SaveManager.deselect()
	main.queue_free()
	await get_tree().process_frame
	await preload("res://tests/test_cleanup.gd").drain_audio(get_tree())
	print("FLOW_PASS")
	get_tree().quit()
