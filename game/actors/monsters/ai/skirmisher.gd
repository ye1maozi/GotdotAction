extends Monster


const WING_TEX := preload("res://assets/placeholder/monsters/parts/bat_wing.png")
const WING_ROOT := Vector2(1, 8)

var _cd := 0.0
var _exit := Vector2.ZERO
var _bit := false
var _jitter := Vector2.ZERO
var _jitter_t := 0.0
var _wings: Array[Sprite2D] = []


func _setup() -> void:
	hover = float(prm("fly", 14.0))
	walks = false
	_cd = randf_range(1.0, 2.5)
	if _wings.is_empty() and prm("wings", true):
		for k in 2:
			var w := Sprite2D.new()
			w.texture = WING_TEX
			w.centered = false
			w.offset = - WING_ROOT
			w.position = Vector2(-1 if k == 0 else 1, -7)
			if k == 0:
				w.modulate = Color(0.7, 0.65, 0.75)
			if def.has("wing_tint"):
				w.self_modulate = def["wing_tint"]
			bob.add_child(w)
			if k == 0:
				bob.move_child(w, 0)
			_wings.append(w)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	var speed := 26.0 if state == &"dive" else 18.0
	for k in _wings.size():
		var flap := sin(_clock * speed) * 0.8
		_wings[k].rotation = -0.3 + flap if k == 1 else -0.6 - flap * 0.6
		_wings[k].scale.x = 1.0 if k == 1 else -1.0


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_jitter_t -= delta
	if _jitter_t <= 0.0:
		_jitter_t = randf_range(0.2, 0.5)
		_jitter = Vector2.from_angle(randf() * TAU)
	if state == &"dive":
		if p == null or state_t > 2.0:
			_end_dive()
			return Vector2.ZERO
		var target := p.global_position if not _bit else _exit
		var to := target - global_position
		if not _bit and in_reach(p, tiles("reach", 0.4)):
			_bit = true
			anim.kick(4.0, -1.0)
			combat.feedback.play(StringName(prm("sfx_attack", "")), -4.0, 0.15)
			hit_player(p, float(prm("damage", 0.025)))
		elif _bit and to.length() < 10.0:
			_end_dive()
		return to.normalized() * move_speed * 1.6
	if not aware or p == null:
		return wander(delta) + _jitter * move_speed * 0.3
	var to := p.global_position - global_position
	var d := to.length()
	if _cd <= 0.0 and on_screen():
		_bit = false
		var through := to.normalized().rotated(randf_range(-0.6, 0.6))
		_exit = p.global_position + through * 3.0 * TILE
		go(&"dive")
		combat.feedback.play(StringName(prm("sfx_attack", "bat_screech")), -4.0, 0.2)
		return Vector2.ZERO
	var ring := tiles("orbit", 4.5)
	var radial := to.normalized() * clampf((d - ring) / TILE, -1.0, 1.0)
	return (to.normalized().orthogonal() + radial + _jitter * 0.8).normalized() * move_speed * 0.8


func _end_dive() -> void:
	_cd = float(prm("dive_cd", 2.5)) * randf_range(0.8, 1.2)
	go(&"idle")


func _reset_ai() -> void:
	go(&"idle")


func _draw_overlay(o: Node2D) -> void:
	if dead or not prm("buzz", false):
		return
	for i in 7:
		var a := _clock * (5.0 + i) + i * 1.7
		var at := Vector2(cos(a) * (8.0 + 2.0 * (i % 3)), sin(a * 1.3) * 6.0 - hover - 7.0)
		o.draw_rect(Rect2(at.round(), Vector2.ONE), Color(0.36, 0.42, 0.28))
