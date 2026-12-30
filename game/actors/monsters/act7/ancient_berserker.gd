extends Monster


const SPIRIT_TEX := preload("res://assets/placeholder/monsters/act7/ancient_berserker_spirit.png")
const SPIRIT_SHADER := preload("res://game/actors/monsters/act7/berserker_spirit.gdshader")
const SPIRIT := Color(0.5, 0.95, 1.0)
const SPIRIT_HI := Color(0.88, 1.0, 1.0)
const SPIRIT_DARK := Color(0.12, 0.35, 0.45)
const STUN_DR_WINDOW := 10.0
const SWING_HALF := 0.87
const ORDER: Array[StringName] = [&"quake", &"berserk"]
const IMMUNE_GAP := 400
const GHOST_GAP := 0.06
const DEATH_TIME := 3.6
const RISE := 170.0

var lurking := false
var casting: StringName = &""
var spirit := false
var _cd := 0.0
var _skill_cd := 0.0
var _next := 0
var _dir := Vector2.RIGHT
var _tick := 0.0
var _immune_at := 0
var _stun_n := 0
var _stun_t := -100.0
var _aura: Sprite2D
var _aura_mat: ShaderMaterial
var _halo: SoftGlow
var _light: LightSource
var _bar: CastBar
const BERSERK_TIP := "古代狂战士要狂暴了，快跑！"
var _ghost_t := 0.0
var _hops := 0
var _lost := 0.0
var _look_t := 0.0
var _swing := -1.0
var _soul: Sprite2D
var _soul_t := 0.0


func _setup() -> void:
	hit_cap = Boss.HIT_CAP
	head_bar = false
	revivable = false
	knockback_resist = 1.0
	aware = true
	_cd = 1.0
	_skill_cd = float(prm("first_skill", 5.0))
	_aura = Sprite2D.new()
	_aura.texture = SPIRIT_TEX
	_aura.centered = false
	_aura.offset = body.offset
	_aura_mat = ShaderMaterial.new()
	_aura_mat.shader = SPIRIT_SHADER
	_aura.material = _aura_mat
	_aura.visible = false
	body.add_child(_aura)


func targetable() -> bool:
	return super.targetable() and not lurking


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if invulnerable and not dead:
		var now := Time.get_ticks_msec()
		if now >= _immune_at and not lurking:
			_immune_at = now + IMMUNE_GAP
			combat.damage_text(global_position + Vector2(0, - body_height - 4), "无敌", SPIRIT_HI)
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


func _separation() -> Vector2:
	return Vector2.ZERO


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	_swing = -1.0
	go(&"idle")


func _think(delta: float, p: Actor) -> Vector2:
	if casting != &"":
		return _cast_step(delta, p)
	if lurking or p == null:
		return Vector2.ZERO
	_cd -= delta
	_skill_cd -= delta
	if state == &"chop":
		anim.pose_lean = -4.0
		if state_t >= float(prm("windup", 0.7)):
			_chop(float(prm("damage", 0.12)), tiles("reach", 2.0))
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
			telegraph_cone(_dir, reach + radius, SWING_HALF, float(prm("windup", 0.7)))
			go(&"chop")
		return Vector2.ZERO
	return chase(p)


func _chop(dmg: float, reach: float, fixed := 0.0) -> void:
	anim.pose_lean = 0.0
	anim.kick(9.0, -3.0)
	combat.feedback.play(&"swing_heavy", 0.0, 0.08)
	var r := reach + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	if spirit:
		FxArt.bits(combat.feedback, global_position + _dir * r * 0.6 + Vector2(0, -30), "cold", "spark", 6, Vector2(40.0, 120.0), Vector2(0.15, 0.3), 0.0, 1.2, _dir.angle())
	if fixed <= 0.0:
		hit_cone(_dir, r, SWING_HALF + 0.15, dmg, 16.0)
		return
	for f in combat.friends():
		var to: Vector2 = f.global_position - global_position
		if to.length() <= r + f.radius and absf(_dir.angle_to(to)) <= SWING_HALF + 0.15:
			if f is Player:
				_fixed_hit(f, fixed, "被狂暴的古代狂战士砍死")
			else:
				hit_player(f, dmg, 16.0, _dir)


func _fixed_hit(f: Actor, frac: float, cause: String) -> void:
	if f == null or f.dead or f.invulnerable:
		return
	var amount := f.max_life * frac
	if f is Player and amount >= f.life:
		(f as Player).death_cause = cause
	f.take_damage(amount / maxf(f.damage_taken_mult(), 0.01), false, global_position)


func cast(skill: StringName) -> void:
	if dead or casting != &"" or lurking:
		return
	if ORDER[_next] == skill:
		_next = (_next + 1) % ORDER.size()
	clear_telegraphs()
	casting = skill
	_tick = 0.0
	_swing = -1.0
	combat.feedback.play(&"enemy_warn", 0.0, 0.0)
	match skill:
		&"quake":
			anim.flash(0.2, Color(1.0, 0.85, 0.6))
			telegraph_circle(global_position, tiles("quake_radius", 4.5), float(prm("quake_warn", 1.6)))
			combat.feedback.play(&"brute_roar", -2.0, 0.05)
		&"berserk":
			_set_invuln(true)
			_show_bar()
			if combat.on_big_warning.is_valid():
				combat.on_big_warning.call(BERSERK_TIP)
			anim.flash(0.25, SPIRIT_HI)
			anim.jitter(2.0, float(prm("berserk_warn", 1.2)))
			combat.feedback.play(&"warcry", 0.0, 0.0)
			combat.feedback.play(&"tusk_roar", -3.0, 0.0)
	go(&"warn")


func _cast_step(delta: float, p: Actor) -> Vector2:
	match casting:
		&"quake":
			_quake_step(delta)
		&"berserk":
			return _berserk_step(delta, p)
	return Vector2.ZERO


func _end_cast() -> void:
	_hide_bar()
	casting = &""
	_set_invuln(false)
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	_swing = -1.0
	_skill_cd = float(prm("skill_gap", 7.0))
	_cd = 0.8
	go(&"idle")


func _set_invuln(on: bool) -> void:
	invulnerable = on


func _quake_step(delta: float) -> void:
	var warn := float(prm("quake_warn", 1.6))
	if state == &"warn":
		var k := clampf(state_t / warn, 0.0, 1.0)
		anim.pose_lean = - roundf(5.0 * k)
		anim.pose_stretch = roundf(3.0 * k)
		_gather_dust(delta, k)
		if state_t >= warn:
			_slam()
			go(&"slammed")
		return
	if state == &"slammed" and state_t >= float(prm("quake_recover", 1.0)):
		_end_cast()


func _gather_dust(delta: float, k: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = lerpf(0.18, 0.06, k)
	if not on_screen():
		return
	var r := tiles("quake_radius", 4.5)
	var pts: Array = []
	for i in 2:
		pts.append(Vector2.from_angle(randf() * TAU) * Vector2(1.0, 0.5) * randf_range(r * 0.2, r * 0.95))
	for pt: Vector2 in pts:
		FxLib.dust(combat.feedback, global_position + pt, 2, 4.0)
	combat.feedback.shake(0.05 + 0.1 * k)


func _slam() -> void:
	var r := tiles("quake_radius", 4.5)
	anim.pose_lean = 0.0
	anim.pose_stretch = -4.0
	anim.kick(12.0, -5.0)
	combat.feedback.play(&"slam_quake", 0.0, 0.0)
	combat.feedback.play(&"golem_slam", -2.0, 0.05)
	FxLib.leap_land(combat.feedback, global_position, r)
	FxLib.enemy_slam(combat.feedback, global_position, r * 0.55)
	var pts: Array = []
	var delays: Array = []
	for i in FxLib.n(SceneFeedback.of(self), 16):
		var a := randf() * TAU
		var d := randf_range(0.25, 1.0)
		pts.append(Vector2.from_angle(a) * Vector2(1.0, 0.5) * r * d)
		delays.append(d * 0.18)
	FxLib.rocks(combat.feedback, global_position, pts, delays, 1.4)
	FxLib.dust_ring(combat.feedback, global_position, 24, r * 0.4, 140.0)
	combat.feedback.shake(1.0)
	hit_circle(global_position, r, float(prm("quake_damage", 0.35)), 40.0)

	get_tree().create_timer(0.22, false).timeout.connect( func() -> void:
		if not is_instance_valid(self):
			return
		var ring := FxRing.new()
		ring.r0 = r * 0.6
		ring.r1 = r * 1.25
		ring.width0 = 4.0
		ring.frames = 6
		ring.fps = 14.0
		ring.colors = FxLib.PHYS
		combat.add_ground(ring, global_position)
		combat.feedback.shake(0.35))


func _berserk_step(delta: float, p: Actor) -> Vector2:
	if state == &"warn":
		_gather_soul(delta)
		if is_instance_valid(_bar):
			_bar.progress = state_t / maxf(float(prm("berserk_warn", 2.5)), 0.01)
			_bar.queue_redraw()
		if state_t >= float(prm("berserk_warn", 2.5)):
			_hide_bar()
			_enter_spirit()
			go(&"rage")
		return Vector2.ZERO
	if state == &"spent":
		anim.pose_lean = 2.0 if int(state_t * 3.0) % 2 == 0 else 1.0
		anim.pose_stretch = -2.0
		if state_t >= float(prm("berserk_recover", 2.0)):
			_end_cast()
		return Vector2.ZERO

	if state_t >= float(prm("berserk_time", 12.0)):
		_leave_spirit()
		go(&"spent")
		return Vector2.ZERO
	_ghosts(delta)
	_cd -= delta
	if combat.war_portals != null and combat.war_portals.hops != _hops:
		_hops = combat.war_portals.hops
		_lost = float(prm("berserk_lose", 1.0))
		_swing = -1.0
		clear_telegraphs()
		anim.pose_lean = 0.0
		combat.damage_text(global_position + Vector2(0, - body_height - 6), "？", SPIRIT_HI)
	if _lost > 0.0:
		_lost -= delta
		_look_t -= delta
		if _look_t <= 0.0:
			_look_t = 0.3
			set_facing( - facing)
		return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	if _swing >= 0.0:
		_swing -= delta
		anim.pose_lean = -3.0
		if _swing < 0.0:
			_chop(float(prm("berserk_damage", 0.08)), tiles("berserk_reach", 1.8), float(prm("berserk_life", 0.4)))
			_cd = float(prm("berserk_cooldown", 0.45))
		return Vector2.ZERO
	var reach := tiles("berserk_reach", 1.8)
	if in_reach(p, reach):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			_swing = float(prm("berserk_windup", 0.3))
			telegraph_cone(_dir, reach + radius, SWING_HALF, _swing)
		return chase(p, 0.3)
	return chase(p, berserk_scale())


func berserk_scale() -> float:
	return float(prm("berserk_vs_player", 2.0)) * combat.options.f(&"move_speed") / maxf(move_speed, 1.0)


func _show_bar() -> void:
	_hide_bar()
	_bar = CastBar.new()
	_bar.position = Vector2(0, - float(prm("art_height", 110)) - 14.0)
	_bar.fill = SPIRIT
	_bar.edge = SPIRIT_HI
	_bar.z_index = 5
	add_child(_bar)


func _hide_bar() -> void:
	if is_instance_valid(_bar):
		_bar.queue_free()
	_bar = null


class CastBar extends Node2D:
	const W := 64.0
	const H := 5.0
	var progress := 0.0
	var fill := Color.WHITE
	var edge := Color.WHITE

	func _draw() -> void:
		var r := Rect2( - W * 0.5, 0.0, W, H)
		draw_rect(r.grow(1.0), Color(0.03, 0.05, 0.07, 0.85))
		draw_rect(Rect2(r.position, Vector2(roundf(W * clampf(progress, 0.0, 1.0)), H)), fill)
		draw_rect(r.grow(1.0), Color(edge, 0.85), false, 1.0)


func _gather_soul(delta: float) -> void:
	_aura.visible = true
	_aura_mat.set_shader_parameter("strength", 0.4 + 0.6 * clampf(state_t / float(prm("berserk_warn", 1.2)), 0.0, 1.0))
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.05
	if not on_screen():
		return
	var fx := FxParticles.new()
	fx.additive = true
	for i in 3:
		var d := Vector2.from_angle(randf() * TAU) * randf_range(36.0, 64.0)
		fx.emit(d, - d * 2.2, 0.4, SPIRIT_HI if i == 0 else SPIRIT, SPIRIT_DARK, 2.0)
	combat.add_air(fx, center())


func _enter_spirit() -> void:
	spirit = true
	anim.set_base(SPIRIT_TEX)
	anim.flash(0.15, SPIRIT_HI)
	anim.kick(0.0, -4.0)
	visual.modulate.a = 0.88
	_aura.visible = true
	_aura_mat.set_shader_parameter("strength", 1.0)
	if _halo == null:
		_halo = SoftGlow.new()
		_halo.color = SPIRIT
		_halo.radius = 60.0
		_halo.strength = 0.35
		_halo.flicker = 0.12
		_halo.position = Vector2(0, -56)
		add_child(_halo)
	if _light == null:
		_light = LightSource.attach(self, SPIRIT, 110.0, 1.0, 0.08, Vector2(0, -40))
	combat.feedback.play(&"war_shout_blast", 0.0, 0.0)
	combat.feedback.shake(0.5)
	combat.feedback.flash(SPIRIT_HI, 0.25)
	FxArt.ring(combat.feedback, global_position, "cold", 3.0 * TILE, 8.0, 0.0, 18.0)
	FxLib.glow(combat.feedback, global_position, 2.5 * TILE, SPIRIT, true).grow = 1.3
	_hops = combat.war_portals.hops if combat.war_portals != null else 0
	_lost = 0.0
	_cd = 0.2


func _leave_spirit() -> void:
	spirit = false
	_set_invuln(false)
	anim.set_base(body_tex())
	anim.flash(0.2, SPIRIT_HI)
	visual.modulate.a = 1.0
	_aura.visible = false
	_swing = -1.0
	clear_telegraphs()
	if _halo != null:
		_halo.queue_free()
		_halo = null
	if _light != null:
		_light.queue_free()
		_light = null
	FxArt.ring(combat.feedback, global_position, "cold", 2.0 * TILE, 4.0, 0.0, 16.0)
	_soul_motes(center(), 18, 60.0)
	combat.feedback.play(&"teleport", -6.0, 0.0)


func body_tex() -> Texture2D:
	return load(MonsterDefs.texture_path(kind))


func _ghosts(delta: float) -> void:
	_ghost_t -= delta
	if _ghost_t > 0.0 or not on_screen() or velocity.length() < 20.0:
		return
	_ghost_t = GHOST_GAP
	FxAfterimage.snapshot(combat.feedback, self, SPIRIT)


func _soul_motes(at: Vector2, count: int, spread: float, up := 1.0) -> void:
	if not on_screen(at):
		return
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 0.5
	for i in count:
		fx.emit(Vector2(randf_range( - spread, spread) * 0.5, randf_range( - spread, spread) * 0.6),
			Vector2(randf_range(-14.0, 14.0), - randf_range(30.0, 80.0) * up), randf_range(0.6, 1.3),
			SPIRIT_HI if i % 3 == 0 else SPIRIT, SPIRIT_DARK, 2.0 if i % 4 == 0 else 1.0)
	combat.add_air(fx, at)


func appear(omen_seconds := 2.0) -> void:
	lurking = true
	visible = false
	set_deferred("collision_layer", 0)
	var at := global_position
	combat.feedback.play(&"bone_spirit", -2.0, 0.0)
	var col := SoftGlow.new()
	col.color = SPIRIT
	col.radius = 40.0
	col.squash = 0.5
	col.strength = 0.0
	combat.add_ground(col, at)
	var tw := col.create_tween()
	tw.tween_property(col, "strength", 0.6, omen_seconds)
	tw.tween_property(col, "strength", 0.0, 0.8)
	tw.tween_callback(col.queue_free)
	var n := int(omen_seconds / 0.1)
	for i in n:
		get_tree().create_timer(i * 0.1, false).timeout.connect( func() -> void:
			if not is_instance_valid(self):
				return
			var fx := FxParticles.new()
			fx.additive = true
			for j in 3:
				var x := randf_range(-20.0, 20.0)
				fx.emit(Vector2(x, - randf_range(140.0, 220.0)), Vector2( - x * 0.3, randf_range(160.0, 240.0)), 0.8,
					SPIRIT_HI if j == 0 else SPIRIT, SPIRIT_DARK, 2.0)
			combat.add_air(fx, at)
			combat.feedback.shake(0.04 + 0.12 * float(i) / n))
	get_tree().create_timer(omen_seconds, false).timeout.connect( func() -> void:
		if not is_instance_valid(self) or dead:
			return
		entrance())


func entrance() -> void:
	lurking = false
	visible = true
	collision_layer = LAYER_ENEMY
	anim.set_base(SPIRIT_TEX)
	_aura.visible = true
	visual.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(visual, "modulate:a", 0.9, 0.45)
	tw.tween_callback( func() -> void:
		anim.set_base(body_tex())
		_aura.visible = false
		visual.modulate.a = 1.0
		anim.flash(0.3, SPIRIT_HI)
		anim.kick(0.0, -6.0)
		FxLib.leap_land(combat.feedback, global_position, 2.5 * TILE)
		FxArt.ring(combat.feedback, global_position, "cold", 2.6 * TILE, 6.0, 0.0, 18.0)
		_soul_motes(center(), 24, 70.0)
		combat.feedback.shake(0.8)
		combat.feedback.play(&"warcry", 0.0, 0.0)
		combat.feedback.play(&"brute_roar", -2.0, 0.0))


func death_time() -> float:
	return DEATH_TIME


func _on_died() -> void:
	_hide_bar()
	casting = &""
	spirit = false
	invulnerable = false
	anim.still = false
	freeze_left = 0.0
	burn_stacks = 0
	chill_left = 0.0
	shock_left = 0.0
	prison_left = 0.0
	if _halo != null:
		_halo.queue_free()
		_halo = null
	if _light != null:
		_light.queue_free()
		_light = null
	_begin_death()
	_play_death()


func _play_death() -> void:

	combat.feedback.play(&"tusk_death", 0.0, 0.0)
	combat.feedback.shake(0.6)
	combat.feedback.flash(SPIRIT_HI, 0.3)
	anim.set_base(body_tex())
	visual.modulate.a = 1.0
	anim.flash(0.12)
	anim.jitter(3.0, 0.5)
	anim.pose_stretch = 3.0
	var tw := create_tween()
	tw.tween_interval(0.35)

	tw.tween_property(anim, "pose_stretch", -3.0, 0.35)
	tw.parallel().tween_property(anim, "pose_lean", 3.0, 0.35)
	tw.parallel().tween_property(anim, "tint", Color(0.6, 0.65, 0.68), 0.35)
	tw.tween_interval(0.25)

	tw.tween_callback( func() -> void:
		_aura.visible = true
		_aura_mat.set_shader_parameter("strength", 1.0)
		anim.flash(0.2, SPIRIT_HI)
		combat.feedback.play(&"bone_spirit", 0.0, 0.0))
	tw.tween_interval(0.25)
	tw.tween_callback(_release_soul)


func _release_soul() -> void:
	_soul = Sprite2D.new()
	_soul.texture = SPIRIT_TEX
	_soul.centered = false
	_soul.offset = body.offset
	_soul.scale.x = visual.scale.x
	_soul.modulate.a = 0.78
	add_child(_soul)
	var halo := Sprite2D.new()
	halo.texture = SPIRIT_TEX
	halo.centered = false
	halo.offset = body.offset
	var mat := ShaderMaterial.new()
	mat.shader = SPIRIT_SHADER
	halo.material = mat
	_soul.add_child(halo)
	var g := SoftGlow.new()
	g.color = SPIRIT
	g.radius = 64.0
	g.strength = 0.4
	g.position = Vector2(0, -56)
	_soul.add_child(g)
	visual.visible = false
	shadow.visible = false
	_soul_t = 0.0
	FxArt.ring(combat.feedback, global_position, "cold", 2.0 * TILE, 6.0, 0.0, 14.0)
	FxLib.glow(combat.feedback, global_position, 2.0 * TILE, SPIRIT, true)
	LightSource.attach(self, SPIRIT, 120.0, 1.0, 0.05, Vector2(0, -60))
	combat.feedback.play(&"teleport", -2.0, 0.0)
	var rise := DEATH_TIME - 1.2
	var tw := create_tween()
	tw.tween_property(_soul, "position:y", - RISE, rise).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_soul, "modulate:a", 0.0, rise).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback( func() -> void:
		_soul.queue_free()
		_soul = null
		for c in get_children():
			if c is LightSource:
				var lt := (c as Node).create_tween()
				lt.tween_property(c, "energy", 0.0, 0.8)
				lt.tween_callback(c.queue_free)
		visible = false)


func _tick_dead(delta: float) -> void:
	if _soul == null:
		return
	_soul_t -= delta
	if _soul_t > 0.0:
		return
	_soul_t = 0.08
	_soul_motes(global_position + Vector2(0, _soul.position.y - 50.0), 4, 50.0, 1.4)
	_soul_motes(global_position, 2, 30.0, 2.0)
