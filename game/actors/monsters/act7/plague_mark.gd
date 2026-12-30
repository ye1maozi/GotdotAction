class_name PlagueMark
extends Node2D


const TICK := 0.5
const RING_R := 7.0
const RING_Y := -42.0

var incubate_left := 0.0
var incubate := 3.0
var left := 0.0
var per_sec := 0.02
var source: Node
var _tick := TICK
var _fx_t := 0.0
var _glow: SoftGlow


static func of(p: Node) -> PlagueMark:
	if p == null or not is_instance_valid(p):
		return null
	var m := p.get_node_or_null(^"PlagueMark") as PlagueMark
	return m if m != null and not m.is_queued_for_deletion() else null


static func infected(p: Node) -> bool:
	var m := of(p)
	return m != null and m.incubate_left <= 0.0 and m.left > 0.0


static func expose(p: Actor, src: Node, p_incubate: float, duration: float, p_per_sec: float) -> PlagueMark:
	if p == null or p.dead:
		return null
	var m := of(p)
	if m != null:
		if m.incubate_left <= 0.0:
			m.left = maxf(m.left, duration)
		return m
	m = PlagueMark.new()
	m.name = "PlagueMark"
	m.source = src
	m.incubate = maxf(p_incubate, 0.01)
	m.incubate_left = p_incubate
	m.left = duration
	m.per_sec = p_per_sec
	p.add_child(m)
	p.combat.feedback.play(&"bubble", -4.0, 0.1)
	p.combat.damage_text(p.global_position + Vector2(0, - p.body_height - 10), "沾上瘟疫", Plague.GREEN)
	return m


static func clear(p: Node) -> void:
	var m := of(p)
	if m != null:
		m.queue_free()


func status() -> Dictionary:
	if incubate_left > 0.0:
		return {"key": "incubate", "left": incubate_left}
	return {"key": "plague", "left": left}


func _ready() -> void:
	z_index = 2
	_glow = SoftGlow.new()
	_glow.color = Plague.GREEN
	_glow.radius = 16.0
	_glow.squash = 0.8
	_glow.strength = 0.0
	_glow.flicker = 0.1
	_glow.position = Vector2(0, -12)
	add_child(_glow)


func _process(delta: float) -> void:
	var p := get_parent() as Actor
	if p == null or p.dead or not _source_alive():
		queue_free()
		return
	if incubate_left > 0.0:
		incubate_left -= delta
		if incubate_left <= 0.0:
			_turn(p)
		queue_redraw()
		return
	left -= delta
	_tick -= delta
	if _tick <= 0.0:
		_tick = maxf(_tick + TICK, 0.0)
		Plague.drain(p, per_sec * TICK, "死于瘟疫")
	_bubbles(p, delta)
	if left <= 0.0:
		p.combat.damage_text(p.global_position + Vector2(0, - p.body_height - 10), "瘟疫退了", Plague.GREEN_HI)
		queue_free()


func _source_alive() -> bool:
	return source != null and is_instance_valid(source) and source.is_inside_tree() and not source.get(&"dead")


func _turn(p: Actor) -> void:
	incubate_left = 0.0
	_tick = TICK
	queue_redraw()
	_glow.strength = 0.35
	SceneFeedback.of(self).play(&"plague_infected", -2.0, 0.05)
	p.combat.damage_text(p.global_position + Vector2(0, - p.body_height - 10), "感染瘟疫", Plague.GREEN_HI)
	FxLib.glow(SceneFeedback.of(self), p.center(), 22.0, Plague.GREEN)
	if FxAtmos.spare(SceneFeedback.of(self)):
		FxAtmos.mist(SceneFeedback.of(self), p.global_position, 18.0, 5, FxAtmos.HAZE["toxic"], 0.2, 1.4)


func _bubbles(p: Actor, delta: float) -> void:
	_fx_t -= delta
	if _fx_t > 0.0:
		return
	_fx_t = 0.14
	if FxLib.n(SceneFeedback.of(self), 1) <= 0:
		return
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 1.5
	for i in 2:
		var at := Vector2(randf_range(-7.0, 7.0), - randf_range(4.0, p.body_height))
		fx.emit(at, Vector2(randf_range(-6.0, 6.0), - randf_range(14.0, 30.0)), randf_range(0.5, 0.9),
			Plague.GREEN_HI if i == 0 else Plague.GREEN, Plague.GREEN_DARK, 1.0)
	p.combat.add_air(fx, p.global_position)


func _draw() -> void:
	if incubate_left <= 0.0:
		return
	var k := clampf(1.0 - incubate_left / incubate, 0.0, 1.0)
	var at := Vector2(0, RING_Y)
	PrimDraw.disc(self, at, RING_R + 1.5, Color(0.02, 0.06, 0.02, 0.55), Vector2.ONE, 16)
	PrimDraw.arc(self, at, RING_R, 0.0, TAU, 20, Color(Plague.GREEN_DARK, 0.9), 2.0)
	if k > 0.01:
		PrimDraw.arc(self, at, RING_R, - PI * 0.5, - PI * 0.5 + TAU * k, maxi(int(20 * k), 2), Plague.GREEN_HI, 2.0)
