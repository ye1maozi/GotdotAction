class_name Frost
extends Node2D


signal fire_lit(f: Campfire)
signal taker_wanted(f: Campfire)
signal fire_owned(f: Campfire)

const TILE := 32.0

const DRAIN_TIME := 60.0
const FIRE_WARM := 0.6
const FIRE_WARM_R := 3.0 * TILE
const KILL_WARM := 0.04
const CAST_WARM := 0.015
const SEED_WARM := 0.35
const SEED_PICK := 18.0
const SEED_CHANCE := 0.5
const SEED_BIG := 0.7
const LIGHT_MIN := 52.0
const LIGHT_MAX := 190.0
const LIGHT_ENERGY := 0.75
const SLOW_HALF := 0.15
const SLOW_LOW := 0.3
const FREEZE_DPS := 0.08
const FREEZE_TICK := 0.5
const DARK := 0.45
const DARK_DEFAULT := Color(0.82, 0.86, 0.95)

const LIGHT_TIME := 0.7
const LIGHT_NEAR := 1.6 * TILE
const STATUES := Vector2i(3, 4)
const TAKER_GAP := 4.0

const KILN_SCALE := 3.0
const KILN_STATUES := Vector2i(6, 8)
const KILN_TAKERS := 8
const KILN_WAVE_GAP := 7.0
const KILN_ZONE := 9.0 * TILE
const SPRING_SCALE := 0.55

const ICE_GRIP := 3.0
const SLICK_GRIP := 1.1
const ICE_KNOCK := 0.35
const CRACK_CHILL := 0.12
const CRACK_KEEP := 3.0 * TILE

const LIT_K := 0.8
const BOLD_WARMTH := 0.5

const TUT_STORM_AT := 2
const TUT_WARN := 8.0
const TUT_HIT := 0.5

const PERIOD := 24.0
const FIRST_CALM := 16.0
const WARN := 4.0
const GUST := 3.5
const GRACE := 0.3
const LEE_FROM := 0.25 * TILE
const LEE_LEN := 2.4 * TILE
const LEE_W := 0.8 * TILE
const FIRE_SAFE := 2.2 * TILE
const PILLAR_COVER := 7
const PILLAR_KEEP := 2.5 * TILE
const LEE_DRAW_R := 12.0 * TILE
const WINDS := [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1),
	Vector2(0.7071, 0.7071), Vector2(-0.7071, 0.7071), Vector2(0.7071, -0.7071), Vector2(-0.7071, -0.7071)]

static var force := false

var player: Player
var hud
var grid: MapGrid
var warmth := 1.0
var fires: Array[Campfire] = []
var pillars: Array[IcePillar] = []
var seeds: Array[FireSeed] = []
var state := &"calm"
var timer := FIRST_CALM
var wind := Vector2.RIGHT
var gusts := 0
var respawn := Vector2.INF
var overlay: FrostOverlay
var _light: LightSource
var _freeze_t := 0.0
var _gust_t := 0.0
var _rng := RandomNumberGenerator.new()
var tutorial := false
var _tut_cold_said := false
var _tut_hit := false
var taker_hinted := false
var ice_lake := false
var cracks: Array[IceCrack] = []
var slicks: Array = []
var _crack_said := false
var wolf_night := false
var _eyes: EyesLayer
var _ice_said := false
var storm_k := 1.0
var storm_again := 0.0
var pillar_cover := PILLAR_COVER
var cabin_at := Vector2.INF
var cabin_fire: Campfire
var rescues: Array = []
var cold_ramp := 0.0
var fire_until := 1.0
var window_at := Vector2.INF
var _reserved: Array[Vector2] = []
var storm_off := false
var light_scale := 1.0
var lamp: Node2D
var lamp_r := 0.0


static func wanted(region: StringName, g: MapGrid) -> bool:
	if RegionDefs.is_town(region):
		return false
	if g.route.is_empty():
		return RegionDefs.get_def(region).get("frost_fixed", false)
	return force or RegionDefs.get_def(region).get("frost", false)


static func dark_ambient(amb: Variant) -> Color:
	var c: Color = amb if amb is Color else DARK_DEFAULT
	return Color(c.r * DARK, c.g * DARK, c.b * DARK)


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		ctx.frost = self


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.frost == self:
		ctx.frost = null
	if is_instance_valid(_eyes):
		_eyes.queue_free()
	if is_instance_valid(_light):
		_light.radius = World.PLAYER_LIGHT_RADIUS
		_light.energy = World.PLAYER_LIGHT_ENERGY
	if is_instance_valid(overlay):
		overlay.queue_free()


func setup(g: MapGrid, actors: Node2D, p: Player) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	grid = g
	player = p
	_rng.seed = hash([g.seed, "frost"])
	for ch in p.get_children():
		if ch is LightSource:
			_light = ch
	var def := RegionDefs.get_def(g.region)
	tutorial = def.get("frost_tutorial", false) and not force
	ice_lake = def.get("ice_lake", false) and not force
	wolf_night = def.get("wolf_night", false) and not force
	storm_k = float(def.get("storm_k", 1.0))
	storm_again = float(def.get("storm_again", 0.0))
	pillar_cover = int(def.get("pillar_cover", PILLAR_COVER))
	var fire_every := maxi(int(def.get("fire_every", 1)), 1)
	storm_off = def.get("storm_off", false)
	cold_ramp = float(def.get("cold_ramp", 0.0))
	fire_until = float(def.get("fire_until", 1.0))
	var route: Array = []
	for c: Vector2i in g.route:
		if g.layout.get(c) != "boss":
			route.append(c)
	var kilns := _spread(route.size(), int(def.get("kilns", 0)))
	var springs := _spread(route.size(), int(def.get("springs", 0)))
	for i in route.size():
		var c: Vector2i = route[i]
		if i % fire_every != 0:
			continue
		if route.size() > 1 and float(i) / (route.size() - 1) > fire_until + 0.001:
			continue
		var at := _block_center(c)
		if tutorial and i == 0:
			at = MapGrid.cell_of(g.start) + Vector2i(3, 1)
		var spot := _clear_cell(at, 4)
		if spot.x < 0:
			continue
		var f := Campfire.new()
		f.position = MapGrid.center(spot)
		if i in springs:
			f.make_spring()
		elif i in kilns:
			f.big = true
			f.statue_n = _rng.randi_range(KILN_STATUES.x, KILN_STATUES.y)
			f.takers_left = KILN_TAKERS
		if tutorial:
			if i == 0:
				f.statue_n = 2
			f.takers_left = 0 if i < 3 else (1 if i == 3 else f.takers_left)
		actors.add_child(f)
		fires.append(f)
		_block_cell(spot)
	if def.get("cabin", false) and not route.is_empty():
		_place_cabin(route[-1], actors)
	if int(def.get("ice_people", 0)) > 0:
		_place_rescues(route, int(def.ice_people), actors)
	if def.get("shelter_window", false) and not route.is_empty():
		var sp := _building_spot(route[-1])
		if sp.x >= 0:
			window_at = MapGrid.center(sp) + Vector2(0, 12)
			_block_building(sp)
	if def.get("pillar_marks", false):
		for m in g.markers:
			if String(m.type) == "Pillar":
				var pl := IcePillar.new()
				pl.cell = m.cell
				pl.position = MapGrid.center(m.cell) + Vector2(0, 8)
				actors.add_child(pl)
				pillars.append(pl)
				_block_cell(m.cell)
	else:
		_place_pillars(actors)
	if ice_lake:
		_place_cracks(int(def.get("cracks", 0)))


func _place_cracks(n: int) -> void:
	var lake: Array = []
	for c: Vector2i in grid.route:
		if grid.layout.get(c) != "boss" and grid.at(_block_center(c)) == MapGrid.GROUND_B:
			lake.append(c)
	if lake.is_empty():
		return
	var keep: Array[Vector2] = [grid.start, grid.waypoint_pos, grid.exit_pos]
	for f in fires:
		keep.append(f.global_position)
	for p in pillars:
		keep.append(p.global_position)
	for i in n:
		var c: Vector2i = lake[i % lake.size()]
		var at := _block_center(c) + Vector2i(_rng.randi_range(-5, 5), _rng.randi_range(-5, 5))
		var spot := _clear_cell(at, 5)
		if spot.x < 0 or grid.at(spot) != MapGrid.GROUND_B or _too_close_r(MapGrid.center(spot), keep, CRACK_KEEP):
			continue
		var base := MapGrid.center(spot)
		for k in _rng.randi_range(2, 3):
			var q := base + Vector2(k * 22.0, _rng.randi_range(-2, 2))
			if grid.at(MapGrid.cell_of(q)) == MapGrid.GROUND_B:
				add_crack(q)
		keep.append(base)


func _place_cabin(block: Vector2i, actors: Node2D) -> void:
	var spot := _building_spot(block)
	if spot.x < 0:
		return
	cabin_at = MapGrid.center(spot) + Vector2(0, 12)
	_block_building(spot)
	var fs := spot + Vector2i(2, 1)
	var f := Campfire.new()
	f.position = MapGrid.center(fs)
	f.statue_n = 2
	f.takers_left = 2
	f.set_meta(&"cabin", true)
	actors.add_child(f)
	fires.append(f)
	cabin_fire = f
	_block_cell(fs)


func _building_spot(block: Vector2i) -> Vector2i:
	var c0 := _block_center(block)
	for r in 6:
		for y in range( - r, r + 1):
			for x in range( - r, r + 1):
				if maxi(absi(x), absi(y)) == r and _room(c0 + Vector2i(x, y), Rect2i(-3, -1, 7, 4)):
					return c0 + Vector2i(x, y)
	return Vector2i(-1, -1)


func _block_building(spot: Vector2i) -> void:
	for y in range(-1, 1):
		for x in range(-1, 2):
			_block_cell(spot + Vector2i(x, y))
	_reserved.append(MapGrid.center(spot) + Vector2(0, 12))


func _place_rescues(route: Array, n: int, actors: Node2D) -> void:
	var idx := _spread(route.size(), n)
	for k in idx.size():
		var c0 := _block_center(route[idx[k]])
		var spot := Vector2i(-1, -1)
		for r in 6:
			for y in range( - r, r + 1):
				for x in range( - r, r + 1):
					if spot.x < 0 and maxi(absi(x), absi(y)) == r and _room(c0 + Vector2i(x, y), Rect2i(-2, -1, 5, 3)):
						spot = c0 + Vector2i(x, y)
		if spot.x < 0:
			spot = _clear_cell(c0, 10)
		if spot.x < 0:
			continue
		_block_cell(spot)
		var at := MapGrid.center(spot) + Vector2(0, 10)
		_reserved.append(at)
		var fs := spot + Vector2i(2, 0)
		if not _roomy(fs):
			fs = _clear_cell(fs, 4)
		if fs.x < 0:
			fs = spot + Vector2i(0, 2)
		var f := Campfire.new()
		f.position = MapGrid.center(fs)
		f.statue_n = 2
		f.takers_left = 1 + k
		f.set_meta(&"rescue", k)
		actors.add_child(f)
		fires.append(f)
		_block_cell(fs)
		rescues.append({"i": k, "at": at, "fire": f})


func _room(c: Vector2i, r: Rect2i) -> bool:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if not grid.walkable(c + Vector2i(x, y)):
				return false
	return true


func _too_close_r(p: Vector2, keep: Array[Vector2], r: float) -> bool:
	for k in keep:
		if k != Vector2.INF and p.distance_to(k) < r:
			return true
	return false


func add_crack(at: Vector2, temp := false) -> IceCrack:
	var c := IceCrack.new()
	c.temp = temp
	c.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(c)
	c.global_position = at
	cracks.append(c)
	return c


func clear_temp_cracks() -> void:
	for i in range(cracks.size() - 1, -1, -1):
		var c = cracks[i]
		if not is_instance_valid(c):
			cracks.remove_at(i)
		elif c.temp:
			cracks.remove_at(i)
			c.queue_free()


func light_radius() -> float:
	return lerpf(LIGHT_MIN, LIGHT_MAX, warmth) * light_scale


func lit_by_fire(pos: Vector2) -> bool:
	for f in fires:
		if is_instance_valid(f) and f.lit and not f.spring and f.doused <= 0.0:
			var r := Campfire.LIGHT_R * (2.0 if f.big else 1.0) * LIT_K
			var d := pos - f.global_position
			if Vector2(d.x, d.y / Lighting.SQUASH).length() < r:
				return true
	return false


func in_light(pos: Vector2) -> bool:
	if is_instance_valid(player):
		var d := pos - player.global_position
		if Vector2(d.x, d.y / Lighting.SQUASH).length() < light_radius() * LIT_K:
			return true
	return lit_by_fire(pos)


func wolves_bold() -> bool:
	return warmth < BOLD_WARMTH or state != &"calm"


func mark_eyes(pos: Vector2, wide := 3.0) -> void:
	if in_light(pos):
		return
	if not is_instance_valid(_eyes):
		_eyes = EyesLayer.new()
		Combat.of(self).fx_air.add_child(_eyes)
	_eyes.marks.append(Vector3(pos.x, pos.y, wide))


class EyesLayer extends Node2D:
	var marks: Array = []
	var _shown: Array = []
	var _t := 0.0

	func _physics_process(_delta: float) -> void:
		_shown = marks
		marks = []
		queue_redraw()

	func _process(delta: float) -> void:
		_t += delta

	func _draw() -> void:
		for i in _shown.size():
			var m: Vector3 = _shown[i]
			if fposmod(_t * 0.7 + i * 0.37, 3.0) < 0.12:
				continue
			var c := Vector2(m.x, m.y).round()
			var col := Color(0.75, 1.0, 0.92, 0.95)
			draw_rect(Rect2(c + Vector2( - m.z * 0.5, 0).round(), Vector2.ONE), col)
			draw_rect(Rect2(c + Vector2(m.z * 0.5, 0).round(), Vector2.ONE), col)


func add_fire(at: Vector2, actors: Node2D) -> Campfire:
	var spot := _clear_cell(MapGrid.cell_of(at), 3)
	if spot.x < 0:
		return null
	var f := Campfire.new()
	f.position = MapGrid.center(spot)
	f.statue_n = 0
	f.takers_left = 0
	actors.add_child(f)
	fires.append(f)
	_block_cell(spot)
	return f


func on_ice(pos: Vector2) -> bool:
	return ice_lake and grid != null and grid.at(MapGrid.cell_of(pos)) == MapGrid.GROUND_B


func grip(pos: Vector2) -> float:
	if not on_ice(pos):
		return -1.0
	var now := Time.get_ticks_msec()
	for s in slicks:
		if now < int(s[2]) and pos.distance_to(s[0]) < float(s[1]):
			return SLICK_GRIP
	return ICE_GRIP


func add_slick(at: Vector2, r: float, seconds: float) -> void:
	slicks.append([at, r, Time.get_ticks_msec() + int(seconds * 1000.0)])


static func _spread(n: int, k: int) -> Array:
	var out: Array = []
	for j in mini(k, maxi(n - 1, 0)):
		out.append(clampi(int(round(float(j + 1) * n / (k + 1))), 1, n - 1))
	return out


func cold_mult(pos: Vector2) -> float:
	if cold_ramp <= 0.0 or grid == null:
		return 1.0
	return 1.0 + cold_ramp * float(grid.depth.get(MapGrid.cell_of(pos) / MapGenerator.BLOCK, 0.0))


func route_index(pos: Vector2) -> int:
	return grid.route.find(MapGrid.cell_of(pos) / MapGenerator.BLOCK)


func _block_center(c: Vector2i) -> Vector2i:
	return c * MapGenerator.BLOCK + Vector2i(MapGenerator.BLOCK / 2, MapGenerator.BLOCK / 2)


func _clear_cell(c: Vector2i, max_r: int) -> Vector2i:
	for r in max_r + 1:
		for y in range( - r, r + 1):
			for x in range( - r, r + 1):
				if maxi(absi(x), absi(y)) != r:
					continue
				var q := c + Vector2i(x, y)
				if _roomy(q):
					return q
	return Vector2i(-1, -1)


func _roomy(q: Vector2i) -> bool:
	for y in range(-1, 2):
		for x in range(-1, 2):
			if not grid.walkable(q + Vector2i(x, y)):
				return false
	return true


func _block_cell(c: Vector2i) -> void:
	grid.block(c)
	if grid.astar != null:
		grid.astar.set_point_solid(c)


func _place_pillars(actors: Node2D) -> void:
	var keep: Array[Vector2] = [grid.start, grid.waypoint_pos, grid.exit_pos]
	for r in _reserved:
		keep.append(r)
		keep.append(r + Vector2(0, -40))
	for f in fires:
		keep.append(f.position)
	var cells: Array[Vector2i] = []
	for y in grid.size.y:
		for x in grid.size.x:
			var c := Vector2i(x, y)
			if grid.walkable(c):
				cells.append(c)
	for i in range(cells.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t := cells[i]
		cells[i] = cells[j]
		cells[j] = t
	var placed: Array[Vector2i] = []
	var cover2 := pillar_cover * pillar_cover
	for c in cells:
		var near := false
		for p in placed:
			if (p - c).length_squared() <= cover2:
				near = true
				break
		if near:
			continue
		var spot := _clear_cell(c, 3)
		if spot.x < 0 or _too_close(MapGrid.center(spot), keep):
			spot = c if grid.walkable(c) and not _too_close(MapGrid.center(c), keep) else Vector2i(-1, -1)
		if spot.x < 0:
			continue
		var pl := IcePillar.new()
		pl.cell = spot
		pl.position = MapGrid.center(spot) + Vector2(0, 8)
		actors.add_child(pl)
		pillars.append(pl)
		placed.append(spot)
		_block_cell(spot)


func _too_close(p: Vector2, keep: Array[Vector2]) -> bool:
	for k in keep:
		if k != Vector2.INF and p.distance_to(k) < PILLAR_KEEP:
			return true
	return false


func add_statue(f: Campfire, m: Monster) -> void:
	f.statues.append(m)
	m.set_meta(&"statue_fire", f)


func tick(delta: float, pos: Vector2) -> void:
	var near_fire: Campfire = null
	var kiln_zone := false
	for f in fires:
		if not is_instance_valid(f):
			continue
		var d := pos.distance_to(f.global_position)
		if not f.lit:
			if d < LIGHT_NEAR and f.doused <= 0.0:
				f.progress = minf(f.progress + delta / LIGHT_TIME, 1.0)
				if f.progress >= 1.0:
					f.light_up()
					fire_lit.emit(f)
			elif f.progress > 0.0:
				f.progress = maxf(f.progress - delta, 0.0)
			continue
		if d < f.warm_r() and f.doused <= 0.0:
			near_fire = f
		if f.spring:
			continue
		if f.big and f.owned and d < KILN_ZONE and f.doused <= 0.0:
			kiln_zone = true
		if not f.owned and f.takers_left > 0:
			f.taker_t -= delta
			if f.taker_t <= 0.0:
				f.takers_left -= 1
				f.taker_t = TAKER_GAP
				if f.big:
					f.taker_t = KILN_WAVE_GAP if (KILN_TAKERS - f.takers_left) % 3 == 0 else 0.8
				taker_wanted.emit(f)
		if not f.owned and f.takers_left == 0 and f.alive_statues() == 0:
			f.owned = true
			if f.has_meta(&"quiet"):
				continue
			respawn = f.stand()
			SceneFeedback.of(self).play(&"shrine", -6.0)
			hud.show_toast("守住了这堆火 · 死了在这里站起来", 2.4, Color(1.0, 0.75, 0.45))
			fire_owned.emit(f)

	var on_crack := false
	if ice_lake:
		for c in cracks:
			if is_instance_valid(c) and c.covers(pos):
				on_crack = true
				break
		if not _ice_said and on_ice(pos):
			_ice_said = true
			hud.show_toast("湖面结着冰：走起来会滑，松手也要滑一段", 3.0, Color(0.75, 0.88, 1.0))
		if on_crack and not _crack_said:
			_crack_said = true
			hud.show_toast("冰缝里冒寒气：站在上面光圈缩得飞快，快走开", 3.0, Color(0.75, 0.88, 1.0))
		if not slicks.is_empty():
			var now := Time.get_ticks_msec()
			slicks = slicks.filter( func(s): return now < int(s[2]))

	if on_crack:
		warmth = maxf(warmth - CRACK_CHILL * delta, 0.0)
	var by_lamp := lamp != null and is_instance_valid(lamp) and lamp.is_visible_in_tree() and pos.distance_to(lamp.global_position) < lamp_r
	if near_fire != null or by_lamp:
		warmth = minf(warmth + FIRE_WARM * delta, 1.0)
	elif not kiln_zone:
		warmth = maxf(warmth - delta / DRAIN_TIME * cold_mult(pos), 0.0)
	if tutorial and not _tut_cold_said and warmth < 0.5:
		_tut_cold_said = true
		hud.show_toast("光圈就是体温：离火久了会缩，缩没了会冻伤 · 火堆、火种、杀怪能暖回来", 3.6, Color(1.0, 0.8, 0.55))


	for i in range(seeds.size() - 1, -1, -1):
		var s = seeds[i]
		if not is_instance_valid(s):
			seeds.remove_at(i)
		elif pos.distance_to(s.global_position) < SEED_PICK:
			warmth = minf(warmth + (SEED_BIG if s.big else SEED_WARM), 1.0)
			FxLib.glow(SceneFeedback.of(self), s.global_position, 20.0, Color(1.0, 0.6, 0.25))
			SceneFeedback.of(self).play(&"fire_whoosh", -8.0, 0.1)
			seeds.remove_at(i)
			s.queue_free()
	if is_instance_valid(_light):
		_light.radius = light_radius()
		_light.energy = LIGHT_ENERGY
	if warmth < 0.2:
		player.apply_slow(SLOW_LOW, 0.25)
	elif warmth < 0.5:
		player.apply_slow(SLOW_HALF, 0.25)
	if warmth <= 0.0:
		_freeze_t -= delta
		if _freeze_t <= 0.0:
			_freeze_t = FREEZE_TICK
			player.death_cause = "冻死在雪里"
			player.take_damage(player.max_life * FREEZE_DPS * FREEZE_TICK, false, pos)
			if player.dead:
				return
			player.death_cause = ""
	else:
		_freeze_t = 0.0
	if not storm_off:
		_tick_storm(delta, pos, near_fire != null)
	if is_instance_valid(overlay):
		overlay.cold = clampf((0.5 - warmth) / 0.5, 0.0, 1.0)


func _tick_storm(delta: float, pos: Vector2, by_fire: bool) -> void:
	if tutorial and gusts == 0 and state == &"calm":
		if route_index(pos) < TUT_STORM_AT:
			return
		timer = 0.0
	timer -= delta
	match state:
		&"calm":
			if timer <= 0.0:
				_begin_warn(pos, false)
		&"warn":
			if timer <= 0.0:
				state = &"gust"
				timer = GUST
				_gust_t = 0.0
				CrashTrail.note("起风")
				SceneFeedback.of(self).play(&"freeze", -6.0, 0.05)
				SceneFeedback.of(self).shake(0.2)
		&"gust":
			_gust_t += delta
			if _gust_t >= GRACE and not by_fire and not sheltered(pos) and not player.invulnerable:
				if tutorial and gusts == 1:
					if not _tut_hit:
						_tut_hit = true
						player.take_damage(player.max_life * TUT_HIT, false, pos)
						FxLib.glow(SceneFeedback.of(self), pos + Vector2(0, -12), 24.0, Color(0.7, 0.88, 1.0))
						hud.show_toast("没躲好！这一次只冻掉一半血 · 下次躲到冰柱背风那面（地上亮的那块）", 3.6, Color(0.75, 0.9, 1.0))
				else:
					_freeze_player(pos)
					return
			if timer <= 0.0:
				state = &"calm"
				timer = PERIOD * storm_k
				CrashTrail.note("风停")
				if storm_again > 0.0 and _rng.randf() < storm_again:
					_begin_warn(pos, true)
	if state != &"calm":
		queue_redraw()
	elif _lee_drawn:
		_lee_drawn = false
		queue_redraw()
	if is_instance_valid(overlay):
		overlay.state = state
		overlay.wind = wind
		overlay.left = timer


func _process(delta: float) -> void:
	if player != null and is_instance_valid(player) and player.dead:
		tick_dead(delta)


func tick_dead(delta: float) -> void:
	if storm_off or state == &"calm":
		return
	timer -= delta
	if timer <= 0.0:
		if state == &"warn":
			state = &"gust"
			timer = GUST
			_gust_t = 0.0
		else:
			state = &"calm"
			timer = PERIOD * storm_k
	if state == &"calm" and _lee_drawn:
		_lee_drawn = false
	queue_redraw()
	if is_instance_valid(overlay):
		overlay.state = state
		overlay.wind = wind
		overlay.left = timer


func _begin_warn(pos: Vector2, again: bool) -> void:
	state = &"warn"
	timer = TUT_WARN if tutorial and gusts == 0 else WARN
	if tutorial and gusts == 0:
		_pillar_near(pos)
	var last := wind
	wind = WINDS[_rng.randi_range(0, WINDS.size() - 1)]
	while again and wind.dot(last) > 0.5:
		wind = WINDS[_rng.randi_range(0, WINDS.size() - 1)]
	gusts += 1
	CrashTrail.note("暴风雪预警（第 %d 阵）" % gusts)
	SceneFeedback.of(self).play(&"frost_nova", -10.0, 0.05)
	var tip := "暴风雪要来了！躲到冰柱背风的一面（地上亮的那块）" if gusts <= 2 else "暴风雪要来了！"
	if again:
		tip = "风转向了！又一阵要来了，换一根冰柱躲！"
	hud.show_toast(tip, 3.0, Color(0.75, 0.88, 1.0))


func _pillar_near(pos: Vector2) -> void:
	for p in pillars:
		if is_instance_valid(p) and p.global_position.distance_to(pos) < 4.0 * TILE:
			return
	var spot := _clear_cell(MapGrid.cell_of(pos) + Vector2i(2, 0), 3)
	if spot.x < 0:
		return
	var pl := IcePillar.new()
	pl.cell = spot
	pl.position = MapGrid.center(spot) + Vector2(0, 8)
	get_parent().get(&"actors").add_child(pl)
	pillars.append(pl)
	_block_cell(spot)
	FxLib.dust_ring(SceneFeedback.of(self), pl.position, 10, 6.0, 40.0)


func add_pillar(c: Vector2i) -> IcePillar:
	var spot := _clear_cell(c, 2)
	if spot.x < 0:
		return null
	var pl := IcePillar.new()
	pl.cell = spot
	pl.position = MapGrid.center(spot) + Vector2(0, 8)
	get_parent().get(&"actors").add_child(pl)
	pillars.append(pl)
	_block_cell(spot)
	return pl


func sheltered(pos: Vector2) -> bool:
	for p in pillars:
		if is_instance_valid(p) and _in_lee(p.global_position, pos):
			return true
	return false


func _in_lee(base: Vector2, pos: Vector2) -> bool:
	var v := pos - base
	var along := v.dot(wind)
	if along < LEE_FROM - 4.0 or along > LEE_FROM + LEE_LEN:
		return false
	var t := (along - LEE_FROM) / LEE_LEN
	var half := LEE_W * (1.0 - 0.35 * clampf(t, 0.0, 1.0))
	return absf(v.dot(Vector2( - wind.y, wind.x))) <= half


func _freeze_player(pos: Vector2) -> void:
	if player.dead:
		return
	player.death_cause = "冻死在风雪里"
	CrashTrail.note("被风雪冻死")
	FxLib.glow(SceneFeedback.of(self), pos + Vector2(0, -12), 30.0, Color(0.7, 0.88, 1.0))
	FxLib.dust_ring(SceneFeedback.of(self), pos, 12, 18.0, 50.0)
	SceneFeedback.of(self).play(&"ice_lance", -2.0)
	player.life = 0.0
	player.die()


func revive_wait() -> float:
	return timer if state == &"gust" else 0.0


func on_kill(m: Monster) -> void:
	warmth = minf(warmth + KILL_WARM, 1.0)
	if m.kind == &"fire_taker":
		drop_seed(m.global_position, bool(m.get(&"carrying")))
	elif m.has_meta(&"statue_fire") and _rng.randf() < SEED_CHANCE:
		drop_seed(m.global_position)


func chill(amount: float) -> void:
	warmth = maxf(warmth - amount, 0.0)


func on_fire_cast() -> void:
	warmth = minf(warmth + CAST_WARM, 1.0)


func drop_seed(at: Vector2, big := false) -> void:
	var s := FireSeed.new()
	s.big = big
	s.position = at
	(get_parent().get(&"actors") as Node2D).add_child(s)
	seeds.append(s)


func revived(at_fire: bool) -> void:
	warmth = 1.0 if at_fire else maxf(warmth, 0.5)
	_freeze_t = 0.0


var _lee_drawn := false


func _draw() -> void:
	if state == &"calm" or player == null:
		return
	_lee_drawn = true
	var pos := player.global_position
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)
	var a := (0.22 + 0.18 * pulse) if state == &"warn" else 0.4
	if tutorial and gusts == 1:
		a = minf(a * 1.8, 0.85)
	var side := Vector2( - wind.y, wind.x)
	for p in pillars:
		if not is_instance_valid(p) or p.global_position.distance_to(pos) > LEE_DRAW_R:
			continue
		var b := p.global_position
		var p0 := b + wind * LEE_FROM
		var p1 := b + wind * (LEE_FROM + LEE_LEN)
		var w0 := LEE_W
		var w1 := LEE_W * 0.65
		var pts := PackedVector2Array([p0 + side * w0, p1 + side * w1, p1 - side * w1, p0 - side * w0])
		PrimDraw.fill(self, pts, Color(0.55, 0.8, 1.0, a * 0.45))
		PrimDraw.line(self, pts, Color(0.75, 0.92, 1.0, a + 0.15), 1.0, true)
