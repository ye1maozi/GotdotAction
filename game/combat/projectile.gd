class_name Projectile
extends Node2D


enum Kind{ARROW, FIREBALL, BONE, BLOOD, POISON, BONE_BOLT, FIRE_ARROW, SPARK, MAGIC, ICE, TOOTH, BONE_SPEAR, SPIRIT}

const COLORS := {
	Kind.FIREBALL: [Color(1, 0.95, 0.6), Color(1, 0.55, 0.15), Color(0.6, 0.15, 0.05)],
	Kind.BONE: [Color(0.9, 1, 0.9), Color(0.5, 0.9, 0.55), Color(0.2, 0.45, 0.25)],
	Kind.BLOOD: [Color(1, 0.6, 0.6), Color(0.85, 0.12, 0.15), Color(0.4, 0.04, 0.06)],
	Kind.POISON: [Color(0.88, 1, 0.6), Color(0.45, 0.85, 0.2), Color(0.15, 0.4, 0.08)],
	Kind.SPARK: [Color(0.96, 0.94, 1), Color(0.62, 0.48, 1), Color(0.26, 0.14, 0.62)],
	Kind.MAGIC: [Color(1, 0.95, 1), Color(0.85, 0.55, 1), Color(0.4, 0.2, 0.7)],
	Kind.ICE: [Color(0.95, 1, 1), Color(0.6, 0.88, 1), Color(0.25, 0.45, 0.7)],
	Kind.SPIRIT: [Color(0.95, 1, 0.95), Color(0.6, 0.95, 0.75), Color(0.15, 0.4, 0.3)],
}

var kind := Kind.ARROW
var dir := Vector2.RIGHT
var speed := 224.0
var range_px := 288.0
var damage_ratio := 0.04
var height := 12.0
var hit_radius := 4.0
var pierce := false
var burn := false
var elem: StringName = &""

var _traveled := 0.0
var level := 1
var _t := 0.0
var _hit_set := {}
var _smashed := {}

var friendly := false
var damage := 0.0
var crit := false
var on_hit := Callable()


var deal := Callable()
var pierce_left := 0
var home: Actor = null
var turn_rate := 7.0
var rehome := false
var source: Actor = null
var trail_elem := ""
var big := false
var _trail_p: FxParticles = null
var _trail: Array = []


const ART := {
	Kind.FIREBALL: ["fire", "p_fireball", 24, 16, 4, "fire", 96.0, true, "fire", "small"],
	Kind.MAGIC: ["magic", "p_magic", 16, 12, 4, "magic", 48.0, true, "magic", "small"],
	Kind.SPARK: ["light", "p_magic", 16, 12, 4, "light", 48.0, true, "light", "small"],
	Kind.ICE: ["cold", "p_ice", 28, 10, 2, "cold", 48.0, true, "cold", "shatter"],
	Kind.TOOTH: ["bone", "p_tooth", 8, 5, 2, "", 0.0, false, "", "spark"],
	Kind.BONE_SPEAR: ["bone", "p_spear", 32, 7, 2, "spirit", 40.0, false, "spirit", "spark"],
	Kind.SPIRIT: ["spirit", "p_spirit", 20, 16, 4, "spirit", 64.0, true, "spirit", "small"],
	Kind.ARROW: ["wood", "p_arrow", 14, 5, 1, "", 0.0, false, "", "spark"],
}

const ART_ALT := {
	"p_ice_s": ["cold", "p_ice_s", 12, 6, 2, "cold", 28.0, true, "cold", "shatter"],
	"p_arrow_bone": ["bone", "p_arrow", 14, 5, 1, "", 0.0, false, "", "spark"],
}
const ART_SND := {Kind.FIREBALL: [&"fireball_hit", -3.0], Kind.MAGIC: [&"magic_bolt_hit", -3.0], Kind.ICE: [&"ice_shard_hit", -3.0],
	Kind.SPARK: [&"spark_crack", -3.0], Kind.SPIRIT: [&"bone_spirit_hit", -3.0], Kind.TOOTH: [&"arrow_hit", -8.0],
	Kind.BONE_SPEAR: [&"arrow_hit", -8.0], Kind.ARROW: [&"arrow_hit", -4.0]}
var art := ""
var _art: Texture2D = null
var _art_frames := 4
var _art_elem := ""
var _art_trail := ""
var _art_impact := ""
var _sheet: FxSheet = null
var _embers: FxBits = null
var _haze: FxAtmos.Emit = null
var _glow: FxAtmos.Emit = null


func _aim_sheet() -> void:
	_sheet.angle = dir.angle()
	_sheet.flip_y = dir.x < 0.0
	_sheet.position = (Vector2(0, - height) - dir * (_art.get_width() / _art_frames / 2.0 - 6.0)).round()


const LIGHTS := {
	Kind.FIREBALL: [Color(1.0, 0.55, 0.2), 72.0], Kind.BLOOD: [Color(0.9, 0.15, 0.15), 40.0], Kind.BONE: [Color(0.5, 0.9, 0.55), 26.0],
	Kind.POISON: [Color(0.5, 0.9, 0.25), 40.0], Kind.FIRE_ARROW: [Color(1.0, 0.55, 0.2), 40.0],
	Kind.SPARK: [Color(0.6, 0.45, 1.0), 56.0], Kind.MAGIC: [Color(0.8, 0.5, 1.0), 40.0], Kind.ICE: [Color(0.55, 0.85, 1.0), 32.0],
	Kind.SPIRIT: [Color(0.55, 0.95, 0.7), 48.0],
}

const GLOWS := {Kind.TOOTH: Color(0.55, 0.95, 0.7), Kind.BONE_SPEAR: Color(0.55, 0.95, 0.7)}


var src := ""


func _ready() -> void:
	if source is Ally:
		src = (source as Ally).src_key()
	if friendly:
		if home != null:
			_cands = Combat.of(self).in_circle(global_position, range_px + 32.0).filter( func(e): return Combat.of(self).awake(e))
		else:
			_cands = Combat.of(self).in_circle(global_position + dir * range_px * 0.5, range_px * 0.5 + 32.0)
	if friendly and (ART.has(kind) or ART_ALT.has(art)):
		var a: Array = ART_ALT[art] if ART_ALT.has(art) else ART[kind]
		_art = FxArt.tex(a[0], a[1], a[2], a[3], a[4])
		_art_frames = a[4]
		_art_elem = a[5]
		_art_trail = a[8]
		_art_impact = a[9]
		if a[7] and a[5] != "":
			var gl := SoftGlow.new()
			gl.color = FxArt.LIGHT.get(a[5], Color.WHITE)
			var fire: bool = a[5] == "fire"
			gl.radius = (22.0 if fire else 12.0) * (1.0 if big else 0.75)
			gl.strength = 0.75 if fire else 0.5
			gl.flicker = 0.15 if fire else 0.0
			gl.position = Vector2(0, - height)
			add_child(gl)
		_sheet = FxSheet.new()
		_sheet.texture = _art
		_sheet.frames = _art_frames
		_sheet.loop = true
		_sheet.fps = 15.0
		_sheet.additive = a[7]
		add_child(_sheet)
		_aim_sheet()
		if a[5] != "" and a[6] > 0.0:
			var lr: float = a[6] * (1.0 if big else 0.7)
			FxArt.follow(SceneFeedback.of(self), self, a[5], lr, 0.9 if lr >= 48.0 else 0.6, 0.22 if a[5] == "fire" else 0.05)
	elif LIGHTS.has(kind):
		LightSource.attach(self, LIGHTS[kind][0], LIGHTS[kind][1] * (1.6 if big else 1.0), 1.2, 0.1)
	if _art == null and (LIGHTS.has(kind) or GLOWS.has(kind)):
		var gl := SoftGlow.new()
		gl.color = GLOWS[kind] if GLOWS.has(kind) else LIGHTS[kind][0]
		gl.radius = 14.0 if big else 9.0
		gl.strength = 0.55 if big else 0.4
		gl.flicker = 0.15 if kind == Kind.FIREBALL or kind == Kind.FIRE_ARROW else 0.0
		gl.position = Vector2(0, - height)
		add_child(gl)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if home != null:
		if is_instance_valid(home) and not home.dead and home.targetable():
			var want := (home.global_position - position).angle()
			dir = Vector2.from_angle(rotate_toward(dir.angle(), want, turn_rate * delta))
		else:
			home = _next_home() if rehome else null
	var step := dir * speed * delta
	var combat := Combat.of(self)
	if combat.streamed_map != null:
		var nav := combat.streamed_map
		var room := nav.level_at(position)
		if room == null or not room.world_rect().has_point(position + step) and not nav.clear_segment(position, position + step, false, not friendly):
			_impact(false)
			return
	position += step
	_traveled += step.length()
	for i in _trail.size():
		_trail[i] -= step
	if _sheet != null and home != null:
		_aim_sheet()
	if _art != null:
		if _art_trail != "":
			_tick_embers()
	elif trail_elem != "":
		if not is_instance_valid(_trail_p) or _trail_p.is_queued_for_deletion():
			_trail_p = FxParticles.new()
			_trail_p.additive = true
			_trail_p.drag = 3.0
			Combat.of(self).add_air(_trail_p, Vector2.ZERO)
		for k in FxLib.n(SceneFeedback.of(self), 2 if trail_elem == "fire" else 1):
			FxSpell.trail(_trail_p, position + Vector2(0, - height), dir, trail_elem)
	_trail.push_front(Vector2.ZERO)
	if _trail.size() > 6:
		_trail.pop_back()
	if friendly:
		_smash_path()
		if _tick_friendly():
			return
	else:
		_tick_hostile()
		if is_queued_for_deletion():
			return
	if _traveled >= range_px or Combat.of(self).blocks_shot(position):
		_impact(false)
		return
	queue_redraw()


func _tick_embers() -> void:
	var fire := _art_trail == "fire"
	if not is_instance_valid(_embers) or _embers.is_queued_for_deletion():
		_embers = FxBits.new()
		_embers.texture = FxArt.tex(FxArt.ramp(_art_trail), "ember", 3, 3, 3)
		_embers.frames = 3
		_embers.drag = 2.5 if fire else 4.0
		_embers.lift = 50.0 if fire else (25.0 if _art_trail == "spirit" else 0.0)
		Combat.of(self).add_air(_embers, Vector2.ZERO)
	var back := float(_art.get_width()) / _art_frames * 0.35
	for k in FxLib.n(SceneFeedback.of(self), 2 if fire else 1):
		_embers.emit(position + Vector2(0, - height) - dir * back + Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 2.0)),
			- dir * randf_range(15.0, 45.0) + Vector2(0, randf_range(-20.0, -5.0) if fire else 0.0), randf_range(0.2, 0.4 if fire else 0.3))
	_tick_haze(back)


func _tick_haze(back: float) -> void:
	var e := _art_trail
	if e == "" or not big and randf() < 0.5:
		return
	if _glow == null:
		_glow = FxAtmos.make(SceneFeedback.of(self), Vector2.ZERO, true)
		_haze = FxAtmos.make(SceneFeedback.of(self), Vector2.ZERO, false)
	var at := position - dir * back
	var L := FxArt.BITS_LINGER
	match e:
		"fire":
			if FxAtmos.n(SceneFeedback.of(self), 1) > 0:
				_glow.add(FxAtmos.K.FLARE, at, - dir * randf_range(10.0, 30.0), randf_range(0.18, 0.3), randf_range(3.0, 4.0), randf_range(1.0, 2.0),
					FxAtmos.FIRE_FLARE_SOFT, 0.0, height + randf_range(-1.0, 1.0), randf_range(4.0, 12.0), 10.0, 3.0)
			if randf() < 0.6 and FxAtmos.n(SceneFeedback.of(self), 1) > 0:
				_haze.add(FxAtmos.K.PUFF, at - dir * 4.0 + Vector2(randf_range(-2.0, 2.0), 0.0), - dir * randf_range(4.0, 12.0), randf_range(0.9, 1.4) * L,
					1.0, randf_range(3.0, 5.0), FxAtmos.FIRE_SMOKE, 0.04, height + randf_range(-1.0, 2.0), randf_range(6.0, 14.0), 4.0, 1.5, 1.0)
		"cold":
			if randf() < 0.5 and FxAtmos.n(SceneFeedback.of(self), 1) > 0:
				_haze.add(FxAtmos.K.PUFF, at, - dir * randf_range(4.0, 10.0), randf_range(0.5, 0.8) * L, 1.0, randf_range(2.0, 4.0), FxAtmos.FROST,
					0.0, height + randf_range(-2.0, 2.0), randf_range(-4.0, 2.0), -2.0, 1.5, 0.5)
			if randf() < 0.4 and FxAtmos.n(SceneFeedback.of(self), 1) > 0:
				_glow.add(FxAtmos.K.GLINT, at + Vector2(randf_range(-3.0, 3.0), 0.0), Vector2.ZERO, randf_range(0.25, 0.4), 1.0, randf_range(1.0, 2.0),
					FxAtmos.ICE_GLINT, 0.0, height + randf_range(-3.0, 3.0))
		_:
			if FxAtmos.n(SceneFeedback.of(self), 1) > 0:
				_glow.add(FxAtmos.K.DOT, at + Vector2(randf_range(-2.0, 2.0), 0.0), - dir * randf_range(6.0, 20.0), randf_range(0.4, 0.7) * L,
					2.0 if randf() < 0.3 else 1.0, 1.0, FxAtmos.MOTE.get(FxArt.ramp(e), FxAtmos.MOTE["magic"]), 0.0, height + randf_range(-3.0, 3.0),
					randf_range(4.0, 14.0), 4.0, 1.5, randf_range(1.0, 2.5), 0.4)


func _tick_hostile() -> void:
	for p: Actor in Combat.of(self).friends():
		if _hit_set.has(p) or position.distance_to(p.global_position) > hit_radius + p.radius:
			continue
		if not Combat.of(self).allows_hostile_hit(position, p.global_position):
			continue
		Combat.of(self).hurt_friend(p, damage_ratio, level, position - dir * 12.0, pierce, elem)
		if kind == Kind.SPARK:
			p.apply_slow(0.5, 0.8)
		if not pierce:
			_impact(true)
			return
		_hit_set[p] = true
		SceneFeedback.of(self).play(&"arrow_hit", -4.0)
		FxLib.sparks(SceneFeedback.of(self), position + Vector2(0, - height), dir, 3, 0.8, Vector2(40.0, 90.0))


var _cands: Array = []


func _next_home() -> Actor:
	var best: Actor = null
	var best_d := INF
	for e in _cands:
		if not is_instance_valid(e) or e.dead or not e.targetable() or _hit_set.has(e):
			continue
		var d := position.distance_to(e.global_position)
		if d < best_d:
			best = e
			best_d = d
	return best


func _smash_path() -> void:
	for b in Combat.of(self).breakables_touching(position, hit_radius + 2.0):
		if not _smashed.has(b):
			_smashed[b] = true
			b.hit(dir)


func _tick_friendly() -> bool:
	for e in _cands:
		if not is_instance_valid(e) or e.dead or not e.targetable() or _hit_set.has(e):
			continue
		if position.distance_to(e.global_position) > hit_radius + e.radius:
			continue
		if deal.is_valid():
			deal.call(e, position)
		else:
			var attacker := source if is_instance_valid(source) else null
			var dealt := Combat.of(self).hit_as(src, e, damage, crit, position - dir * 12.0, attacker)
			if attacker != null:
				Combat.of(self).on_friend_hit(attacker, e, dealt)
		if on_hit.is_valid():
			on_hit.call(e, position)
		_hit_set[e] = true
		if not pierce:
			if pierce_left > 0:
				pierce_left -= 1
				if home == e:
					home = null
				continue
			_impact(true)
			return true
	return false


func _impact(hit_player: bool) -> void:
	var at := position + Vector2(0, - height)
	if burn:
		var pool := BloodPool.new()
		pool.fire = true
		pool.level = level
		pool.radius = 18.0
		pool.duration = 2.0
		pool.damage_ratio = damage_ratio * 0.3
		Combat.of(self).add_ground(pool, position)
	if _art != null:
		var snd: Array = ART_SND.get(kind, [&"arrow_hit", -4.0])
		SceneFeedback.of(self).play(snd[0], snd[1])
		var look := _art_elem if _art_elem != "" else ("bone" if kind in [Kind.TOOTH, Kind.BONE_SPEAR] else "phys")
		if hit_player:
			if not deal.is_valid():
				FxArt.spark_hit(SceneFeedback.of(self), at, look, dir)
		else:
			match _art_impact:
				"shatter":
					FxArt.shatter(SceneFeedback.of(self), at, position, 5)
				"small":
					FxArt.hit_small(SceneFeedback.of(self), at, position, look, dir)
				_:
					FxArt.bits(SceneFeedback.of(self), at, look, "spark", 3, Vector2(40.0, 100.0), Vector2(0.1, 0.2), 0.0, 1.6, ( - dir).angle())
					FxArt.dust(SceneFeedback.of(self), position, 1, 2.0)
		queue_free()
		return
	match kind:
		Kind.TOOTH, Kind.BONE_SPEAR:
			SceneFeedback.of(self).play(&"arrow_hit", -8.0)
			FxLib.sparks(SceneFeedback.of(self), at, - dir, 2, 0.8, Vector2(30.0, 70.0))
		Kind.ARROW, Kind.BONE_BOLT, Kind.FIRE_ARROW:
			SceneFeedback.of(self).play(&"arrow_hit", -4.0)
			FxLib.sparks(SceneFeedback.of(self), at, - dir, 3, 0.8, Vector2(40.0, 90.0))
			if not hit_player:
				FxLib.dust(SceneFeedback.of(self), position, 3, 2.0)
		_:
			var c: Array = COLORS[kind]
			var snd := {Kind.SPARK: &"spark_crack", Kind.FIREBALL: &"fireball_hit", Kind.MAGIC: &"magic_bolt_hit", Kind.ICE: &"ice_shard_hit",
				Kind.SPIRIT: &"bone_spirit_hit"}
			SceneFeedback.of(self).play(snd.get(kind, &"blood_hit"), -3.0)
			FxLib.glow(SceneFeedback.of(self), at, 10.0, c[1])
			var p := FxParticles.new()
			p.additive = kind != Kind.BLOOD
			p.drag = 5.0
			for i in FxLib.n(SceneFeedback.of(self), 10):
				p.emit(Vector2.ZERO, Vector2.from_angle(randf() * TAU) * randf_range(30.0, 90.0), randf_range(0.2, 0.4), c[1], c[2])
			Combat.of(self).add_air(p, at)
	queue_free()


func _draw() -> void:
	var up := Vector2(0, - height)

	draw_rect(Rect2(Vector2(-1, 0), Vector2(3, 1)), Color(0, 0, 0, 0.35))
	if _art != null:
		return
	match kind:
		Kind.ARROW:
			var head := up.round()
			draw_line(head, (head - dir * 8.0).round(), Color(0.85, 0.8, 0.7), 1.0)
			draw_rect(Rect2(head, Vector2.ONE), Color(1, 1, 1))
			draw_line((head - dir * 8.0).round(), (head - dir * 14.0).round(), Color(1, 1, 1, 0.25), 1.0)
		Kind.FIRE_ARROW:
			var head := up.round()
			draw_line(head, (head - dir * 8.0).round(), Color(0.7, 0.45, 0.25), 1.0)
			draw_rect(Rect2(head - Vector2.ONE, Vector2(3, 3)), Color(1, 0.6, 0.15))
			draw_rect(Rect2(head, Vector2.ONE), Color(1, 0.95, 0.6))
			for i in range(1, _trail.size()):
				draw_rect(Rect2((_trail[i] + up).round(), Vector2.ONE), Color(1, 0.5, 0.1) if i < 3 else Color(0.6, 0.15, 0.05))
		Kind.TOOTH:
			var head := up.round()
			draw_line(head, (head - dir * 4.0).round(), Color(0.95, 0.93, 0.85), 2.0)
			draw_rect(Rect2(head, Vector2(2, 2)), Color(1, 1, 0.95))
		Kind.BONE_SPEAR:
			var head := up.round()
			draw_line(head, (head - dir * 20.0).round(), Color(0.85, 0.83, 0.74), 3.0)
			draw_line(head, (head - dir * 18.0).round(), Color(0.98, 0.97, 0.9), 1.0)
			draw_rect(Rect2(head - Vector2.ONE, Vector2(3, 3)), Color(1, 1, 1))
			draw_line((head - dir * 22.0).round(), (head - dir * 40.0).round(), Color(0.6, 0.95, 0.75, 0.3), 2.0)
		Kind.ICE:
			var head := up.round()
			if big:
				draw_line(head, (head - dir * 11.0).round(), Color(0.75, 0.95, 1.0), 3.0)
			draw_line(head, (head - dir * 7.0).round(), Color(0.6, 0.88, 1.0), 2.0)
			draw_line(head, (head - dir * 5.0).round(), Color(0.95, 1, 1), 1.0)
			draw_rect(Rect2(head, Vector2.ONE), Color(1, 1, 1))
			draw_line((head - dir * 7.0).round(), (head - dir * 14.0).round(), Color(0.6, 0.88, 1.0, 0.35), 1.0)
		Kind.BONE_BOLT:
			var head := up.round()
			draw_line(head, (head - dir * 10.0).round(), Color(0.72, 0.86, 0.82), 2.0)
			draw_rect(Rect2(head, Vector2(2, 2)), Color(0.92, 1, 0.97))
			draw_line((head - dir * 10.0).round(), (head - dir * 18.0).round(), Color(0.4, 0.9, 0.9, 0.4), 1.0)
		Kind.BONE:
			var c: Array = COLORS[kind]
			var spin := Vector2.from_angle(_t * 18.0) * 3.0
			draw_line((up - spin).round(), (up + spin).round(), c[0], 1.0)
			for i in range(1, _trail.size()):
				draw_rect(Rect2((_trail[i] + up).round(), Vector2.ONE), c[1] if i < 3 else c[2])
		_:
			var c: Array = COLORS[kind]
			var k := 1.7 if big else 1.0
			for i in range(_trail.size() - 1, 0, -1):
				var r := (2.0 - i * 0.3) * k
				draw_circle((_trail[i] + up).round(), maxf(r, 1.0), c[2] if i > 2 else c[1])
			var flick := 1.0 if int(_t * 20.0) % 2 == 0 else 0.0
			draw_circle(up.round(), (3.0 + flick) * k, c[1])
			draw_circle(up.round(), 1.5 * k, c[0])
