extends Monster


var mother: Monster
var offset := Vector2.ZERO


func _setup() -> void:
	head_bar = true
	revivable = false
	knockback_resist = 1.0
	collision_mask = 0
	walks = false


func _think(_delta: float, _p: Actor) -> Vector2:
	if not is_instance_valid(mother) or mother.dead:
		queue_free()
		return Vector2.ZERO
	aware = mother.aware
	return Vector2.ZERO


func _after_move(_delta: float) -> void:
	if is_instance_valid(mother):
		global_position = mother.global_position + offset


func launch(_vz: float) -> void:
	pass


func knockback(_dir: Vector2, _distance: float) -> void:
	pass


func _on_died() -> void:
	_begin_death()
	anim.flash(0.2, Color(1.0, 0.3, 0.3))
	combat.feedback.play(&"pustule_pop")
	FxLib.blood_mist(combat.feedback, center(), 14)
	var at := global_position
	var r := tiles("blast_radius", 1.5)
	var warn := float(prm("blast_warn", 1.0))
	var lv := level
	var ratio := float(prm("blast_damage", 0.15))
	var el := elem_of(&"blast")
	var t := FxTelegraph.new()
	t.radius = r
	t.duration = warn
	combat.add_ground(t, at)

	var ctx := combat
	var room := ctx.map
	get_tree().create_timer(warn, false).timeout.connect( func():
		if ctx.map != room or not is_instance_valid(ctx.feedback):
			return
		FxLib.corpse_explode(ctx.feedback, at, r)
		for f in ctx.friends():
			if f.global_position.distance_to(at) <= r + f.radius:
				ctx.hurt_friend(f, ratio, lv, at, false, el))
	if is_instance_valid(mother) and mother.has_method(&"pustule_popped"):
		mother.pustule_popped(self)
	_finish_death(false)
	visible = false
	queue_free.call_deferred()
