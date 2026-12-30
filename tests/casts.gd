extends Node

var casts := 0
var learned := 0
var passive_checks := 0
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("Kit-Campaign-Test-"):
		get_tree().quit(1)
		return
	run.call_deferred()


func _loadouts(session: CharacterSession) -> Array:
	var out := [{}]
	for u in Items.table("uniques"):
		var item := Items.make(u.base, 3, 70, rng, {"unique_id": u.id})
		out.append({Items.base(u.base).slot: item})
	for definition in Items.table("sets"):
		var gear := {}
		for piece in definition.pieces:
			var slot := String(Items.base(piece.base).slot)
			if gear.has(slot):
				slot = piece.id
			gear[slot] = Items.make(piece.base, 4, 70, rng, {"set_piece": piece.id})
			out.append(gear.duplicate())
	for word in Items.table("runewords"):
		for base in Items.table("bases"):
			if not base.tags.has(word.tags[0]):
				continue
			var item := Items.make(base.id, 0, 70, rng)
			item.socket_ids = []
			item.socket_ids.resize(int(word.sockets))
			item.socket_ids.fill("")
			for rune in word.runes:
				session.add_material(rune, 1)
				if not Items.socket(item, rune, session.inventory(), session.class_id()):
					push_error("Socket failed " + word.id)
			if Items.runeword_of(item).get("id") != word.id:
				push_error("Runeword failed " + word.id)
			out.append({base.slot: item})
			break
	return out


func _cast(hero: Player, skill: Skill, origin: Vector2) -> bool:
	hero.global_position = origin
	hero.set_facing(1)
	hero.resource = hero.resource_cap()
	if skill is CorpseExplosion:
		hero.combat.add_ground(BonePile.new(), origin + Vector2(24, 0))
	if skill is Sacrifice and (skill as Sacrifice)._skeletons().is_empty():
		(hero.skill("raise_skeleton") as NecroRaise).summon(origin + Vector2(24, 0))
	if skill is Scavenge:
		hero.combat.corpses.append({"pos": origin, "t": Time.get_ticks_msec(), "kind": &"imp", "level": 70, "tier": "normal", "searched": false})
	skill.tick_cooldown(9999.0)
	if skill.aim == Skill.Aim.HOLD:
		hero.held.append(skill.id)
	skill.aim_shape(Vector2.RIGHT * 0.2)
	if not hero._start(skill, Vector2.RIGHT * 0.2):
		return false
	for t in 240:
		if t == 36:
			hero.held.clear()
		if hero.action == null:
			break
		hero._executor.update(1.0 / 60.0)
	hero.held.clear()
	return hero.action == null and not skill.active and is_finite(hero.resource) and is_finite(hero.life)


func run() -> void:
	seed(372)
	rng.seed = 893
	var main = load("res://game/main/main.tscn").instantiate()
	add_child(main)
	for cls in ["berserker", "mage", "necro"]:
		var c := SaveManager.make_character("Cast", cls, true)
		c.intro_done = true
		c.level = 70
		for id in SkillDefs.all_ids(true, cls):
			if not SkillDefs.is_basic(id):
				c.skills[id] = 1
		main._enter(c, false)
		var world: World = main._screen
		var hero := world.player
		var dummy := world.combat.dummy
		if not is_instance_valid(dummy):
			push_error("Missing target")
			get_tree().quit(1)
			return
		var origin := dummy.global_position - Vector2(24, 0)
		hero.set_physics_process(false)
		hero.invulnerable = true
		var loadouts := _loadouts(hero.session)
		var start := casts
		learned += hero.skills.size()
		for i in loadouts.size():
			hero.apply_stats(StatBlock.compute_for(hero.session, loadouts[i], 70))
			for id in SkillDefs.all_ids(true, cls):
				if SkillDefs.is_passive(id):
					if hero.passive(id) <= 0:
						push_error("Passive missing " + id)
					passive_checks += 1
			for skill: Skill in hero.skills.values():
				if not _cast(hero, skill, origin):
					push_error("Cast failed %s/%s gear %d at %.3f" % [cls, skill.id, i, skill.time])
					get_tree().quit(1)
					return
				casts += 1
				if i == 0:
					for frame in 36:
						await get_tree().process_frame
			for frame in 4:
				await get_tree().process_frame
		for frame in 200:
			await get_tree().process_frame
		print("CAST_CHECK ", cls, " loadouts=", loadouts.size(), " casts=", casts-start, " hits=", dummy.hits)
		if dummy.hits <= 0 or loadouts.size() != 135:
			push_error("Incomplete coverage")
		SaveManager.deselect()
		main.show_select()
		await get_tree().process_frame
	main.queue_free()
	await get_tree().process_frame
	await preload("res://tests/test_cleanup.gd").drain_audio(get_tree())
	if learned == 40 and casts == 5400 and passive_checks == 1755:
		print("CAST_PASS active=", learned, " casts=", casts, " passive_checks=", passive_checks)
	get_tree().quit()
