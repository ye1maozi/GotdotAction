class_name CorpseBlast
extends Node2D


const TEX := preload("res://assets/placeholder/monsters/plague_zombie.png")
const WINDOW := 150


var fuse := 1.0
var radius := 42.0
var life_frac := 0.1
var facing := 1
var _t := 0.0
var _gone := false
var _body: Sprite2D
var _glow: SoftGlow
var _fx_t := 0.0


func _ready() -> void:
	z_index = 1
	_body = Sprite2D.new()
	_body.texture = TEX
	_body.rotation = - PI * 0.5 * facing
	_body.flip_h = facing < 0
	_body.position = Vector2(-6.0 * facing, -5.0)
	add_child(_body)
	_glow = SoftGlow.new()
	_glow.color = Plague.GREEN
	_glow.radius = 18.0
	_glow.squash = 0.6
	_glow.strength = 0.0
	_glow.flicker = 0.15
	_glow.position = Vector2(0, -4)
	add_child(_glow)


func cancel(quiet := false) -> void:
	if _gone:
		return
	_gone = true
	if is_inside_tree() and not quiet and _near_player():
		FxArt.chunks(SceneFeedback.of(self), global_position + Vector2(0, -4), "gore", 3, Vector2(20.0, 60.0), Vector2(40.0, 80.0))
		if FxAtmos.spare(SceneFeedback.of(self)):
			FxAtmos.mist(SceneFeedback.of(self), global_position, 14.0, 3, FxAtmos.HAZE["toxic"], 0.2, 1.0)
	queue_free()


func _process(delta: float) -> void:
	if _gone or delta <= 0.0:
		return
	_t += delta
	var k := clampf(_t / fuse, 0.0, 1.0)

	_body.modulate = Color(1.0, 1.0, 1.0).lerp(Color(0.7, 1.5, 0.55), k)
	var amp := 0.5 + 1.5 * k * k
	_body.position = Vector2(-6.0 * facing, -5.0) + Vector2(randf_range( - amp, amp), randf_range( - amp, amp) * 0.5).round()
	_glow.strength = 0.45 * k
	_glow.radius = 14.0 + 10.0 * k
	_swell(delta, k)
	queue_redraw()
	if _t >= fuse:
		_blast()


func _swell(delta: float, k: float) -> void:
	_fx_t -= delta
	if _fx_t > 0.0:
		return
	_fx_t = 0.18 - 0.1 * k
	if not _near_player() or FxLib.n(SceneFeedback.of(self), 1) <= 0:
		return
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 1.5
	fx.emit(Vector2(randf_range(-10.0, 10.0), - randf_range(2.0, 8.0)), Vector2(randf_range(-6.0, 6.0), - randf_range(12.0, 26.0)),
		randf_range(0.3, 0.5), Plague.GREEN_HI, Plague.GREEN_DARK, 1.0)
	Combat.of(self).add_air(fx, global_position)


func _blast() -> void:
	_gone = true
	var at := global_position
	var now := Time.get_ticks_msec()
	var ctx := Combat.of(self)
	ctx.recent_blasts = ctx.recent_blasts.filter( func(t): return now - int(t) < WINDOW)
	var busy := ctx.recent_blasts.size()
	ctx.recent_blasts.append(now)
	if _near_player():
		if busy == 0:
			FxArt.corpse_burst(SceneFeedback.of(self), at, radius)
			SceneFeedback.of(self).play(&"corpse_explode", -2.0, 0.1)
			SceneFeedback.of(self).shake(0.35)
		elif busy < 4:
			FxArt.explode(SceneFeedback.of(self), at, radius, "poison", 0)
			FxArt.chunks(SceneFeedback.of(self), at + Vector2(0, -6), "gore", 5, Vector2(50.0, 120.0), Vector2(90.0, 160.0))
			if busy == 2:
				SceneFeedback.of(self).play(&"corpse_explode", -6.0, 0.15)
		else:
			FxArt.ring(SceneFeedback.of(self), at, "toxic", radius, 6.0, 0.0, 20.0)
			FxArt.chunks(SceneFeedback.of(self), at + Vector2(0, -6), "gore", 3, Vector2(50.0, 120.0), Vector2(90.0, 160.0))
	for f in Combat.of(self).friends():
		if f.global_position.distance_to(at) <= radius + f.radius:
			Plague.fixed_hit(f, life_frac, "被尸爆炸死", at)
	queue_free()


func _near_player() -> bool:
	var p := Combat.of(self).player
	if p == null:
		return false
	var d := global_position - p.global_position
	return absf(d.x) < Monster.SCREEN_HALF.x + radius and absf(d.y) < Monster.SCREEN_HALF.y + radius


func _draw() -> void:
	if _gone:
		return
	var p := clampf(_t / fuse, 0.0, 1.0)
	var edge := FxTelegraph.EDGE if p < 0.8 or int(_t * 20.0) % 2 == 0 else Color(1, 0.8, 0.6)
	PrimDraw.disc(self, Vector2.ZERO, radius, FxTelegraph.FILL, Vector2.ONE, 24)
	if p > 0.02:
		PrimDraw.disc(self, Vector2.ZERO, radius * p, FxTelegraph.INNER, Vector2.ONE, 20)
	PrimDraw.arc(self, Vector2.ZERO, radius, 0.0, TAU, 28, edge, 1.0)
