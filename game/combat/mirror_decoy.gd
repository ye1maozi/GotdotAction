class_name MirrorDecoy
extends Node2D


const LIFE := 3.0
const TICK := 1.0
const RANGE := 2.5 * 32.0
const TARGETS := 2
const MULT := 0.5
const COLOR := Color(0.7, 0.55, 1.0)
const CORE := Color(0.95, 0.92, 1.0)

var skill: ChainLightning
var texture: Texture2D
var offset := Vector2.ZERO
var flip := false

var _t := 0.0
var _tick := 0.3


func _ready() -> void:
	z_index = 1
	LightSource.attach(self, COLOR, 48.0, 0.8, 0.25)
	FxArt.blink(SceneFeedback.of(self), global_position, true)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if _t >= LIFE or not is_instance_valid(skill):
		FxArt.blink(SceneFeedback.of(self), global_position)
		queue_free()
		return
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		_zap()
	queue_redraw()


func _zap() -> void:
	var at := global_position
	var near := Combat.of(self).in_circle(at, RANGE).filter( func(e): return not e.dead and Combat.of(self).awake(e))
	near.sort_custom( func(a, b): return at.distance_to(a.global_position) < at.distance_to(b.global_position))
	for i in mini(TARGETS, near.size()):
		var e: Actor = near[i]
		FxBolt.link(SceneFeedback.of(self), self, Vector2(0, -14), e, 0.15)
		FxArt.zaps(SceneFeedback.of(self), e.center(), "light", 1, 4.0)
		skill.zap(e, MULT)
	if not near.is_empty():
		FxArt.flash(SceneFeedback.of(self), at, "light", 36.0, 0.7, 0.25)


func _draw() -> void:
	if texture == null or (LIFE - _t < 0.5 and int(_t * 16.0) % 2 == 0):
		return
	var a := 0.4 + 0.15 * sin(_t * 12.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	draw_texture(texture, offset, Color(COLOR.r, COLOR.g, COLOR.b, a))
	draw_texture(texture, offset + Vector2(1, 0), Color(CORE.r, CORE.g, CORE.b, a * 0.35))
