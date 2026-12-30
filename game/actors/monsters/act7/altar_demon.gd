extends Monster


const STATUE_TEX := preload("res://assets/placeholder/monsters/act7/altar_demon_statue.png")
const SWING_HALF := 0.95
const MAX_GROW := 3
const STONE := Color(0.62, 0.62, 0.66)
const FEL := Color(0.4, 1.0, 0.45)

var lord: Monster
var is_stone := false
var grow := 0
var _cd := 0.0
var _dir := Vector2.RIGHT
var _base_radius := 0.0
var _base_shadow := 0.0
var _base_height := 0.0
var _base_life := 0.0
var _base_dmg := 1.0
var _body_tex: Texture2D


func _setup() -> void:
	knockback_resist = 0.8
	revivable = false
	_cd = 1.0
	_base_radius = radius
	_base_shadow = shadow.width
	_base_height = body_height
	_base_life = max_life
	_body_tex = body.texture


func set_level(lv: int) -> void:
	super (lv)
	_base_life = max_life


func _separation() -> Vector2:
	return Vector2.ZERO if is_stone else super ()


func _think(delta: float, p: Actor) -> Vector2:
	if p == null:
		return Vector2.ZERO
	_cd -= delta
	var reach := _reach()
	if state == &"smash":
		anim.pose_lean = -3.0
		anim.pose_stretch = 2.0
		if state_t >= float(prm("windup", 0.9)):
			_smash(reach)
		return Vector2.ZERO
	if in_reach(p, reach):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			telegraph_cone(_dir, reach + radius, SWING_HALF, float(prm("windup", 0.9)))
			go(&"smash")
		return Vector2.ZERO
	return chase(p)


func _reach() -> float:
	return tiles("reach", 1.3) * (1.0 + grow * 0.6)


func _smash(reach: float) -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	anim.kick(6.0, -3.0)
	combat.feedback.play(&"golem_slam", -4.0 + grow * 2.0, 0.08)
	var r := reach + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	FxLib.dust(combat.feedback, global_position + _dir * r * 0.6, 6 + grow * 4, 6.0 + grow * 4.0)
	combat.feedback.shake(0.15 + grow * 0.15)
	_cd = float(prm("cooldown", 2.2))
	go(&"idle")
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.18)), 18.0 + grow * 8.0)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	go(&"idle")


func die() -> void:
	if is_stone:
		return
	if lord == null or not is_instance_valid(lord) or lord.dead:
		super ()
		return
	is_stone = true
	dead = true
	life = 0.0
	clear_telegraphs()
	_reset_ai()
	invulnerable = true
	stun_left = 0.0
	fear_left = 0.0
	burn_stacks = 0
	freeze_left = 0.0
	set_deferred("collision_layer", 0)
	anim.set_base(STATUE_TEX)
	anim.still = true
	anim.tint = Color.WHITE
	anim.flash(0.15, Color(0.85, 0.85, 0.9))
	combat.feedback.play(&"rock_spikes", -2.0, 0.1)
	combat.feedback.play(&"golem_groan", -6.0, 0.1)
	combat.feedback.shake(0.3 + grow * 0.15)
	var pts: Array = []
	for i in FxLib.n(SceneFeedback.of(self), 8 + grow * 4):
		pts.append(Vector2.from_angle(randf() * TAU) * randf_range(6.0, 16.0) * body.scale.x)
	FxLib.rocks(combat.feedback, global_position, pts)
	FxLib.dust_ring(combat.feedback, global_position, 12 + grow * 6, radius, 60.0)


func revive() -> void:
	if not is_stone or (lord != null and is_instance_valid(lord) and lord.dead):
		return
	grow = mini(grow + 1, MAX_GROW)
	is_stone = false
	dead = false
	invulnerable = false
	anim.still = false
	anim.set_base(_body_tex)
	_apply_size()
	max_life = _base_life * pow(float(prm("grow_life", 1.8)), grow)
	life = max_life
	damage_mult = _base_dmg * pow(float(prm("grow_dmg", 1.6)), grow)
	collision_layer = LAYER_ENEMY
	_cd = 1.2
	go(&"idle")
	anim.flash(0.3, FEL)
	anim.kick(0.0, -6.0)
	combat.feedback.play(&"brute_roar", -2.0 + grow * 2.0, 0.05)
	combat.feedback.play(&"rock_spikes", 0.0, 0.1)
	combat.feedback.shake(0.4 + grow * 0.25)
	FxLib.glow(combat.feedback, global_position, (1.5 + grow) * TILE, FEL, true).grow = 1.4
	var pts: Array = []
	for i in FxLib.n(SceneFeedback.of(self), 12 + grow * 6):
		pts.append(Vector2.from_angle(randf() * TAU) * randf_range(8.0, 22.0) * body.scale.x)
	FxLib.rocks(combat.feedback, global_position, pts, [], 1.0 + grow * 0.4)
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 1.5
	for i in FxLib.n(SceneFeedback.of(self), 30 + grow * 10):
		fx.emit(Vector2(randf_range( - radius, radius), randf_range(-4, 4)), Vector2(randf_range(-30, 30), - randf_range(60.0, 160.0)),
			randf_range(0.4, 0.9), FEL, Color(0.05, 0.4, 0.12), 2.0 if i % 3 == 0 else 1.0)
	combat.add_air(fx, global_position)


func _apply_size() -> void:
	var k := 1.0 + grow
	body.scale = Vector2(k, k)
	radius = _base_radius * k
	combat.crowd.invalidate()
	body_height = _base_height * k
	shadow.width = _base_shadow * k
	for c in get_children():
		if c is CollisionShape2D and (c as CollisionShape2D).shape is CircleShape2D:
			((c as CollisionShape2D).shape as CircleShape2D).radius = radius
	move_speed = tiles("speed", 0.8) * (1.0 + grow * 0.15)
	knockback_resist = minf(0.8 + grow * 0.1, 1.0)


func crumble() -> void:
	if is_queued_for_deletion():
		return
	is_stone = true
	dead = true
	clear_telegraphs()
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	anim.set_base(STATUE_TEX)
	anim.still = true
	anim.flash(0.1, Color.WHITE)
	var tw := create_tween()
	tw.tween_interval(randf_range(0.3, 0.8))
	tw.tween_callback( func() -> void:
		combat.feedback.play(&"rock_spikes", -2.0, 0.1)
		var pts: Array = []
		for i in FxLib.n(SceneFeedback.of(self), 14 + grow * 6):
			pts.append(Vector2.from_angle(randf() * TAU) * randf_range(4.0, 20.0) * body.scale.x)
		FxLib.rocks(combat.feedback, global_position, pts, [], 1.0 + grow * 0.3)
		FxLib.dust_ring(combat.feedback, global_position, 18, radius, 70.0)
		queue_free())


func _tick_dead(_delta: float) -> void:
	if not is_stone:
		super (_delta)
		return
	var p := combat.player
	if p == null or p.dead:
		return
	var d := p.global_position - global_position
	var min_d := radius + p.radius
	if d.length() < min_d:
		var n := d.normalized() if d.length() > 0.5 else Vector2.DOWN
		p.global_position = global_position + n * min_d


func death_time() -> float:
	return 0.5
