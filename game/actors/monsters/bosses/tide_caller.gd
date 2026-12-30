extends Boss


const SWING_HALF := 0.9
const BELL_REACH := 1.6
const WALK_GIVE_UP := 5.0

var bells: Array[TideBell] = []
var patches: Array[WaterPatch] = []
var _blocked := {}
var _cd := 0.0
var _ring_cd := 0.0
var _charge_cd := 0.0
var _target := -1
var _dir := Vector2.RIGHT
var _from := Vector2.ZERO
var _hit := false
var _wob := 0.0


func setup_arena(g: MapGrid, bs: Array[TideBell]) -> void:
	bells = bs
	bells.sort_custom( func(a: TideBell, b: TideBell) -> bool: return a.side < b.side)
	var lv := get_parent().get_parent()
	var origin := MapGrid.cell_of(global_position) / MapGenerator.BLOCK * MapGenerator.BLOCK
	var sides: Array = []
	for i in bells.size():
		var arr: Array[Vector2i] = []
		sides.append(arr)
	for y in MapGenerator.BLOCK:
		for x in MapGenerator.BLOCK:
			var c := origin + Vector2i(x, y)
			if g.at(c) != MapGrid.GROUND_B or bells.is_empty():
				continue
			var best := 0
			var best_a := INF
			var a := (MapGrid.center(c) - arena_center).angle()
			for i in bells.size():
				var d := absf(angle_difference(a, (bells[i].global_position - arena_center).angle()))
				if d < best_a:
					best_a = d
					best = i
			(sides[best] as Array[Vector2i]).append(c)
	for i in bells.size():
		var w := WaterPatch.new()
		w.flood_time = float(prm("flood_time", 5.0))
		lv.add_child(w)
		lv.move_child(w, get_parent().get_index())
		w.setup(sides[i])
		patches.append(w)
		bells[i].rung.connect(_on_bell_rung)


func _setup() -> void:
	_cd = 0.8
	_ring_cd = 3.0
	_charge_cd = float(prm("charge_cd", 7.0)) * 0.6
	_target = -1
	_blocked.clear()


func reset_fight() -> void:
	_calm()
	super.reset_fight()


func _on_died() -> void:
	_calm()
	super._on_died()


func _calm() -> void:
	for w in patches:
		w.drain()
	for b in bells:
		b.rearm()
	_blocked.clear()


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_ring_cd -= delta
	_charge_cd -= delta
	_drown_check(p)
	match state:
		&"to_bell":
			if _target < 0 or _blocked.has(_target):
				_pick_bell()
				if _target < 0:
					_rage()
				return Vector2.ZERO
			var bp := bells[_target].global_position
			if global_position.distance_to(bp) <= BELL_REACH * TILE or state_t >= WALK_GIVE_UP:
				face(bp)
				part_raise(float(prm("ring_windup", 0.7)), -150.0)
				go(&"ring")
				return Vector2.ZERO
			return _wobble((bp - global_position).normalized() * move_speed, delta)
		&"ring":
			anim.pose_stretch = 2.0
			if _target >= 0 and _blocked.has(_target):
				anim.pose_stretch = 0.0
				go(&"to_bell")
				return Vector2.ZERO
			if state_t >= float(prm("ring_windup", 0.7)):
				_ring()
			return Vector2.ZERO
		&"swing":
			anim.pose_lean = -3.0
			if state_t >= float(prm("windup", 0.5)):
				_swing()
			return Vector2.ZERO
		&"charge_warn":
			anim.pose_lean = 2.0
			if state_t >= float(prm("charge_warn", 0.8)):
				anim.pose_lean = 0.0
				_from = global_position
				_hit = false
				combat.feedback.play(&"knight_charge", -2.0, 0.05)
				go(&"charge")
			return Vector2.ZERO
		&"charge":
			if not _hit and p != null and dist_to(p) <= radius + p.radius + 4.0:
				_hit = true
				hit_player(p, float(prm("charge_damage", 0.12)), tiles("charge_knock", 1.5), _dir, &"charge")
				combat.feedback.shake(0.25)
			if global_position.distance_to(_from) >= tiles("charge_len", 6.0) or (state_t > 0.2 and velocity.length() < 10.0):
				apply_vulnerable(0.5, float(prm("stagger", 1.2)))
				go(&"stagger")
				return Vector2.ZERO
			if int(state_t * 30.0) % 2 == 0:
				FxLib.dust(combat.feedback, global_position, 1, 3.0, - _dir)
			return _dir * tiles("charge_speed", 9.0)
		&"stagger":
			anim.pose_stretch = -1.0 if int(state_t * 5.0) % 2 == 0 else 0.0
			if state_t >= float(prm("stagger", 1.2)):
				anim.pose_stretch = 0.0
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	if _ring_cd <= 0.0 and not bells.is_empty():
		_ring_cd = float(prm("ring_cd", 8.0))
		_pick_bell()
		if _target < 0:
			_rage()
			return Vector2.ZERO
		big_warning("bell")
		go(&"to_bell")
		return Vector2.ZERO
	if _charge_cd <= 0.0 and dist_to(p) > 2.5 * TILE:
		_charge_cd = float(prm("charge_cd", 7.0))
		_begin_charge(p)
		return Vector2.ZERO
	if in_reach(p, tiles("reach", 1.4)):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			var w := float(prm("windup", 0.5))
			telegraph_cone(_dir, tiles("reach", 1.4) + radius, SWING_HALF, w)
			part_raise(w)
			go(&"swing")
		return Vector2.ZERO
	return _wobble(chase(p), delta)


func _wobble(v: Vector2, delta: float) -> Vector2:
	_wob += delta * 2.6
	var side := Vector2( - v.y, v.x) * sin(_wob) * 0.6
	anim.pose_lean = roundf(sin(_wob) * 2.0)
	return v + side


func _pick_bell() -> void:
	_target = -1
	var best := INF
	for i in bells.size():
		if _blocked.has(i) or not patches[i].idle():
			continue
		var d := global_position.distance_to(bells[i].global_position) + randf() * TILE * 3.0
		if d < best:
			best = d
			_target = i


func _ring() -> void:
	anim.pose_stretch = 0.0
	anim.kick(6.0, -3.0)
	part_swing(80.0)
	go(&"idle")
	var b := bells[_target]
	b.ring_by_boss()
	combat.feedback.shake(0.4)
	var wave := BellWave.new()
	wave.level = level
	wave.damage_ratio = float(prm("wave_damage", 0.1)) * damage_mult
	wave.speed = tiles("wave_speed", 4.5)
	wave.max_r = tiles("wave_range", 9.0)
	combat.add_ground(wave, b.global_position)
	patches[_target].warn(float(prm("flood_warn", 1.0)))
	_end_round()


func _end_round() -> void:
	_blocked.clear()
	for i in bells.size():
		if i != _target:
			bells[i].rearm()
	_target = -1


func _rage() -> void:
	combat.feedback.play(StringName(prm("sfx_notice", "")), 0.0, 0.05)
	FxLib.rally(combat.feedback, self, TILE * 2.0, Color(0.9, 0.5, 0.4))
	_end_round()
	var p := _player()
	if p != null:
		_begin_charge(p)
	else:
		go(&"idle")


func _begin_charge(p: Actor) -> void:
	_dir = (p.global_position - global_position).normalized().rotated(randf_range(-0.25, 0.25))
	face(global_position + _dir)
	telegraph_line(_dir, tiles("charge_len", 6.0), TILE, float(prm("charge_warn", 0.8)))
	go(&"charge_warn")


func _swing() -> void:
	anim.pose_lean = 0.0
	anim.kick(7.0, -2.0)
	part_swing(70.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	var r := tiles("reach", 1.4) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	_cd = float(prm("cooldown", 1.6))
	go(&"idle")
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.1)), 12.0)


func _on_bell_rung(bell: TideBell, by_player: bool) -> void:
	if not by_player or dead:
		return
	_blocked[bell.side] = true
	if bell.side < patches.size() and patches[bell.side].is_warning():
		patches[bell.side].drain()
	FxLib.glow(combat.feedback, bell.global_position + Vector2(0, -20), 22.0, Color(0.7, 0.92, 1.0))


func _drown_check(_p: Actor) -> void:
	var pl := _player() as Player
	if pl == null or pl.dead:
		return
	var c := MapGrid.cell_of(pl.global_position)
	for w in patches:
		if w.drowns(c):
			pl.death_cause = "被潮水淹没"
			FxLib.splash(combat.feedback, pl.global_position, 1.4)
			pl.life = 0.0
			pl.die()
			return
