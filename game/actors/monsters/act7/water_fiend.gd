extends "res://game/actors/monsters/act7/water_lord.gd"


signal downed(fiend: Monster)

const FIEND_FLOW := preload(ART + "water_fiend_flow.png")
const RISE_TIME := 0.5

var lord: Monster
var is_down := false
var _puddle: WaterFx.Puddle


func _flow_map() -> Texture2D:
	return FIEND_FLOW


func _uses_skills() -> bool:
	return false


func _boss_rules() -> void:
	pass


func _setup() -> void:
	size_k = 0.5
	super ()
	_cd = 1.0


func _separation() -> Vector2:
	var push := Vector2.ZERO
	for e in combat.members():
		if e == self or not (e is Monster) or e.kind != kind or e.get("is_down"):
			continue
		var d: Vector2 = global_position - e.global_position
		var min_d: float = radius + e.radius + 4.0
		if d.length() < min_d:
			push += (d.normalized() if d.length() > 0.1 else Vector2.RIGHT) * (min_d - d.length()) / min_d
	return push * SEPARATION


func rise(delay: float) -> void:
	_set_solidity(0.0)
	invulnerable = true
	_form_hold = delay + RISE_TIME + 0.3 - FORM_TIME
	go(&"forming")
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_callback( func() -> void:
		SceneFeedback.of(self).play(&"water_burst", -8.0, 0.1)
		WaterFx.splash(SceneFeedback.of(self), global_position, 20, 13.0))
	tw.tween_method(_set_solidity, 0.0, 1.0, RISE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback( func() -> void:
		if not is_down:
			invulnerable = false)


func die() -> void:
	if is_down:
		return
	if lord == null or not is_instance_valid(lord) or lord.dead:
		super ()
		return
	is_down = true
	dead = true
	life = 0.0
	clear_telegraphs()
	_reset_ai()
	_set_shell(false)
	invulnerable = true
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	SceneFeedback.of(self).play(&"water_burst", -4.0, 0.1)
	SceneFeedback.of(self).shake(0.3)
	anim.flash(0.1, Color(0.85, 1.0, 1.0))
	WaterFx.splash(SceneFeedback.of(self), global_position, 30, 13.0)
	var tw := create_tween()
	tw.tween_method(_set_solidity, 1.0, 0.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback( func() -> void:
		for c in get_children():
			if c is CanvasItem:
				c.visible = false)
	_puddle = WaterFx.Puddle.new()
	combat.add_ground(_puddle, global_position)
	downed.emit(self)


func flow_away() -> void:
	if _puddle != null and is_instance_valid(_puddle):
		_puddle.fade = true


func _exit_tree() -> void:
	if _puddle != null and is_instance_valid(_puddle):
		_puddle.queue_free()
	super._exit_tree()


func death_time() -> float:
	return 0.6


func _on_died() -> void:
	_begin_death()
	_set_shell(false)
	WaterFx.splash(SceneFeedback.of(self), global_position, 30, 13.0)
	var tw := create_tween()
	tw.tween_method(_set_solidity, 1.0, 0.0, 0.5)
	tw.tween_callback(queue_free)
