class_name PlagueAura
extends Node2D


const FADE := 0.8

var warn := 4.5
var time := 6.0
var speed := 448.0
var max_r := 1500.0
var on_done := Callable()

var _t := 0.0
var _r := 0.0
var _tick := 0.0
var _reached := false
var _fx_t := 0.0
var _done := false


func _ready() -> void:
	z_index = 1


func spreading() -> bool:
	return _t >= warn


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if _t < warn:
		queue_redraw()
		return
	var on := _t - warn
	if on < time:
		_r = minf(_r + speed * delta, max_r)
		_hurt(delta)
		_motes(delta)
		if Combat.of(self).plague_land != null:
			Combat.of(self).plague_land.haze(1.0)
	elif on >= time + FADE:
		_finish()
		return
	queue_redraw()


func _finish() -> void:
	if _done:
		return
	_done = true
	if Combat.of(self).plague_land != null:
		Combat.of(self).plague_land.haze(0.0)
	if on_done.is_valid():
		on_done.call()
	queue_free()


func _exit_tree() -> void:
	if Combat.of(self).plague_land != null and not _done:
		Combat.of(self).plague_land.haze(0.0)


func _hurt(_delta: float) -> void:
	var p := Combat.of(self).player
	if _reached or p == null or p.dead or global_position.distance_to(p.global_position) > _r:
		return
	_reached = true
	if PlagueCloud.sheltered(p):
		Combat.of(self).damage_text(p.global_position + Vector2(0, - p.body_height - 10), "躲过了", Plague.GREEN_HI)
		return
	_kill(p)


func _kill(p: Actor) -> void:
	if p.invulnerable:
		return
	Combat.of(self).damage_text(p.global_position + Vector2(0, - p.body_height - 10), "秒杀", Plague.GREEN_HI)
	SceneFeedback.of(self).vignette(Color(0.25, 0.75, 0.1), 0.6)
	SceneFeedback.of(self).flash(Color(0.55, 1.0, 0.35), 0.35)
	FxLib.glow(SceneFeedback.of(self), p.center(), 36.0, Plague.GREEN)
	CrashTrail.note("被瘟疫爆发毒死")
	if p._ignores_damage():
		return
	if p is Player:
		(p as Player).death_cause = "被瘟疫爆发毒死"
	p.life = 0.0
	p.die()


func _motes(delta: float) -> void:
	_fx_t -= delta
	if _fx_t > 0.0 or FxLib.n(SceneFeedback.of(self), 1) <= 0:
		return
	_fx_t = 0.08
	var p := Combat.of(self).player
	if p == null:
		return
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 0.8
	var n := 0
	for i in 4:
		var at := p.global_position + Vector2(randf_range(-1.0, 1.0) * Monster.SCREEN_HALF.x, randf_range(-1.0, 1.0) * Monster.SCREEN_HALF.y)
		if at.distance_to(global_position) > _r:
			continue
		n += 1
		fx.emit(at - p.global_position, Vector2(randf_range(-8.0, 8.0), - randf_range(16.0, 34.0)), randf_range(0.8, 1.4),
			Plague.GREEN_HI if i == 0 else Plague.GREEN, Plague.GREEN_DARK, 2.0 if i == 0 else 1.0)
	if n == 0:
		fx.free()
		return
	Combat.of(self).add_air(fx, p.global_position)


func _draw() -> void:
	if _t < warn:
		_draw_warn()
		return
	var on := _t - warn
	var k := 1.0 - clampf((on - time) / FADE, 0.0, 1.0)
	var n := clampi(int(_r / 8.0), 24, 120)

	PrimDraw.disc(self, Vector2.ZERO, _r, Color(0.2, 0.55, 0.08, 0.1 * k), Vector2.ONE, n)
	PrimDraw.disc(self, Vector2.ZERO, minf(_r, 140.0), Color(0.3, 0.75, 0.12, 0.12 * k), Vector2(1.0, 0.6), 32)
	if _r < max_r:
		PrimDraw.arc(self, Vector2.ZERO, maxf(_r - 30.0, 1.0), 0.0, TAU, n, Color(Plague.GREEN, 0.08 * k), 24.0)
		PrimDraw.arc(self, Vector2.ZERO, maxf(_r - 12.0, 1.0), 0.0, TAU, n, Color(Plague.GREEN, 0.18 * k), 12.0)
		PrimDraw.arc(self, Vector2.ZERO, maxf(_r - 3.0, 1.0), 0.0, TAU, n, Color(Plague.GREEN_HI, 0.45 * k), 4.0)
	var pulse := 0.5 + 0.5 * sin(_t * 6.0)
	PrimDraw.arc(self, Vector2.ZERO, 48.0 + 6.0 * pulse, 0.0, TAU, 32, Color(Plague.GREEN_HI, (0.25 + 0.2 * pulse) * k), 2.0, Vector2(1.0, 0.5))


func _draw_warn() -> void:
	var p := clampf(_t / warn, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(_t * (6.0 + 10.0 * p))
	PrimDraw.disc(self, Vector2.ZERO, 30.0 + 40.0 * p, Color(0.25, 0.65, 0.1, 0.1 + 0.12 * pulse), Vector2(1.0, 0.5), 32)
	PrimDraw.arc(self, Vector2.ZERO, 34.0 + 44.0 * p, 0.0, TAU, 36, Color(Plague.GREEN_HI, 0.3 + 0.4 * pulse), 2.0, Vector2(1.0, 0.5))
	PrimDraw.arc(self, Vector2.ZERO, 20.0 + 20.0 * p, 0.0, TAU, 28, Color(Plague.GREEN, 0.25 + 0.3 * pulse), 1.5, Vector2(1.0, 0.5))
