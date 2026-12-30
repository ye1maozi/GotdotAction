extends Monster


const CAST_TEX := preload("res://assets/placeholder/monsters/act7/evil_warlock_cast.png")
const DEMON := &"altar_demon"
const ORB_IDLE := Vector2(22, -102)
const ORB_CAST := Vector2(29, -121)
const STUN_DR_WINDOW := 10.0
const ORDER: Array[StringName] = [&"death", &"energy"]
const VOID := Color(0.72, 0.32, 1.0)
const VOID_DARK := Color(0.2, 0.05, 0.32)
const FEL := Color(0.4, 1.0, 0.45)
const BLOCK_GRACE := 0.15

var lurking := false
var casting: StringName = &""
var demons: Array = []
var _cd := 0.0
var _skill_cd := 0.0
var _next := 0
var _aim := Vector2.RIGHT
var _stun_n := 0
var _stun_t := -100.0
var _beam: WarlockBeam
var _expose := 0.0
var _charge := 0.0
var _blocked_t := 0.0
var _target: Monster
var _tick := 0.0
var _orb_glow: SoftGlow


func _setup() -> void:
	hit_cap = Boss.HIT_CAP
	head_bar = false
	revivable = false
	knockback_resist = 1.0
	aware = true
	_cd = 1.5
	_skill_cd = float(prm("first_skill", 5.0))
	_orb_glow = SoftGlow.new()
	_orb_glow.color = VOID
	_orb_glow.radius = 14.0
	_orb_glow.strength = 0.4
	_orb_glow.flicker = 0.1
	add_child(_orb_glow)


func targetable() -> bool:
	return super.targetable() and not lurking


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


func orb() -> Vector2:
	var o := ORB_CAST if anim.sprite.texture == CAST_TEX else ORB_IDLE
	return global_position + visual.position + Vector2(o.x * facing, o.y)


func _physics_process(delta: float) -> void:
	if not dead and not lurking:
		_orb_glow.position = orb() - global_position
	super (delta)


func _think(delta: float, p: Actor) -> Vector2:
	if casting != &"":
		_cast_step(delta)
		return Vector2.ZERO
	if lurking or p == null:
		return Vector2.ZERO
	_cd -= delta
	_skill_cd -= delta
	if state == &"bolt":
		face(p.global_position)
		_aim = (p.global_position - global_position).normalized()
		if state_t >= float(prm("bolt_windup", 0.6)):
			_bolts()
		return Vector2.ZERO
	if _skill_cd <= 0.0:
		cast(ORDER[_next])
		return Vector2.ZERO
	if _cd <= 0.0 and global_position.distance_to(p.global_position) < tiles("keep_far", 7.0) + 2.0 * TILE:
		anim.set_base(CAST_TEX)
		go(&"bolt")
		return Vector2.ZERO
	face(p.global_position)
	return keep_distance(p, tiles("keep_near", 4.0), tiles("keep_far", 7.0))


func _bolts() -> void:
	anim.set_base(body_tex())
	anim.kick(4.0)
	combat.feedback.play(&"enemy_warn", -10.0, 0.1)
	combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0, 0.1)
	for a in [-0.22, 0.0, 0.22]:
		shoot(Projectile.Kind.SPARK, _aim.rotated(a), float(prm("bolt_speed", 6.0)), float(prm("bolt_range", 10.0)),
			float(prm("damage", 0.07)), 30.0)
	_cd = float(prm("cooldown", 2.4))
	go(&"idle")


func body_tex() -> Texture2D:
	return load(MonsterDefs.texture_path(kind))


func stones() -> Array:
	return demons.filter( func(d): return is_instance_valid(d) and d.is_stone)


func cast(skill: StringName) -> void:
	if dead or casting != &"" or lurking:
		return
	if skill == &"energy" and stones().is_empty():
		skill = &"death"
	if ORDER[_next] == skill:
		_next = (_next + 1) % ORDER.size()
	clear_telegraphs()
	casting = skill
	_expose = 0.0
	_charge = 0.0
	_blocked_t = 0.0
	_tick = 0.0
	_target = null
	anim.set_base(CAST_TEX)
	combat.feedback.play(&"enemy_warn", 0.0, 0.0)
	combat.feedback.play(&"bone_spirit", -4.0, 0.0)
	anim.flash(0.2, VOID if skill == &"death" else FEL)
	go(&"warn")


func _cast_step(delta: float) -> void:
	if state == &"warn":
		_gather(delta, VOID if casting == &"death" else FEL)
		if state_t >= float(prm("skill_warn", 1.2)):
			_open_beam()
			go(&"beam")
		return
	if state_t >= float(prm("beam_time", 14.0)):
		_end_cast()
		return
	match casting:
		&"death": _death_step(delta)
		&"energy": _energy_step(delta)


func _end_cast() -> void:
	casting = &""
	_close_beam()
	_target = null
	anim.set_base(body_tex())
	anim.pose_lean = 0.0
	_skill_cd = float(prm("skill_gap", 7.0))
	_cd = 1.0
	go(&"idle")


func _gather(delta: float, col: Color) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.05
	if not on_screen():
		return
	var fx := FxParticles.new()
	fx.additive = true
	for i in 3:
		var d := Vector2.from_angle(randf() * TAU) * randf_range(28.0, 52.0)
		fx.emit(d, - d * 2.4, 0.38, Color(1, 1, 1) if i == 0 else col, VOID_DARK, 2.0)
	combat.add_air(fx, orb())


func _open_beam() -> void:
	_close_beam()
	_beam = WarlockBeam.new()
	_beam.kind = WarlockBeam.Kind.DEATH if casting == &"death" else WarlockBeam.Kind.ENERGY
	_beam.from = orb()
	_beam.to = orb()
	combat.add_air(_beam, Vector2.ZERO)
	combat.feedback.play(&"war_shout_blast", -6.0, 0.0)
	combat.feedback.shake(0.3)


func _close_beam() -> void:
	if is_instance_valid(_beam):
		_beam.close()
	_beam = null


static func _seg_hit(a: Vector2, b: Vector2, p: Vector2) -> Vector2:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 1.0:
		return Vector2(0.0, p.distance_to(a))
	var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return Vector2(t, p.distance_to(a + ab * t))


func _death_step(delta: float) -> void:
	var p := combat.player
	if p == null or p.dead or not is_instance_valid(_beam):
		_end_cast()
		return
	face(p.global_position)
	var a := global_position
	var cover: Monster = null
	var best := 2.0
	for s: Monster in stones():
		var h := _seg_hit(a, p.global_position, s.global_position)
		if h.x > 0.02 and h.x < 0.98 and h.y < s.radius * 1.25 + 2.0 and h.x < best:
			best = h.x
			cover = s
	_beam.from = orb()
	if cover != null:
		_blocked_t += delta
		_beam.to = cover.global_position + Vector2(0, - cover.body_height * 0.55)
		if _blocked_t >= BLOCK_GRACE:
			_expose = 0.0
	else:
		_blocked_t = 0.0
		_beam.to = p.center()
		_expose += delta
	_beam.progress = _expose / float(prm("doom_time", 7.0)) if _expose > 0.0 else -1.0
	_beam.progress_at = p.global_position + Vector2(0, - p.body_height - 12.0)
	_tick -= delta
	if _tick <= 0.0 and cover == null:
		_tick = 1.0
		combat.feedback.play(&"heartbeat" if _expose > float(prm("doom_time", 7.0)) * 0.6 else &"bone_spirit_hit", -8.0, 0.05)
	if _expose >= float(prm("doom_time", 7.0)):
		_obliterate(p)
		_end_cast()


func _obliterate(f: Actor) -> void:
	if f.dead or f.invulnerable:
		return
	combat.damage_text(f.global_position + Vector2(0, - f.body_height - 10), "秒杀", VOID)
	FxLib.glow(combat.feedback, f.center(), 40.0, VOID)
	combat.feedback.flash(Color(0.6, 0.3, 1.0), 0.4)
	combat.feedback.shake(0.8)
	if f._ignores_damage():
		return
	if f is Player:
		(f as Player).death_cause = "被死亡射线吞噬"
	f.life = 0.0
	f.die()


func _energy_step(delta: float) -> void:
	if not is_instance_valid(_beam):
		_end_cast()
		return
	if _target == null or not is_instance_valid(_target) or not _target.is_stone:
		_target = _pick_stone()
		_charge = 0.0
		if _target == null:
			_end_cast()
			return
	face(_target.global_position)
	var p := combat.player
	var aim := _target.global_position + Vector2(0, - _target.body_height * 0.55)
	var blocker: Actor = null
	if p != null and not p.dead:
		var h := _seg_hit(global_position, _target.global_position, p.global_position)
		if h.x > 0.02 and h.x < 0.98 and h.y < p.radius + 8.0:
			blocker = p
	_beam.from = orb()
	_tick -= delta
	if blocker != null:
		_blocked_t += delta
		_beam.to = blocker.center()
		if _blocked_t >= BLOCK_GRACE:
			_charge = 0.0
		if _tick <= 0.0:
			_tick = 0.5
			hit_player(blocker, float(prm("energy_damage", 0.03)))
	else:
		_blocked_t = 0.0
		_beam.to = aim
		_charge += delta
	var need := float(prm("revive_time", 7.0))
	_beam.progress = _charge / need if _charge > 0.0 else -1.0
	_beam.progress_at = _target.global_position + Vector2(0, - _target.body_height - 10.0)
	_beam.progress_r = 9.0 + _target.grow * 3.0
	if _charge >= need:
		_target.revive()
		_target = null
		_charge = 0.0


func _pick_stone() -> Monster:
	var p := combat.player
	var best: Monster = null
	var far := -1.0
	for s: Monster in stones():
		var d := s.global_position.distance_to(p.global_position) if p != null else 0.0
		if d > far:
			far = d
			best = s
	return best


func appear(omen_seconds := 2.2) -> void:
	lurking = true
	visible = false
	set_deferred("collision_layer", 0)
	var at := global_position
	combat.feedback.play(&"bone_spirit", -2.0, 0.0)
	var n := int(omen_seconds / 0.08)
	for i in n:
		get_tree().create_timer(i * 0.08, false).timeout.connect( func() -> void:
			if not is_instance_valid(self):
				return
			var k := float(i) / n
			var fx := FxParticles.new()
			fx.drag = 1.0
			for j in 3:
				var d := Vector2.from_angle(randf() * TAU) * Vector2(1.0, 0.5) * randf_range(20.0, 60.0) * (1.2 - k)
				fx.emit(d, Vector2( - d.x * 0.6, - randf_range(20.0, 50.0)), randf_range(0.6, 1.1),
					VOID_DARK if j > 0 else VOID, Color(0.05, 0.02, 0.08), 3.0 if j == 0 else 2.0)
			combat.add_air(fx, at)
			combat.feedback.shake(0.03 + 0.1 * k))
	var ring := FxRing.new()
	ring.r0 = 3.0 * TILE
	ring.r1 = 10.0
	ring.width0 = 3.0
	ring.frames = 8
	ring.fps = 8.0 / omen_seconds
	ring.colors = [Color(1, 0.9, 1), VOID, Color(0.45, 0.15, 0.7), VOID_DARK]
	combat.add_ground(ring, at)
	get_tree().create_timer(omen_seconds, false).timeout.connect( func() -> void:
		if not is_instance_valid(self) or dead:
			return
		entrance())


func entrance() -> void:
	lurking = false
	visible = true
	collision_layer = LAYER_ENEMY
	anim.set_base(CAST_TEX)
	anim.flash(0.3, VOID)
	visual.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(visual, "modulate:a", 1.0, 0.5)
	tw.tween_callback( func() -> void: anim.set_base(body_tex()))
	FxLib.glow(combat.feedback, global_position, 2.5 * TILE, VOID, true).grow = 1.3
	FxArt.ring(combat.feedback, global_position, "magic", 2.4 * TILE, 6.0, 0.0, 16.0)
	combat.feedback.shake(0.5)
	combat.feedback.play(&"warlock_laugh", 0.0, 0.0)
	_spawn_demons()


func _spawn_demons() -> void:
	for sgn in [-1.0, 1.0]:
		var at := global_position + Vector2(sgn * 5.0 * TILE, 1.2 * TILE)
		if combat.map != null:
			at = combat.map.nearest_walkable(at)
		var d = MonsterDefs.create(DEMON)
		d.position = at
		d.lord = self
		get_parent().add_child(d)
		if level > 1:
			d.set_level(level)
		d.notice(false)
		demons.append(d)
		FxLib.leap_land(combat.feedback, at, 1.6 * TILE)
		var pts: Array = []
		for i in FxLib.n(SceneFeedback.of(self), 10):
			pts.append(Vector2.from_angle(randf() * TAU) * randf_range(6.0, 16.0))
		FxLib.rocks(combat.feedback, at, pts)
	combat.feedback.play(&"brute_roar", -2.0, 0.05)


func death_time() -> float:
	return 2.4


func _on_died() -> void:
	casting = &""
	_close_beam()
	anim.still = false
	freeze_left = 0.0
	burn_stacks = 0
	_begin_death()
	for d in demons:
		if is_instance_valid(d):
			d.crumble()
	demons.clear()
	combat.feedback.play(&"void_death", 0.0, 0.0)
	combat.feedback.shake(0.6)
	combat.feedback.flash(Color(0.7, 0.4, 1.0), 0.3)
	anim.set_base(CAST_TEX)
	anim.flash(0.15)
	anim.jitter(3.0, 0.8)
	var o := orb()
	FxLib.glow(combat.feedback, o, 50.0, VOID)
	FxArt.ring(combat.feedback, o, "magic", 3.0 * TILE, 4.0, 0.0, 16.0)
	var tw := create_tween()
	tw.tween_interval(0.5)
	tw.tween_callback( func() -> void:
		anim.set_base(body_tex())
		_orb_glow.visible = false)
	tw.tween_property(anim, "pose_stretch", -3.0, 0.3)
	tw.tween_callback(_dissolve)


func _dissolve() -> void:
	var fx := FxParticles.new()
	fx.drag = 0.8
	for i in FxLib.n(SceneFeedback.of(self), 60):
		var at := Vector2(randf_range(-20.0, 20.0), - randf_range(4.0, body_height))
		fx.emit(at, Vector2(randf_range(-20, 20), - randf_range(20.0, 70.0)), randf_range(0.8, 1.6),
			VOID_DARK if i % 3 else VOID, Color(0.04, 0.02, 0.06), 3.0 if i % 4 == 0 else 2.0, 0.0, randf() * 0.6)
	combat.add_air(fx, global_position)
	var tw := create_tween()
	tw.tween_property(visual, "modulate:a", 0.0, 1.0)
	tw.parallel().tween_property(shadow, "modulate:a", 0.0, 1.0)
	tw.tween_callback( func() -> void: visible = false)


func _tick_dead(_delta: float) -> void:
	pass


func _exit_tree() -> void:
	_close_beam()
	super._exit_tree()
