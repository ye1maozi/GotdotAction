extends Boss


const DIR := "res://assets/placeholder/monsters/"
const FORMS := ["dark_god_blood", "dark_god_bone", "dark_god_fire", "dark_god"]
const AT := [0.75, 0.5, 0.25]
const QUOTES := ["“我想守住封印……”", "“站好……所有人都站好……”", "“别让它灭……”", "“没有人骗过谁。”"]
const LAST_WORDS := "“你……是你把小鬼赶走的？谢谢你。”"
const CHANGE_TIME := 2.0
const CHARGE_STUN := 2.0
const SUCK_ON := 6.0
const SPIKE_STEP := 1.1
const SPIKE_GAP := 0.07
const SPIKE_FAN := 0.42
const STRIPES := 7
const STRIPE_W := 2.4
const TINTS := [Color(1.0, 0.7, 0.7), Color(0.65, 0.9, 1.0), Color(1.0, 0.6, 0.25), Color(0.7, 0.55, 1.0)]

var form := 0
var _a_cd := 0.0
var _b_cd := 0.0
var _dir := Vector2.RIGHT
var _room := Rect2()
var _spots: Array[Vector2] = []
var _cage_at := Vector2.ZERO
var _charge_left := 0.0
var _charge_hit := {}
var _suck_left := 0.0
var _suck_sfx_t := 0.0
var _heat_t := 0.0
var _flood: FloodRing
var _waves := 0
var _spoke := false
var _trail_d := 0.0
var _cage_again := false
var _fire_t := 0.0


func _setup() -> void:
	form = 0
	_a_cd = 1.5
	_b_cd = 4.0
	_suck_left = 0.0
	_waves = 0
	_spoke = false
	invulnerable = false
	hover = 6.0
	float_amp = 2.0
	walks = false
	body.texture = load(DIR + FORMS[0] + ".png")
	_room = Rect2(home + Vector2(-12.5, -1.5) * TILE, Vector2(25.0, 16.0) * TILE)
	arena_center = _room.get_center()
	arena_radius = 7.5 * TILE


func player_in_arena() -> bool:
	var p := _player()
	return p != null and _room.has_point(p.global_position)


func _fight(delta: float, p: Actor) -> Vector2:
	_a_cd -= delta
	_b_cd -= delta
	if not _spoke:
		_spoke = true
		_speak(QUOTES[0])
	if _suck_left > 0.0 and p != null:
		_suck(delta, p)
	match state:
		&"change":
			anim.jitter(2.0, 0.05)
			if state_t >= CHANGE_TIME:
				invulnerable = false
				go(&"idle")
			return Vector2.ZERO
		&"rain":
			if state_t >= float(prm("rain_warn", 1.0)):
				_rain_hit(p)
			return Vector2.ZERO
		&"charge_warn":
			anim.pose_lean = 3.0
			if state_t >= float(prm("charge_warn", 0.9)):
				_charge_left = tiles("charge_len", 12.0)
				_charge_hit = {}
				combat.feedback.play(&"queen_charge", 0.0, 0.0)
				go(&"charge")
			return Vector2.ZERO
		&"charge":
			return _charging(delta, p)
		&"dizzy":
			anim.pose_stretch = -2.0
			if state_t >= CHARGE_STUN:
				anim.pose_stretch = 0.0
				anim.pose_lean = 0.0
				go(&"idle")
			return Vector2.ZERO
		&"cage":
			if state_t >= float(prm("cage_warn", 1.0)):
				_cage_hit(p)
			return Vector2.ZERO
		&"spike":
			if state_t >= 0.3:
				_spikes()
			return Vector2.ZERO
		&"mold":
			if state_t >= 0.6:
				_mold()
			return Vector2.ZERO
		&"whisper":
			anim.pose_stretch = 3.0
			if state_t >= float(prm("whisper_windup", 0.8)):
				_whisper()
			return Vector2.ZERO
		&"stunned":
			anim.jitter(1.0, 0.05)
			if state_t >= float(prm("bell_stun", 3.0)):
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	face(p.global_position)
	if form < AT.size() and life / max_life <= AT[form]:
		_change_form()
		return Vector2.ZERO
	match form:
		0:
			if _a_cd <= 0.0:
				_start_rain(p)
			elif _b_cd <= 0.0:
				_start_charge(p)
		1:
			if _a_cd <= 0.0:
				_start_cage(p)
			elif _b_cd <= 0.0:
				_start_spikes(p)
		2:
			if _a_cd <= 0.0:
				_a_cd = float(prm("suck_cd", 11.0))
				_suck_left = SUCK_ON
				big_warning("suck")
			elif _b_cd <= 0.0 and _suck_left <= 0.0:
				_b_cd = float(prm("mold_cd", 8.0))
				big_warning("mold")
				go(&"mold")
		_:
			if _a_cd <= 0.0:
				_a_cd = float(prm("whisper_cd", 6.0)) * (ECHO_WHISPER if echo else 1.0)
				big_warning("whisper")
				go(&"whisper")
			elif _b_cd <= 0.0:
				if randf() < 0.5:
					_start_rain(p)
				else:
					_start_spikes(p)
	return Vector2.ZERO


func _start_rain(p: Actor) -> void:
	if form == 0:
		_a_cd = float(prm("rain_cd", 7.0))
	else:
		_b_cd = float(prm("mix_cd", 5.0))
	combat.feedback.play(&"blood_rain")
	big_warning("rain")
	var warn := float(prm("rain_warn", 1.0))
	var r := tiles("rain_radius", 1.2)
	_spots.clear()
	_spots.append(p.global_position)
	for i in int(prm("rain_count", 9) * (ECHO_RAIN if echo else 1.0)):
		_spots.append(arena_point(randf() * TAU, sqrt(randf()) * 0.95))
	for at in _spots:
		telegraph_circle(at, r, warn)
	go(&"rain")


func _rain_hit(p: Actor) -> void:
	var r := tiles("rain_radius", 1.2)
	var hit := {}
	for at in _spots:
		FxLib.glow(combat.feedback, at, r, Color(0.9, 0.1, 0.1), true)
		FxBoss.blood_rain(combat.feedback, at, r)
		for f in friends_in(at, r):
			if not hit.has(f):
				hit[f] = true
				hit_player(f, float(prm("rain_damage", 0.14)))
	combat.feedback.shake(0.5)
	_spots.clear()
	go(&"idle")


func _start_charge(p: Actor) -> void:
	_b_cd = float(prm("charge_cd", 8.0))
	_dir = (p.global_position - global_position).normalized()
	telegraph_line(_dir, tiles("charge_len", 12.0), radius * 2.0 + 8.0, float(prm("charge_warn", 0.9)))
	big_warning("charge")
	go(&"charge_warn")


func _charging(delta: float, p: Actor) -> Vector2:
	var step := tiles("charge_speed", 14.0) * delta
	var next := global_position + _dir * (step + radius)
	if combat.map != null and not combat.map.walkable_at(next):
		combat.feedback.play(&"queen_stun")
		combat.feedback.shake(0.8)
		FxLib.dust_ring(combat.feedback, next, 12, 10.0, 70.0)
		anim.pose_lean = -2.0
		apply_vulnerable(0.5, CHARGE_STUN)
		go(&"dizzy")
		return Vector2.ZERO
	_charge_left -= step
	if echo:
		_trail_d += step
		if _trail_d >= ECHO_TRAIL_STEP:
			_trail_d = 0.0
			echo_trail(global_position)
	for f in combat.friends():
		if not _charge_hit.has(f) and dist_to(f) <= radius + f.radius + 4.0:
			_charge_hit[f] = true
			hit_player(f, float(prm("charge_damage", 0.16)), TILE * 1.5, _dir)
	if _charge_left <= 0.0:
		anim.pose_lean = 0.0
		go(&"idle")
		return Vector2.ZERO
	return _dir * tiles("charge_speed", 14.0)


func _start_cage(p: Actor) -> void:
	_a_cd = float(prm("cage_cd", 11.0))
	var h := _player()
	_cage_at = (h if h != null else p).global_position
	telegraph_circle(_cage_at, tiles("cage_radius", 1.1), float(prm("cage_warn", 1.0)))
	big_warning("cage")
	combat.feedback.play(&"chant", -2.0)
	go(&"cage")


func _cage_hit(p: Actor) -> void:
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
	_b_cd = float(prm("spike_cd", 5.0)) if form == 1 else float(prm("mix_cd", 5.0))
	_dir = (p.global_position - global_position).normalized()
	big_warning("spikes")
	go(&"spike")


func _spikes() -> void:
	combat.feedback.play(&"bone_bolt", -2.0)
	combat.feedback.shake(0.3)
	go(&"idle")
	for a in [ - SPIKE_FAN, 0.0, SPIKE_FAN]:
		var once := {}
		var d: Vector2 = _dir.rotated(a)
		for i in int(prm("spike_count", 9)):
			var at: Vector2 = global_position + d * (radius + TILE * SPIKE_STEP * (i + 1))
			if combat.map != null and not combat.map.walkable_at(at):
				break
			var b := DelayedBlast.new()
			b.level = level
			b.radius = tiles("spike_radius", 0.8)
			b.delay = float(prm("spike_warn", 0.55)) + SPIKE_GAP * i
			b.damage_ratio = float(prm("spike_damage", 0.12)) * damage_mult
			b.style = "spike"
			b.once = once
			combat.add_ground(b, at)


func _suck(delta: float, p: Actor) -> void:
	_suck_left -= delta
	for f in combat.friends():
		f.knockback(global_position - f.global_position, tiles("suck_speed", 2.0) * delta)
	_suck_sfx_t -= delta
	if _suck_sfx_t <= 0.0:
		_suck_sfx_t = 2.2
		combat.feedback.play(&"furnace_suck", -5.0, 0.0)
	_heat_t -= delta
	if _heat_t <= 0.0:
		_heat_t = 0.5
		for f in friends_in(global_position, tiles("mouth_radius", 3.0)):
			hit_player(f, float(prm("mouth_damage", 0.04)), 0.0, Vector2.ZERO, &"mouth")
	if echo:
		_fire_t -= delta
		if _fire_t <= 0.0:
			_fire_t = ECHO_FIRE_EVERY
			echo_fire(p.global_position + Vector2.from_angle(randf() * TAU) * randf_range(1.0, 2.5) * TILE)


func _mold() -> void:
	combat.feedback.play(&"mold_ignite", 0.0, 0.0)
	combat.feedback.shake(0.3)
	go(&"idle")
	var w := STRIPE_W * TILE
	var vertical := randf() < 0.5
	for wave in 2:
		var s := FireStripes.new()
		s.level = level
		s.delay = float(wave) * float(prm("mold_gap", 1.2))
		s.warn = float(prm("mold_warn", 1.0))
		s.damage_ratio = float(prm("mold_damage", 0.14)) * damage_mult
		for i in STRIPES:
			if i % 2 != wave:
				continue
			var off := (float(i) - (STRIPES - 1) * 0.5) * w
			var r := Rect2(_room.position.x + _room.size.x * 0.5 + off - w * 0.5, _room.position.y, w, _room.size.y) if vertical\
			else Rect2(_room.position.x, _room.position.y + _room.size.y * 0.5 + off - w * 0.5, _room.size.x, w)
			s.rects.append(r.intersection(_room))
		combat.add_ground(s, Vector2.ZERO)


func _whisper() -> void:
	anim.pose_stretch = 0.0
	_waves += 1
	if combat.session.quests.flag("bell_cast") and _waves % 2 == 0:
		combat.feedback.play(&"bell_toll", 0.0, 0.0)
		combat.feedback.shake(0.6)
		combat.feedback.flash(Color(1.0, 0.9, 0.6), 0.2)
		_speak("远处传来钟声：它的低语断了")
		anim.flash(0.3, Color(1.0, 0.95, 0.8))
		apply_vulnerable(0.5, float(prm("bell_stun", 3.0)))
		go(&"stunned")
		return
	combat.feedback.play(&"whisper_wave", 0.0, 0.0)
	var w := WhisperWave.new()
	w.level = level
	w.speed = tiles("wave_speed", 6.0)
	w.max_r = _room.size.length()
	w.damage_ratio = float(prm("wave_damage", 0.16)) * damage_mult
	combat.add_ground(w, global_position)
	go(&"idle")


func _change_form() -> void:
	form += 1
	invulnerable = true
	_suck_left = 0.0
	clear_telegraphs()
	_drain()
	go(&"change")
	_a_cd = CHANGE_TIME + 1.0
	_b_cd = CHANGE_TIME + 3.0
	body.texture = load(DIR + FORMS[form] + ".png")
	combat.feedback.play(StringName(prm("sfx_notice", "")))
	combat.feedback.shake(1.0)
	combat.feedback.flash(TINTS[form], 0.3)
	FxLib.rally(combat.feedback, self, 4.0 * TILE, TINTS[form])
	FxBoss.god_shift(combat.feedback, self, TINTS[form], 4.0 * TILE)
	_speak(QUOTES[form])
	if form == 1:
		big_warning("flood")
		_flood = FloodRing.new()
		_flood.room = _room
		var keep := Vector2(14.0, 9.0) * TILE
		_flood.final_rect = Rect2(_room.get_center() - keep * 0.5, keep)
		_flood.time = float(prm("flood_time", 20.0))
		_flood.damage_ratio = float(prm("flood_damage", 0.015)) * damage_mult
		_flood.level = level
		combat.add_ground(_flood, Vector2.ZERO)
		combat.feedback.play(&"flood_rise", -1.0)


func _speak(text: String) -> void:
	if combat.on_big_warning.is_valid():
		combat.on_big_warning.call(text)


func _drain() -> void:
	if is_instance_valid(_flood):
		_flood.drain()
	_flood = null


func reset_fight() -> void:
	_drain()
	super.reset_fight()


func _on_died() -> void:
	_drain()
	_speak(LAST_WORDS)
	super._on_died()


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	if state != &"change":
		go(&"idle")


func stun(seconds: float) -> void:
	if state in [&"change", &"charge", &"stunned"]:
		return
	super.stun(seconds)
