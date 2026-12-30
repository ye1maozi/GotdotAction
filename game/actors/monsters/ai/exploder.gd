extends Monster


const PLAYER_BLAST_GAP_MS := 300


var chained := false
var _cd := 0.0
var _swell_left := -1.0
var _swell_total := 1.0
var _tele: FxTelegraph


func _setup() -> void:
	_cd = randf() * 0.5
	chained = false
	_swell_left = -1.0


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	match state:
		&"windup":
			anim.pose_lean = -2.0
			if state_t >= float(prm("windup", 0.4)):
				anim.pose_lean = 0.0
				anim.kick(5.0, -2.0)
				combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0, 0.12)
				_cd = float(prm("cooldown", 1.5))
				go(&"recover")
				if p != null and in_reach(p, tiles("reach", 0.5) + 6.0):
					hit_player(p, float(prm("damage", 0.04)), 6.0)
			return Vector2.ZERO
		&"recover":
			if state_t >= 0.3:
				go(&"idle")
			return Vector2.ZERO
	if not aware or p == null:
		return wander(delta)
	if in_reach(p, tiles("reach", 0.5)):
		face(p.global_position)
		if _cd <= 0.0:
			go(&"windup")
		return Vector2.ZERO
	return chase(p)


func _on_died() -> void:
	_begin_death()
	_swell_total = float(prm("chain_swell", 0.35)) if chained else float(prm("swell", 1.0))
	_swell_left = _swell_total
	_tele = telegraph_circle(global_position, tiles("blast_radius", 1.5), _swell_total)
	combat.feedback.play(&"corpse_swell", -2.0)


func _tick_dead(delta: float) -> void:
	if _swell_left < 0.0:
		super._tick_dead(delta)
		return
	_swell_left -= delta
	var u := 1.0 - _swell_left / _swell_total
	anim.pose_stretch = roundf(4.0 * u)
	anim.jitter(1.0 * u, 0.05)
	if int(u * 10.0) % 2 == 0:
		anim.flash(0.04, Color(1.0, 0.3, 0.25))
	if is_instance_valid(_tele):
		_tele.global_position = global_position
	if _swell_left <= 0.0:
		_explode()


func _explode() -> void:
	_swell_left = -1.0
	var r := tiles("blast_radius", 1.5)
	var pos := global_position
	if prm("blast_fx", "") == "toad":
		FxLib.toad_burst(combat.feedback, pos, r)
	elif prm("blast_fx", "") == "fire":
		FxLib.fire_burst(combat.feedback, pos, r)
	elif prm("blast_fx", "") == "shock":
		FxLib.shock_burst(combat.feedback, pos, r)
	else:
		FxLib.corpse_explode(combat.feedback, pos, r)
	FxShards.burst(combat.feedback, self, Vector2.ZERO, 1.6, prm("blast_tint", Color(1.0, 0.7, 0.7)))
	_variant_on_death()
	var p := _player()
	var now := Time.get_ticks_msec()
	if p != null and p.global_position.distance_to(pos) <= r + p.radius and now - combat.last_player_blast > PLAYER_BLAST_GAP_MS:
		combat.last_player_blast = now
		hit_player(p, float(prm("blast_damage", 0.15)), tiles("blast_knock", 1.0), Vector2.ZERO, &"blast")
	for e in combat.enemies():
		if e.global_position.distance_to(pos) > r + e.radius:
			continue
		var dir := (e.global_position - pos).normalized()
		if e.has_method(&"corpse_blast"):
			e.corpse_blast()
			continue
		if e.has_method(&"_explode"):
			e.set(&"chained", true)
		e.take_damage(max_life * float(prm("blast_monster", 2.0)), false, pos)
		e.knockback(dir, 20.0)
		e.launch(120.0)
	anim.pose_stretch = 0.0
	_finish_death(false)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	go(&"idle")
