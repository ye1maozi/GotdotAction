extends Monster


const FIRE_SHADER := preload("res://game/actors/monsters/act7/demon_fire.gdshader")
const ART := "res://assets/placeholder/monsters/act7/"
const FIRE_MAP := preload(ART + "fire_demon_fire.png")
const CHARRED := preload(ART + "fire_demon_charred.png")
const PIECES := preload(ART + "fire_demon_pieces.png")
const PIECE_JSON := ART + "fire_demon_pieces.json"
const RUBBLE := preload(ART + "fire_demon_rubble.png")
const DEATH_TIME := 2.5
const PIECE_GRAVITY := 900.0
const CHAR_TINT := Color(0.42, 0.4, 0.4)
const SMOKE := Color(0.3, 0.27, 0.25)
const SMOKE_DARK := Color(0.14, 0.12, 0.11)
const EMBER_GAP := 0.07
const STUN_DR_WINDOW := 10.0
const SWING_HALF := 0.87
const ORDER: Array[StringName] = [&"rain", &"barrage", &"dark"]
const DARK_TICK := 0.5
const INVULN_TINT := Color(1.0, 0.86, 0.62)
const IMMUNE_GAP := 400

var lurking := false
var casting: StringName = &""
var _cd := 0.0
var _skill_cd := 0.0
var _next := 0
var _dir := Vector2.RIGHT
var _n := 0
var _tick := 0.0
var _shell: SoftGlow
var _immune_at := 0
var _bolts: DemonBolts
var _orb: SparkOrb
var _orb_dir := Vector2.RIGHT
var _orb_turn := 0.0
var _giant: GiantFireball
var _dark := false
var _ambient := Color.WHITE
var _ember_t := 0.0
var _fire_mats: Array = []
var _fire_sprites: Array = []
var _glow: FireGlow
var _smoke_t := 0.0
var _smoking := 0
var _pieces: Node2D
var _stun_n := 0
var _stun_t := -100.0


func _setup() -> void:
	hit_cap = Boss.HIT_CAP
	head_bar = false
	revivable = false
	knockback_resist = 1.0
	aware = true
	_cd = 1.0
	_skill_cd = float(prm("first_skill", 5.0))
	_build_fire()


func _build_fire() -> void:
	for is_front in [false, true]:
		var s := Sprite2D.new()
		s.texture = FIRE_MAP
		s.centered = false
		s.offset = Vector2( - FIRE_MAP.get_width() / 2.0, - FIRE_MAP.get_height())
		s.show_behind_parent = not is_front
		var mat := ShaderMaterial.new()
		mat.shader = FIRE_SHADER
		mat.set_shader_parameter("front", is_front)
		s.material = mat
		_fire_mats.append(mat)
		_fire_sprites.append(s)
		body.add_child(s)
	_glow = FireGlow.new()
	add_child(_glow)
	move_child(_glow, 0)


func _physics_process(delta: float) -> void:
	if not dead and not lurking and on_screen():
		_emit_embers(delta)
	super (delta)


func _emit_embers(delta: float) -> void:
	_ember_t -= delta
	if _ember_t > 0.0:
		return
	_ember_t = EMBER_GAP
	var p := FxParticles.new()
	p.drag = 0.6
	for i in 2:
		var from := Vector2(randf_range(-22.0, 22.0), - randf_range(20.0, 80.0))
		p.emit(from, Vector2(randf_range(-12.0, 12.0), - randf_range(25.0, 55.0)), randf_range(0.5, 1.0),
			FxLib.EMBER, FxLib.EMBER_DARK, 1.0)
	combat.add_air(p, global_position)


func targetable() -> bool:
	return super.targetable() and not lurking


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if invulnerable and not dead:
		var now := Time.get_ticks_msec()
		if now >= _immune_at and not lurking:
			_immune_at = now + IMMUNE_GAP
			combat.damage_text(global_position + Vector2(0, - body_height - 4), "无敌", Color(1.0, 0.8, 0.4))
		return 0.0
	return super.take_damage(amount, crit, from)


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


func _think(delta: float, p: Actor) -> Vector2:
	if casting != &"":
		_cast_step(delta, p)
		return Vector2.ZERO
	if lurking or p == null:
		return Vector2.ZERO
	_cd -= delta
	_skill_cd -= delta
	if state == &"claw":
		anim.pose_lean = -3.0
		if state_t >= float(prm("windup", 0.55)):
			_claw()
		return Vector2.ZERO
	if _skill_cd <= 0.0:
		cast(ORDER[_next])
		return Vector2.ZERO
	var reach := tiles("reach", 1.8)
	if in_reach(p, reach):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			telegraph_cone(_dir, reach + radius, SWING_HALF, float(prm("windup", 0.55)))
			go(&"claw")
		return Vector2.ZERO
	return chase(p)


func mouth() -> Vector2:
	return global_position + Vector2(DemonFx.MOUTH.x * facing, DemonFx.MOUTH.y)


func _separation() -> Vector2:
	return Vector2.ZERO


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")


func _claw() -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -2.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	var r := tiles("reach", 1.8) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	FxArt.bits(combat.feedback, global_position + _dir * r * 0.6 + Vector2(0, -24), "hell", "spark", 8, Vector2(40.0, 120.0), Vector2(0.15, 0.3), 0.0, 1.2, _dir.angle())
	_cd = float(prm("cooldown", 1.6))
	go(&"idle")
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.1)), 14.0)


func cast(skill: StringName) -> void:
	if dead or casting != &"" or lurking:
		return
	if ORDER[_next] == skill:
		_next = (_next + 1) % ORDER.size()
	clear_telegraphs()
	casting = skill
	CrashTrail.note("火焰恶魔放招 %s" % skill)
	_n = 0
	_tick = 0.0
	if skill == &"dark":
		_set_invuln(true)
	else:
		_set_rage(true)
	combat.feedback.play(&"enemy_warn", 0.0, 0.0)
	anim.flash(0.2, Color(1.0, 0.8, 0.45))
	var warn := float(prm("skill_warn", 1.2))
	match skill:
		&"rain":
			DemonFx.light(combat.feedback, mouth(), 60.0, 1.0, warn, FxLight.Mode.GROW)
		&"barrage":
			DemonFx.light(combat.feedback, global_position, 90.0, 1.1, warn, FxLight.Mode.GROW)
	go(&"warn")


func _cast_step(delta: float, p: Actor) -> void:
	if p != null and not lurking:
		face(p.global_position)
	match casting:
		&"rain": _rain_step(delta, p)
		&"barrage": _barrage_step(delta)
		&"dark": _dark_step(delta)


func _end_cast() -> void:
	casting = &""
	_set_invuln(false)
	anim.pose_lean = 0.0
	_skill_cd = float(prm("skill_gap", 7.0))
	_cd = 0.8
	if is_instance_valid(_bolts):
		_bolts.close()
	_bolts = null
	go(&"idle")


func _set_invuln(on: bool) -> void:
	invulnerable = on
	_set_rage(on)
	anim.tint = INVULN_TINT if on else Color.WHITE
	if on and _shell == null:
		_shell = DemonFx.glow(self, 58.0, 0.4, 0.12, Vector2(0, -46), Color(1.0, 0.72, 0.32))
	elif not on and _shell != null:
		_shell.queue_free()
		_shell = null


func _gather(at: Vector2, delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.05
	if not on_screen():
		return
	var p := FxParticles.new()
	p.additive = true
	for i in 3:
		var d := Vector2.from_angle(randf() * TAU) * randf_range(30.0, 56.0)
		p.emit(d, - d * 2.2, 0.4, Color(1.0, 0.85, 0.5), FxLib.EMBER, 2.0)
	combat.add_air(p, at)


func _rain_step(delta: float, p: Actor) -> void:
	if state == &"warn":
		anim.pose_lean = 3.0
		_gather(mouth(), delta)
		if state_t >= float(prm("skill_warn", 1.2)):
			anim.pose_lean = 0.0
			_tick = 0.0
			go(&"rain")
		return
	var time := float(prm("rain_time", 15.0))
	_tick -= delta
	if _tick <= 0.0 and state_t < time:
		_tick += float(prm("rain_every", 0.25))
		_spit(p)
	if state_t >= time + 0.8:
		_end_cast()


func _spit(p: Actor) -> void:
	var at := global_position + Vector2.from_angle(randf() * TAU) * randf_range(1.5, 4.0) * TILE
	if p != null:
		match _n % 3:
			0: at = p.global_position
			1: at = p.global_position + p.velocity * randf_range(0.6, 1.2) + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 0.6) * TILE
			_: at = p.global_position + Vector2.from_angle(randf() * TAU) * randf_range(1.0, float(prm("rain_spread", 4.0))) * TILE
	if combat.map != null:
		at = combat.map.nearest_walkable(at)
	_n += 1
	var dir := (at - global_position).normalized()
	DemonFx.spit(combat.feedback, mouth(), global_position, dir, _n % 2 == 1)
	anim.kick(-2.0, -2.0)
	var f := DemonFireball.new()
	f.from = global_position + Vector2(DemonFx.MOUTH.x * facing, 0.0)
	f.from_z = - DemonFx.MOUTH.y
	f.radius = tiles("rain_radius", 0.9)
	f.shake = 0.12
	f.on_land = _rain_land
	combat.add_ground(f, at)


func _rain_land(at: Vector2, r: float) -> void:
	if not dead:
		hit_circle(at, r, float(prm("rain_damage", 0.14)), 10.0, &"rain")


func _barrage_step(delta: float) -> void:
	if state == &"warn":
		_gather(global_position + Vector2(0, -40), delta)
		anim.jitter(1.0, 0.05)
		if state_t >= float(prm("skill_warn", 1.2)):
			_tick = 0.0
			go(&"barrage")
		return
	var waves := int(prm("barrage_waves", 8))
	var gap := float(prm("barrage_gap", 0.45))
	_tick -= delta
	if _n < waves and _tick <= 0.0:
		_tick += gap
		_wave()
	if state_t >= waves * gap + 0.6:
		_end_cast()


func _wave() -> void:
	if not is_instance_valid(_bolts):
		_bolts = DemonBolts.new()
		_bolts.bounds = combat.bounds.grow(6.0 * TILE) if combat.bounds.has_area() else Rect2()
		_bolts.on_hit = _bolt_hit
		combat.add_air(_bolts, Vector2.ZERO)
	var count := int(prm("barrage_count", 20))
	_bolts.ring(global_position, count, tiles("barrage_speed", 3.3), (_n % 2) * PI / count + _n * 0.07)
	_n += 1
	anim.kick(0.0, -2.0)
	DemonFx.light(combat.feedback, global_position, 70.0, 1.2, 0.3)
	FxArt.sheet(combat.feedback, DemonFx.tex("cast", 24, 24, 4), 4, global_position + Vector2(0, -40), false, 18.0)
	combat.feedback.play(&"fire_whoosh", -4.0, 0.1)


func _bolt_hit(f: Actor) -> void:
	if not dead:
		hit_player(f, float(prm("barrage_damage", 0.25)), 6.0, Vector2.ZERO, &"barrage")


func _dark_step(delta: float) -> void:
	match state:
		&"warn":
			var k := clampf(state_t / float(prm("skill_warn", 1.2)), 0.0, 1.0)
			_set_heat(1.0 - 0.7 * k)
			anim.jitter(1.0, 0.05)
			if k >= 1.0:
				_dark_begin()
		&"dark":
			_orb_move(delta)
			_dark_hurt(delta)
			if state_t >= float(prm("dark_time", 8.0)):
				_giant_begin()
		&"reform":
			if state_t >= 1.0:
				_reform()


func _dark_begin() -> void:
	anim.flash(0.25, Color(1.0, 0.85, 0.5))
	combat.feedback.play(&"fire_extinguish", -4.0, 0.0)
	lurking = true
	visible = false
	collision_layer = 0
	_orb = SparkOrb.new()
	_orb.light_radius = tiles("dark_safe", 3.2) + 8.0
	combat.add_air(_orb, global_position)
	_orb.burst_in()
	_dark = true
	_ambient = DemonDarkness.begin(combat.player, 0.9)
	_orb_dir = Vector2.from_angle(randf() * TAU)
	_orb_turn = randf_range(1.0, 1.8)
	_tick = DARK_TICK
	go(&"dark")


func _orb_move(delta: float) -> void:
	if not is_instance_valid(_orb):
		return
	_orb_turn -= delta
	if _orb_turn <= 0.0:
		_orb_turn = randf_range(1.0, 1.8)
		_orb_dir = Vector2.from_angle(randf() * TAU)
	var speed := tiles("dark_speed", 2.2)
	var next := _orb.global_position + _orb_dir * speed * delta
	if not combat.is_walkable(next):
		_orb_dir = ((home - _orb.global_position).normalized() + Vector2.from_angle(randf() * TAU) * 0.6).normalized()
		_orb_turn = randf_range(0.8, 1.4)
		next = _orb.global_position + _orb_dir * speed * delta
		if not combat.is_walkable(next):
			return
	_orb.global_position = next
	global_position = next


func _dark_hurt(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0 or not is_instance_valid(_orb):
		return
	_tick = DARK_TICK
	var safe := tiles("dark_safe", 3.2)
	for f: Actor in combat.friends():
		if f.dead or f.global_position.distance_to(_orb.global_position) <= safe:
			continue
		hit_player(f, float(prm("dark_damage", 0.05)), 0.0, Vector2.ZERO, &"dark")
		FxLib.ember_puff(combat.feedback, f.global_position + Vector2(randf_range(-6.0, 6.0), -12.0), 2)


func _giant_begin() -> void:
	go(&"giant")
	if not is_instance_valid(_orb):
		_giant_land(global_position)
		return
	var at := _orb.global_position
	var kill := tiles("dark_safe", 3.2)
	var flight := float(prm("giant_flight", 1.8))
	telegraph_circle(at, kill, flight)
	combat.feedback.play(&"enemy_warn", 2.0, 0.0)
	_giant = GiantFireball.new()
	CrashTrail.note("火焰恶魔 巨大火球")
	var px := combat.player.global_position.x if combat.player != null else at.x
	var side := -1.0 if at.x > px else 1.0
	_giant.start = at + Vector2(side * -520.0, -260.0)
	_giant.target = at
	_giant.start_z = 200.0
	_giant.flight = flight
	_giant.radius = kill
	_giant.on_land = _giant_land
	combat.add_air(_giant, _giant.start)


func _giant_land(at: Vector2) -> void:
	_giant = null
	var kill := tiles("dark_safe", 3.2)
	for f: Actor in combat.friends():
		if f.global_position.distance_to(at) <= kill + f.radius:
			_obliterate(f)
	if is_instance_valid(_orb):
		_orb.vanish()
	_orb = null
	global_position = at
	_end_dark()
	go(&"reform")


func _obliterate(f: Actor) -> void:
	if f.dead or f.invulnerable:
		return
	combat.damage_text(f.global_position + Vector2(0, - f.body_height - 10), "秒杀", Color(1.0, 0.45, 0.2))
	if f._ignores_damage():
		return
	if f is Player:
		(f as Player).death_cause = "被巨大的火球砸死"
	f.life = 0.0
	f.die()


func _end_dark() -> void:
	if not _dark:
		return
	_dark = false
	DemonDarkness.end(combat.player, _ambient, 1.4)


func _reform() -> void:
	lurking = false
	visible = true
	collision_layer = LAYER_ENEMY
	_end_cast()
	_set_heat(1.0)
	entrance()


func _exit_tree() -> void:
	_end_dark()
	if is_instance_valid(_orb):
		_orb.queue_free()
	if is_instance_valid(_giant):
		_giant.queue_free()
	if is_instance_valid(_bolts):
		_bolts.close()
	super._exit_tree()


func _set_rage(on: bool) -> void:
	for mat: ShaderMaterial in _fire_mats:
		mat.set_shader_parameter("flame_length", 32.0 if on else 24.0)
		mat.set_shader_parameter("speed", 1.8 if on else 1.0)
		mat.set_shader_parameter("fps", 16.0 if on else 12.0)


func appear(omen_seconds := 2.5) -> void:
	lurking = true
	visible = false
	set_deferred("collision_layer", 0)
	intro_omen(combat.feedback, global_position, omen_seconds)
	combat.feedback.play(&"demon_intro", 0.0, 0.0)
	get_tree().create_timer(omen_seconds, false).timeout.connect( func() -> void:
		if not is_instance_valid(self) or dead:
			return
		lurking = false
		visible = true
		collision_layer = LAYER_ENEMY
		entrance())


static func intro_omen(scene_fx: SceneFeedback, pos: Vector2, seconds: float) -> void:
	var o := Omen.new()
	o.seconds = seconds
	FxLib.place(scene_fx, o, pos, true)


func entrance() -> void:
	combat.feedback.play(&"fire_pillar", -2.0, 0.0)
	combat.feedback.shake(0.9)
	combat.feedback.flash(Color(1.0, 0.7, 0.35), 0.45)
	anim.flash(0.35, Color(1.0, 0.75, 0.4))
	anim.kick(0.0, -6.0)
	_set_rage(true)
	FxLib.glow(combat.feedback, global_position, 3.0 * TILE, FxLib.GLOW_RAGE, true).grow = 1.3
	FxLib.glow(combat.feedback, global_position + Vector2(0, -50), 50.0, FxLib.SPARK_MAIN)
	var ring := FxRing.new()
	ring.r0 = 8.0
	ring.r1 = 3.0 * TILE
	ring.width0 = 8.0
	ring.frames = 7
	ring.fps = 16.0
	ring.colors = FxLib.RAGE
	ring.flash_fill = 0.35
	ring.echo = true
	combat.add_ground(ring, global_position)

	var p := FxParticles.new()
	p.additive = true
	p.drag = 1.5
	for i in FxLib.n(SceneFeedback.of(self), 70):
		var c := Color(1, 0.9, 0.55) if i % 4 == 0 else (FxLib.EMBER if i % 2 == 0 else Color(1.0, 0.4, 0.1))
		p.emit(Vector2(randf_range(-16, 16), randf_range(-3, 3)), Vector2(randf_range(-30, 30), - randf_range(160.0, 380.0)),
			randf_range(0.35, 0.8), c, FxLib.EMBER_DARK, 3.0 if i % 3 == 0 else 2.0, 0.0, randf() * 0.25)
	combat.add_air(p, global_position)
	combat.feedback.play(&"overseer_roar", 0.0)
	get_tree().create_timer(1.2, false).timeout.connect( func() -> void:
		if is_instance_valid(self) and not dead:
			_set_rage(false))


func death_time() -> float:
	return DEATH_TIME


func _on_died() -> void:
	casting = &""
	anim.pose_lean = 0.0
	_begin_death()
	_play_death()


func _tick_dead(delta: float) -> void:
	if _smoking > 0:
		_emit_smoke(delta)


func _play_death() -> void:

	combat.feedback.play(&"demon_death", 0.0, 0.0)
	combat.feedback.shake(0.6)
	combat.feedback.flash(Color(1.0, 0.8, 0.5), 0.35)
	anim.flash(0.12)
	anim.jitter(3.0, 0.6)
	anim.pose_stretch = 3.0
	_set_rage(true)
	for mat: ShaderMaterial in _fire_mats:
		mat.set_shader_parameter("flame_length", 40.0)
	FxLib.glow(combat.feedback, center(), 40.0, FxLib.GLOW_RAGE)
	var p := FxParticles.new()
	p.gravity = 200.0
	p.drag = 1.0
	for i in FxLib.n(SceneFeedback.of(self), 30):
		p.emit(Vector2(randf_range(-20, 20), - randf_range(20, 80)), Vector2(randf_range(-80, 80), - randf_range(20, 90)),
			randf_range(0.5, 1.0), FxLib.EMBER, FxLib.EMBER_DARK, 2.0 if i % 3 == 0 else 1.0, randf_range(20, 80))
	combat.add_air(p, global_position)

	var tw := create_tween()
	tw.tween_interval(0.3)

	tw.tween_callback( func() -> void:
		combat.feedback.play(&"fire_extinguish", 0.0, 0.0)
		_set_rage(false)
		_smoking = 1)
	tw.tween_method(_set_heat, 1.0, 0.0, 1.0)
	tw.tween_callback( func() -> void:
		anim.set_base(CHARRED)
		anim.tint = Color.WHITE
		for fs: Sprite2D in _fire_sprites:
			fs.visible = false)

	tw.tween_property(anim, "pose_stretch", -3.0, 0.25)
	tw.tween_interval(0.1)

	tw.tween_callback(_crack)
	tw.tween_interval(0.15)

	tw.tween_callback(_crumble)


func _piece_data() -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(PIECE_JSON))
	return d if d is Dictionary else {"pivot": [0, 0], "pieces": []}


func _crack() -> void:
	anim.pose_stretch = 0.0
	body.visible = false
	_pieces = Node2D.new()
	visual.add_child(_pieces)
	for d: Dictionary in _piece_data()["pieces"]:
		var sp := Sprite2D.new()
		sp.texture = PIECES
		sp.region_enabled = true
		var r: Array = d["r"]
		sp.region_rect = Rect2(r[0], r[1], r[2], r[3])
		sp.position = Vector2(d["from"][0], d["from"][1])
		sp.set_meta(&"d", d)
		_pieces.add_child(sp)
	combat.feedback.play(&"kill_shatter", -2.0, 0.05)
	combat.feedback.shake(0.35)
	FxLib.glow(combat.feedback, center(), 30.0, FxLib.GLOW_RAGE)
	FxLib.sparks(combat.feedback, center(), Vector2.UP, 8, 1.4, Vector2(40.0, 120.0))
	var tw := create_tween()
	for k in 4:
		tw.tween_property(_pieces, "position:x", 1.0 if k % 2 == 0 else -1.0, 0.035)
	tw.tween_property(_pieces, "position:x", 0.0, 0.01)


func _crumble() -> void:
	if not is_instance_valid(_pieces):
		return
	var last := 0.0
	for sp: Sprite2D in _pieces.get_children():
		var d: Dictionary = sp.get_meta(&"d")
		var to := Vector2(d["to"][0], d["to"][1])
		var fall := maxf(to.y - sp.position.y, 4.0)
		var dur := clampf(sqrt(2.0 * fall / PIECE_GRAVITY), 0.18, 0.5)
		var delay := randf() * 0.12 + (0.1 if d.get("head", false) else 0.0)
		last = maxf(last, delay + dur)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(sp, "position:x", to.x, dur).set_delay(delay)
		tw.tween_property(sp, "position:y", to.y, dur).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(sp, "rotation", float(d["rot"]) * PI * 0.5, dur).set_delay(delay)
		tw.chain().tween_callback(_piece_landed.bind(sp))
		tw.chain().tween_property(sp, "position:y", to.y - 2.0, 0.05)
		tw.chain().tween_property(sp, "position:y", to.y, 0.05)
	get_tree().create_timer(last + 0.12, false).timeout.connect(_land_rubble)


func _piece_landed(sp: Sprite2D) -> void:
	if not is_instance_valid(sp):
		return
	var at := global_position + Vector2(sp.position.x * facing, sp.position.y + 6.0)
	combat.feedback.play(&"body_thud", -6.0, 0.2)
	combat.feedback.shake(0.12)
	FxLib.dust(combat.feedback, Vector2(at.x, global_position.y + 2.0), 3, 6.0)


func _set_heat(h: float) -> void:
	for mat: ShaderMaterial in _fire_mats:
		mat.set_shader_parameter("heat", h)
	anim.tint = CHAR_TINT.lerp(Color.WHITE, h)
	if _glow != null:
		_glow.power = h


func _land_rubble() -> void:
	if not is_instance_valid(self):
		return
	if is_instance_valid(_pieces):
		_pieces.queue_free()
	shadow.visible = false
	var r := Sprite2D.new()
	r.texture = RUBBLE
	r.centered = false
	var pivot: Array = _piece_data()["pivot"]
	r.offset = - Vector2(pivot[0], pivot[1])
	visual.add_child(r)
	_smoking = 2
	combat.feedback.play(&"slam_quake", -6.0, 0.05)
	combat.feedback.shake(0.3)
	FxLib.dust_ring(combat.feedback, global_position, 22, 30.0, 90.0)
	var p := FxParticles.new()
	p.gravity = 260.0
	p.drag = 1.2
	for i in FxLib.n(SceneFeedback.of(self), 24):
		var col := Color(0.4, 0.36, 0.33) if i % 2 == 0 else Color(0.18, 0.16, 0.15)
		p.emit(Vector2(randf_range(-50.0, 50.0), randf_range(-6, 6)), Vector2(randf_range(-40, 40), randf_range(-20, 10)),
			randf_range(0.4, 0.8), col, col.darkened(0.4), 1.0, randf_range(40, 120))
	combat.add_air(p, global_position)


func _emit_smoke(delta: float) -> void:
	_smoke_t -= delta
	if _smoke_t > 0.0:
		return
	_smoke_t = 0.04 if _smoking == 1 else 0.22
	if not on_screen():
		return
	var p := FxParticles.new()
	p.drag = 0.8
	var from := Vector2(randf_range(-22.0, 22.0), - randf_range(20.0, 80.0))
	if _smoking == 2:
		from = Vector2(facing * randf_range(-50.0, 60.0), - randf_range(2.0, 18.0))
	p.emit(from, Vector2(randf_range(-6, 6), - randf_range(14.0, 30.0)), randf_range(0.8, 1.6), SMOKE, SMOKE_DARK, 2.0)
	if randf() < 0.1:
		p.emit(from, Vector2(randf_range(-20, 20), - randf_range(30.0, 60.0)), randf_range(0.2, 0.4), FxLib.EMBER, FxLib.EMBER_DARK)
	combat.add_air(p, global_position)


class FireGlow extends Node2D:
	var power := 1.0
	var _t := 0.0

	func _ready() -> void:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat

	func _process(delta: float) -> void:
		if power <= 0.0:
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		if power <= 0.0:
			return
		var k := 1.0 + 0.08 * sin(_t * 7.0) + 0.05 * sin(_t * 13.0)

		var sq := Vector2(1.0, 0.4)
		PrimDraw.disc(self, Vector2.ZERO, roundf(44.0 * k), Color(0.9, 0.3, 0.05, 0.1 * power), sq)
		PrimDraw.disc(self, Vector2.ZERO, roundf(30.0 * k), Color(1.0, 0.45, 0.1, 0.14 * power), sq)
		PrimDraw.disc(self, Vector2.ZERO, roundf(18.0 * k), Color(1.0, 0.6, 0.2, 0.18 * power), sq)


class Omen extends Node2D:
	var seconds := 3.0
	var _t := 0.0
	var _emit_t := 0.0
	var _shake_t := 0.0

	func _ready() -> void:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m
		var cracks := FxCracks.new()
		cracks.radius = 2.6 * 32.0
		cracks.count = 10
		cracks.width = 2.0
		cracks.grow_frames = 24
		cracks.hold = seconds + 0.5
		cracks.glow_time = seconds + 0.5
		Combat.of(self).add_ground(cracks, global_position)

	func _process(delta: float) -> void:
		_t += delta
		var k := clampf(_t / seconds, 0.0, 1.0)
		_shake_t -= delta
		if _shake_t <= 0.0:
			_shake_t = 0.15
			SceneFeedback.of(self).shake(0.08 + 0.25 * k)
			SceneFeedback.of(self).vignette(Color(1.0, 0.3, 0.1), 0.15 + 0.35 * k)
		_emit_t -= delta
		if _emit_t <= 0.0:
			_emit_t = lerpf(0.12, 0.03, k)
			var p := FxParticles.new()
			p.drag = 0.8
			var at := Vector2.from_angle(randf() * TAU) * randf() * 2.4 * 32.0 * Vector2(1.0, 0.5)
			if randf() < 0.6:
				p.emit(at, Vector2(randf_range(-10, 10), - randf_range(30, 70) * (0.6 + k)), randf_range(0.4, 0.9),
					FxLib.EMBER, FxLib.EMBER_DARK, 2.0 if randf() < 0.3 else 1.0)
			else:
				p.emit(at, Vector2(randf_range(-6, 6), - randf_range(12, 26)), randf_range(0.8, 1.3), Color(0.3, 0.25, 0.22),
					Color(0.15, 0.12, 0.1), 2.0)
			Combat.of(self).add_air(p, global_position)
		if _t >= seconds:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var k := clampf(_t / seconds, 0.0, 1.0)
		var pulse := 1.0 + 0.1 * sin(_t * 9.0)
		var sq := Vector2(1.0, 0.5)
		PrimDraw.disc(self, Vector2.ZERO, roundf(90.0 * pulse), Color(1.0, 0.35, 0.08, 0.08 * k), sq, 48)
		PrimDraw.disc(self, Vector2.ZERO, roundf(60.0 * pulse), Color(1.0, 0.45, 0.1, 0.12 * k), sq, 40)
		PrimDraw.disc(self, Vector2.ZERO, roundf(32.0 * pulse), Color(1.0, 0.6, 0.2, 0.2 * k), sq)
