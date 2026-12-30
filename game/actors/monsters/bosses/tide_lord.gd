extends Boss


const NAMES := ["小海", "罗安", "埃里克的儿子", "老萨格的女儿", "娜妲的丈夫", "第一个被腌的人"]
const PHASE_LINES := ["……小海。", "……罗安。"]
const STAKE_NEAR := 1.6 * 32.0
const CORE_R := 2.2
const RING_R := [5.4, 4.2, 3.2]

var pads: Array[Vector2] = []
var pad_w: Array[WaterPatch] = []
var walk_w: Array[WaterPatch] = []
var ring_w: Array[WaterPatch] = []
var core_cells := {}
var mira_at := Vector2.INF
var stakes: Array[AltarStake] = []
var phase := 1
var _cd := 0.0
var _name_cd := 0.0
var _lot_cd := 0.0
var _wave_cd := 0.0
var _undertow_cd := 0.0
var _undertow_left := 0.0
var _throw_cd := 0.0
var _flood_cd := 0.0
var _flood_order: Array[WaterPatch] = []
var _last_page_done := false
var _lot_dir := Vector2.RIGHT
var _page_t := -1.0
var _marks: Array[Node] = []
var _center := Vector2.ZERO


func setup_arena(g: MapGrid, _bells: Array[TideBell]) -> void:
	var lv := get_parent().get_parent()
	var center_cell := Vector2i(-1, -1)
	for m in g.markers:
		if String(m.type) == "Pad":
			pads.append(MapGrid.center(m.cell))
		elif String(m.type) == "Mira":
			mira_at = MapGrid.center(m.cell)
			center_cell = m.cell + Vector2i(0, 1)
	pads.resize(6)
	_center = MapGrid.center(center_cell) if center_cell.x >= 0 else arena_center
	arena_center = _center
	arena_radius = 15.0 * TILE
	var pad_cells: Array = []
	var walk_cells: Array = []
	var ring_cells: Array = []
	for i in 6:
		var a: Array[Vector2i] = []
		pad_cells.append(a)
		var b: Array[Vector2i] = []
		walk_cells.append(b)
	for i in 3:
		var r: Array[Vector2i] = []
		ring_cells.append(r)
	for y in g.size.y:
		for x in g.size.x:
			var c := Vector2i(x, y)
			if not g.walkable(c):
				continue
			var p := MapGrid.center(c)
			var dc := p.distance_to(_center) / TILE
			if g.at(c) == MapGrid.GROUND_B:
				(walk_cells[_nearest_pad(p)] as Array[Vector2i]).append(c)
				continue
			if dc <= CORE_R:
				core_cells[c] = true
				continue
			if dc <= RING_R[0]:
				var k := 0
				while k < 2 and dc <= RING_R[k + 1]:
					k += 1
				(ring_cells[k] as Array[Vector2i]).append(c)
				continue
			var pi := _nearest_pad(p)
			if p.distance_to(pads[pi]) <= 2.6 * TILE:
				(pad_cells[pi] as Array[Vector2i]).append(c)
	for i in 6:
		pad_w.append(_patch(lv, pad_cells[i]))
		walk_w.append(_patch(lv, walk_cells[i]))
	for i in 3:
		ring_w.append(_patch(lv, ring_cells[i]))


func _nearest_pad(p: Vector2) -> int:
	var best := 0
	var bd := INF
	for i in pads.size():
		var d := p.distance_to(pads[i])
		if d < bd:
			bd = d
			best = i
	return best


func _patch(lv: Node, cells: Array[Vector2i]) -> WaterPatch:
	var w := WaterPatch.new()
	lv.add_child(w)
	lv.move_child(w, get_parent().get_index())
	w.setup(cells)
	return w


func _setup() -> void:
	phase = 1
	_cd = 1.0
	_name_cd = 3.0
	_lot_cd = 6.0
	_wave_cd = 9.0
	_undertow_cd = 6.0
	_throw_cd = 3.0
	_flood_cd = 2.0
	_last_page_done = false
	_page_t = -1.0


func reset_fight() -> void:
	_calm()
	super.reset_fight()


func _on_died() -> void:
	_calm()
	super._on_died()


func _calm() -> void:
	for w in pad_w + walk_w + ring_w:
		w.flood_time = 5.0
		w.drain()
	_sink_stakes()
	for m in _marks:
		if is_instance_valid(m):
			m.queue_free()
	_marks.clear()
	_flood_order.clear()
	_undertow_left = 0.0


func tide_text() -> Array:
	if not aware:
		return ["", Color.WHITE]
	return ["潮主的名册：翻到第 %d 页" % phase, Color(0.75, 0.88, 1.0)]


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_name_cd -= delta
	_lot_cd -= delta
	_wave_cd -= delta
	_undertow_cd -= delta
	_throw_cd -= delta
	_flood_cd -= delta
	_drown_check()
	_tick_undertow(delta, p)
	var ratio := life / max_life
	if phase == 1 and ratio <= 0.7:
		_to_phase(2)
	elif phase == 2 and ratio <= 0.3:
		_to_phase(3)
	if phase == 3:
		_tick_great_tide()
		if not _last_page_done and ratio <= float(prm("last_page", 0.15)):
			_last_page()
			return Vector2.ZERO
	match state:
		&"lot_warn":
			anim.pose_lean = -2.0
			if state_t >= float(prm("lot_warn", 0.7)):
				_throw_lot(p)
			return Vector2.ZERO
		&"slap":
			if state_t >= float(prm("windup", 0.6)):
				_slap()
			return Vector2.ZERO
		&"page":
			if state_t >= float(prm("page_warn", 2.0)):
				_page_hit()
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	if phase < 3 and _name_cd <= 0.0:
		_name_cd = float(prm("name_cd", 7.0))
		_call_name(p)
	if phase < 3 and _lot_cd <= 0.0 and dist_to(p) < 8.0 * TILE:
		_lot_cd = float(prm("lot_cd", 9.0))
		_lot_dir = (p.global_position - global_position).normalized()
		face(p.global_position)
		big_warning("lot")
		telegraph_line(_lot_dir, 8.0 * TILE, TILE * 0.9, float(prm("lot_warn", 0.7)))
		go(&"lot_warn")
		return Vector2.ZERO
	if phase == 1 and _wave_cd <= 0.0:
		_wave_cd = float(prm("wave_cd", 12.0))
		_wave()
	if phase == 2 and _undertow_cd <= 0.0:
		_undertow_cd = float(prm("undertow_cd", 10.0))
		big_warning("undertow")
		_undertow_left = float(prm("undertow", 2.0))
		FxLib.splash(combat.feedback, global_position, 2.0)
		combat.feedback.play(&"water_jet", -2.0, 0.05)
	if phase == 3 and _throw_cd <= 0.0:
		_throw_cd = float(prm("throw_cd", 6.0)) * (0.5 + ratio)
		_throw_drowned(p)
	if in_reach(p, tiles("reach", 1.6)):
		face(p.global_position)
		if _cd <= 0.0:
			var dir := (p.global_position - global_position).normalized()
			telegraph_cone(dir, tiles("reach", 1.6) + radius, 0.9, float(prm("windup", 0.6)))
			_lot_dir = dir
			go(&"slap")
		return Vector2.ZERO
	return chase(p)


func _to_phase(n: int) -> void:
	phase = n
	_say(PHASE_LINES[n - 2])
	FxLib.rally(combat.feedback, self, TILE * 2.5, Color(0.6, 0.85, 1.0))
	combat.feedback.play(StringName(prm("sfx_notice", "")), 0.0, 0.05)
	combat.feedback.shake(0.5)
	if n == 2:
		_raise_stakes()
	else:
		_sink_stakes()
		for w in ring_w:
			w.flood_time = 5.0
			w.drain()
		big_warning("great_tide")
		_flood_order.clear()
		var pl := _player()
		var ranked: Array = []
		for i in 6:
			ranked.append([ - pads[i].distance_to(pl.global_position) if pl != null else float(i), i])
		ranked.sort()
		var order: Array[int] = []
		for r: Array in ranked:
			order.append(int(r[1]))
		for i: int in order:
			_flood_order.append(pad_w[i])
		for i: int in order:
			_flood_order.append(walk_w[i])
		for w in ring_w:
			_flood_order.append(w)
		_flood_cd = 3.0


func _say(text: String) -> void:
	combat.damage_text(global_position + Vector2(0, - body_height - 18), text, Color(0.8, 0.92, 1.0))


func _call_name(p: Actor) -> void:
	var pick := -1
	for i in pads.size():
		if p.global_position.distance_to(pads[i]) <= 2.6 * TILE and pad_w[i].idle():
			pick = i
	if pick < 0:
		var free: Array[int] = []
		for i in pads.size():
			if pad_w[i].idle():
				free.append(i)
		if free.is_empty():
			return
		pick = free[randi() % free.size()]
	big_warning("name")
	var nm: String = NAMES[randi() % NAMES.size()]
	var lbl := Label.new()
	lbl.text = nm
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.18))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.position = pads[pick] + Vector2(-40, -10)
	lbl.size = Vector2(80, 16)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	get_parent().add_child(lbl)
	_marks.append(lbl)
	var warn := float(prm("name_warn", 3.0))
	get_tree().create_timer(warn + float(prm("name_flood", 4.0))).timeout.connect( func():
		if is_instance_valid(lbl):
			lbl.queue_free())
	_say("……" + nm + "。")
	pad_w[pick].flood_time = float(prm("name_flood", 4.0))
	pad_w[pick].warn(warn)


func _throw_lot(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(5.0, -2.0)
	go(&"idle")
	combat.feedback.play(&"brute_swing", -4.0, 0.1)
	shoot(Projectile.Kind.ARROW, _lot_dir, 14.0, 8.0, 0.01, 18.0)
	if p == null or p.dead:
		return
	var rel := p.global_position - global_position
	var along := rel.dot(_lot_dir)
	if along < 0.0 or along > 8.0 * TILE or absf(rel.cross(_lot_dir)) > TILE * 0.7:
		return
	var mark := LotMark.new()
	mark.boss = self
	mark.holder = p
	mark.time_left = float(prm("lot_time", 5.0))
	mark.damage = float(prm("lot_damage", 0.3)) * damage_mult
	get_parent().add_child(mark)
	_marks.append(mark)
	combat.damage_text(p.global_position + Vector2(0, -40), "被抽中了！碰一下随潮者能转给它", Color(1.0, 0.75, 0.4))


func _wave() -> void:
	combat.feedback.play(&"water_splash", -2.0, 0.1)
	for k in int(prm("wave_n", 3)):
		var at := global_position + Vector2.from_angle(randf() * TAU) * TILE * 2.0
		FxLib.splash(combat.feedback, at, 1.2)
		call_minion(&"tide_drowned", at, int(prm("wave_cap", 6)))


func _slap() -> void:
	anim.kick(7.0, -2.0)
	FxLib.splash(combat.feedback, global_position + _lot_dir * TILE, 1.3)
	combat.feedback.play(&"water_splash", -4.0, 0.1)
	_cd = float(prm("cooldown", 1.8))
	go(&"idle")
	hit_cone(_lot_dir, tiles("reach", 1.6) + radius, 1.05, float(prm("damage", 0.1)), 14.0)


func _raise_stakes() -> void:
	var lv := get_parent().get_parent()
	for i in pads.size():
		var s := AltarStake.make(int(prm("stake_hits", 3)))
		s.position = pads[i] + Vector2(0, 8)
		if combat.map != null:
			combat.map.add_breakable(s)
		get_parent().add_child(s)
		s.opened.connect( func(_b: Breakable, _d: Vector2): _update_rings())
		stakes.append(s)
		FxLib.splash(combat.feedback, s.position, 1.2)
	_update_rings()


func _sink_stakes() -> void:
	for s in stakes:
		if is_instance_valid(s):
			if combat.map != null and not s.done:
				combat.map.remove_breakable(s)
			s.queue_free()
	stakes.clear()


func _alive_stakes() -> int:
	return stakes.filter( func(s: AltarStake) -> bool: return is_instance_valid(s) and not s.done).size()


func _update_rings() -> void:
	if phase != 2:
		return
	var n := _alive_stakes()
	var want := 2 if n >= 4 else (1 if n >= 1 else 0)
	for k in ring_w.size():
		var w := ring_w[k]
		if k < want:
			if w.idle():
				w.flood_time = 1000000000.0
				w.warn(1.5)
		elif not w.idle():
			w.flood_time = 5.0
			w.drain()


func _tick_undertow(delta: float, p: Actor) -> void:
	if _undertow_left <= 0.0:
		return
	_undertow_left -= delta
	if p == null or p.dead:
		return
	for s in stakes:
		if is_instance_valid(s) and not s.done and p.global_position.distance_to(s.global_position) < STAKE_NEAR:
			return
	var out := (p.global_position - _center).normalized()
	p.knockback(out, 0.9)
	if randf() < 0.2:
		FxLib.dust(combat.feedback, p.global_position, 1, 3.0, out * 20.0)


func _tick_great_tide() -> void:
	if _flood_cd > 0.0 or _flood_order.is_empty():
		return
	_flood_cd = float(prm("great_step", 4.0))
	var w: WaterPatch = _flood_order.pop_front()
	w.flood_time = 1000000000.0
	w.warn(float(prm("great_warn", 2.0)))
	combat.feedback.play(&"water_splash", -6.0, 0.1)


func _throw_drowned(p: Actor) -> void:
	if p == null:
		return
	var at := p.global_position
	FxLib.splash(combat.feedback, global_position, 1.4)
	combat.feedback.play(&"water_jet", -6.0, 0.1)
	var b := DelayedBlast.new()
	b.level = level
	b.style = "geyser"
	b.radius = tiles("throw_radius", 1.2)
	b.delay = float(prm("throw_warn", 1.0))
	b.damage_ratio = float(prm("throw_damage", 0.12)) * damage_mult
	elem_into(b)
	combat.add_ground(b, at)
	get_tree().create_timer(b.delay).timeout.connect( func():
		if not dead:
			call_minion(&"tide_drowned", at, int(prm("wave_cap", 6))))


func _last_page() -> void:
	_last_page_done = true
	big_warning("last_page")
	_say("……米拉。")
	FxLib.rally(combat.feedback, self, TILE * 4.0, Color(0.7, 0.9, 1.0))
	for c: Vector2i in core_cells:
		FxLib.glow(combat.feedback, MapGrid.center(c), 14.0, Color(1.0, 0.95, 0.7))
	go(&"page")


func _page_hit() -> void:
	go(&"idle")
	combat.feedback.shake(0.9)
	combat.feedback.play(&"sluice_open", 0.0, 0.0)
	for i in 10:
		FxLib.splash(combat.feedback, _center + Vector2.from_angle(i * TAU / 10.0) * TILE * 4.0, 1.6)
	var pl := _player()
	if pl != null and not pl.dead and not core_cells.has(MapGrid.cell_of(pl.global_position)):
		hit_player(pl, float(prm("page_damage", 0.45)), 30.0, (_center - pl.global_position).normalized())
	for m in minions:
		if is_instance_valid(m) and not m.dead and not core_cells.has(MapGrid.cell_of(m.global_position)):
			m.die()


func _drown_check() -> void:
	var pl := _player() as Player
	if pl == null or pl.dead:
		return
	var c := MapGrid.cell_of(pl.global_position)
	for w in pad_w + walk_w + ring_w:
		if w.drowns(c):
			pl.death_cause = "被潮水淹没"
			FxLib.splash(combat.feedback, pl.global_position, 1.4)
			pl.life = 0.0
			pl.die()
			return


class LotMark extends Node2D:
	var boss: Node
	var holder: Actor
	var time_left := 5.0
	var damage := 0.3
	var _shown := -1

	func _process(delta: float) -> void:
		if holder == null or not is_instance_valid(holder) or holder.dead or boss == null or not is_instance_valid(boss):
			queue_free()
			return
		time_left -= delta
		global_position = holder.global_position + Vector2(0, - holder.body_height - 14)
		if holder is Player:
			for e in Combat.of(self).enemies():
				var m := e as Monster
				if m != null and m.kind == &"tide_drowned" and not m.dead and m.global_position.distance_to(holder.global_position) < 22.0:
					holder = m
					Combat.of(self).damage_text(m.global_position + Vector2(0, -30), "签转给它了", Color(0.7, 1.0, 0.7))
					break
		var s := ceili(time_left)
		if s != _shown:
			_shown = s
			queue_redraw()
		if time_left <= 0.0:
			_burst()

	func _burst() -> void:
		var at := holder.global_position
		if holder is Monster and not holder.dead:
			holder.die()
		var b := DelayedBlast.new()
		b.level = (boss as Monster).level
		b.style = "geyser"
		b.radius = 1.3 * 32.0
		b.delay = 0.35
		b.damage_ratio = damage
		(boss as Monster).elem_into(b)
		Combat.of(self).add_ground(b, at)
		queue_free()

	func _draw() -> void:
		draw_line(Vector2(-2, 6), Vector2(3, -8), Color(0.15, 0.1, 0.05), 3.0)
		draw_line(Vector2(-2, 6), Vector2(3, -8), Color(0.95, 0.8, 0.4), 1.0)
		draw_string(ThemeDB.fallback_font, Vector2(6, 0), str(maxi(_shown, 0)), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.85, 0.5))


class AltarStake extends Breakable:
	static func make(hits: int) -> AltarStake:
		var s := AltarStake.new(&"altar_stake", {"path": "res://assets/quest/stake_bound.png", "base": [1, 1]},
			{"path": "res://assets/quest/stake_freed.png"})
		s._hits = hits
		return s

	func special() -> bool:
		return true
