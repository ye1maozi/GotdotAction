extends Monster


const HIT_GAP := 9
const FLY_TIME := 0.6
const BACK_TIME := 0.45

var king
var role := &"channel"
var channel_k := 0.0
var flying := false
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _h0 := 0.0
var _fly_t := 0.0
var _fly_time := FLY_TIME
var _back := false
var _hit_at := 0
var _cd := 0.0
var _dir := Vector2.RIGHT
var _ring: Ring
var _glow: SoftGlow


class Ring extends Node2D:
	var k := 0.0

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var sq := Vector2(1.0, 0.5)
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.009)
		PrimDraw.disc(self, Vector2.ZERO, 22.0, Color(0.2, 0.35, 0.7, 0.12 + 0.1 * pulse), sq, 24)
		PrimDraw.arc(self, Vector2.ZERO, 22.0, 0.0, TAU, 28, Color(BoneStorm.SOUL_DARK, 0.9), 3.0, sq)
		if k > 0.01:
			PrimDraw.arc(self, Vector2.ZERO, 22.0, - PI * 0.5, - PI * 0.5 + TAU * k, maxi(int(28 * k), 2), BoneStorm.SOUL_HI, 3.0, sq)


func _setup() -> void:
	revivable = false
	knockback_resist = 1.0
	aware = true
	role = StringName(prm("role", "channel"))
	if role == &"hand":
		hover = 10.0
		float_amp = 2.0
		walks = false
		_cd = 1.2


func targetable() -> bool:
	return super.targetable() and not flying


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if dead or flying or amount <= 0.0:
		return 0.0
	if from.distance_squared_to(global_position) < 1.0:
		return 0.0
	var now := Engine.get_physics_frames()
	if now < _hit_at:
		return 0.0
	_hit_at = now + HIT_GAP
	invulnerable = false
	hit_cap = float(prm("hit_frac", 0.3))
	return super.take_damage(max_life * 1000.0, crit, from)


func stun(seconds: float) -> void:
	if role == &"hand" and not flying:
		super.stun(seconds)


func fear(_seconds: float, _from: Vector2) -> void:
	pass


func _separation() -> Vector2:
	return Vector2.ZERO


func fly_out(to: Vector2, h0: float) -> void:
	flying = true
	_back = false
	_from = global_position
	_to = to
	_h0 = h0
	_fly_t = 0.0
	_fly_time = FLY_TIME * randf_range(0.9, 1.15)
	collision_layer = 0
	_place(0.0)


func recall(to: Vector2) -> void:
	if dead:
		return
	flying = true
	_back = true
	_from = global_position
	_to = to
	_h0 = 0.0
	_fly_t = 0.0
	_fly_time = BACK_TIME
	collision_layer = 0
	clear_telegraphs()
	go(&"idle")
	_drop_ring()


func _place(k: float) -> void:
	global_position = _from.lerp(_to, k)
	var z := lerpf(_h0, 0.0, k) + sin(k * PI) * (26.0 if not _back else 40.0)
	visual.position.y = - roundf(z + hover)
	visual.rotation = 0.0 if _back else sin(k * PI * 2.0) * 0.4 * (1.0 - k)
	shadow.lift = z


func _physics_process(delta: float) -> void:
	if flying and not dead:
		_fly_t += delta
		var k := clampf(_fly_t / _fly_time, 0.0, 1.0)
		_place(k)
		if k >= 1.0:
			if _back:
				queue_free()
				return
			_land()
		return
	super (delta)


func _land() -> void:
	flying = false
	visual.rotation = 0.0
	visual.position.y = - hover
	shadow.lift = hover
	collision_layer = LAYER_ENEMY
	if role == &"hand":
		collision_mask = LAYER_PLAYER
	home = global_position
	anim.kick(0.0, -3.0)
	if on_screen():
		FxLib.dust(combat.feedback, global_position, 4, 10.0)
		FxArt.chunks(combat.feedback, global_position + Vector2(0, -4), "bone", 3, Vector2(30.0, 70.0), Vector2(40.0, 80.0), Vector2(0.4, 0.6))
	combat.feedback.play(&"bone_clatter", -6.0, 0.15)
	if role != &"hand":
		_ring = Ring.new()
		combat.add_ground(_ring, global_position)
		_glow = DemonFx.glow(self, 12.0, 0.35, 0.1, Vector2(0, - body_height * 0.5), BoneStorm.SOUL)


func _drop_ring() -> void:
	if is_instance_valid(_ring):
		_ring.queue_free()
	_ring = null


func _think(delta: float, p: Actor) -> Vector2:
	if role != &"hand":
		if is_instance_valid(_ring):
			_ring.k = channel_k
		anim.pose_stretch = roundf(sin(_clock * 6.0) * 1.0)
		if on_screen() and int(_clock * 20.0) % 7 == 0:
			_mote()
		return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	_cd -= delta
	if state == &"slash":
		if state_t >= float(prm("windup", 0.5)):
			_slash()
		return Vector2.ZERO
	var reach := tiles("reach", 1.2)
	if in_reach(p, reach):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			telegraph_cone(_dir, reach + radius, 0.9, float(prm("windup", 0.5)))
			anim.kick(-4.0, 0.0)
			go(&"slash")
		return Vector2.ZERO
	return (p.global_position - global_position).normalized() * move_speed


func _slash() -> void:
	var r := tiles("reach", 1.2) + radius
	anim.kick(8.0, -2.0)
	combat.feedback.play(&"swing_heavy", -2.0, 0.1)
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, 0.9)
	hit_cone(_dir, r, 1.05, float(prm("damage", 0.1)), 12.0)
	_cd = float(prm("cooldown", 1.4))
	go(&"idle")


func _mote() -> void:
	if FxLib.n(SceneFeedback.of(self), 1) <= 0:
		return
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 1.0
	fx.emit(Vector2(randf_range(-8.0, 8.0), - randf_range(4.0, body_height)), Vector2(randf_range(-4.0, 4.0), - randf_range(16.0, 30.0)),
		randf_range(0.5, 0.9), BoneStorm.SOUL_HI, BoneStorm.SOUL_DARK, 1.0)
	combat.add_air(fx, global_position)


func _reset_ai() -> void:
	go(&"idle")


func _on_died() -> void:
	burn_stacks = 0
	freeze_left = 0.0
	chill_left = 0.0
	shock_left = 0.0
	prison_left = 0.0
	_drop_ring()
	_begin_death()
	_finish_death(true)
	if on_screen():
		FxLib.glow(combat.feedback, center(), 24.0, BoneStorm.SOUL)
		FxArt.chunks(combat.feedback, global_position + Vector2(0, -8), "bone", 6, Vector2(40.0, 120.0), Vector2(60.0, 130.0))
	if king != null and is_instance_valid(king) and king.has_method(&"part_died"):
		king.part_died(self)


func _exit_tree() -> void:
	_drop_ring()
	super._exit_tree()
