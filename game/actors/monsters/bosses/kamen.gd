extends Boss


const SWING_HALF := 0.9

var _cd := 0.0
var _coin_cd := 0.0
var _smash_cd := 0.0
var _horns := 0
var _dir := Vector2.RIGHT
var _my_cracks: Array = []


func _setup() -> void:
	_cd = 1.0
	_coin_cd = 2.5
	_smash_cd = float(prm("smash_cd", 9.0)) * 0.5
	_horns = 0


func reset_fight() -> void:
	super.reset_fight()
	_clear_cracks()
	_setup()


func _on_died() -> void:
	super._on_died()
	_clear_cracks()


func _clear_cracks() -> void:
	for c in _my_cracks:
		if is_instance_valid(c):
			FxLib.dust(combat.feedback, (c as Node2D).global_position, 2, 6.0)
			c.queue_free()
	_my_cracks.clear()


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_coin_cd -= delta
	_smash_cd -= delta
	match state:
		&"swing":
			anim.pose_lean = -3.0
			if state_t >= float(prm("windup", 0.6)):
				_swing()
			return Vector2.ZERO
		&"coins":
			anim.pose_stretch = 2.0
			if state_t >= 0.4:
				anim.pose_stretch = 0.0
				_throw_coins(p)
			return Vector2.ZERO
		&"smash":
			anim.pose_stretch = - roundf(3.0 * minf(state_t / float(prm("smash_warn", 1.0)), 1.0))
			if state_t >= float(prm("smash_warn", 1.0)):
				_smash(p)
			return Vector2.ZERO
		&"horn":
			anim.jitter(1.5, 0.05)
			if state_t >= 0.6:
				_horn(p)
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	face(p.global_position)
	var ratio := life / max_life
	if _horns < 3 and ratio <= 0.75 - 0.25 * _horns:
		_horns += 1
		combat.feedback.play(StringName(prm("sfx_horn", "caravan_horn")), -1.0, 0.05)
		FxLib.rally(combat.feedback, self, arena_radius * 0.5, Color(1.0, 0.85, 0.55))
		go(&"horn")
		return Vector2.ZERO
	if _smash_cd <= 0.0:
		_smash_cd = float(prm("smash_cd", 9.0)) * randf_range(0.9, 1.1)
		_dir = (p.global_position - global_position).normalized()
		big_warning("smash")
		telegraph_line(_dir, tiles("smash_len", 7.0), TILE, float(prm("smash_warn", 1.0)))
		combat.feedback.play(&"brute_swing", -4.0, 0.1)
		go(&"smash")
		return Vector2.ZERO
	if in_reach(p, tiles("reach", 1.6)) and _cd <= 0.0:
		_dir = (p.global_position - global_position).normalized()
		telegraph_cone(_dir, tiles("reach", 1.6) + radius, SWING_HALF, float(prm("windup", 0.6)))
		go(&"swing")
		return Vector2.ZERO
	if _coin_cd <= 0.0:
		_coin_cd = float(prm("coin_cd", 6.0)) * randf_range(0.9, 1.1)
		big_warning("coins")
		go(&"coins")
		return Vector2.ZERO
	return Vector2.ZERO


func _swing() -> void:
	anim.pose_lean = 0.0
	anim.kick(6.0, -2.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	var r := tiles("reach", 1.6) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	_cd = float(prm("cooldown", 1.8))
	go(&"idle")
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.1)), 12.0)


func _throw_coins(p: Actor) -> void:
	go(&"idle")
	if p == null:
		return
	combat.feedback.play(&"coins", -2.0, 0.1)
	FxLib.sparks(combat.feedback, center() + Vector2(facing * 10.0, -6.0), Vector2(facing, -0.6), 8, 0.8)
	var once := {}
	for i in int(prm("coin_count", 4)):
		var at := p.global_position
		if i > 0:
			at += Vector2.from_angle(randf() * TAU) * TILE * randf_range(1.6, 3.0)
		at = combat.map.nearest_walkable(at) if combat.map != null else at
		var warn := float(prm("coin_warn", 0.8)) + i * 0.12
		var b := DelayedBlast.new()
		b.level = level
		b.radius = tiles("coin_radius", 1.0)
		b.delay = warn
		b.damage_ratio = float(prm("coin_damage", 0.05)) * damage_mult
		b.once = once
		elem_into(b, &"coins")
		combat.add_ground(b, at)
		get_tree().create_timer(warn).timeout.connect(_coin_slick.bind(at))


func _coin_slick(at: Vector2) -> void:
	if dead or not is_inside_tree():
		return
	var r := tiles("slick_radius", 1.6)
	var t := float(prm("slick_time", 7.0))
	var s := CoinSlick.new()
	s.r = r
	s.life = t
	combat.add_ground(s, at)
	if combat.frost != null:
		combat.frost.add_slick(at, r, t)
	combat.feedback.play(&"coins", -6.0, 0.15)


func _smash(p: Actor) -> void:
	go(&"idle")
	anim.pose_stretch = 0.0
	anim.kick(2.0, -6.0)
	combat.feedback.shake(0.4)
	combat.feedback.play(&"ice_shatter", 0.0, 0.05)
	var ln := tiles("smash_len", 7.0)
	var from := global_position + _dir * radius
	for f: Actor in friends_in(global_position + _dir * ln * 0.5, ln * 0.5 + 8.0):
		var v := f.global_position - global_position
		var along := v.dot(_dir)
		if along >= 0.0 and along <= ln and absf(v.dot(_dir.orthogonal())) <= TILE * 0.5 + f.radius:
			hit_player(f, float(prm("smash_damage", 0.12)), 10.0, _dir, &"smash")
	var fr := combat.frost
	var step := 22.0
	var n := int(ln / step)
	for i in n:
		var at := from + _dir * (i + 0.5) * step
		FxLib.ice_shatter(combat.feedback, at, false, 6.0)
		if fr != null and fr.on_ice(at) and combat.map != null and combat.map.walkable(MapGrid.cell_of(at)):
			_my_cracks.append(fr.add_crack(at.round(), true))
	while _my_cracks.size() > int(prm("crack_cap", 12)):
		var old = _my_cracks.pop_front()
		if is_instance_valid(old):
			old.queue_free()


func _horn(p: Actor) -> void:
	go(&"idle")
	if p == null:
		return
	var dir := (p.global_position - global_position).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(facing, 0)
	var side := dir.orthogonal()
	var n := int(prm("horn_count", 3))
	for i in n:
		var off := (float(i) - (n - 1) * 0.5) * 2.0 * TILE
		var at := global_position - dir * TILE * 1.5 + side * off
		var m := call_minion(&"pack_mule", at, int(prm("horn_cap", 6)))
		if m == null:
			continue
		m.set_meta(&"summoned", true)
		var lane := m.global_position.distance_to(p.global_position + side * off) / TILE + 3.0
		m.def = m.def.duplicate()
		m.def["warn"] = float(prm("horn_warn", 1.2))
		m.def["charge_len"] = clampf(lane, 5.0, 11.0)
		m.call(&"_begin_warn", dir)


class CoinSlick extends Node2D:
	const TEX := preload("res://assets/tiles/shared/act6_coins.png")
	var r := 48.0
	var life := 7.0
	var _t := 0.0
	var _spots: Array = []

	func _ready() -> void:
		for i in 4:
			var a := randf() * TAU
			_spots.append((Vector2(cos(a), sin(a) * 0.5) * r * randf_range(0.1, 0.6)).round())

	func _process(delta: float) -> void:
		_t += delta
		if _t >= life:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var fade := clampf((life - _t) / 0.8, 0.0, 1.0)
		var k := 0.5 + 0.5 * sin(_t * 3.0)
		var sq := Vector2(1.0, 0.5)
		PrimDraw.disc(self, Vector2.ZERO, r, Color(0.75, 0.88, 1.0, (0.1 + 0.05 * k) * fade), sq, 40)
		PrimDraw.arc(self, Vector2.ZERO, r, 0.0, TAU, 40, Color(0.85, 0.95, 1.0, 0.5 * fade), 1.0, sq)
		for s: Vector2 in _spots:
			draw_texture(TEX, s - Vector2(7, 3), Color(1, 1, 1, fade))
