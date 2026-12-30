extends Node


var combat := Combat.new()


func _ready() -> void:
	combat.bind(self)
	var success := _isolation()
	# The isolation case releases its root. Range queries need a live binding.
	combat.bind(self)
	success = _ranges() and success
	for count in [100, 500, 1000]:
		success = _campaign(count, false) and success
	success = _campaign(500, true) and success
	if success:
		print("KIT_SPATIAL_PASS")
	get_tree().quit(0 if success else 1)


# Use campaign actors and the original pairwise push rule in both paths.
func _campaign(count: int, dense: bool) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = 476
	var extent := Vector2(160, 160) if dense else Vector2(1440, 1080)
	var units: Array[Monster] = []
	for i in count:
		var m := Monster.new()
		m.position = (Vector2(rng.randf(), rng.randf()) - Vector2.ONE * 0.5) * extent
		m.radius = rng.randf_range(4.0, 12.0)
		units.append(m)
	var ok := true
	var linear := []
	var indexed := []
	for sample in 3:
		var expected := []
		var start := Time.get_ticks_usec()
		seed(14)
		for m in units:
			expected.append(m._push_from(units))
		linear.append((Time.get_ticks_usec() - start) / 1000.0)
		start = Time.get_ticks_usec()
		seed(14)
		combat.index_crowd(units)
		for i in count:
			var m := units[i]
			var actual := m._push_from(combat.crowd.candidates(m.position))
			ok = ok and actual == expected[i]
		indexed.append((Time.get_ticks_usec() - start) / 1000.0)
	# Teleport across multiple cells during the same tick.
	units[1].position = units[0].position + Vector2.ONE
	combat.crowd.moved(units[1])
	ok = ok and units[0]._push_from(units) == units[0]._push_from(combat.crowd.candidates(units[0].position))
	linear.sort()
	indexed.sort()
	print("CAMPAIGN_CROWD ", JSON.stringify({"monsters": count, "dense": dense,
		"matches": ok, "linear_ms": linear[1], "grid_ms": indexed[1]}))
	combat.index_crowd([])
	for m in units:
		m.free()
	return ok


func _ranges() -> bool:
	var units: Array[Monster] = []
	for i in 96:
		var mob := MonsterDefs.create(&"imp")
		mob.position = Vector2(i % 12 - 6, i / 12 - 4) * 26.0
		units.append(mob)
		add_child(mob)
	var ok := true
	for step in 5:
		match step:
			1:
				units[0].position = Vector2(1, 1)
				units[54].statue = true
			2:
				var extra := MonsterDefs.create(&"imp")
				extra.position = Vector2(2, 0)
				add_child(extra)
				units.append(extra)
			3:
				units.pop_back().free()
				units[54].statue = false
			4:
				units[1].radius = 200.0
				combat.crowd.invalidate()
		for radius in [0.0, 12.0, 39.0, 111.0, 1200.0]:
			var at := Vector2(-2, 3)
			var circle: Array[Actor] = []
			var cone: Array[Actor] = []
			var closest: Actor
			var best: float = radius
			for mob in units:
				if not mob.targetable():
					continue
				var d := mob.global_position - at
				if d.length() - mob.radius <= best:
					best = d.length() - mob.radius
					closest = mob
				if d.length() > radius + mob.radius:
					continue
				circle.append(mob)
				if d.length() <= mob.radius + 4.0 or absf(Vector2.RIGHT.angle_to(d)) <= 1.1:
					cone.append(mob)
			if combat.in_circle(at, radius) != circle or combat.in_cone(at, Vector2.RIGHT, radius, 1.1) != cone or combat.nearest(at, radius) != closest:
				push_error("Range or ordering mismatch at step %d radius %f" % [step, radius])
				ok = false
	for mob in units:
		mob.free()
	print("RANGE_CHECK scenarios=25 shapes=3 matches=", ok)
	return ok


func _isolation() -> bool:
	var other := Combat.new()
	var branch := Node2D.new()
	other.bind(branch)
	add_child(branch)
	var a := MonsterDefs.create(&"imp")
	var b := MonsterDefs.create(&"imp")
	add_child(a)
	branch.add_child(b)
	combat.player = a
	other.player = b
	combat.shooters[1] = 100
	combat.corpses.append({"only": true})
	var ok := combat.nearest(Vector2.ZERO, 5.0) == a and other.nearest(Vector2.ZERO, 5.0) == b
	ok = ok and a.combat == combat and b.combat == other and other.shooters.is_empty() and other.corpses.is_empty()
	ok = ok and combat.friends() == [a] and other.friends() == [b]
	b.reparent(self)
	ok = ok and b.combat == combat and other.members().is_empty() and combat.in_circle(Vector2.ZERO, 5.0) == [a, b]
	move_child(b, 0)
	ok = ok and combat.in_circle(Vector2.ZERO, 5.0) == [b, a]
	other.release()
	branch.free()
	ok = ok and combat.player == a and combat.members().size() == 2 and combat.corpses.size() == 1
	a.free()
	b.free()
	combat.release()
	ok = ok and Combat.of(self) == null and combat.members().is_empty()
	print("SCOPE_CHECK independent_worlds=", ok)
	return ok
