extends RefCounted

signal progressed(kind: StringName)
signal completed(source: Actor)

const WAVE_EVERY := 0.1
const SPAWN_BOX := Vector2(640, 420)
const SPAWN_PER_TICK := 2
const WAKE_BOX := Vector2(480, 300)
const SLEEP_BOX := Vector2(560, 360)
const SLEEP_EVERY := 0.2
const ELITE_LEVEL_BONUS := 2

var grid: MapGrid
var actors: Node2D
var mobs := {}
var block_mobs := {}
var route_i := 0
var cleared := false
var _boss: Monster
var _wave_left := 0.0
var _sleep_left := 0.0
var _session: CharacterSession
var _player: Player
var _rng: RandomNumberGenerator
var _on_death: Callable
var _side_final := false
var _generation := 0
var _pending_groups: Array[Dictionary] = []
var _pending_waves: Array[Dictionary] = []
var _waiting_for_clear := false


func activate(session: CharacterSession, hero: Player, rng: RandomNumberGenerator, death_handler: Callable, side_final: bool) -> void:
	_session = session
	_player = hero
	_rng = rng
	_on_death = death_handler
	_side_final = side_final
	_wave_left = 0.0
	_sleep_left = 0.0


func deactivate() -> void:
	_generation += 1
	for group: Dictionary in _pending_groups:
		group.spawned = false
	for wave: Dictionary in _pending_waves:
		wave.fired = false
	_pending_groups.clear()
	_pending_waves.clear()
	_session = null
	_player = null
	_rng = null
	_on_death = Callable()


static func zone_level(lr: Array, zone: int) -> int:
	match zone:
		0: return int(lr[0])
		2: return int(lr[1]) + 1
	return roundi((int(lr[0]) + int(lr[1])) * 0.5)


func register(m: Monster, lr: Array, diff: int, rng: RandomNumberGenerator, death_handler: Callable) -> void:
	m.died.connect(death_handler)
	if not lr.is_empty():
		var deep := m.elite and m.has_meta(&"deep")
		m.set_level(zone_level(lr, int(m.get_meta(&"zone", 1))) + (ELITE_LEVEL_BONUS if m.elite else 0) + (1 if deep else 0))
	if m.elite or m.champion:
		MonsterAffixes.roll(m, "elite" if m.elite else "champion", diff, rng, 1 if m.elite and m.has_meta(&"deep") else 0)
	var block: Vector2i = m.get_meta(&"block")
	var members: Dictionary = block_mobs.get_or_add(block, {})
	members[m] = true
	if _is_final(block) and not m.prm("no_reward", false):
		mobs[m] = true


func track_boss(boss: Monster) -> void:
	_boss = boss
	mobs = {boss: true}


func living_monsters() -> Array[Monster]:
	var live: Array[Monster] = []
	for node: Node in actors.get_children():
		var mob := node as Monster
		if mob != null and not mob.dead:
			live.append(mob)
	return live


func _is_final(block: Vector2i) -> bool:
	return not grid.route.is_empty() and block == grid.route.back()


func final_waves_left() -> bool:
	if grid.route.is_empty():
		return false
	var final: Vector2i = grid.route.back()
	for wave: Dictionary in grid.waves:
		if wave.block == final and not wave.done:
			return true
	for group: Dictionary in grid.pending:
		if group.block == final and not group.spawned:
			return true
	for group: Dictionary in _pending_groups:
		if group.block == final:
			return true
	return false


func tick_sleep(delta: float, pos: Vector2, combat: Combat, owned_only := false) -> void:
	_sleep_left -= delta
	if _sleep_left > 0.0:
		return
	_sleep_left = SLEEP_EVERY
	for node: Node in combat.members():
		var mob := node as Monster
		if mob == null or mob.statue or (owned_only and mob.get_parent() != actors):
			continue
		var distance := (mob.global_position - pos).abs()
		var crossing := owned_only and not Rect2(actors.global_position, grid.size_px()).has_point(mob.global_position)
		var fighting := crossing or mob.returning_home or (mob is Boss and (mob.aware or (mob as Boss).player_in_arena())) or mob.has_meta(&"stage_boss")
		if mob.process_mode == Node.PROCESS_MODE_DISABLED:
			if fighting or (distance.x < WAKE_BOX.x and distance.y < WAKE_BOX.y):
				mob.process_mode = Node.PROCESS_MODE_INHERIT
		else:
			var box := SLEEP_BOX * (1.5 if mob.aware else 1.0)
			if not fighting and (distance.x > box.x or distance.y > box.y):
				mob.process_mode = Node.PROCESS_MODE_DISABLED
	_tick_pending(actors.to_local(pos))


func _tick_pending(pos: Vector2) -> void:
	var near: Array[Dictionary] = []
	for group: Dictionary in grid.pending:
		if not group.spawned:
			var distance: Vector2 = ((group.at as Vector2) - pos).abs()
			if distance.x < SPAWN_BOX.x and distance.y < SPAWN_BOX.y:
				near.append(group)
	near.sort_custom(func(a, b): return (a.at as Vector2).distance_squared_to(pos) < (b.at as Vector2).distance_squared_to(pos))
	for i in mini(near.size(), SPAWN_PER_TICK):
		_spawn_pending(near[i])


func _spawn_pending(group: Dictionary) -> void:
	if group.spawned:
		return
	group.spawned = true
	_pending_groups.append(group)
	_build_pending.call_deferred(group, _generation)


func _build_pending(group: Dictionary, generation: int) -> void:
	if generation != _generation or not _runtime_ready():
		return
	var pos := _player.global_position if is_instance_valid(_player) else Vector2.ZERO
	for mob in _create_pack(group, _session.tier(), _on_death):
		var distance := (mob.global_position - pos).abs()
		if distance.x > WAKE_BOX.x or distance.y > WAKE_BOX.y:
			mob.process_mode = Node.PROCESS_MODE_DISABLED
	_pending_groups.erase(group)
	if _is_final(group.block):
		_retry_clear()
		progressed.emit(&"targets")


func prepare_entry_pack(at: Vector2, tier: int, death_handler: Callable) -> bool:
	for group: Dictionary in grid.pending:
		var distance := ((group.at as Vector2) - at).abs()
		if not group.spawned and distance.x < SPAWN_BOX.x and distance.y < SPAWN_BOX.y:
			_create_pack(group, tier, death_handler)
			return false
	return true


func _create_pack(group: Dictionary, tier: int, death_handler: Callable) -> Array[Monster]:
	var levels := RegionDefs.level_range(grid.region, tier)
	var diff := Tiers.eff(tier, grid.region)
	var affix_rng := RandomNumberGenerator.new()
	affix_rng.seed = hash([int(group.seed), "affix"])
	var spawned := MapSpawner.spawn_pending(group, grid, actors)
	for mob in spawned:
		register(mob, levels, diff, affix_rng, death_handler)
	return spawned


func _spawn_block_pending(block: Vector2i) -> bool:
	var queued := false
	for group: Dictionary in grid.pending:
		if group.block == block and not group.spawned:
			_spawn_pending(group)
			queued = true
	return queued


func tick_waves(delta: float, pos: Vector2) -> void:
	_wave_left -= delta
	if _wave_left > 0.0:
		return
	_wave_left = WAVE_EVERY
	if grid.route.is_empty():
		return
	pos = actors.to_local(pos)
	var next := grid.route.find(MapGrid.cell_of(pos) / MapGenerator.BLOCK)
	if next > route_i:
		route_i = next
		if route_i == grid.route.size() - 1:
			_spawn_block_pending(grid.route.back())
		progressed.emit(&"route")
	for wave: Dictionary in grid.waves:
		if not wave.fired and wave.style != &"reinforce" and pos.distance_to(wave.trigger) < wave.radius:
			_fire_wave(wave)


func _on_region_mob_died(actor: Actor) -> void:
	if not actor.has_meta(&"block"):
		return
	var block: Vector2i = actor.get_meta(&"block")
	var left: Dictionary = block_mobs.get(block, {})
	if not left.erase(actor) or not left.is_empty() or _spawn_block_pending(block):
		return
	for wave: Dictionary in grid.waves:
		if not wave.fired and wave.block == block and (_is_final(block) or wave.style == &"reinforce"):
			_fire_wave(wave)


func on_mob_died(actor: Actor) -> void:
	_on_region_mob_died(actor)
	if mobs.erase(actor):
		check_clear(actor)
		progressed.emit(&"death")


func fire_all_waves() -> bool:
	var pending := not _pending_groups.is_empty()
	for group: Dictionary in grid.pending:
		if not group.spawned:
			pending = true
			_spawn_pending(group)
	for wave: Dictionary in grid.waves:
		if not wave.done:
			pending = true
			_fire_wave(wave)
	return pending


func _fire_wave(wave: Dictionary) -> void:
	if wave.fired:
		return
	wave.fired = true
	_pending_waves.append(wave)
	_spawn_wave.call_deferred(wave, _generation)


func _spawn_wave(wave: Dictionary, generation: int) -> void:
	if generation != _generation or not _runtime_ready():
		return
	var tier := _session.tier()
	var levels := RegionDefs.level_range(grid.region, tier)
	var diff := Tiers.eff(tier, grid.region)
	for mob in MapSpawner.spawn_wave(wave, grid, actors, _rng):
		mob.set_meta(&"script_wave", true)
		register(mob, levels, diff, _rng, _on_death)
		mob.emerge()
		mob.notice(false)
	wave.done = true
	_pending_waves.erase(wave)
	_retry_clear()
	progressed.emit(&"wave")


func _runtime_ready() -> bool:
	return _session != null and not _session.closed and is_instance_valid(actors) and actors.is_inside_tree()


func _retry_clear() -> void:
	if _waiting_for_clear:
		check_clear()


func check_clear(source: Actor = null) -> void:
	if cleared or not _runtime_ready():
		return
	if source == null or source != _boss:
		if not mobs.is_empty():
			return
		if final_waves_left():
			_waiting_for_clear = true
			return
	_waiting_for_clear = false
	cleared = true
	_record_clear()
	completed.emit(source)


func _record_clear() -> void:
	var region := grid.region
	if _side_final:
		if RegionDefs.get_def(region).get("side_return_portal", false):
			_session.mark_cleared(region)
			return
		var home := String(RegionDefs.side_home(region))
		var done: Array = _session.progress().get_or_add("sides_done", [])
		if home != "" and not home in done:
			done.append(home)
		return
	if RegionDefs.in_list(region) or RegionDefs.is_stage(region):
		_session.mark_cleared(region)
	if region == &"reef_beach":
		_session.quests.set_flag("landed")
	if region == &"snow_line":
		_session.quests.set_flag("uphill")
