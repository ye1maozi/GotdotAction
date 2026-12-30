extends Boss


const NAMES_TIME := 2.5
const PACE := 1.4
const FAN := 0.42
const SPIKE_STEP := 1.1
const SPIKE_GAP := 0.07

var phase := 1
var _sweep_cd := 0.0
var _raise_cd := 0.0
var _cage_cd := 0.0
var _spike_cd := 0.0
var _dir := Vector2.RIGHT
var _cage_at := Vector2.ZERO
var _room := Rect2()
var _flood: FloodRing
var _cage_again := false


func _setup() -> void:
	phase = 1
	_sweep_cd = 1.0
	_raise_cd = 4.0
	_cage_cd = 7.0
	_spike_cd = 3.0
	invulnerable = false
	anim.tint = Color.WHITE
	_room = Rect2(home + Vector2(-12.5, -1.5) * TILE, Vector2(25.0, 16.0) * TILE)
	arena_center = _room.get_center()
	arena_radius = 7.5 * TILE


func player_in_arena() -> bool:
	var p := _player()
	return p != null and _room.has_point(p.global_position)


func _fight(delta: float, p: Actor) -> Vector2:
	var k := delta * (PACE if phase == 2 else 1.0)
	_sweep_cd -= k
	_raise_cd -= k
	_cage_cd -= k
	_spike_cd -= k
	match state:
		&"sweep":
			anim.pose_lean = -3.0
			if state_t >= float(prm("sweep_warn", 0.7)):
				_sweep(p)
			return Vector2.ZERO
		&"chant":
			anim.jitter(1.0, 0.05)
			if int(state_t * 8.0) % 2 == 0:
				FxLib.glow(combat.feedback, hand_pos(), 10.0, Color(0.35, 0.85, 0.9))
			if state_t >= float(prm("raise_time", 0.8)):
				_raise()
			return Vector2.ZERO
		&"cage":
			if state_t >= float(prm("cage_warn", 1.0)):
				_cage_hit(p)
			return Vector2.ZERO
		&"spike":
			if state_t >= float(prm("spike_windup", 0.45)):
				_spikes()
			return Vector2.ZERO
		&"names":
			anim.jitter(2.0, 0.05)
			if state_t >= NAMES_TIME:
				invulnerable = false
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	face(p.global_position)
	if phase == 1 and life / max_life <= 0.5:
		_change_phase()
		return Vector2.ZERO
	if _cage_cd <= 0.0:
		_start_cage(p)
		return Vector2.ZERO
	if _raise_cd <= 0.0:
		_raise_cd = float(prm("raise_cd", 10.0))
		part_raise(0.3, -150.0)
		combat.feedback.play(&"chant", -2.0)
		go(&"chant")
		return Vector2.ZERO
	var reach := tiles("sweep_radius", 2.5)
	if dist_to(p) <= reach * 0.8 + radius:
		if _sweep_cd <= 0.0:
			_start_sweep(p)
		return Vector2.ZERO
	if _spike_cd <= 0.0:
		_start_spikes(p)
		return Vector2.ZERO
	return chase(p)


func _start_sweep(p: Actor) -> void:
	_dir = (p.global_position - global_position).normalized()
	var w := float(prm("sweep_warn", 0.7))
	telegraph_cone(_dir, tiles("sweep_radius", 2.5) + radius, deg_to_rad(float(prm("sweep_angle", 110.0)) * 0.5), w)
	part_raise(w)
	go(&"sweep")


func _sweep(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -2.0)
	part_swing(70.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	_sweep_cd = float(prm("sweep_cd", 2.6))
	var r := tiles("sweep_radius", 2.5) + radius
	var half := deg_to_rad(float(prm("sweep_angle", 110.0)) * 0.5)
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, half)
	FxBoss.king_sweep(combat.feedback, global_position, _dir, r, half)
	go(&"idle")
	hit_cone(_dir, r, half + 0.15, float(prm("damage", 0.11)), 20.0)


func _raise() -> void:
	part_swing(0.0)
	combat.feedback.play(&"revive")
	go(&"idle")
	var cap := int(prm("raise_cap", 6))
	for i in int(prm("raise_count", 3)):
		_soldier(arena_point(randf() * TAU, randf_range(0.4, 0.9)), cap)


func _soldier(at: Vector2, cap: int) -> void:
	FxLib.glow(combat.feedback, at, 12.0, Color(0.35, 0.85, 0.9), true)
	var m := call_minion(&"royal_guard", at, cap)
	if m != null:
		FxShards.assemble(combat.feedback, m, 0.5)
		if echo:
			m.champion = true
			var rng := RandomNumberGenerator.new()
			rng.randomize()
			MonsterAffixes.roll(m, "champion", maxi(combat.session.tier(), 1), rng)


func _start_cage(p: Actor) -> void:
	_cage_cd = float(prm("cage_cd", 12.0))
	var h := _player()
	_cage_at = (h if h != null else p).global_position
	telegraph_circle(_cage_at, tiles("cage_radius", 1.1), float(prm("cage_warn", 1.0)))
	big_warning("cage")
	part_raise(0.3, -140.0)
	combat.feedback.play(&"chant", -2.0)
	go(&"cage")


func _cage_hit(p: Actor) -> void:
	part_swing(0.0)
	go(&"idle")
	var r := tiles("cage_radius", 1.1)
	FxLib.bone_spikes(combat.feedback, _cage_at, r)
	hit_circle(_cage_at, r, float(prm("cage_damage", 0.06)))
	var h := _player()
	if h != null and h.global_position.distance_to(_cage_at) <= r + h.radius:
		combat.feedback.play(&"bone_cage")
		var c := call_minion(&"bone_cage", h.global_position)
		c.global_position = h.global_position
	if echo and not _cage_again and p != null:
		_cage_again = true
		_start_cage(p)
	else:
		_cage_again = false


func _start_spikes(p: Actor) -> void:
	_spike_cd = float(prm("spike_cd", 6.0))
	_dir = (p.global_position - global_position).normalized()
	big_warning("spikes")
	part_raise(0.3, -120.0)
	go(&"spike")


func _spikes() -> void:
	part_swing(60.0)
	combat.feedback.play(&"bone_bolt", -2.0)
	combat.feedback.shake(0.3)
	go(&"idle")
	var lanes := [0.0] if phase == 1 else [ - FAN, 0.0, FAN]
	for a in lanes:
		var once := {}
		var d: Vector2 = _dir.rotated(a)
		for i in int(prm("spike_count", 8)):
			var at: Vector2 = global_position + d * (radius + TILE * SPIKE_STEP * (i + 1))
			if combat.map != null and not combat.map.walkable_at(at):
				break
			var b := DelayedBlast.new()
			b.level = level
			b.radius = tiles("spike_radius", 0.8)
			b.delay = float(prm("spike_warn", 0.55)) + SPIKE_GAP * i
			b.damage_ratio = float(prm("spike_damage", 0.13)) * damage_mult
			b.style = "spike"
			b.once = once
			combat.add_ground(b, at)


func _change_phase() -> void:
	phase = 2
	invulnerable = true
	clear_telegraphs()
	go(&"names")
	anim.tint = Color(0.82, 0.95, 1.0)
	part_raise(0.4, -150.0)
	combat.feedback.play(StringName(prm("sfx_notice", "")))
	combat.feedback.shake(1.0)
	combat.feedback.flash(Color(0.35, 0.85, 0.9), 0.3)
	FxLib.rally(combat.feedback, self, 4.0 * TILE, Color(0.35, 0.85, 0.9))
	big_warning("flood")
	var n := int(prm("names_count", 6))
	for i in n:
		_soldier(arena_point(TAU * i / n, 0.9), int(prm("raise_cap", 6)) + n)
	_flood = FloodRing.new()
	_flood.room = _room
	var keep := Vector2(float(prm("flood_keep_x", 14.0)), float(prm("flood_keep_y", 9.0))) * TILE
	_flood.final_rect = Rect2(_room.get_center() - keep * 0.5, keep)
	_flood.time = float(prm("flood_time", 30.0))
	_flood.damage_ratio = float(prm("flood_damage", 0.015)) * damage_mult
	_flood.level = level
	combat.add_ground(_flood, Vector2.ZERO)
	combat.feedback.play(&"flood_rise", -1.0)
	for i in 8:
		FxLib.splash(combat.feedback, _room.position + Vector2(randf() * _room.size.x, randf() * _room.size.y), 1.0)


func _drain() -> void:
	if is_instance_valid(_flood):
		_flood.drain()
	_flood = null


func reset_fight() -> void:
	_drain()
	super.reset_fight()


func _on_died() -> void:
	_drain()
	super._on_died()


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	if state != &"names":
		go(&"idle")


func stun(seconds: float) -> void:
	if state == &"names":
		return
	super.stun(seconds)
