extends Monster


const BALL_TEX := preload("res://assets/placeholder/monsters/act7/ice_demon_ball.png")
const ICE := Color(0.55, 0.9, 1.0)
const ICE_HI := Color(0.9, 1.0, 1.0)
const ICE_DARK := Color(0.08, 0.2, 0.32)
const CORE := Vector2(0, -58)
const STUN_DR_WINDOW := 10.0
const SWING_HALF := 0.87
const ORDER: Array[StringName] = [&"ball", &"spires"]
const BALL_H := 240.0
const DEATH_TIME := 2.6

var lurking := false
var casting: StringName = &""
var airborne := false
var _cd := 0.0
var _skill_cd := 0.0
var _next := 0
var _dir := Vector2.RIGHT
var _tick := 0.0
var _mist_t := 0.0
var _stun_n := 0
var _stun_t := -100.0
var _ball: Sprite2D
var _core: SoftGlow
var _slams := 0
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _spires: Array = []
var _spots: Array = []
var _dropped := 0
var _wave: FrostWave
var _blown := false


func _setup() -> void:
	hit_cap = Boss.HIT_CAP
	head_bar = false
	revivable = false
	knockback_resist = 1.0
	aware = true
	walks = false
	float_amp = 2.0
	_cd = 1.2
	_skill_cd = float(prm("first_skill", 5.0))
	_ball = Sprite2D.new()
	_ball.texture = BALL_TEX
	_ball.centered = false
	_ball.offset = Vector2(-36, -72)
	_ball.visible = false
	add_child(_ball)
	_core = SoftGlow.new()
	_core.color = ICE
	_core.radius = 20.0
	_core.strength = 0.5
	_core.flicker = 0.05
	_core.position = CORE
	bob.add_child(_core)
	LightSource.attach(self, Color(0.55, 0.85, 1.0), 120.0, 0.7, 0.03, Vector2(0, -50))


func targetable() -> bool:
	return super.targetable() and not lurking and not airborne


func stun(seconds: float) -> void:
	if casting != &"":
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _stun_t > STUN_DR_WINDOW:
		_stun_n = 0
	_stun_t = now
	var s := seconds * pow(0.5, _stun_n)
	_stun_n += 1
	if s >= 0.2:
		super.stun(s)


func fear(seconds: float, from: Vector2) -> void:
	if casting == &"":
		super.fear(seconds, from)


func interrupt() -> void:
	if casting == &"":
		super.interrupt()


func _separation() -> Vector2:
	return Vector2.ZERO


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")


func body_tex() -> Texture2D:
	return load(MonsterDefs.texture_path(kind))


func _think(delta: float, p: Actor) -> Vector2:
	if not lurking:
		_drift_mist(delta)
	if casting != &"":
		_cast_step(delta)
		return Vector2.ZERO
	if lurking or p == null:
		return Vector2.ZERO
	_cd -= delta
	_skill_cd -= delta
	if state == &"swipe":
		anim.pose_lean = -3.0
		if state_t >= float(prm("windup", 0.6)):
			_swipe()
			_cd = float(prm("cooldown", 1.8))
			go(&"idle")
		return Vector2.ZERO
	if _skill_cd <= 0.0:
		cast(ORDER[_next])
		return Vector2.ZERO
	var reach := tiles("reach", 2.0)
	if in_reach(p, reach):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			telegraph_cone(_dir, reach + radius, SWING_HALF, float(prm("windup", 0.6)))
			go(&"swipe")
		return Vector2.ZERO
	return chase(p)


func _swipe() -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -2.0)
	combat.feedback.play(&"swing_heavy", -2.0, 0.08)
	combat.feedback.play(&"ice_shard", -6.0, 0.1)
	var r := tiles("reach", 2.0) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	FxArt.bits(combat.feedback, global_position + _dir * r * 0.6 + Vector2(0, -30), "cold", "spark", 6, Vector2(40.0, 120.0), Vector2(0.15, 0.3), 0.0, 1.2, _dir.angle())
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.12)), 12.0)


func _drift_mist(delta: float) -> void:
	_mist_t -= delta
	if _mist_t > 0.0 or airborne or dead:
		return
	_mist_t = 0.16
	if not on_screen() or FxLib.n(SceneFeedback.of(self), 1) <= 0:
		return
	var fx := FxParticles.new()
	fx.drag = 1.2
	for i in 2:
		var at := Vector2(randf_range(-30.0, 30.0), - randf_range(10.0, 80.0))
		fx.emit(at, Vector2(randf_range(-12.0, 12.0), randf_range(10.0, 30.0)), randf_range(0.8, 1.4),
			ICE_HI if i == 0 else Color(0.7, 0.85, 0.95), ICE_DARK, 1.0)
	combat.add_air(fx, global_position)


func cast(skill: StringName) -> void:
	if dead or casting != &"" or lurking:
		return
	if ORDER[_next] == skill:
		_next = (_next + 1) % ORDER.size()
	clear_telegraphs()
	casting = skill
	_tick = 0.0
	_slams = 0
	_dropped = 0
	_blown = false
	CrashTrail.note("冰魔放招 %s" % String(skill))
	combat.feedback.play(&"enemy_warn", 0.0, 0.0)
	combat.feedback.play(&"ice_gather", -3.0, 0.0)
	anim.flash(0.2, ICE_HI)
	go(&"warn")


func _cast_step(delta: float) -> void:
	match casting:
		&"ball": _ball_step(delta)
		&"spires": _spires_step(delta)


func _end_cast() -> void:
	casting = &""
	airborne = false
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	_skill_cd = float(prm("skill_gap", 7.0))
	_cd = 0.8
	go(&"idle")


func _gather(delta: float, up := false) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.05
	if not on_screen():
		return
	var fx := FxParticles.new()
	fx.additive = true
	var c := global_position + visual.position + CORE
	for i in 3:
		var d := Vector2.from_angle(randf() * TAU) * randf_range(30.0, 60.0)
		var v := - d * 2.4 if not up else Vector2(randf_range(-20.0, 20.0), - randf_range(120.0, 220.0))
		fx.emit(d if not up else Vector2(randf_range(-30.0, 30.0), randf_range(-10.0, 10.0)), v, 0.38,
			ICE_HI if i == 0 else ICE, ICE_DARK, 2.0)
	combat.add_air(fx, c)


func _ball_step(delta: float) -> void:
	match state:
		&"warn":
			anim.jitter(1.0, 0.1)
			_gather(delta)
			if state_t >= float(prm("ball_warn", 0.9)):
				_curl()
				go(&"ball_rest")
		&"ball_rest":
			if state_t >= float(prm("ball_rest", 0.35)):
				if _slams < int(prm("ball_count", 3)):
					_leap()
					go(&"leap")
				else:
					_uncurl()
					go(&"ball_end")
		&"leap":
			_fly(state_t / float(prm("ball_air", 1.1)))
			if state_t >= float(prm("ball_air", 1.1)):
				_slam()
				go(&"ball_rest")
		&"ball_end":
			if state_t >= 0.5:
				_end_cast()


func _curl() -> void:
	visual.visible = false
	_ball.visible = true
	_ball.position = Vector2.ZERO
	_ball.modulate = Color(1.6, 1.8, 2.0)
	var tw := create_tween()
	tw.tween_property(_ball, "modulate", Color.WHITE, 0.25)
	FxArt.shatter(combat.feedback, global_position + Vector2(0, -36), global_position, 10)
	FxArt.ring(combat.feedback, global_position, "cold", 2.0 * TILE, 6.0, 0.0, 18.0)
	combat.feedback.play(&"freeze", -2.0, 0.05)
	combat.feedback.shake(0.3)


func _leap() -> void:
	var p := combat.player
	_from = global_position
	_to = p.global_position if p != null and not p.dead else global_position
	if combat.map != null:
		_to = combat.map.nearest_walkable(_to)
	telegraph_circle(_to, tiles("ball_radius", 2.2), float(prm("ball_air", 1.1)))
	airborne = true
	set_deferred("collision_layer", 0)
	shadow.visible = false
	combat.feedback.play(&"whirl_whoosh", -4.0, 0.1)
	FxLib.leap_takeoff(combat.feedback, global_position)


func _fly(k: float) -> void:
	k = clampf(k, 0.0, 1.0)
	global_position = _from.lerp(_to, smoothstep(0.0, 1.0, k))
	var z: float
	if k < 0.45:
		var u := 1.0 - k / 0.45
		z = BALL_H * (1.0 - u * u)
	else:
		var u := (k - 0.45) / 0.55
		z = BALL_H * (1.0 - u * u)
	_ball.position = Vector2(0, - roundf(z))
	_ball.rotation = 0.0


func _slam() -> void:
	_slams += 1
	airborne = false
	collision_layer = LAYER_ENEMY
	shadow.visible = true
	_ball.position = Vector2.ZERO
	global_position = _to
	var r := tiles("ball_radius", 2.2)
	combat.feedback.play(&"ice_ball_slam", 0.0, 0.05)
	FxArt.explode(combat.feedback, global_position, r, "cold", 2)
	FxArt.ring(combat.feedback, global_position, "cold", r * 1.3, 8.0, 0.0, 16.0)
	FxArt.cracks(combat.feedback, global_position, "stone", r, 8)
	FxLib.dust_ring(combat.feedback, global_position, 18, r * 0.5, 90.0)
	FxArt.icebits(combat.feedback, global_position, 20.0, 18, Vector2(80.0, 200.0))
	combat.feedback.shake(0.7)
	for f in friends_in(global_position, r):
		_fixed_hit(f, float(prm("ball_life", 0.5)), "被冰魔的冰球砸死")
		f.knockback(f.global_position - global_position, 20.0)


func _fixed_hit(f: Actor, frac: float, cause: String) -> void:
	if f == null or f.dead or f.invulnerable:
		return
	var amount := f.max_life * frac
	if f is Player and amount >= f.life:
		(f as Player).death_cause = cause
	f.take_damage(amount / maxf(f.damage_taken_mult(), 0.01), false, global_position)


func _uncurl() -> void:
	_ball.visible = false
	visual.visible = true
	anim.set_base(body_tex())
	anim.flash(0.25, ICE_HI)
	anim.kick(0.0, -4.0)
	FxArt.shatter(combat.feedback, global_position + Vector2(0, -40), global_position, 12)
	combat.feedback.play(&"ice_shatter", -4.0, 0.1)


func _spires_step(delta: float) -> void:
	match state:
		&"warn":
			anim.pose_stretch = 3.0
			anim.pose_lean = -2.0
			_gather(delta, true)
			if state_t >= float(prm("spire_warn", 1.0)):
				_spots = _spire_spots()
				go(&"drop")
		&"drop":


			var gap := float(prm("spire_gap", 0.55))
			var fall := float(prm("spire_fall", 1.0))
			if not is_instance_valid(_wave) and not _blown:
				_charge_storm(float(_spots.size() - 1) * gap + fall)
			anim.jitter(1.5, 0.1)
			_gather(delta)
			if _dropped < _spots.size() and state_t >= _dropped * gap:
				_drop(_spots[_dropped])
				_dropped += 1
				if is_instance_valid(_wave):
					_wave.spires = _spires.filter( func(s): return is_instance_valid(s))
			if is_instance_valid(_wave) and _wave.expanding() and not _blown:
				_blow()
			if _blown:
				go(&"charge")
		&"charge":
			anim.jitter(1.5, 0.1)
			_gather(delta)
			if is_instance_valid(_wave) and _wave.expanding() and not _blown:
				_blow()
			if not is_instance_valid(_wave):
				go(&"storm_end")
		&"storm_end":
			anim.pose_stretch = -2.0
			if state_t >= float(prm("storm_recover", 1.0)):
				_end_cast()


func _spire_spots() -> Array:
	var p := combat.player
	var c := p.global_position if p != null and not p.dead else global_position + Vector2(0, 4.0 * TILE)
	var out: Array = [_walkable(c)]
	var n := int(prm("spire_count", 3))
	for i in 80:
		if out.size() >= n:
			break
		var at := _walkable(c + Vector2.from_angle(randf() * TAU) * randf_range(2.5, 4.5) * TILE)
		if at.distance_to(global_position) < 3.5 * TILE or out.any( func(q): return q.distance_to(at) < 2.6 * TILE):
			continue
		out.append(at)
	while out.size() < n:
		out.append(_walkable(c + Vector2.from_angle(randf() * TAU) * 3.0 * TILE))
	return out


func _walkable(at: Vector2) -> Vector2:
	return combat.map.nearest_walkable(at) if combat.map != null else at


func _drop(at: Vector2) -> void:
	var s := IceSpire.new()
	s.position = at
	s.fall = float(prm("spire_fall", 1.0))
	s.radius = tiles("spire_radius", 0.9)
	s.on_land = func(pos: Vector2, r: float) -> void:
		if not dead:
			hit_circle(pos, r, float(prm("spire_damage", 0.36)), 16.0, &"spire")
	get_parent().add_child(s)
	_spires.append(s)
	anim.kick(0.0, 2.0)


func _charge_storm(charge: float) -> void:
	_wave = FrostWave.new()
	_wave.charge = charge
	_wave.speed = tiles("storm_speed", 340.0)
	_wave.spires = _spires.filter( func(s): return is_instance_valid(s))
	_wave.on_reach = _storm_reach
	combat.add_ground(_wave, global_position)
	anim.flash(0.3, ICE_HI)
	combat.feedback.play(&"ice_demon_roar", 0.0, 0.0)
	combat.feedback.shake(0.4)


func _blow() -> void:
	_blown = true
	for s in _spires:
		if is_instance_valid(s):
			s.crack()
	anim.pose_stretch = 4.0
	anim.kick(0.0, -4.0)
	combat.feedback.play(&"frost_storm", 0.0, 0.0)
	FxLib.frost_burst(combat.feedback, global_position, 2.0 * TILE)
	FxArt.ring(combat.feedback, global_position, "cold", 3.0 * TILE, 10.0, 0.0, 14.0)
	combat.feedback.shake(0.9)
	combat.feedback.flash(Color(0.8, 0.92, 1.0), 0.25)
	if combat.ice_lake != null:
		var p := combat.player
		combat.ice_lake.gust((p.global_position - global_position) if p != null else Vector2.RIGHT, 2.4)


func _storm_reach(f: Actor, sheltered: bool) -> void:
	if f == null or f.dead or dead:
		return
	if sheltered:
		combat.damage_text(f.global_position + Vector2(0, - f.body_height - 10), "挡住了", ICE_HI)
		return
	if f is Player:
		_obliterate(f)
	else:
		hit_player(f, float(prm("storm_damage", 0.48)), 24.0, f.global_position - global_position, &"storm")


func _obliterate(f: Actor) -> void:
	if f.dead or f.invulnerable:
		return
	combat.damage_text(f.global_position + Vector2(0, - f.body_height - 10), "秒杀", ICE_HI)
	FxLib.frost_burst(combat.feedback, f.global_position, 1.2 * TILE)
	FxLib.glow(combat.feedback, f.center(), 36.0, ICE)
	combat.feedback.flash(Color(0.75, 0.9, 1.0), 0.4)
	combat.feedback.shake(0.8)
	CrashTrail.note("被极寒风暴冻死")
	if f._ignores_damage():
		return
	if f is Player:
		(f as Player).death_cause = "被极寒风暴冻死"
	f.life = 0.0
	f.die()


func appear(omen_seconds := 2.0) -> void:
	lurking = true
	visible = false
	set_deferred("collision_layer", 0)
	var at := global_position
	combat.feedback.play(&"ice_gather", -2.0, 0.0)
	var g := SoftGlow.new()
	g.color = ICE
	g.radius = 44.0
	g.squash = 0.5
	g.strength = 0.0
	combat.add_ground(g, at)
	var tw := g.create_tween()
	tw.tween_property(g, "strength", 0.6, omen_seconds)
	tw.tween_property(g, "strength", 0.0, 0.8)
	tw.tween_callback(g.queue_free)
	var n := int(omen_seconds / 0.08)
	for i in n:
		get_tree().create_timer(i * 0.08, false).timeout.connect( func() -> void:
			if not is_instance_valid(self):
				return
			var k := float(i) / n
			var fx := FxParticles.new()
			fx.additive = true
			fx.drag = 1.0
			for j in 3:
				var d := Vector2.from_angle(randf() * TAU) * Vector2(1.0, 0.5) * randf_range(30.0, 80.0) * (1.2 - k)
				fx.emit(d, - d * 1.6 + Vector2(0, - randf_range(10.0, 30.0)), randf_range(0.5, 0.9),
					ICE_HI if j == 0 else ICE, ICE_DARK, 2.0 if j == 0 else 1.0)
			combat.add_air(fx, at)
			combat.feedback.shake(0.03 + 0.1 * k))
	get_tree().create_timer(omen_seconds, false).timeout.connect( func() -> void:
		if not is_instance_valid(self) or dead:
			return
		entrance())


func entrance() -> void:
	visible = true
	visual.visible = false
	_ball.visible = true
	_ball.position = Vector2(0, - BALL_H)
	var tw := create_tween()
	tw.tween_property(_ball, "position:y", 0.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback( func() -> void:
		lurking = false
		collision_layer = LAYER_ENEMY
		FxArt.explode(combat.feedback, global_position, 2.0 * TILE, "cold", 2)
		FxArt.ring(combat.feedback, global_position, "cold", 2.8 * TILE, 8.0, 0.0, 16.0)
		FxLib.leap_land(combat.feedback, global_position, 2.2 * TILE)
		combat.feedback.play(&"ice_ball_slam", 0.0, 0.0)
		combat.feedback.shake(0.8))
	tw.tween_interval(0.25)
	tw.tween_callback( func() -> void:
		_uncurl()
		combat.feedback.play(&"ice_demon_roar", 0.0, 0.0)
		combat.feedback.shake(0.5))


func death_time() -> float:
	return DEATH_TIME


func _on_died() -> void:
	casting = &""
	airborne = false
	anim.still = false
	freeze_left = 0.0
	burn_stacks = 0
	chill_left = 0.0
	shock_left = 0.0
	prison_left = 0.0
	_ball.visible = false
	visual.visible = true
	for s in _spires:
		if is_instance_valid(s):
			s.shatter()
	_spires.clear()
	if is_instance_valid(_wave):
		_wave.queue_free()
	_wave = null
	_begin_death()
	combat.feedback.play(&"ice_demon_death", 0.0, 0.0)
	combat.feedback.shake(0.6)
	combat.feedback.flash(ICE_HI, 0.3)
	anim.set_base(body_tex())
	anim.flash(0.15, ICE_HI)
	var tw := create_tween()
	tw.tween_property(anim, "tint", Color(1.6, 1.8, 2.0), 0.6)
	tw.parallel().tween_property(_core, "strength", 0.0, 0.8)
	tw.tween_callback( func() -> void: anim.jitter(3.0, 0.8))
	tw.tween_interval(0.8)
	tw.tween_callback(_shatter_body)


func _shatter_body() -> void:
	var c := global_position + Vector2(0, -50)
	FxArt.explode(combat.feedback, global_position, 2.5 * TILE, "cold", 3)
	FxArt.shatter(combat.feedback, c, global_position, 24)
	FxArt.icebits(combat.feedback, global_position, 60.0, 30, Vector2(60.0, 220.0))
	FxArt.ring(combat.feedback, global_position, "cold", 3.2 * TILE, 10.0, 0.0, 14.0)
	if FxAtmos.spare(combat.feedback):
		FxAtmos.mist(combat.feedback, global_position, 40.0, 8, FxAtmos.FROST, 0.2, 2.4)
	FxLib.glow(combat.feedback, c, 60.0, ICE)
	combat.feedback.play(&"ice_pillar_shatter", 0.0, 0.0)
	combat.feedback.shake(0.8)
	visual.visible = false
	shadow.visible = false
	for ch in get_children():
		if ch is LightSource:
			var lt := (ch as Node).create_tween()
			lt.tween_property(ch, "energy", 0.0, 0.8)
			lt.tween_callback(ch.queue_free)


func _tick_dead(_delta: float) -> void:
	pass


func _exit_tree() -> void:
	if is_instance_valid(_wave):
		_wave.queue_free()
	super._exit_tree()
