class_name Actor
extends "res://framework/combat/combat_body.gd"


signal died(actor: Actor)

const LAYER_WORLD := 1
const LAYER_PLAYER := 2
const LAYER_ENEMY := 4
const TRAIL_SPEED := 90.0

var visual: Node2D
var bob: Node2D
var body: Sprite2D
var shadow: ActorShadow
var anim: BodyAnimator

var _trail_t := 0.0
var combat: Combat:
	get:
		if combat == null:
			combat = Combat.new()
		return combat


func _enter_tree() -> void:
	var context := Combat.of(self)
	if context != null:
		combat = context


func build_body(texture: Texture2D, art_height: float, shadow_width: float) -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	col.shape = shape
	add_child(col)

	shadow = ActorShadow.new()
	shadow.width = shadow_width
	add_child(shadow)
	visual = Node2D.new()
	add_child(visual)
	bob = Node2D.new()
	visual.add_child(bob)
	body = Sprite2D.new()
	body.texture = texture
	body.centered = false
	var size := texture.get_size()
	body.offset = Vector2( - floorf(size.x / 2.0), - size.y)
	bob.add_child(body)

	anim = BodyAnimator.new()
	add_child(anim)
	anim.setup(body, bob, art_height)
	body_height = art_height
	life = max_life


func set_facing(dir_x: float) -> void:
	if absf(dir_x) < 0.01:
		return
	var next := 1 if dir_x > 0.0 else -1
	if facing != next:
		facing = next
		visual.scale.x = facing


func stun(_seconds: float) -> void:
	pass


func is_stunned() -> bool:
	return false


func fear(_seconds: float, _from: Vector2) -> void:
	pass


func is_feared() -> bool:
	return false


func interrupt() -> void:
	pass


func _flow_hit(_flow: Vector2, _delta: float) -> void:
	pass


func move_with(desired: Vector2, delta: float) -> void:
	var flow := combat.currents.at(global_position) if combat.currents != null else Vector2.ZERO
	velocity = desired * slow_factor() + _knock_vel + flow
	move_and_slide()
	if flow != Vector2.ZERO:
		_flow_hit(flow, delta)
	if _knock_vel.length() > TRAIL_SPEED and not is_airborne() and delta > 0.0:
		_trail_t -= delta
		if _trail_t <= 0.0:
			_trail_t = 0.03
			FxLib.dust(combat.feedback, global_position, 2, 2.0, - _knock_vel.normalized() * 0.3)
	var damp := KNOCK_DAMP
	if _knock_vel != Vector2.ZERO and combat.frost != null and combat.frost.on_ice(global_position):
		damp *= Frost.ICE_KNOCK
	_advance_motion(delta, damp)


func _on_bounce() -> void:
	FxLib.dust(combat.feedback, global_position, 6, 4.0)
	combat.feedback.play(&"body_thud", -4.0, 0.15)
	anim.kick(0.0, -2.0)


func _show_lift(height: float) -> void:
	visual.position.y = - roundf(height)
	shadow.lift = height


func _navigation_grid() -> NavigationGrid:
	return combat.navigation


func _hit_feedback(dmg: float, crit: bool, from: Vector2) -> void:
	var nc := _number_color(crit)
	if not crit and incoming_hit != null:
		nc = FxSpell.NUMBER.get(incoming_hit.appearance, nc)
	combat.damage_number(global_position + Vector2(0, - body_height - 2 - _z), dmg, crit, nc)
	anim.flash(0.08)
	anim.jitter(2.0 if crit else 1.0, 0.14)

	var away := signf(global_position.x - from.x)
	if away == 0.0:
		away = - float(facing)
	anim.kick(2.0 * away * float(facing), -1.0)


func die() -> void:
	super.die()
	died.emit(self)


func _number_color(crit: bool) -> Color:
	return Color(1.0, 0.82, 0.25) if crit else Color(1, 1, 1)
