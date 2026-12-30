extends Boss


const GATES := [PI * 0.25, PI * 0.75, PI * 1.25, PI * 1.75]
const PULL := 0.5

var _cd := 0.0
var _smash_cd := 0.0
var _jet_cd := 0.0
var _dir := Vector2.RIGHT


func _setup() -> void:
	_cd = 0.5
	_smash_cd = float(prm("smash_cd", 9.0)) * 0.5
	_jet_cd = float(prm("jet_cd", 10.0)) * 0.6


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_smash_cd -= delta
	_jet_cd -= delta
	match state:
		&"punch":
			anim.pose_lean = -3.0
			if state_t >= float(prm("punch_windup", 0.45)):
				_punch(p)
			return Vector2.ZERO
		&"smash":
			anim.pose_stretch = roundf(5.0 * minf(state_t / float(prm("smash_warn", 1.2)), 1.0))
			anim.jitter(1.0, 0.05)
			if state_t >= float(prm("smash_warn", 1.2)):
				_smash(p)
			return Vector2.ZERO
		&"pull":
			anim.pose_lean = -2.0
			if state_t >= PULL:
				anim.pose_lean = 0.0
				anim.kick(4.0, 2.0)
				go(&"idle")
			return Vector2.ZERO
		&"pant":
			anim.pose_stretch = -2.0 if int(state_t * 3.0) % 2 == 0 else -1.0
			if state_t >= float(prm("pant", 1.5)):
				anim.pose_stretch = 0.0
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	if _jet_cd <= 0.0:
		_open_gates(p)
		return Vector2.ZERO
	var d := dist_to(p)
	if _smash_cd <= 0.0 and d <= tiles("smash_radius", 2.5) + radius:
		_start_smash()
		return Vector2.ZERO
	if in_reach(p, tiles("punch_reach", 1.2)):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			go(&"punch")
		return Vector2.ZERO
	return chase(p)


func _punch(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -3.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")), -2.0)
	FxLib.dust(combat.feedback, global_position + _dir * 22.0, 6, 6.0, _dir)
	_cd = float(prm("cooldown", 1.5))
	go(&"idle")
	if p != null and in_reach(p, tiles("punch_reach", 1.2) + 6.0):
		hit_player(p, float(prm("damage", 0.07)), 14.0, _dir)


func _start_smash() -> void:
	_smash_cd = float(prm("smash_cd", 9.0))
	telegraph_circle(global_position, tiles("smash_radius", 2.5), float(prm("smash_warn", 1.2)))
	big_warning("smash")
	combat.feedback.play(StringName(prm("sfx_notice", "")), -2.0)
	go(&"smash")


func _smash(p: Actor) -> void:
	var r := tiles("smash_radius", 2.5)
	anim.pose_stretch = 0.0
	anim.kick(1.0, -7.0)
	FxLib.enemy_slam(combat.feedback, global_position, r)
	FxBoss.iron_smash(combat.feedback, global_position, r)
	combat.feedback.shake(0.8)
	hit_circle(global_position, r, float(prm("smash_damage", 0.2)), 28.0)
	apply_vulnerable(0.5, float(prm("pant", 1.5)))
	go(&"pant")


func _open_gates(p: Actor) -> void:
	_jet_cd = float(prm("jet_cd", 10.0))
	big_warning("jet")
	combat.feedback.play(&"brute_swing", -2.0)
	combat.feedback.shake(0.3)
	FxLib.rally(combat.feedback, self, radius * 2.0, Color(0.4, 0.85, 0.95))
	var count := int(prm("jet_count", 2)) + (1 if life / max_life <= 0.5 else 0)
	var gates := GATES.duplicate()
	gates.shuffle()
	var warn := float(prm("jet_warn", 1.0))
	for i in mini(count, gates.size()):
		var from := arena_point(gates[i], 1.0)
		var aim := p.global_position if i == 0 else arena_center + Vector2.from_angle(randf() * TAU) * TILE * 2.0
		_jet(from, (aim - from).normalized(), warn + 0.15 * i)
	go(&"pull")


func _jet(from: Vector2, dir: Vector2, warn: float) -> void:
	var length := _clip(from, dir, arena_radius * 2.0)
	var t := FxTelegraph.new()
	t.shape = FxTelegraph.Shape.LINE
	t.radius = length
	t.width = tiles("jet_width", 1.2)
	t.dir_angle = dir.angle()
	t.duration = warn
	_add_tele(t, from)
	var j := WaterJet.new()
	j.dir = dir
	j.length = length
	j.width = tiles("jet_width", 1.2)
	j.delay = warn
	j.hold = float(prm("jet_hold", 1.1))
	j.damage_ratio = float(prm("jet_damage", 0.1)) * damage_mult
	j.knock = tiles("jet_knock", 2.0)
	j.slow = prm("jet_slow", [])
	j.level = level
	j.ended.connect(_on_jet_end)
	combat.add_ground(j, from)
	_jets.append(j)


var _jets: Array = []


func _clip(from: Vector2, dir: Vector2, most: float) -> float:
	if combat.map == null:
		return most
	var d := TILE
	while d < most:
		if combat.blocks_shot(from + dir * d):
			return maxf(d - TILE * 0.5, TILE)
		d += TILE * 0.5
	return most


func _on_jet_end(at: Vector2) -> void:
	if dead or not aware:
		return
	FxLib.splash(combat.feedback, at, 1.2)
	call_minion(&"drowned", at, int(prm("drowned_cap", 4)))


func reset_fight() -> void:
	for j in _jets:
		if is_instance_valid(j):
			j.queue_free()
	_jets.clear()
	super.reset_fight()


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")


func stun(seconds: float) -> void:
	if state == &"smash":
		return
	super.stun(seconds)
