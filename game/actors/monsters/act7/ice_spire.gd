class_name IceSpire
extends Node2D


const TEX := preload("res://assets/placeholder/monsters/act7/ice_pillar.png")
const CRACKED := preload("res://assets/placeholder/monsters/act7/ice_pillar_cracked.png")
const UP := 320.0
const ICE := Color(0.6, 0.9, 1.0)
const BLOCK_R := 9.0

var fall := 1.0
var radius := 28.0
var on_land := Callable()
var brief := false
var follow: Actor
var landed := false
var cracked := false

var _t := 0.0
var _light: LightSource


func _ready() -> void:
	if not brief:
		var tg := FxTelegraph.new()
		tg.radius = radius
		tg.duration = fall
		Combat.of(self).add_ground(tg, global_position)
	SceneFeedback.of(self).play(&"ice_pillar_fall", -2.0 if not brief else -7.0, 0.08)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	if not landed:
		_t += delta
		if is_instance_valid(follow) and not follow.dead:
			global_position = follow.global_position
		if _t >= fall:
			_land()
		elif FxLib.n(SceneFeedback.of(self), 1) > 0 and randf() < 0.5:
			_trail()
		queue_redraw()
		return
	if brief:
		_t += delta
		if _t >= fall + 0.2:
			shatter()
		return
	_push_out()


func _trail() -> void:
	var z := _height()
	if z < 20.0:
		return
	var fx := FxParticles.new()
	fx.additive = true
	fx.drag = 2.0
	for i in 2:
		fx.emit(Vector2(randf_range(-8.0, 8.0), - z - randf_range(0.0, 40.0)), Vector2(randf_range(-10.0, 10.0), - randf_range(20.0, 60.0)),
			randf_range(0.25, 0.45), Color(0.9, 1.0, 1.0) if i == 0 else ICE, Color(0.2, 0.4, 0.55), 2.0)
	Combat.of(self).add_air(fx, global_position)


func _height() -> float:
	var k := clampf(_t / fall, 0.0, 1.0)
	return UP * (1.0 - k * k)


func _land() -> void:
	landed = true
	_t = fall
	queue_redraw()
	FxArt.explode(SceneFeedback.of(self), global_position, radius, "cold", 2)
	FxArt.ring(SceneFeedback.of(self), global_position, "cold", radius * 1.4, 6.0, 0.0, 16.0)
	FxArt.cracks(SceneFeedback.of(self), global_position, "stone", radius * 0.9, 6)
	FxLib.dust_ring(SceneFeedback.of(self), global_position, 12, radius * 0.6, 60.0)
	SceneFeedback.of(self).shake(0.35 if not brief else 0.15)
	_light = LightSource.attach(self, Color(0.55, 0.8, 1.0), 48.0, 0.35, 0.0, Vector2(0, -22))
	if on_land.is_valid():
		on_land.call(global_position, radius)


func _push_out() -> void:
	for f in Combat.of(self).friends():
		var a := f as Actor
		if a == null or a.dead:
			continue
		var d := a.global_position - global_position
		var min_d := BLOCK_R + a.radius
		if d.length_squared() < min_d * min_d:
			var n := d.normalized() if d.length() > 0.5 else Vector2.DOWN
			a.global_position = global_position + n * min_d


func crack() -> void:
	if cracked or not landed:
		return
	cracked = true
	queue_redraw()
	FxArt.shatter(SceneFeedback.of(self), global_position + Vector2(0, -24), global_position, 4)
	SceneFeedback.of(self).play(&"ice_shatter", -8.0, 0.1)


func shatter(push := Vector2.ZERO) -> void:
	if not landed or is_queued_for_deletion():
		return
	SceneFeedback.of(self).play(&"ice_pillar_shatter", -1.0 if not brief else -8.0, 0.08)
	FxArt.shatter(SceneFeedback.of(self), global_position + Vector2(0, -22), global_position, 16)
	FxArt.icebits(SceneFeedback.of(self), global_position, 30.0, 14, Vector2(60.0, 150.0))
	if FxAtmos.spare(SceneFeedback.of(self)):
		FxAtmos.mist(SceneFeedback.of(self), global_position + push * 10.0, 18.0, 4, FxAtmos.FROST, 0.1, 1.4)
	FxLib.glow(SceneFeedback.of(self), global_position + Vector2(0, -20), 26.0, ICE)
	SceneFeedback.of(self).shake(0.25)
	queue_free()


func _draw() -> void:
	if not landed:
		var k := clampf(_t / fall, 0.0, 1.0)
		if k > 0.3:
			var s := (k - 0.3) / 0.7
			PrimDraw.disc(self, Vector2.ZERO, 6.0 + 8.0 * s, Color(0.02, 0.05, 0.1, 0.18 + 0.3 * s), Vector2(1.0, 0.45), 16)
		draw_texture(TEX, Vector2(-12.0, -44.0 - _height()).round())
		return
	PrimDraw.disc(self, Vector2(0, 0), 13.0, Color(0.02, 0.05, 0.1, 0.35), Vector2(1.0, 0.4), 16)
	draw_texture(CRACKED if cracked else TEX, Vector2(-12.0, -44.0))
