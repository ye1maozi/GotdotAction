class_name StormCloud
extends Node2D


const HEIGHT := 46.0
const LIT := 0.12
const SKY := 120.0

var skill: Thunderstorm
var left := 20.0

var _cd := 0.6
var _t := 0.0
var _flash := 0.0
var _dark: Array = []
var _lit: Array = []
var _star := false


func _ready() -> void:
	z_index = 2
	_add_cloud(Vector2(0, - HEIGHT), false)
	var sh := Sprite2D.new()
	sh.texture = FxArt.tex("meteor", "shadow", 48, 16, 4)
	sh.region_enabled = true
	sh.region_rect = Rect2(48 * 3, 0, 48, 16)
	sh.modulate.a = 0.5
	add_child(sh)


func _add_cloud(at: Vector2, flip: bool) -> void:
	for lit in [false, true]:
		var s := FxSheet.new()
		s.texture = FxArt.tex("", "cloud_lit" if lit else "cloud_dark", 48, 20, 4)
		s.frames = 4
		s.loop = true
		s.fps = 4.0
		s.additive = false
		s.flip_x = flip
		s.position = at
		add_child(s)
		s.visible = not lit
		(_lit if lit else _dark).append(s)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	left -= delta
	_flash = maxf(_flash - delta, 0.0)
	var p := Combat.of(self).player
	if left <= 0.0 or p == null or p.dead or not is_instance_valid(skill):
		queue_free()
		return
	global_position = global_position.lerp(p.global_position, minf(delta * 6.0, 1.0))
	var star: bool = skill.player.has_effect("storm_jump")
	if star and not _star:
		_star = true
		_add_cloud(Vector2(20, - HEIGHT + 4), true)
	modulate.a = clampf(left / 1.0, 0.0, 1.0)
	for s in _dark:
		s.visible = _flash <= 0.0
	for s in _lit:
		s.visible = _flash > 0.0
	_cd -= delta
	if _cd > 0.0:
		return
	_cd = skill.val("interval")
	var near := Combat.of(self).in_circle(p.global_position, skill.val("range") * 32.0 * (Thunderstorm.STAR_RANGE if star else 1.0))
	if near.is_empty():
		_cd = 0.25
		return
	var e: Actor = near.pick_random()

	var sky := e.global_position + Vector2(randf_range(-10.0, 10.0), - SKY)
	for k in 2:
		var bolt := FxBolt.link(SceneFeedback.of(self), sky, Vector2.ZERO, e, 0.22 if k == 0 else 0.14)
		bolt.z_index = 2
	FxArt.zaps(SceneFeedback.of(self), e.center(), "light", 3, 8.0, 0.08)
	FxArt.sheet(SceneFeedback.of(self), FxArt.tex("light", "burst_s", 32, 32, 5), 5, e.center(), false, 18.0)
	FxArt.flash(SceneFeedback.of(self), e.global_position, "light", 64.0, 1.3, 0.35)
	SceneFeedback.of(self).flash(FxSpell.main("light"), 0.06)
	SceneFeedback.of(self).shake(0.25)
	SceneFeedback.of(self).play(&"thunder_strike", -5.0, 0.12)
	_flash = LIT
	skill.strike(e)
