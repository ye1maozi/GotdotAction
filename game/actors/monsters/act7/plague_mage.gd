extends Monster


const CAST_TEX := preload("res://assets/placeholder/monsters/act7/plague_mage_cast.png")
const ZOMBIE := &"plague_zombie"
const SKULL_IDLE := Vector2(23, -115)
const SKULL_CAST := Vector2(23, -119)
const CENSER := Vector2(6, -44)
const STUN_DR_WINDOW := 10.0
const IMMUNE_GAP := 400
const ORDER: Array[StringName] = [&"horde", &"spread", &"souls"]
const DEATH_TIME := 2.8

var lurking := false
var casting: StringName = &""
var _cd := 0.0
var _skill_cd := 0.0
var _next := 0
var _aim := Vector2.RIGHT
var _stun_n := 0
var _stun_t := -100.0
var _immune_at := 0
var _tick := 0.0
var _smoke_t := 0.0
var _spawn_t := 0.0
var _launched := 0

var _zombies: Array = []
var _withers: Array = []
var _blasts: Array = []
var _clouds: Array = []
var _orbs: Array = []
var _aura: PlagueAura
var _cloud_t := 0.0
var _channel: Channel
var _skull: SoftGlow
var _shell: SoftGlow


class Channel extends Node2D:
	var k := 0.0

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var sq := Vector2(1.0, 0.5)
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)
		PrimDraw.disc(self, Vector2.ZERO, 46.0, Color(0.15, 0.4, 0.06, 0.12 + 0.08 * pulse), sq, 32)
		PrimDraw.arc(self, Vector2.ZERO, 46.0, 0.0, TAU, 40, Color(Plague.GREEN_DARK, 0.85), 3.0, sq)
		if k > 0.01:
			PrimDraw.arc(self, Vector2.ZERO, 46.0, - PI * 0.5, - PI * 0.5 + TAU * k, maxi(int(40 * k), 2), Plague.GREEN_HI, 3.0, sq)


func _setup() -> void:
	hit_cap = Boss.HIT_CAP
	head_bar = false
	revivable = false
	knockback_resist = 1.0
	aware = true
	_cd = 1.5
	_skill_cd = float(prm("first_skill", 5.0))
	_skull = DemonFx.glow(self, 16.0, 0.45, 0.12, SKULL_IDLE, Plague.GREEN)
	LightSource.attach(self, Color(0.5, 0.95, 0.3), 110.0, 0.6, 0.06, Vector2(0, -60))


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


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if invulnerable and not dead:
		var now := Time.get_ticks_msec()
		if now >= _immune_at and not lurking:
			_immune_at = now + IMMUNE_GAP
			combat.damage_text(global_position + Vector2(0, - body_height - 4), "无敌", Plague.GREEN_HI)
		return 0.0
	return super.take_damage(amount, crit, from)


func _separation() -> Vector2:
	return Vector2.ZERO


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")


func body_tex() -> Texture2D:
	return load(MonsterDefs.texture_path(kind))


func skull() -> Vector2:
	var o := SKULL_CAST if anim.sprite.texture == CAST_TEX else SKULL_IDLE
	return global_position + visual.position + Vector2(o.x * facing, o.y)


func _physics_process(delta: float) -> void:
	if not dead and not lurking:
		_skull.position = skull() - global_position
	super (delta)


func _think(delta: float, p: Actor) -> Vector2:
	if not lurking:
		_censer(delta)
		_tick_clouds(delta, p)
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
	combat.feedback.play(&"bone_bolt", -4.0, 0.1)
	for a in [-0.22, 0.0, 0.22]:
		shoot(Projectile.Kind.POISON, _aim.rotated(a), float(prm("bolt_speed", 6.0)), float(prm("bolt_range", 10.0)),
			float(prm("damage", 0.08)), 30.0)
	_cd = float(prm("cooldown", 2.2))
	go(&"idle")


func _censer(delta: float) -> void:
	_smoke_t -= delta
	if _smoke_t > 0.0 or dead:
		return
	_smoke_t = 0.1 if casting != &"" else 0.22
	if not on_screen() or FxLib.n(SceneFeedback.of(self), 1) <= 0:
		return
	var fx := FxParticles.new()
	fx.drag = 1.0
	var at := visual.position + Vector2(CENSER.x * facing, CENSER.y)
	for i in 2:
		fx.emit(at + Vector2(randf_range(-2.0, 2.0), 0.0), Vector2(randf_range(-6.0, 6.0), - randf_range(14.0, 26.0)), randf_range(0.8, 1.3),
			Color(0.45, 0.7, 0.25) if i == 0 else Color(0.3, 0.45, 0.2), Color(0.12, 0.18, 0.1), 2.0 if i == 0 else 1.0)
	combat.add_air(fx, global_position)


func cast(skill: StringName) -> void:
	if dead or casting != &"" or lurking:
		return
	if ORDER[_next] == skill:
		_next = (_next + 1) % ORDER.size()
	clear_telegraphs()
	casting = skill
	_tick = 0.0
	_spawn_t = 0.0
	_launched = 0
	_withers.clear()
	CrashTrail.note("瘟疫法师放招 %s" % String(skill))
	anim.set_base(CAST_TEX)
	anim.flash(0.2, Plague.GREEN_HI)
	combat.feedback.play(&"enemy_warn", 0.0, 0.0)
	combat.feedback.play(&"chant", -4.0, 0.0)
	if skill == &"horde" or skill == &"souls":
		_set_ward(true)
	if skill == &"spread":
		_open_spread()
	go(&"warn")


func _cast_step(delta: float) -> void:
	match casting:
		&"horde": _horde_step(delta)
		&"spread": _spread_step(delta)
		&"souls": _souls_step(delta)


func _end_cast() -> void:
	casting = &""
	_set_ward(false)
	anim.set_base(body_tex())
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	_skill_cd = float(prm("skill_gap", 7.0))
	_cd = 0.8
	go(&"idle")


func _set_ward(on: bool) -> void:
	invulnerable = on
	anim.tint = Color(0.82, 1.1, 0.78) if on else Color.WHITE
	if on and _shell == null:
		_shell = DemonFx.glow(self, 60.0, 0.38, 0.12, Vector2(0, -52), Plague.GREEN)
	elif not on and _shell != null:
		_shell.queue_free()
		_shell = null


func _gather(delta: float, at: Vector2) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.05
	if not on_screen():
		return
	var fx := FxParticles.new()
	fx.additive = true
	for i in 3:
		var d := Vector2.from_angle(randf() * TAU) * randf_range(26.0, 54.0)
		fx.emit(d, - d * 2.4, 0.38, Plague.GREEN_HI if i == 0 else Plague.GREEN, Plague.GREEN_DARK, 2.0 if i == 0 else 1.0)
	combat.add_air(fx, at)


func _horde_step(delta: float) -> void:
	match state:
		&"warn":
			anim.jitter(1.0, 0.1)
			_gather(delta, global_position + Vector2(0, -8))
			if state_t >= float(prm("horde_warn", 1.0)):
				_channel = Channel.new()
				combat.add_ground(_channel, global_position)
				combat.feedback.play(&"zombie_groan", -2.0, 0.0)
				combat.feedback.shake(0.4)
				go(&"channel")
		&"channel":
			var total := float(prm("horde_time", 10.0))
			if is_instance_valid(_channel):
				_channel.k = clampf(state_t / total, 0.0, 1.0)
			anim.pose_stretch = 1.0 + roundf(sin(state_t * 6.0))
			_spawn_t -= delta
			if _spawn_t <= 0.0:
				_spawn_t = float(prm("horde_every", 0.35))
				if _live_zombies() < int(prm("horde_cap", 25)):
					_raise_zombie()
			if state_t >= total:
				_release_horde()
				go(&"horde_end")
		&"horde_end":
			for w: Array in _withers:
				if float(w[1]) >= 0.0 and state_t >= float(w[1]):
					w[1] = -1.0
					if is_instance_valid(w[0]):
						w[0].wither()
			if state_t >= 0.9:
				_withers.clear()
				_end_cast()


func _live_zombies() -> int:
	_zombies = _zombies.filter( func(z): return is_instance_valid(z) and not z.dead)
	return _zombies.size()


func _raise_zombie() -> void:
	var p := combat.player
	var c := p.global_position if p != null and not p.dead else global_position
	var at := c
	for i in 10:
		at = c + Vector2.from_angle(randf() * TAU) * randf_range(2.5, 5.0) * TILE
		if combat.map != null:
			at = combat.map.nearest_walkable(at)
		if at.distance_to(global_position) > 2.0 * TILE and at.distance_to(c) > 1.5 * TILE:
			break
	var z = MonsterDefs.create(ZOMBIE)
	z.position = at
	z.mage = self
	get_parent().add_child(z)
	if level > 1:
		z.set_level(level)
	z.notice(false)
	_zombies.append(z)
	if on_screen(at):
		FxLib.glow(combat.feedback, at, 18.0, Plague.GREEN, true)
		if FxAtmos.spare(combat.feedback):
			FxAtmos.mist(combat.feedback, at, 12.0, 3, FxAtmos.HAZE["toxic"], 0.2, 1.2)


func _release_horde() -> void:
	if is_instance_valid(_channel):
		_channel.queue_free()
	_channel = null
	_live_zombies()
	_withers.clear()
	for z in _zombies:
		_withers.append([z, randf_range(0.0, 0.5)])
	anim.set_base(body_tex())
	anim.flash(0.25, Plague.GREEN_HI)
	anim.kick(0.0, -4.0)
	FxArt.ring(combat.feedback, global_position, "toxic", 3.0 * TILE, 6.0, 0.0, 16.0)
	combat.feedback.play(&"plague_mage_laugh", 0.0, 0.0)
	combat.feedback.play(&"curse", -4.0, 0.0)
	combat.feedback.shake(0.4)


func note_blast(b) -> void:
	_blasts = _blasts.filter( func(x): return is_instance_valid(x))
	_blasts.append(b)


func _open_spread() -> void:
	_close_spread()
	_aura = PlagueAura.new()
	_aura.warn = float(prm("spread_warn", 5.0))
	_aura.time = float(prm("spread_time", 1.5))
	_aura.speed = tiles("spread_speed", 40.0)
	combat.add_ground(_aura, global_position)
	_clouds = _clouds.filter( func(c): return is_instance_valid(c) and not c.gone())
	for at in _cloud_spots(int(prm("burst_near", 2)), 2.5, 4.5):
		_make_cloud(at, -1.0)
	for c in _clouds:
		c.hold = true
	combat.feedback.play(&"plague_spread", 0.0, 0.0)


func _tick_clouds(delta: float, p: Actor) -> void:
	_cloud_t -= delta
	if _cloud_t > 0.0 or p == null or p.dead:
		return
	_cloud_t = float(prm("cloud_every", 1.2))
	_clouds = _clouds.filter( func(c): return is_instance_valid(c) and not c.gone())
	if casting == &"spread" or _clouds.size() >= int(prm("cloud_ambient", 5)):
		return
	var near := _clouds.filter( func(c): return c.global_position.distance_to(p.global_position) < 6.0 * TILE).size()
	var spots := _cloud_spots(1, 2.5, 6.0) if near < 2 else _cloud_spots(1, 3.0, 10.0)
	if not spots.is_empty():
		_make_cloud(spots[0], randf_range(float(prm("cloud_life_min", 6.0)), float(prm("cloud_life_max", 10.0))))


func _make_cloud(at: Vector2, life: float) -> PlagueCloud:
	var cl := PlagueCloud.new()
	cl.radius = tiles("cloud_radius", 1.1)
	cl.life = life
	cl.slow = float(prm("cloud_slow", 0.5))
	cl.tick = float(prm("cloud_tick", 0.5))
	cl.frac = float(prm("cloud_hurt", 0.02))
	cl.source = self
	combat.add_ground(cl, at)
	_clouds.append(cl)
	return cl


func _cloud_spots(n: int, lo: float, hi: float) -> Array:
	var p := combat.player
	var c := p.global_position if p != null and not p.dead else global_position + Vector2(0, 4.0 * TILE)
	var taken: Array = _clouds.filter( func(x): return is_instance_valid(x) and not x.gone()).map( func(x): return x.global_position)
	var out: Array = []
	for i in 120:
		if out.size() >= n:
			break
		var at := c + Vector2.from_angle(randf() * TAU) * randf_range(lo, hi) * TILE
		if combat.map != null:
			at = combat.map.nearest_walkable(at)
		if at.distance_to(global_position) < 2.5 * TILE or (out + taken).any( func(q): return q.distance_to(at) < 2.5 * TILE):
			continue
		out.append(at)
	return out


func _spread_step(delta: float) -> void:
	match state:
		&"warn":
			anim.jitter(0.6, 0.1)
			_gather(delta, global_position + Vector2(0, -50))
			if is_instance_valid(_aura) and _aura.spreading():
				anim.set_base(body_tex())
				anim.pose_stretch = 3.0
				anim.flash(0.3, Plague.GREEN_HI)
				FxArt.ring(combat.feedback, global_position, "toxic", 3.0 * TILE, 6.0, 0.0, 14.0)
				FxLib.glow(combat.feedback, global_position + Vector2(0, -50), 60.0, Plague.GREEN)
				combat.feedback.shake(0.6)
				combat.feedback.play(&"plague_mage_laugh", -2.0, 0.0)
				go(&"spread")
			elif not is_instance_valid(_aura):
				go(&"spread")
		&"spread":
			anim.pose_stretch = 2.0 + roundf(sin(state_t * 5.0))
			if not is_instance_valid(_aura):
				_close_spread()
				go(&"spread_end")
		&"spread_end":
			anim.pose_stretch = 0.0
			if state_t >= 0.6:
				_end_cast()


func _close_spread(_leaving := false) -> void:
	for cl in _clouds:
		if is_instance_valid(cl) and cl.hold:
			cl.hold = false
			cl.life = cl._t + randf_range(2.0, 4.0)
	if is_instance_valid(_aura):
		_aura.queue_free()
	_aura = null


func _clear_clouds(leaving := false) -> void:
	var cls := _clouds.duplicate()
	_clouds.clear()
	for cl in cls:
		if is_instance_valid(cl):
			if leaving:
				cl.queue_free()
			else:
				cl.dismiss()


func _souls_step(delta: float) -> void:
	match state:
		&"warn":
			anim.pose_stretch = 3.0
			anim.jitter(0.8, 0.1)
			_gather(delta, skull())
			_skull.strength = 0.45 + 0.5 * clampf(state_t / float(prm("souls_warn", 1.2)), 0.0, 1.0)
			_skull.radius = 16.0 + 10.0 * clampf(state_t / float(prm("souls_warn", 1.2)), 0.0, 1.0)
			if state_t >= float(prm("souls_warn", 1.2)):
				combat.feedback.play(&"soul_orb_launch", 0.0, 0.0)
				go(&"launch")
		&"launch":
			var n := int(prm("soul_count", 3))
			if _launched < n and state_t >= _launched * float(prm("soul_gap", 0.35)):
				_launch(_launched, n)
				_launched += 1
			if _launched >= n:
				_skull.strength = 0.45
				_skull.radius = 16.0
				go(&"souls")
		&"souls":
			if _live_orbs() == 0:
				anim.set_base(body_tex())
				anim.pose_stretch = 0.0
				go(&"souls_end")
		&"souls_end":
			if state_t >= 0.6:
				_end_cast()


func _live_orbs() -> int:
	_orbs = _orbs.filter( func(o): return is_instance_valid(o) and not o.is_gone())
	return _orbs.size()


func _launch(i: int, n: int) -> void:
	var p := combat.player
	var to := (p.global_position - global_position).normalized() if p != null and not p.dead else Vector2(facing, 0)
	var o := SoulOrb.new()
	o.speed = tiles("soul_speed", 2.4)
	o.turn = float(prm("soul_turn", 1.6))
	o.life = float(prm("soul_life", 15.0))
	o.dir = to.rotated((i - (n - 1) * 0.5) * 0.7)
	o.target = p
	o.home = self
	o.arm_r = radius + 2.0 * TILE
	o.on_hit_target = _soul_struck
	o.on_hit_home = _soul_hit
	var s := skull()
	o.lift = maxf(global_position.y - s.y - SoulOrb.HEIGHT, 0.0)
	combat.add_air(o, Vector2(s.x, global_position.y + 2.0))
	o.burst_in()
	_orbs.append(o)
	anim.kick(0.0, -3.0)
	anim.flash(0.12, Plague.GREEN_HI)
	combat.feedback.play(&"bone_bolt", -2.0, 0.1)


func _soul_struck(f) -> void:
	if dead or f == null or not is_instance_valid(f):
		return
	Plague.fixed_hit(f, float(prm("soul_hit", 0.3)), "被亡魂瘟疫砸死", global_position)


func _soul_hit(_who) -> void:
	if dead:
		return
	var amount := max_life * float(prm("soul_self", 0.1))
	life -= amount
	combat.damage_number(global_position + Vector2(0, - body_height - 2), amount, true, Plague.GREEN_HI)
	anim.flash(0.2, Plague.GREEN_HI)
	anim.jitter(3.0, 0.3)
	anim.kick(0.0, -3.0)
	combat.feedback.shake(0.5)
	damaged.emit(amount)
	if life <= 0.0:
		life = 0.0
		die()


func appear(omen_seconds := 2.0) -> void:
	lurking = true
	visible = false
	set_deferred("collision_layer", 0)
	var at := global_position
	combat.feedback.play(&"bubble", -2.0, 0.0)
	var g := SoftGlow.new()
	g.color = Plague.GREEN
	g.radius = 50.0
	g.squash = 0.5
	g.strength = 0.0
	g.flicker = 0.05
	combat.add_ground(g, at)
	var tw := g.create_tween()
	tw.tween_property(g, "strength", 0.55, omen_seconds)
	tw.tween_property(g, "strength", 0.0, 1.2)
	tw.tween_callback(g.queue_free)
	if FxAtmos.spare(combat.feedback):
		FxAtmos.mist(combat.feedback, at, 40.0, 8, FxAtmos.HAZE["toxic"], omen_seconds * 0.6, omen_seconds + 1.5)
	var n := int(omen_seconds / 0.1)
	for i in n:
		get_tree().create_timer(i * 0.1, false).timeout.connect( func() -> void:
			if not is_instance_valid(self):
				return
			var k := float(i) / n
			var fx := FxParticles.new()
			fx.additive = true
			fx.drag = 1.0
			for j in 3:
				var d := Vector2.from_angle(randf() * TAU) * Vector2(1.0, 0.5) * randf_range(4.0, 40.0)
				fx.emit(d, Vector2(randf_range(-6.0, 6.0), - randf_range(16.0, 40.0)), randf_range(0.4, 0.8),
					Plague.GREEN_HI if j == 0 else Plague.GREEN, Plague.GREEN_DARK, 2.0 if j == 0 else 1.0)
			combat.add_air(fx, at)
			if i % 4 == 0:
				combat.feedback.play(&"bubble", -8.0, 0.2)
			combat.feedback.shake(0.02 + 0.08 * k))
	get_tree().create_timer(omen_seconds, false).timeout.connect( func() -> void:
		if not is_instance_valid(self) or dead:
			return
		entrance())


func entrance() -> void:
	visible = true
	anim.set_base(CAST_TEX)
	anim.pose_stretch = - (body_height - 4.0)
	var tw := create_tween()
	tw.tween_property(anim, "pose_stretch", 0.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback( func() -> void:
		lurking = false
		collision_layer = LAYER_ENEMY
		anim.flash(0.3, Plague.GREEN_HI)
		FxArt.ring(combat.feedback, global_position, "toxic", 2.8 * TILE, 6.0, 0.0, 16.0)
		FxLib.glow(combat.feedback, global_position, 2.5 * TILE, Plague.GREEN, true)
		combat.feedback.play(&"plague_mage_laugh", 0.0, 0.0)
		combat.feedback.shake(0.5))
	tw.tween_interval(0.6)
	tw.tween_callback( func() -> void:
		if not dead and casting == &"":
			anim.set_base(body_tex()))
	FxArt.bits(combat.feedback, global_position + Vector2(0, -10), "toxic", "spark", 16, Vector2(40.0, 120.0), Vector2(0.3, 0.6))
	combat.feedback.play(&"zombie_rise", -2.0, 0.0)


func death_time() -> float:
	return DEATH_TIME


func _on_died() -> void:
	casting = &""
	anim.still = false
	freeze_left = 0.0
	burn_stacks = 0
	chill_left = 0.0
	shock_left = 0.0
	prison_left = 0.0
	_set_ward(false)
	_clear_all()
	_begin_death()
	combat.feedback.play(&"plague_mage_death", 0.0, 0.0)
	combat.feedback.shake(0.6)
	combat.feedback.flash(Color(0.6, 1.0, 0.4), 0.3)
	anim.set_base(CAST_TEX)
	anim.flash(0.15, Plague.GREEN_HI)
	anim.jitter(3.0, 1.0)
	FxLib.glow(combat.feedback, skull(), 40.0, Plague.GREEN)
	FxArt.ring(combat.feedback, skull(), "toxic", 2.0 * TILE, 4.0, 0.0, 16.0)
	var tw := create_tween()
	tw.tween_property(_skull, "strength", 0.0, 0.6)
	tw.tween_callback( func() -> void: anim.set_base(body_tex()))
	tw.tween_callback(_sink)


func _clear_all(leaving := false) -> void:
	var orbs := _orbs.duplicate()
	_orbs.clear()
	for o in orbs:
		if is_instance_valid(o):
			o.cancel(leaving)
	var zs := _zombies.duplicate()
	_zombies.clear()
	_withers.clear()
	for z in zs:
		if is_instance_valid(z):
			z.mage = null
			if not leaving:
				z.dispel()
	var bs := _blasts.duplicate()
	_blasts.clear()
	for b in bs:
		if is_instance_valid(b):
			b.cancel(leaving)
	_close_spread(leaving)
	_clear_clouds(leaving)
	if is_instance_valid(_channel):
		_channel.queue_free()
	_channel = null
	PlagueMark.clear(combat.player)


func _sink() -> void:
	var at := global_position
	FxArt.corpse_burst(combat.feedback, at, 2.0 * TILE)
	if FxAtmos.spare(combat.feedback):
		FxAtmos.smoke(combat.feedback, at, 2.0 * TILE, 20, 1.2, FxAtmos.HAZE["toxic"], 6.0, 0.0)
	var tw := create_tween()
	tw.tween_property(anim, "pose_stretch", - (body_height - 4.0), 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(visual, "modulate:a", 0.0, 1.4)
	tw.parallel().tween_property(shadow, "modulate:a", 0.0, 1.4)
	tw.tween_callback( func() -> void: visible = false)
	for ch in get_children():
		if ch is LightSource:
			var lt := (ch as Node).create_tween()
			lt.tween_property(ch, "energy", 0.0, 1.2)
			lt.tween_callback(ch.queue_free)


func _tick_dead(_delta: float) -> void:
	pass


func _exit_tree() -> void:
	_clear_all(true)
	super._exit_tree()
