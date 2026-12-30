extends Monster


const SHADER := preload("res://game/actors/monsters/act7/water_lord.gdshader")
const ART := "res://assets/placeholder/monsters/act7/"
const FLOW_MAP := preload(ART + "water_lord_flow.png")
const FIEND := &"water_fiend"
const SWING_HALF := deg_to_rad(70.0)
const FORM_TIME := 0.9
const FORM_HOLD := 1.5
const DEATH_TIME := 2.6
const DRIP_GAP := 0.09
const FIST_HEIGHT := 58.0
const SPLIT_OUT := 0.9
const SPLIT_FLY := 0.45
const MERGE_TIME := 0.8
const REFORM_HOLD := 0.6
const CHARGE_PAUSE := 0.35
const STUN_DR_WINDOW := 10.0
const IMMUNE_GAP := 400
const INVULN_TINT := Color(0.8, 1.0, 1.0)
const ORDER: Array[StringName] = [&"split", &"flood"]

var lurking := false
var away := false
var casting: StringName = &""
var fiends: Array = []
var size_k := 1.0
var _cd := 1.0
var _skill_cd := 0.0
var _next := 0
var _aim := Vector2.RIGHT
var _form_hold := FORM_HOLD
var _mat: ShaderMaterial
var _drip_t := 0.0
var _ripples: WaterFx.Ripples
var _shell: WaterFx.Shell
var _immune_at := 0
var _stun_n := 0
var _stun_t := -100.0
var _charge_cd := 0.0
var _dashes_left := 0
var _dash_dir := Vector2.RIGHT
var _dash_left := 0.0
var _dash_hit := false
var _splash_t := 0.0
var _ghost := false


func _flow_map() -> Texture2D:
	return FLOW_MAP


func _uses_skills() -> bool:
	return true


func _boss_rules() -> void:
	hit_cap = Boss.HIT_CAP
	head_bar = false
	knockback_resist = 1.0


func _setup() -> void:
	revivable = false
	aware = true
	walks = false
	_boss_rules()
	_cd = 1.0
	_skill_cd = float(prm("first_skill", 5.0))
	_charge_cd = float(prm("charge_first", 4.0))
	_mat = body.material as ShaderMaterial
	_mat.shader = SHADER
	_mat.set_shader_parameter(&"flow_map", _flow_map())
	_mat.set_shader_parameter(&"art_height", float(prm("art_height", 112.0)))
	_mat.set_shader_parameter(&"feet_rows", roundf(float(prm("art_height", 112.0)) * 0.22))
	_ripples = WaterFx.Ripples.new()
	_ripples.k = size_k
	add_child(_ripples)
	move_child(_ripples, 0)
	_shell = WaterFx.Shell.new()
	_shell.k = size_k
	_shell.visible = false
	bob.add_child(_shell)


func _physics_process(delta: float) -> void:
	if not dead and not lurking and not away and on_screen():
		_emit_drips(delta)
	super (delta)
	if _ripples != null:
		_ripples.moving = velocity.length() > 8.0


func targetable() -> bool:
	return super.targetable() and not lurking and not away


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if invulnerable and not dead:
		var now := Time.get_ticks_msec()
		if now >= _immune_at and not lurking and not away:
			_immune_at = now + IMMUNE_GAP
			combat.damage_text(global_position + Vector2(0, - body_height - 4), "无敌", Color(0.7, 0.95, 1.0))
		return 0.0
	return super.take_damage(amount, crit, from)


func stun(seconds: float) -> void:
	if casting != &"" or invulnerable:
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
	if casting == &"" and not invulnerable:
		super.fear(seconds, from)


func interrupt() -> void:
	if casting == &"" and not invulnerable:
		super.interrupt()


func _tick_skill_cd(delta: float) -> void:
	if _uses_skills() and not lurking and casting == &"":
		_skill_cd -= delta


func _separation() -> Vector2:
	return Vector2.ZERO


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")


func _think(delta: float, p: Actor) -> Vector2:
	match state:
		&"forming":
			if state_t >= FORM_TIME + _form_hold:
				_formed()
			return Vector2.ZERO
		&"split_out":
			if state_t >= SPLIT_OUT:
				_spawn_fiends()
			return Vector2.ZERO
		&"away":
			return Vector2.ZERO
		&"flood":
			_flood_pose()
			return Vector2.ZERO
		&"punch":
			_tick_skill_cd(delta)
			anim.pose_lean = -4.0
			if state_t >= float(prm("windup", 0.6)):
				_punch(p)
			return Vector2.ZERO
		&"recover":
			_tick_skill_cd(delta)
			if state_t >= 0.4:
				go(&"idle")
			return Vector2.ZERO
		&"charge_aim":
			if state_t >= float(prm("charge_warn", 0.8)):
				_begin_dash()
			return Vector2.ZERO
		&"charge_dash":
			return _tick_dash(delta, p)
		&"charge_pause":
			if state_t >= CHARGE_PAUSE:
				if _dashes_left > 0 and p != null and not p.dead:
					_aim_dash(p)
				else:
					_end_charge()
			return Vector2.ZERO
	if lurking or p == null:
		return Vector2.ZERO
	_cd -= delta
	if _uses_skills():
		_tick_skill_cd(delta)
		if _skill_cd <= 0.0:
			cast(ORDER[_next])
			return Vector2.ZERO
	if def.has("charge_count"):
		_charge_cd -= delta
		if _charge_cd <= 0.0 and in_reach(p, tiles("charge_dist", 9.0)):
			start_charge(p)
			return Vector2.ZERO
	var reach := tiles("reach", 2.2)
	if in_reach(p, reach):
		face(p.global_position)
		if _cd <= 0.0:
			_aim = (p.global_position - global_position).normalized()
			if _aim == Vector2.ZERO:
				_aim = Vector2(facing, 0.0)
			telegraph_cone(_aim, reach + radius, SWING_HALF, float(prm("windup", 0.6)))
			anim.pose_stretch = 3.0
			go(&"punch")
		return Vector2.ZERO
	return chase(p)


func _punch(_p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	anim.kick(8.0, -3.0)
	var r := tiles("reach", 2.2) + radius
	combat.feedback.play(&"water_punch", 0.0, 0.1)
	combat.feedback.shake(0.25 * (1.0 if size_k >= 1.0 else 0.5))
	_splash_arc(r)
	_cd = float(prm("cooldown", 2.2))
	go(&"recover")
	hit_cone(_aim, r, SWING_HALF + 0.15, float(prm("damage", 0.1)), 28.0)


func _splash_arc(r: float) -> void:
	var p := FxParticles.new()
	p.gravity = 380.0
	p.drag = 1.6
	p.bounce = 0.0
	for i in FxLib.n(SceneFeedback.of(self), 36):
		var a := _aim.angle() + randf_range( - SWING_HALF, SWING_HALF)
		var dist := randf_range(0.35, 1.0) * r
		var dir := Vector2.from_angle(a)
		var c: Color = WaterFx.FOAM if i % 3 == 0 else (WaterFx.WATER_LIGHT if i % 3 == 1 else WaterFx.WATER_MID)
		p.emit(dir * dist * 0.4, dir * randf_range(80.0, 200.0), randf_range(0.35, 0.6), c, WaterFx.FOAM_DARK,
			2.0 if i % 4 == 0 else 1.0, randf_range(40.0, 140.0))
		p.parts.back().z = randf_range(10.0, FIST_HEIGHT * size_k)
	combat.add_air(p, global_position)
	var ring := FxRing.new()
	ring.r0 = 10.0
	ring.r1 = r
	ring.width0 = 6.0
	ring.arc_from = _aim.angle() - SWING_HALF
	ring.arc_to = _aim.angle() + SWING_HALF
	ring.frames = 5
	ring.colors = WaterFx.COLORS
	ring.flash_fill = 0.3
	ring.echo = true
	combat.add_ground(ring, global_position)
	var s := FxSlash.new()
	s.radius = r * 0.8
	s.thickness = 10.0
	s.dir_angle = _aim.angle()
	s.clockwise = _aim.x >= 0.0
	s.spread = SWING_HALF * 2.4
	s.colors = WaterFx.COLORS
	s.core = WaterFx.FOAM
	s.glow = WaterFx.WATER_LIGHT
	combat.add_air(s, global_position + Vector2(0, - FIST_HEIGHT * size_k * 0.5))


func _emit_drips(delta: float) -> void:
	_drip_t -= delta
	if _drip_t > 0.0 or not visible:
		return
	_drip_t = DRIP_GAP * (0.4 if state == &"flood" else 1.0)
	var p := FxParticles.new()
	p.gravity = 320.0
	p.bounce = 0.0
	p.drag = 0.5
	for i in 2:
		var h := randf_range(24.0, 96.0) * size_k
		p.emit(Vector2(randf_range(-30.0, 30.0) * size_k, randf_range(-3.0, 3.0)), Vector2(randf_range(-6.0, 6.0), 0.0),
			sqrt(2.0 * h / 320.0) + 0.12, WaterFx.FOAM if i == 0 else WaterFx.WATER_LIGHT, WaterFx.FOAM_DARK)
		p.parts.back().z = h
	combat.add_air(p, global_position)


func _set_shell(on: bool) -> void:
	invulnerable = on
	if _shell != null:
		_shell.visible = on
	anim.tint = INVULN_TINT if on else Color.WHITE
	if not on:
		collision_mask = LAYER_WORLD | LAYER_PLAYER
		turn_to_move = true


func cast(skill: StringName) -> void:
	if dead or casting != &"" or lurking or away or state in [&"forming", &"charge_aim", &"charge_dash", &"charge_pause"]:
		return
	if ORDER[_next] == skill:
		_next = (_next + 1) % ORDER.size()
	if skill == &"flood" and combat.shallows == null:
		_skill_cd = 1.0
		return
	clear_telegraphs()
	_reset_ai()
	velocity = Vector2.ZERO
	casting = skill
	combat.feedback.play(&"enemy_warn", 0.0, 0.0)
	match skill:
		&"split":
			start_split()
		&"flood":
			start_flood()


func _end_cast() -> void:
	casting = &""
	_set_shell(false)
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	_mat.set_shader_parameter(&"speed", 26.0)
	if _ripples != null:
		_ripples.charge = 0.0
	_skill_cd = float(prm("skill_gap", 7.0))
	_cd = 0.8
	go(&"idle")


func start_split() -> void:
	invulnerable = true
	combat.feedback.play(&"wave_charge", -2.0, 0.0)
	anim.flash(0.15, Color(0.8, 1.0, 1.0))
	anim.jitter(2.0, SPLIT_OUT)
	anim.pose_stretch = 3.0
	var tw := create_tween()
	tw.tween_interval(0.3)
	tw.tween_method(_set_solidity, 1.0, 0.0, SPLIT_OUT - 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	go(&"split_out")


func _spawn_fiends() -> void:
	anim.pose_stretch = 0.0
	combat.feedback.play(&"water_burst", -2.0, 0.05)
	combat.feedback.shake(0.5)
	WaterFx.splash(combat.feedback, global_position, 50, 26.0)
	var side := Vector2.RIGHT
	var p := _player()
	if p != null:
		var to := p.global_position - global_position
		if to.length() > 4.0:
			side = to.orthogonal().normalized()
	fiends.clear()
	for sgn in [-1.0, 1.0]:
		var at := _land(global_position + side * sgn * tiles("split_spread", 3.0))
		var blob := WaterFx.WaterBlob.new()
		blob.from = global_position
		blob.to = at
		blob.time = SPLIT_FLY
		combat.add_ground(blob, global_position)
		var f = MonsterDefs.create(FIEND)
		f.position = at
		f.lord = self
		get_parent().add_child(f)
		if level > 1:
			f.set_level(level)
		f.rise(SPLIT_FLY)
		f.downed.connect(_on_fiend_downed)
		fiends.append(f)
	away = true
	visible = false
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	go(&"away")


func _land(at: Vector2) -> Vector2:
	return combat.map.nearest_walkable(at) if combat.map != null else at


func _on_fiend_downed(_f: Monster) -> void:
	for f in fiends:
		if is_instance_valid(f) and not f.is_down:
			return
	if dead or not is_inside_tree():
		return
	var live := fiends.filter( func(f): return is_instance_valid(f))
	if live.is_empty():
		_reform(global_position)
		return
	var mid := Vector2.ZERO
	for f in live:
		mid += f.global_position
	mid = _land(mid / live.size())
	for f in live:
		var blob := WaterFx.WaterBlob.new()
		blob.from = f.global_position
		blob.to = mid
		blob.time = MERGE_TIME
		combat.add_ground(blob, f.global_position)
		f.flow_away()
	combat.feedback.play(&"water_intro", -6.0, 0.0)
	get_tree().create_timer(MERGE_TIME, false).timeout.connect(_reform.bind(mid))


func _reform(at: Vector2) -> void:
	if dead or not is_inside_tree():
		return
	for f in fiends:
		if is_instance_valid(f):
			f.queue_free()
	fiends.clear()
	global_position = at
	away = false
	visible = true
	collision_layer = LAYER_ENEMY
	collision_mask = LAYER_WORLD | LAYER_PLAYER
	entrance(REFORM_HOLD, false)


func start_flood() -> void:
	_set_shell(true)
	anim.flash(0.2, Color(0.75, 0.95, 1.0))
	combat.feedback.play(&"wave_charge", 2.0, 0.0)
	_mat.set_shader_parameter(&"speed", 70.0)
	var sh := combat.shallows
	sh.flood(float(prm("skill_warn", 1.5)), float(prm("flood_rise", 7.0)), float(prm("flood_hold", 6.0)),
		float(prm("flood_fall", 2.5)), float(prm("raft_speed", 1.2)))
	if not sh.flood_over.is_connected(_end_flood):
		sh.flood_over.connect(_end_flood, CONNECT_ONE_SHOT)
	go(&"flood")


func _flood_pose() -> void:
	var lvl := combat.shallows.level if combat.shallows != null else 0.0
	if _ripples != null:
		_ripples.charge = maxf(0.2, lvl)
	anim.pose_lean = roundf(sin(state_t * 2.5) * 2.0)
	anim.pose_stretch = roundf(3.0 * lvl)


func _end_flood() -> void:
	if dead or casting != &"flood":
		return
	anim.kick(0.0, -4.0)
	WaterFx.splash(combat.feedback, global_position, 30, 20.0)
	_end_cast()


func start_charge(p: Actor) -> void:
	clear_telegraphs()
	_reset_ai()
	_dashes_left = int(prm("charge_count", 2))
	_set_shell(true)
	combat.feedback.play(&"enemy_warn", -2.0, 0.05)
	anim.flash(0.15, Color(0.85, 1.0, 1.0))
	_aim_dash(p)


func _aim_dash(p: Actor) -> void:
	face(p.global_position)
	_dash_dir = (p.global_position - global_position).normalized()
	if _dash_dir == Vector2.ZERO:
		_dash_dir = Vector2(facing, 0.0)
	_dash_left = _dash_reach(_dash_dir, tiles("charge_dist", 9.0))
	telegraph_line(_dash_dir, _dash_left + radius, (radius + 7.0) * 2.0, float(prm("charge_warn", 0.8)))
	anim.pose_lean = -4.0
	anim.pose_stretch = -2.0
	go(&"charge_aim")


func _dash_reach(dir: Vector2, dist: float) -> float:
	var d := 0.0
	while d < dist:
		if not combat.is_walkable(global_position + dir * (d + 8.0 + radius * 0.5)):
			break
		d += 8.0
	return maxf(d, 16.0)


func _begin_dash() -> void:
	anim.pose_lean = 6.0
	anim.pose_stretch = 0.0
	anim.kick(6.0, 0.0)
	_dash_hit = false
	_dashes_left -= 1
	turn_to_move = false
	collision_mask = LAYER_WORLD
	combat.feedback.play(&"water_dash", 0.0, 0.1)
	combat.feedback.shake(0.3)
	go(&"charge_dash")


func _tick_dash(delta: float, p: Actor) -> Vector2:
	var speed := tiles("charge_speed", 14.0)
	_dash_left -= speed * delta
	_dash_trail(delta)
	if p != null and not p.dead and not _dash_hit:
		if global_position.distance_to(p.global_position) <= radius + p.radius + 2.0:
			_dash_hit = true
			_hit_by_dash(p)
	if _dash_left <= 0.0 or (state_t > 0.1 and velocity.length() < speed * 0.3):
		_stop_dash()
		return Vector2.ZERO
	return _dash_dir * speed


func _hit_by_dash(p: Actor) -> void:
	if p.invulnerable:
		return
	var side := _dash_dir.orthogonal()
	if side.dot(p.global_position - global_position) < 0.0:
		side = - side
	hit_player(p, float(prm("charge_damage", 0.12)), 48.0, (side + _dash_dir * 0.5).normalized())
	combat.feedback.shake(0.4)
	WaterFx.splash(combat.feedback, p.global_position, 24, 10.0)


func _stop_dash() -> void:
	anim.pose_lean = 0.0
	anim.kick(-4.0, -2.0)
	collision_mask = LAYER_WORLD | LAYER_PLAYER
	turn_to_move = true
	velocity = Vector2.ZERO
	WaterFx.splash(combat.feedback, global_position + _dash_dir * radius, 18, 10.0)
	go(&"charge_pause")


func _end_charge() -> void:
	_set_shell(false)
	_charge_cd = float(prm("charge_cd", 10.0))
	_cd = maxf(_cd, 0.8)
	go(&"recover")


func _dash_trail(delta: float) -> void:
	_splash_t -= delta
	if _splash_t > 0.0:
		return
	_splash_t = 0.03
	_ghost = not _ghost
	if _ghost:
		FxAfterimage.snapshot(combat.feedback, self, Color(0.55, 0.88, 0.92))
	var p := FxParticles.new()
	p.gravity = 360.0
	p.drag = 1.5
	p.bounce = 0.0
	var side := _dash_dir.orthogonal()
	for i in 10:
		var sgn := 1.0 if i % 2 == 0 else -1.0
		var at := side * sgn * randf_range(radius * 0.6, radius * 1.2) + _dash_dir * randf_range(-4.0, 10.0)
		p.emit(at, (side * sgn * randf_range(50.0, 120.0) - _dash_dir * 30.0), randf_range(0.3, 0.55),
			WaterFx.FOAM if i < 5 else WaterFx.WATER_LIGHT, WaterFx.FOAM_DARK, 2.0 if i < 4 else 1.0, randf_range(80.0, 190.0))
	combat.add_air(p, global_position)
	var foam := FxParticles.new()
	foam.drag = 2.0
	for i in 5:
		foam.emit(Vector2(randf_range( - radius, radius), randf_range(-3, 3)), Vector2.ZERO, randf_range(0.5, 0.9), WaterFx.FOAM, WaterFx.FOAM_DARK, 3.0)
	combat.add_ground(foam, global_position)


func appear(omen_seconds := 3.0) -> void:
	lurking = true
	visible = false
	set_deferred("collision_layer", 0)
	var o := WaterFx.WaterRush.new()
	o.seconds = omen_seconds
	combat.add_ground(o, global_position)
	combat.feedback.play(&"water_intro", 0.0, 0.0)
	get_tree().create_timer(omen_seconds, false).timeout.connect( func() -> void:
		if not is_instance_valid(self) or dead:
			return
		lurking = false
		visible = true
		collision_layer = LAYER_ENEMY
		entrance())


func entrance(hold := FORM_HOLD, loud := true) -> void:
	_form_hold = hold
	combat.feedback.play(&"water_burst", 2.0 if loud else -2.0, 0.0)
	combat.feedback.shake(0.8 if loud else 0.45)
	combat.feedback.flash(Color(0.75, 0.95, 1.0), 0.35 if loud else 0.2)
	_mat.set_shader_parameter(&"solidity", 0.0)
	var tw := create_tween()
	tw.tween_method(_set_solidity, 0.0, 1.0, FORM_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_form_splash)
	anim.kick(0.0, -6.0)

	var p := FxParticles.new()
	p.gravity = 260.0
	p.drag = 0.6
	p.bounce = 0.0
	for i in FxLib.n(SceneFeedback.of(self), 90):
		var c: Color = WaterFx.FOAM if i % 3 == 0 else (WaterFx.WATER_LIGHT if i % 3 == 1 else WaterFx.WATER_MID)
		p.emit(Vector2(randf_range(-14, 14), randf_range(-3, 3)), Vector2(randf_range(-40, 40), randf_range(-12, 12)),
			randf_range(0.9, 1.6), c, WaterFx.FOAM_DARK, 2.0 if i % 3 == 0 else 1.0, randf_range(220.0, 420.0), randf() * FORM_TIME * 0.6)
	combat.add_air(p, global_position)
	_cd = 1.5
	go(&"forming")


func _formed() -> void:
	if casting == &"split":
		_end_cast()
	else:
		go(&"idle")


func _set_solidity(v: float) -> void:
	_mat.set_shader_parameter(&"solidity", v)
	if _ripples != null:
		_ripples.power = v


func _form_splash() -> void:
	if dead:
		return
	combat.feedback.play(&"enemy_slam", -4.0, 0.05)
	combat.feedback.shake(0.45 * size_k)
	anim.flash(0.12, Color(0.8, 1.0, 1.0))
	var ring := FxRing.new()
	ring.r0 = 10.0
	ring.r1 = 3.5 * TILE * size_k
	ring.width0 = 7.0
	ring.frames = 7
	ring.fps = 16.0
	ring.colors = WaterFx.COLORS
	ring.echo = true
	combat.add_ground(ring, global_position)
	WaterFx.splash(combat.feedback, global_position, int(48 * size_k), 26.0 * size_k)


func death_time() -> float:
	return DEATH_TIME


func _on_died() -> void:
	_begin_death()
	_set_shell(false)
	invulnerable = false
	for f in fiends:
		if is_instance_valid(f):
			f.queue_free()
	fiends.clear()
	combat.feedback.play(&"water_burst", 0.0, 0.0)
	combat.feedback.play(&"water_lord_death", 2.0, 0.0)
	combat.feedback.shake(0.5)
	anim.flash(0.12, Color(0.8, 1.0, 1.0))
	anim.jitter(2.0, 0.5)
	anim.pose_stretch = 3.0
	var tw := create_tween()
	tw.tween_interval(0.4)
	tw.tween_callback( func() -> void:
		anim.pose_stretch = 0.0
		WaterFx.splash(combat.feedback, global_position, 40, 26.0)
		var back := WaterFx.WaterRush.new()
		back.outward = true
		back.seconds = DEATH_TIME - 0.6
		combat.add_ground(back, global_position)
		combat.add_ground(WaterFx.CalmRipples.new(), global_position))
	tw.tween_method(_set_solidity, 1.0, 0.0, 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback( func() -> void:
		visible = false
		shadow.visible = false)


func _tick_dead(_delta: float) -> void:
	pass


func _exit_tree() -> void:
	if casting == &"flood" and combat.shallows != null:
		combat.shallows.stop_flood()
		if combat.shallows.flood_over.is_connected(_end_flood):
			combat.shallows.flood_over.disconnect(_end_flood)
	super._exit_tree()
