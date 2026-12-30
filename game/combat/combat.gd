class_name Combat


# Bound to the root of one encounter. Detached actors may run isolated rules.
const CONTEXT := &"battle_context"
var _root: Node
var group := StringName("battle_%d" % get_instance_id())
var shooters := {}
var rebirth_at := 0
var stone_at := -100000
var recent_blasts: Array = []
var last_erupt := -100000
var last_charge := {}
var last_player_blast := -10000
var last_leap := -100000
var index_dirty := true
var _density_frame := -1
var crowd_stride := 1
var spawn_sequence := 0
var max_radius := 0.0
var crowd := preload("res://framework/world/crowd_grid.gd").new()
var feedback: SceneFeedback
var fx_ground: Node2D:
	get: return feedback.ground if is_instance_valid(feedback) else null
	set(value): feedback.ground = value
var fx_air: Node2D:
	get: return feedback.air if is_instance_valid(feedback) else null
	set(value): feedback.air = value
var player: Actor
var dummy: TrainingDummy
var allies: Array = []
var bounds := Rect2()
var map: MapGrid
var streamed_map: WorldNavigation
var navigation: MapGrid:
	get: return streamed_map if streamed_map != null else map
var mob_mult := Vector2.ONE
var session: CharacterSession
var options: GameOptions:
	get:
		if session != null:
			return session.options
		if options == null:
			options = GameOptions.new()
		return options
var beacon: Beacon
var currents: Currents
var frost: Frost
var lighting: Lighting
var tide: Tide
var bone_palace: BonePalace
var ice_lake: IceLake
var plague_land: PlagueLand
var shallows: Shallows
var war_portals: WarPortals
var _recent_numbers: Array = []


var on_big_warning := Callable()
var on_summon := Callable()
var on_search := Callable()


const CORPSE_TIME := 6.0
var corpses: Array = []


const MAX_CORPSES := 30

const PIERCE_RATIO := 0.3
var remains: Array = []


var town := false


const ELEM_NAMES := {&"fire": "火焰", &"cold": "冰冷", &"light": "闪电", &"poison": "毒素"}
const ELEM_COLORS := {&"fire": Color(1.0, 0.55, 0.2), &"cold": Color(0.55, 0.85, 1.0), &"light": Color(1.0, 0.95, 0.4),
	&"poison": Color(0.55, 0.95, 0.3)}


func add_remains(c: Node2D) -> void:
	remains = remains.filter( func(r): return is_instance_valid(r) and r.has_corpse())
	remains.append(c)
	while remains.size() > MAX_CORPSES:
		var old: Node2D = remains.pop_front()
		old.consume_corpse()


func corpse_life(c: Node2D) -> float:
	if not is_instance_valid(c) or of(c) != self:
		return 0.0
	return float(c.corpse_life) if c is BonePile else (c as Monster).max_life


func corpses_near(pos: Vector2, r: float) -> Array:
	var out: Array = []
	for m in remains:
		if is_instance_valid(m) and m.is_inside_tree() and m.has_corpse() and pos.distance_to(m.global_position) <= r:
			out.append(m)
	out.sort_custom( func(a, b): return pos.distance_to(a.global_position) < pos.distance_to(b.global_position))
	return out


func on_friend_hit(attacker: Actor, target: Actor, dealt: float) -> void:
	if dealt <= 0.0 or attacker == null or not is_instance_valid(attacker) or attacker.dead:
		return
	var m := target as Monster
	if m != null and m.cursed(&"thirst"):
		attacker.life = minf(attacker.life + dealt * m.curse_pow(&"thirst"), attacker.max_life)
	var hero := player as Player
	if attacker is Minion and hero != null:
		var leech := hero.mstat("minion_leech")
		if leech > 0.0:
			attacker.life = minf(attacker.life + dealt * leech / 100.0, attacker.max_life)
	if attacker is Merc:
		(attacker as Merc).on_hit(target, dealt)


func add_corpse(m: Monster) -> void:
	if m.prm("no_reward", false):
		return
	_prune_corpses()
	var tier := "normal"
	if m is Boss:
		tier = "act_boss" if m.prm("act_boss", false) else "boss"
	elif m.elite:
		tier = "elite"
	elif m.champion:
		tier = "champion"
	corpses.append({"pos": m.global_position, "t": Time.get_ticks_msec(), "kind": m.kind, "level": m.level,
		"tier": tier, "searched": false})


func fresh_corpses(pos: Vector2, r: float) -> Array:
	_prune_corpses()
	return corpses.filter( func(c): return not c.searched and pos.distance_to(c.pos) <= r)


func _prune_corpses() -> void:
	var now := Time.get_ticks_msec()
	corpses = corpses.filter( func(c): return now - int(c.t) <= CORPSE_TIME * 1000.0)


func is_walkable(p: Vector2) -> bool:
	if navigation != null:
		return navigation.walkable_at(p)
	return bounds.has_point(p)


func clamp_walkable(from: Vector2, to: Vector2) -> Vector2:
	if navigation != null:
		return navigation.clamp_walk(from, to)
	return Vector2(clampf(to.x, bounds.position.x, bounds.end.x), clampf(to.y, bounds.position.y, bounds.end.y))


func blocks_shot(p: Vector2) -> bool:
	if navigation != null:
		return navigation.opaque(MapGrid.cell_of(p))
	return not bounds.grow(12.0).has_point(p)


func friends() -> Array:
	var out: Array = []
	if player != null and not player.dead:
		out.append(player)
	for a in allies:
		if is_instance_valid(a) and not a.dead:
			out.append(a)
	return out


func hurt_friend(f: Actor, ratio: float, attacker_level: int, from: Vector2, pierce := false, elem: StringName = &"", attacker: Actor = null) -> void:
	if not is_instance_valid(f) or f.dead or f.combat != self or (is_instance_valid(attacker) and attacker.combat != self):
		return
	if not allows_hostile_hit(attacker.global_position if is_instance_valid(attacker) else from, f.global_position):
		return
	pierce = pierce or ratio >= PIERCE_RATIO
	ratio *= mob_mult.y
	if f is Player:
		(f as Player).hurt(ratio, attacker_level, from, pierce, elem, attacker)
	elif f.has_method("hurt"):
		f.hurt(ratio, attacker_level, from, pierce, elem)
	else:
		f.take_damage(f.max_life * ratio, false, from)


func allows_hostile_hit(from: Vector2, to: Vector2) -> bool:
	if streamed_map == null:
		return true
	var a := streamed_map.level_at(from)
	var b := streamed_map.level_at(to)
	return (a != null and a == b) or streamed_map.road_open(a, b, true)


func enemies() -> Array[Actor]:
	var out: Array[Actor] = []
	for n in members():
		var a := n as Actor
		if a != null and a.targetable():
			out.append(a)
	return out


func awake(a: Actor) -> bool:
	return is_instance_valid(a) and a.combat == self and a.process_mode != Node.PROCESS_MODE_DISABLED


func in_circle(center: Vector2, r: float) -> Array[Actor]:
	var out: Array[Actor] = []
	for a: Actor in nearby_candidates(center, r):
		if not a.targetable():
			continue
		if center.distance_to(a.global_position) <= r + a.radius:
			out.append(a)
	return out


func in_cone(origin: Vector2, dir: Vector2, r: float, half_angle: float) -> Array[Actor]:
	var out: Array[Actor] = []
	for a: Actor in nearby_candidates(origin, r):
		if not a.targetable():
			continue
		var d := a.global_position - origin
		var dist := d.length()
		if dist > r + a.radius:
			continue
		if dist <= a.radius + 4.0 or absf(dir.angle_to(d)) <= half_angle:
			out.append(a)
	return out


func smash_circle(center: Vector2, r: float) -> int:
	var n := 0
	for b: Breakable in _breakables_near(center, r):
		var d := b.global_position - center
		if d.length() <= r + b.radius:
			b.hit(d.normalized())
			n += 1
	return n


func smash_cone(origin: Vector2, dir: Vector2, r: float, half_angle: float) -> int:
	var n := 0
	for b: Breakable in _breakables_near(origin, r):
		var d := b.global_position - origin
		if d.length() <= r + b.radius and (d.length() <= b.radius + 4.0 or absf(dir.angle_to(d)) <= half_angle):
			b.hit(dir)
			n += 1
	return n


func nearest_breakable(pos: Vector2, max_dist: float) -> Breakable:
	var best: Breakable = null
	var best_d := max_dist
	for b: Breakable in _breakables_near(pos, max_dist):
		var d := pos.distance_to(b.global_position) - b.radius
		if d <= best_d:
			best = b
			best_d = d
	return best


func breakables_touching(center: Vector2, r: float) -> Array:
	return _breakables_near(center, r).filter( func(b: Breakable): return not b.done and b.global_position.distance_to(center) <= r + b.radius)


func _breakables_near(pos: Vector2, r: float) -> Array:
	return navigation.breakables_near(pos, r) if navigation != null else []


func nearest(pos: Vector2, max_dist: float) -> Actor:
	var best: Actor = null
	var best_d := max_dist
	for a: Actor in nearby_candidates(pos, max_dist):
		if not a.targetable():
			continue
		var d := pos.distance_to(a.global_position) - a.radius
		if d <= best_d:
			best = a
			best_d = d
	return best


func auto_target(pos: Vector2, max_dist: float) -> Actor:
	if options.value("target_priority") == 1:
		var best: Actor = null
		var best_d := max_dist
		for a: Actor in nearby_candidates(pos, max_dist):
			if not a.targetable():
				continue
			var m := a as Monster
			if m == null or not (m.elite or m.champion or m is Boss):
				continue
			var d := pos.distance_to(a.global_position) - a.radius
			if d <= best_d:
				best = a
				best_d = d
		if best != null:
			return best
	return nearest(pos, max_dist)


func add_ground(node: Node2D, pos: Vector2) -> Node2D:
	node.position = pos
	fx_ground.add_child(node)
	return node


func add_air(node: Node2D, pos: Vector2) -> Node2D:
	node.position = pos
	fx_air.add_child(node)
	return node


func hit_as(key: String, target: Actor, amount: float, crit: bool, from: Vector2, attacker: Actor = null) -> float:
	if not is_instance_valid(target) or target.combat != self or (is_instance_valid(attacker) and attacker.combat != self):
		return 0.0
	return target.receive_hit(Actor.Hit.new(key, attacker), amount, crit, from)


func damage_text(pos: Vector2, text: String, color: Color) -> void:
	if fx_air == null:
		return
	var n := FxNumber.new()
	n.text = text
	n.color = color
	add_air(n, pos.round())


func damage_number(pos: Vector2, amount: float, crit: bool, color: Color) -> void:
	if fx_air == null:
		return
	var mode := options.value("damage_numbers")
	if mode == 2 or (mode == 1 and not crit):
		return
	var n := FxNumber.new()
	n.text = str(maxi(roundi(amount), 1))
	n.crit = crit
	n.color = color

	var at := pos + Vector2(randf_range(-8.0, 8.0), randf_range(-3.0, 1.0))
	var now := Time.get_ticks_msec()
	var keep: Array = []
	var stack := 0
	for r in _recent_numbers:
		if now - int(r[0]) > 250:
			continue
		keep.append(r)
		var p: Vector2 = r[1]
		if absf(p.x - at.x) < 22.0 and absf(p.y - at.y) < 10.0:
			stack += 1
	at.y -= 11.0 * stack
	keep.append([now, at])
	_recent_numbers = keep
	add_air(n, at.round())

func bind(root: Node, presentation: SceneFeedback = null) -> void:
	_root = root
	feedback = presentation
	root.set_meta(CONTEXT, self)


static func session_of(node: Node) -> CharacterSession:
	var ctx := of(node)
	if ctx != null:
		return ctx.session
	# Character selection can open a menu before a world exists.
	while node != null:
		if node.has_meta(&"menu_session"):
			return node.get_meta(&"menu_session")
		node = node.get_parent()
	return null


static func of(node: Node) -> Combat:
	while node != null:
		if node.has_meta(CONTEXT):
			return node.get_meta(CONTEXT)
		node = node.get_parent()
	return null


func release() -> void:
	if is_instance_valid(_root) and _root.get_meta(CONTEXT, null) == self:
		_root.remove_meta(CONTEXT)
	_root = null
	player = null
	dummy = null
	map = null
	streamed_map = null
	session = null
	beacon = null
	currents = null
	frost = null
	lighting = null
	tide = null
	bone_palace = null
	ice_lake = null
	plague_land = null
	shallows = null
	war_portals = null
	feedback = null
	allies.clear()
	corpses.clear()
	remains.clear()
	shooters.clear()
	_recent_numbers.clear()
	on_summon = Callable()
	on_search = Callable()
	on_big_warning = Callable()
	index_dirty = true
	index_crowd([])


func invalidate_order() -> void:
	index_dirty = true


# Preserve tree order, including groups registered before the node entered a world.
static func scoped_nodes(source: Node, tag: StringName) -> Array[Node]:
	var result: Array[Node] = []
	var ctx := Combat.of(source)
	if ctx == null or not source.is_inside_tree():
		return result
	for member in source.get_tree().get_nodes_in_group(tag):
		if not member.is_queued_for_deletion() and Combat.of(member) == ctx:
			result.append(member)
	return result


func members() -> Array:
	if not is_instance_valid(_root) or not _root.is_inside_tree():
		return []
	return _root.get_tree().get_nodes_in_group(group)


func index_crowd(units: Array) -> void:
	max_radius = 0.0
	for unit: Actor in units:
		max_radius = maxf(max_radius, unit.radius)
	crowd.rebuild(units, max_radius * 2.0 + 2.0)
	_refresh_density(units)


func _refresh_density(units: Array) -> void:
	_density_frame = Engine.get_physics_frames()
	var active := 0
	for unit: Actor in units:
		if not unit.dead and unit.process_mode != Node.PROCESS_MODE_DISABLED:
			active += 1
	crowd_stride = 1 if active < 64 else (3 if active < 160 else 4)


func nearby_candidates(at: Vector2, distance: float) -> Array:
	if index_dirty or crowd.invalidated:
		index_crowd(members())
		index_dirty = false
	elif Engine.get_physics_frames() - _density_frame >= 12:
		_refresh_density(members())
	return crowd.candidates(at, maxf(distance, 0.0) + max_radius)
