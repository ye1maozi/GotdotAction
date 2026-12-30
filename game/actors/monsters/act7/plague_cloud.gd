class_name PlagueCloud
extends Node2D


const PUFFS := 7

var radius := 36.0
var life := -1.0
var hold := false
var slow := 0.5
var tick := 0.5
var frac := 0.02
var source: Node
var _hurt_t := 0.0
var _t := 0.0
var _out := -1.0
var _puffs: Array = []
var _fx_t := 0.0
var _glow: SoftGlow


func _ready() -> void:
	z_index = 1
	add_to_group(&"plague_clouds")
	for i in PUFFS:
		var a := TAU * i / PUFFS + randf_range(-0.3, 0.3)
		_puffs.append([a, randf_range(0.25, 0.6) if i > 0 else 0.0, randf_range(0.45, 0.65), randf() * TAU])
	_glow = SoftGlow.new()
	_glow.color = Plague.GREEN
	_glow.radius = radius * 1.3
	_glow.squash = 0.5
	_glow.strength = 0.0
	_glow.flicker = 0.08
	add_child(_glow)
	FxLib.glow(SceneFeedback.of(self), global_position + Vector2(0, -6), radius * 0.8, Plague.GREEN, true)
	SceneFeedback.of(self).play(&"bubble", -6.0, 0.15)


func dismiss() -> void:
	if _out < 0.0:
		_out = 0.0


func gone() -> bool:
	return _out >= 0.0


func covers(a: Actor) -> bool:
	if a == null or _out >= 0.0 or _t < 0.3:
		return false
	var d := a.global_position - global_position
	return Vector2(d.x, d.y * 1.6).length() <= radius + a.radius


static func sheltered(a: Actor) -> bool:
	if a == null or not a.is_inside_tree():
		return false
	for n in Combat.scoped_nodes(a, &"plague_clouds"):
		var c := n as PlagueCloud
		if c != null and not c.is_queued_for_deletion() and c.covers(a):
			return true
	return false


func _process(delta: float) -> void:
	_t += delta
	var k := _alpha()
	_glow.strength = 0.35 * k
	if _out >= 0.0:
		_out += delta
		if _out >= 0.8:
			queue_free()
	elif life > 0.0 and _t >= life and not hold:
		dismiss()
	elif _t >= 0.3:
		_touch(delta)
	if _near_player():
		_spores(delta, k)
		queue_redraw()


func _alpha() -> float:
	var a := clampf(_t / 0.5, 0.0, 1.0)
	if _out >= 0.0:
		a *= 1.0 - clampf(_out / 0.8, 0.0, 1.0)
	return a


func _touch(delta: float) -> void:
	var p := Combat.of(self).player
	if p == null or p.dead or not covers(p):
		_hurt_t = 0.0
		return
	p.apply_slow(slow, 0.2)
	_hurt_t -= delta
	if _hurt_t > 0.0:
		return
	_hurt_t = tick
	Plague.drain(p, frac, "被瘟疫云毒死")
	FxLib.glow(SceneFeedback.of(self), p.center(), 12.0, Plague.GREEN)


func _near_player() -> bool:
	var p := Combat.of(self).player
	if p == null:
		return false
	var d := global_position - p.global_position
	return absf(d.x) < Monster.SCREEN_HALF.x + radius and absf(d.y) < Monster.SCREEN_HALF.y + radius


func _spores(delta: float, k: float) -> void:
	_fx_t -= delta
	if _fx_t > 0.0 or k < 0.3 or FxLib.n(SceneFeedback.of(self), 1) <= 0:
		return
	_fx_t = 0.12
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 1.2
	for i in 2:
		var at := Vector2.from_angle(randf() * TAU) * Vector2(1.0, 0.5) * radius * sqrt(randf()) * 0.9
		fx.emit(at + Vector2(0, - randf_range(2.0, 10.0)), Vector2(randf_range(-6.0, 6.0), - randf_range(10.0, 26.0)),
			randf_range(0.6, 1.1), Plague.GREEN_HI if i == 0 else Plague.GREEN, Plague.GREEN_DARK, 1.0)
	Combat.of(self).add_air(fx, global_position)


func _draw() -> void:
	var k := _alpha()
	if k <= 0.01:
		return
	var grow := 0.6 + 0.4 * clampf(_t / 0.5, 0.0, 1.0)
	var r := radius * grow

	PrimDraw.disc(self, Vector2.ZERO, r * 1.05, Color(0.12, 0.3, 0.06, 0.22 * k), Vector2(1.0, 0.5), 28)

	for pf: Array in _puffs:
		var a := float(pf[0]) + _t * 0.25
		var c := Vector2.from_angle(a) * Vector2(1.0, 0.45) * r * float(pf[1]) + Vector2(0, -6.0)
		var s := r * float(pf[2]) * (1.0 + 0.08 * sin(_t * 2.2 + float(pf[3])))
		PrimDraw.disc(self, c + Vector2(0, 2), s, Color(0.1, 0.26, 0.05, 0.35 * k), Vector2(1.0, 0.55), 20)
		PrimDraw.disc(self, c + Vector2(0, -2), s * 0.8, Color(0.3, 0.6, 0.14, 0.3 * k), Vector2(1.0, 0.5), 18)
		PrimDraw.disc(self, c + Vector2( - s * 0.15, - s * 0.22), s * 0.42, Color(0.6, 0.95, 0.35, 0.22 * k), Vector2(1.0, 0.5), 14)
