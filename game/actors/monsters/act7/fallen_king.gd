extends Monster


const CAST_TEX := preload("res://assets/placeholder/monsters/act7/fallen_king_cast.png")
const FEET_PAD := 10.0
const EYES := Vector2(3, -86)
const CHEST := Vector2(2, -61)
const SLASH_HALF := 1.0
const STUN_DR_WINDOW := 10.0
const IMMUNE_GAP := 400
const ORDER: Array[StringName] = [&"undying", &"storm"]

const PARTS := [[&"king_head", Vector2(-1, -72)], [&"king_body", Vector2(-6.5, -4)], [&"king_legs", Vector2(-2, 0)], [&"king_hand", Vector2(23.5, 10)]]
const DEATH_TIME := 2.4

var lurking := false
var casting: StringName = &""
var cracks := 0
var _cd := 0.0
var _skill_cd := 0.0
var _next := 0
var _dir := Vector2.RIGHT
var _windup := 0.6
var _reach := 1.8 * 32.0
var _lunge_to := Vector2.ZERO
var _stun_n := 0
var _stun_t := -100.0
var _immune_at := 0
var _tick := 0.0
var _waves := 0
var _phase := 0.0
var _storm: BoneStorm
var _ward: Ward
var _shell: SoftGlow
var _eyes: SoftGlow
var _chest: SoftGlow

var _scattered := false
var _final := false
var _parts: Array = []
var _reform_t := 0.0
var _rise_t := -1.0
var _alive_n := 0
var _wisp_t := 0.0


class Ward extends Node2D:
	var cracks := 0
	var need := 3
	var _lines: Array = []

	func _ready() -> void:
		for i in 6:
			_lines.append(_crack(i))


	func _crack(i: int) -> PackedVector2Array:
		var a := - PI * 0.5 + i * 2.39 + 0.35
		var p := Vector2(cos(a) * 34.0, sin(a) * 58.0)
		var pts := PackedVector2Array([p])
		var inward := - p.normalized()
		for k in 4:
			p += inward.rotated((0.8 if k % 2 == 0 else -0.8) * (0.6 + 0.1 * k)) * (9.0 - k)
			pts.append(p.round())
		return pts

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(0, -54)
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
		draw_set_transform(c)
		PrimDraw.arc(self, Vector2.ZERO, 34.0, 0.0, TAU, 40, Color(BoneStorm.SOUL_HI, 0.3 + 0.25 * pulse), 1.5, Vector2(1.0, 58.0 / 34.0))
		for i in mini(cracks, _lines.size()):
			PrimDraw.line(self, _lines[i], Color(BoneStorm.SOUL_HI, 0.95), 1.0)
		draw_set_transform(Vector2.ZERO)


func _setup() -> void:
	hit_cap = Boss.HIT_CAP
	head_bar = false
	revivable = false
	knockback_resist = 1.0
	aware = true
	body.offset.y += FEET_PAD
	_cd = 1.5
	_skill_cd = float(prm("first_skill", 5.0))
	_eyes = DemonFx.glow(self, 10.0, 0.5, 0.15, EYES, BoneStorm.SOUL)
	_chest = DemonFx.glow(self, 8.0, 0.4, 0.2, CHEST, BoneStorm.SOUL)
	LightSource.attach(self, Color(0.55, 0.75, 1.0), 100.0, 0.5, 0.06, Vector2(0, -60))


func targetable() -> bool:
	return super.targetable() and not lurking and not _scattered


func stun(seconds: float) -> void:
	if casting != &"" or _scattered:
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
	if casting == &"" and not _scattered:
		super.fear(seconds, from)


func interrupt() -> void:
	if casting == &"" and not _scattered:
		super.interrupt()


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if invulnerable and not dead:
		var now := Time.get_ticks_msec()
		if now >= _immune_at and not lurking and not _scattered:
			_immune_at = now + IMMUNE_GAP
			combat.damage_text(global_position + Vector2(0, - body_height - 4), "无敌", BoneStorm.SOUL_HI)
		return 0.0
	return super.take_damage(amount, crit, from)


func _separation() -> Vector2:
	return Vector2.ZERO


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	if casting == &"" and not dead:
		anim.set_base(body_tex())
	go(&"idle")


func body_tex() -> Texture2D:
	return load(MonsterDefs.texture_path(kind))


func _physics_process(delta: float) -> void:
	if _scattered and not dead:
		_scatter_step(delta)
		return
	if not dead and not lurking:
		var o := visual.position
		_eyes.position = o + Vector2(EYES.x * facing, EYES.y)
		_chest.position = o + Vector2(CHEST.x * facing, CHEST.y)
	super (delta)


func _think(delta: float, p: Actor) -> Vector2:
	if lurking:
		return Vector2.ZERO
	if casting != &"":
		return _cast_step(delta, p)
	if p == null:
		return Vector2.ZERO
	_cd -= delta
	_skill_cd -= delta
	if state == &"recover":
		if state_t >= 1.0:
			go(&"idle")
		return Vector2.ZERO
	if state == &"slash":
		_slash_step()
		return Vector2.ZERO
	if _skill_cd <= 0.0:
		cast(ORDER[_next])
		return Vector2.ZERO
	return _approach(p, 1.0)


func _approach(p: Actor, scale: float) -> Vector2:
	var undying := casting == &"undying"
	var reach := tiles("ward_reach", 0.4) if undying else tiles("reach", 1.8)
	var windup := float(prm("ward_windup", 0.9)) if undying else float(prm("windup", 0.6))
	if in_reach(p, reach):
		face(p.global_position)
		if _cd <= 0.0 or undying:
			_dir = (p.global_position - global_position).normalized()
			_windup = windup
			_reach = reach
			_lunge_to = p.global_position
			telegraph_cone(_dir, reach + radius, SLASH_HALF, windup)
			anim.set_base(CAST_TEX)
			anim.kick(-3.0, 0.0)
			go(&"slash")
		return Vector2.ZERO
	return chase(p, scale)


func _slash_step() -> void:
	anim.pose_lean = -3.0
	if state_t >= _windup:
		_slash()


func _slash() -> void:
	anim.set_base(body_tex())
	anim.pose_lean = 0.0
	anim.kick(10.0, -3.0)
	combat.feedback.play(&"swing_heavy", 0.0, 0.08)
	var r := _reach + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SLASH_HALF)
	if casting == &"undying":
		for f in combat.friends():
			var to: Vector2 = f.global_position - global_position
			if to.length() <= r + f.radius and absf(_dir.angle_to(to)) <= SLASH_HALF + 0.15:
				if f is Player:
					_fixed_hit(f, float(prm("ward_life", 0.4)), "被不死君王砍死")
				else:
					hit_player(f, float(prm("damage", 0.12)), 14.0, _dir)
	else:
		hit_cone(_dir, r, SLASH_HALF + 0.15, float(prm("damage", 0.12)), 14.0)
	_cd = float(prm("cooldown", 1.6))
	go(&"idle")


func cast(skill: StringName) -> void:
	if dead or casting != &"" or lurking or _scattered:
		return
	if ORDER[_next] == skill:
		_next = (_next + 1) % ORDER.size()
	clear_telegraphs()
	anim.set_base(body_tex())
	anim.pose_lean = 0.0
	casting = skill
	cracks = 0
	_waves = 0
	_tick = 0.0
	CrashTrail.note("保罗放招 %s" % String(skill))
	combat.feedback.play(&"enemy_warn", 0.0, 0.0)
	match skill:
		&"undying":
			_set_ward(true)
			anim.flash(0.25, BoneStorm.SOUL_HI)
			combat.feedback.play(&"fallen_king_roar", 0.0, 0.0)
		&"storm":
			anim.set_base(CAST_TEX)
			_open_storm()
			combat.feedback.play(&"bone_rattle", 0.0, 0.0)
	go(&"warn")


func _cast_step(delta: float, p: Actor) -> Vector2:
	match casting:
		&"undying": return _undying_step(delta, p)
		&"storm": _storm_step(delta)
	return Vector2.ZERO


func _end_cast() -> void:
	casting = &""
	_set_ward(false)
	anim.set_base(body_tex())
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	_skill_cd = float(prm("skill_gap", 7.0))
	_cd = 0.8
	go(&"idle")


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
		var d := Vector2.from_angle(randf() * TAU) * randf_range(26.0, 56.0)
		fx.emit(d, - d * 2.4, 0.38, BoneStorm.SOUL_HI if i == 0 else BoneStorm.SOUL, BoneStorm.SOUL_DARK, 2.0 if i == 0 else 1.0)
	combat.add_air(fx, at)


func _set_ward(on: bool) -> void:
	invulnerable = on
	anim.tint = Color(0.86, 0.94, 1.12) if on else Color.WHITE
	if on and _ward == null:
		_ward = Ward.new()
		_ward.need = int(prm("ward_cracks", 3))
		add_child(_ward)
		_shell = DemonFx.glow(self, 60.0, 0.32, 0.12, Vector2(0, -54), BoneStorm.SOUL)
	elif not on:
		if is_instance_valid(_ward):
			_ward.queue_free()
		_ward = null
		if is_instance_valid(_shell):
			_shell.queue_free()
		_shell = null


func _undying_step(delta: float, p: Actor) -> Vector2:
	match state:
		&"warn":
			anim.jitter(1.0, 0.1)
			anim.pose_stretch = 2.0
			_gather(delta, global_position + Vector2(0, -54))
			if state_t >= float(prm("ward_warn", 1.0)):
				anim.pose_stretch = 0.0
				FxArt.ring(combat.feedback, global_position, "cold", 3.0 * TILE, 6.0, 0.0, 16.0)
				combat.feedback.shake(0.5)
				combat.feedback.play(&"spike_click", 0.0, 0.0)
				go(&"hunt")
			return Vector2.ZERO
		&"flinch":
			anim.pose_lean = -2.0
			if state_t >= 0.6:
				anim.pose_lean = 0.0
				go(&"hunt")
			return Vector2.ZERO
		&"broken":
			anim.pose_lean = -2.0
			anim.pose_stretch = -2.0
			if int(state_t * 10.0) % 4 == 0:
				anim.jitter(1.0, 0.1)
			if state_t >= float(prm("ward_stun", 2.0)):
				_end_cast()
			return Vector2.ZERO
		&"slash":
			_cd -= delta
			_slash_step()
			if state == &"idle":
				go(&"ward_rest")
			return Vector2.ZERO
		&"ward_rest":
			_cd -= delta
			anim.pose_lean = 0.0
			if state_t >= float(prm("ward_recover", 1.0)):
				go(&"hunt")
				return Vector2.ZERO
			var lunge := float(prm("ward_lunge", 0.15))
			var to := _lunge_to - global_position
			if state_t < lunge and to.length() > 2.0:
				return to / maxf(lunge - state_t, 1.0 / 60.0)
			return Vector2.ZERO
	_cd -= delta
	if p == null:
		return Vector2.ZERO
	return _approach(p, float(prm("ward_speed", 1.8)) / maxf(float(prm("speed", 1.3)), 0.1))


func _arm(on: bool) -> void:
	if combat.bone_palace != null:
		combat.bone_palace.arm(on)


func spike_hit(f: Actor) -> void:
	if not dead:
		hit_player(f, float(prm("spike_damage", 0.36)), 12.0, Vector2.UP)


func spikes_fired(r: Rect2) -> void:
	if dead or _scattered:
		return
	if casting == &"undying" and state != &"warn" and state != &"broken" and r.grow(radius * 0.6).has_point(global_position):
		_spiked()


func _spiked() -> void:
	cracks += 1
	var need := int(prm("ward_cracks", 3))
	if is_instance_valid(_ward):
		_ward.cracks = cracks
	clear_telegraphs()
	anim.set_base(body_tex())
	anim.flash(0.25, BoneStorm.SOUL_HI)
	anim.jitter(4.0, 0.4)
	anim.kick(0.0, -6.0)
	combat.damage_text(global_position + Vector2(0, - body_height - 12), "%d/%d" % [mini(cracks, need), need], BoneStorm.SOUL_HI)
	FxArt.bits(combat.feedback, global_position + Vector2(0, -50), "cold", "spark", 14, Vector2(60.0, 160.0), Vector2(0.25, 0.5))
	FxLib.glow(combat.feedback, global_position + Vector2(0, -50), 40.0, BoneStorm.SOUL)
	combat.feedback.shake(0.5)
	CrashTrail.note("保罗被地刺扎 %d" % cracks)
	if cracks >= need:
		_break_ward()
	else:
		combat.feedback.play(&"ward_crack", 0.0, 0.05)
		go(&"flinch")


func _break_ward() -> void:
	_set_ward(false)
	clear_telegraphs()
	anim.set_base(body_tex())
	combat.feedback.play(&"ward_shatter", 0.0, 0.0)
	FxArt.ring(combat.feedback, global_position + Vector2(0, -20), "cold", 2.6 * TILE, 8.0, 0.0, 16.0)
	FxArt.bits(combat.feedback, global_position + Vector2(0, -54), "cold", "spark", 30, Vector2(80.0, 220.0), Vector2(0.4, 0.8))
	FxLib.glow(combat.feedback, global_position + Vector2(0, -54), 70.0, BoneStorm.SOUL)
	combat.feedback.flash(Color(0.75, 0.88, 1.0), 0.25)
	combat.feedback.shake(0.8)
	go(&"broken")


func _open_storm() -> void:
	_close_storm()
	_storm = BoneStorm.new()
	_storm.on_hit = _bone_hit
	var pal := combat.bone_palace
	if pal != null and pal.stage is BossStage:
		_storm.bounds = (pal.stage as BossStage).playable.grow(10.0)
		_storm.bounds.position += pal.stage.global_position
	elif combat.map != null:
		_storm.bounds = Rect2(Vector2.ZERO, Vector2(combat.map.size) * TILE)
	_storm.swirl_at = global_position
	combat.add_air(_storm, Vector2.ZERO)
	_phase = randf() * TAU


func _close_storm(leaving := false) -> void:
	if is_instance_valid(_storm):
		if leaving:
			_storm.queue_free()
		else:
			_storm.close()
	_storm = null


func _storm_step(delta: float) -> void:
	match state:
		&"warn":
			var warn := float(prm("storm_warn", 1.2))
			anim.jitter(0.8, 0.1)
			anim.pose_stretch = 2.0
			_gather(delta, global_position + Vector2(0, -60))
			if is_instance_valid(_storm):
				_storm.swirl_at = global_position
				_storm.swirl_k = state_t / warn
			if state_t >= warn:
				go(&"waves")
		&"waves":
			var n := int(prm("storm_waves", 3))
			if _waves < n and state_t >= _waves * float(prm("storm_gap", 0.9)):
				_wave()
				_waves += 1
			if _waves >= n:
				if is_instance_valid(_storm):
					_storm.close()
				_storm = null
				anim.set_base(body_tex())
				anim.pose_stretch = 0.0
				go(&"storm_end")
		&"storm_end":
			if state_t >= float(prm("storm_recover", 1.0)):
				_end_cast()


func _wave() -> void:
	if not is_instance_valid(_storm):
		return
	var count := int(prm("storm_count", 60))
	_storm.wave(global_position, count, tiles("storm_speed", 8.0), _phase + _waves * PI / count)
	if _waves == int(prm("storm_waves", 3)) - 1:
		_storm.swirl_at = Vector2.INF
	anim.kick(0.0, -4.0)
	anim.flash(0.12, BoneStorm.SOUL_HI)
	FxArt.ring(combat.feedback, global_position, "bone", 2.0 * TILE, 6.0, 0.0, 18.0)
	FxLib.dust_ring(combat.feedback, global_position, 14, 20.0, 90.0)
	combat.feedback.shake(0.45)
	combat.feedback.play(&"bone_storm", 0.0, 0.05)


func _bone_hit(f) -> void:
	if f == null or not is_instance_valid(f) or f.dead:
		return
	if f is Player:
		_fixed_hit(f, float(prm("storm_life", 0.5)), "被白骨风暴砸死")
	else:
		hit_player(f, float(prm("storm_damage", 0.48)), 10.0, f.global_position - global_position)
	combat.feedback.play(&"bone_hit", -2.0, 0.1)


func _fixed_hit(f: Actor, frac: float, cause: String) -> void:
	if f == null or f.dead or f.invulnerable:
		return
	var amount := f.max_life * frac
	if f is Player and amount >= f.life:
		(f as Player).death_cause = cause
	f.take_damage(amount / maxf(f.damage_taken_mult(), 0.01), false, global_position)


func die() -> void:
	if dead:
		return
	if not _final:
		_scatter()
		return
	super.die()


func _scatter() -> void:
	CrashTrail.note("保罗散架")
	_close_storm()
	_set_ward(false)
	casting = &""
	clear_telegraphs()
	burn_stacks = 0
	freeze_left = 0.0
	chill_left = 0.0
	shock_left = 0.0
	prison_left = 0.0
	stun_left = 0.0
	fear_left = 0.0
	anim.still = false
	anim.set_base(body_tex())
	go(&"idle")
	_scattered = true
	invulnerable = true
	_reform_t = 0.0
	_rise_t = -1.0
	set_deferred("collision_layer", 0)
	visible = false
	life = max_life * float(prm("reform_life", 0.5))
	var at := global_position
	combat.feedback.play(&"skeleton_collapse", 0.0, 0.0)
	combat.feedback.play(&"fallen_king_roar", -4.0, 0.0)
	combat.feedback.shake(0.7)
	FxLib.glow(combat.feedback, at + Vector2(0, -50), 50.0, BoneStorm.SOUL)
	FxArt.chunks(combat.feedback, at + Vector2(0, -40), "bone", 10, Vector2(60.0, 160.0), Vector2(80.0, 160.0))
	FxArt.ring(combat.feedback, at, "bone", 2.4 * TILE, 6.0, 0.0, 16.0)
	var p := combat.player
	var a0 := (p.global_position - at).angle() if p != null and not p.dead else randf() * TAU
	var lo := float(prm("scatter_min", 2.0))
	var hi := float(prm("scatter_max", 3.5))
	var used: Array = []
	_parts.clear()
	for i in PARTS.size():
		var info: Array = PARTS[i]
		var off: Vector2 = info[1]
		var a := a0 + (0.0 if i == 3 else TAU * (i + 1) / 4.0) + randf_range(-0.3, 0.3)
		var to := at
		for tries in 8:
			to = at + Vector2.from_angle(a) * randf_range(lo, hi) * TILE
			if combat.map != null:
				to = combat.map.nearest_walkable(to)
			if used.all( func(u): return u.distance_to(to) > 1.2 * TILE) and to.distance_to(at) > 1.2 * TILE:
				break
			a += 0.5
		used.append(to)
		var part = MonsterDefs.create(info[0])
		part.position = at + Vector2(off.x * facing, 0.0)
		part.king = self
		get_parent().add_child(part)
		if level > 1:
			part.set_level(level)
		part.damage_mult = damage_mult
		part.set_facing(float(facing))
		part.fly_out(to, maxf( - off.y, 0.0))
		_parts.append(part)


func part_died(part) -> void:
	if not is_instance_valid(part) or not on_screen(part.global_position):
		return
	var fx := FxParticles.new()
	fx.additive = true
	var to: Vector2 = global_position - part.global_position + Vector2(0, -30)
	for i in 8:
		fx.emit(Vector2(randf_range(-6.0, 6.0), - randf_range(6.0, 20.0)), to * randf_range(0.6, 1.0) + Vector2(randf_range(-20.0, 20.0), 0.0),
			randf_range(0.6, 0.9), BoneStorm.SOUL_HI, BoneStorm.SOUL_DARK, 2.0 if i < 3 else 1.0)
	combat.add_air(fx, part.global_position)


func _scatter_step(delta: float) -> void:
	if _rise_t >= 0.0:
		_rise_t -= delta
		if _rise_t < 0.0:
			_rise()
		return
	_parts = _parts.filter( func(q): return is_instance_valid(q) and not q.dead)
	var readers := _readers()
	if readers == 0:
		_final_death()
		return
	_reform_t += delta
	var k := clampf(_reform_t / float(prm("reform_time", 15.0)), 0.0, 1.0)
	for q in _parts:
		q.channel_k = k
	life = maxf(max_life * float(prm("reform_life", 0.5)) * readers / float(PARTS.size() - 1), 1.0)
	_wisp_t -= delta
	if _wisp_t <= 0.0:
		_wisp_t = 0.12
		if on_screen():
			var fx := FxParticles.new()
			fx.additive = true
			fx.emit(Vector2(randf_range(-12.0, 12.0), - randf_range(0.0, 10.0)), Vector2(randf_range(-6.0, 6.0), - randf_range(14.0, 30.0)) * (0.5 + k),
				randf_range(0.5, 0.9), BoneStorm.SOUL_HI, BoneStorm.SOUL_DARK, 1.0 + roundf(k))
			combat.add_air(fx, global_position)
	if k >= 1.0:
		_reform()


func _readers() -> int:
	var n := 0
	for q in _parts:
		if is_instance_valid(q) and not q.dead and q.role != &"hand":
			n += 1
	return n


func _reform() -> void:
	_alive_n = _readers()
	CrashTrail.note("保罗重组 %d" % _alive_n)
	var ps := _parts.duplicate()
	_parts.clear()
	for q in ps:
		if is_instance_valid(q) and not q.dead:
			q.recall(global_position)
	_rise_t = 0.55
	combat.feedback.play(&"bones_reform", 0.0, 0.0)


func _rise() -> void:
	_scattered = false
	_rise_t = -1.0
	visible = true
	invulnerable = false
	collision_layer = LAYER_ENEMY
	life = maxf(max_life * float(prm("reform_life", 0.5)) * _alive_n / float(PARTS.size() - 1), 1.0)
	_skill_cd = float(prm("first_skill", 5.0))
	_cd = 1.2
	anim.flash(0.3, BoneStorm.SOUL_HI)
	anim.pose_stretch = 0.0
	anim.kick(0.0, -4.0)
	FxArt.ring(combat.feedback, global_position, "cold", 2.8 * TILE, 6.0, 0.0, 16.0)
	FxLib.glow(combat.feedback, global_position + Vector2(0, -50), 60.0, BoneStorm.SOUL)
	combat.feedback.shake(0.6)
	combat.feedback.play(&"fallen_king_roar", 0.0, 0.0)
	go(&"recover")


func _final_death() -> void:
	_scattered = false
	_final = true
	life = 0.0
	die()


func appear(omen_seconds := 2.0) -> void:
	_arm(true)
	lurking = true
	visible = false
	set_deferred("collision_layer", 0)
	var at := global_position
	combat.feedback.play(&"bone_rattle", -2.0, 0.0)
	var g := SoftGlow.new()
	g.color = BoneStorm.SOUL
	g.radius = 50.0
	g.squash = 0.5
	g.strength = 0.0
	g.flicker = 0.05
	combat.add_ground(g, at)
	var tw := g.create_tween()
	tw.tween_property(g, "strength", 0.6, omen_seconds)
	tw.tween_property(g, "strength", 0.0, 1.4)
	tw.tween_callback(g.queue_free)
	if FxAtmos.spare(combat.feedback):
		FxAtmos.mist(combat.feedback, at, 40.0, 8, FxAtmos.HAZE["cold"], omen_seconds * 0.6, omen_seconds + 1.5)
	var n := int(omen_seconds / 0.15)
	for i in n:
		get_tree().create_timer(i * 0.15, false).timeout.connect( func() -> void:
			if not is_instance_valid(self):
				return
			var k := float(i) / n
			var d := Vector2.from_angle(randf() * TAU) * Vector2(1.0, 0.5) * randf_range(6.0, 40.0)
			FxArt.chunks(combat.feedback, at + d, "bone", 1 + int(k * 2.0), Vector2(10.0, 30.0), Vector2(40.0, 70.0 + 60.0 * k), Vector2(0.3, 0.5))
			if i % 3 == 0:
				combat.feedback.play(&"bone_clatter", -10.0 + 6.0 * k, 0.2)
			combat.feedback.shake(0.02 + 0.08 * k))
	get_tree().create_timer(omen_seconds, false).timeout.connect( func() -> void:
		if not is_instance_valid(self) or dead:
			return
		entrance())


func entrance() -> void:
	FxShards.assemble(combat.feedback, self, 1.0, anim.tint)
	combat.feedback.play(&"bones_reform", 0.0, 0.0)
	get_tree().create_timer(1.0, false).timeout.connect( func() -> void:
		if not is_instance_valid(self) or dead:
			return
		visible = true
		anim.flash(0.3, BoneStorm.SOUL_HI)
		anim.kick(0.0, -4.0)
		FxArt.ring(combat.feedback, global_position, "cold", 2.8 * TILE, 6.0, 0.0, 16.0)
		FxLib.glow(combat.feedback, global_position + Vector2(0, -50), 2.0 * TILE, BoneStorm.SOUL)
		combat.feedback.play(&"fallen_king_roar", 0.0, 0.0)
		combat.feedback.shake(0.5)
		get_tree().create_timer(0.5, false).timeout.connect( func() -> void:
			if not is_instance_valid(self) or dead:
				return
			lurking = false
			collision_layer = LAYER_ENEMY))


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
	visible = false
	var at := global_position
	combat.feedback.play(&"fallen_king_death", 0.0, 0.0)
	combat.feedback.shake(0.8)
	combat.feedback.flash(Color(0.7, 0.85, 1.0), 0.3)
	FxLib.glow(combat.feedback, at + Vector2(0, -40), 70.0, BoneStorm.SOUL)
	FxArt.ring(combat.feedback, at, "cold", 3.2 * TILE, 8.0, 0.0, 14.0)
	FxArt.bits(combat.feedback, at + Vector2(0, -30), "cold", "spark", 30, Vector2(60.0, 200.0), Vector2(0.5, 1.0), 40.0)
	if FxAtmos.spare(combat.feedback):
		FxAtmos.smoke(combat.feedback, at, 1.6 * TILE, 18, 1.0, FxAtmos.HAZE["cold"], 6.0, 0.0)
	for ch in get_children():
		if ch is LightSource:
			var lt := (ch as Node).create_tween()
			lt.tween_property(ch, "energy", 0.0, 1.4)
			lt.tween_callback(ch.queue_free)


func _clear_all(leaving := false) -> void:
	_close_storm(leaving)
	if not leaving:
		_arm(false)
	var ps := _parts.duplicate()
	_parts.clear()
	if not leaving:
		for q in ps:
			if is_instance_valid(q) and not q.dead:
				q.king = null
				q.life = 0.0
				q.die()


func _tick_dead(_delta: float) -> void:
	pass


func _exit_tree() -> void:
	_clear_all(true)
	super._exit_tree()
