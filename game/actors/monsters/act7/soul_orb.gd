class_name SoulOrb
extends Node2D


const TEX := preload("res://assets/placeholder/monsters/act7/plague_skull.png")
const HEIGHT := 26.0
const LIFT_DROP := 120.0

var speed := 77.0
var turn := 1.6
var life := 15.0
var hit_r := 14.0
var arm_r := 64.0
var dir := Vector2.RIGHT
var target
var home
var lift := 0.0
var hunts := false
var seek_r := 260.0
var on_hit_target := Callable()
var on_hit_home := Callable()
var on_gone := Callable()

var _t := 0.0
var _armed := false
var _gone := false
var _ended := false
var _sprite: Sprite2D
var _halo: SoftGlow
var _core: SoftGlow
var _light: FxLight
var _trail: FxParticles
var _trail_t := 0.0


func is_gone() -> bool:
	return _gone


func _ready() -> void:
	z_index = 2
	_halo = DemonFx.glow(self, 30.0, 0.5, 0.1, Vector2(0, - HEIGHT), Plague.GREEN)
	_core = DemonFx.glow(self, 12.0, 0.45, 0.05, Vector2(0, - HEIGHT), Plague.GREEN_HI)
	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.position = Vector2(0, - HEIGHT)
	add_child(_sprite)
	_light = DemonFx.light(SceneFeedback.of(self), global_position, 72.0, 0.9, 0.0, FxLight.Mode.FOLLOW, Plague.GREEN)
	_light.follow = self
	_light.flicker = 0.1
	_light.pool = 1.0


func burst_in() -> void:
	_sprite.position = Vector2(0, - HEIGHT - roundf(lift))
	_halo.position = _sprite.position
	_core.position = _sprite.position
	FxArt.bits(SceneFeedback.of(self), _sky(), "toxic", "spark", 10, Vector2(50.0, 120.0), Vector2(0.15, 0.3))
	FxLib.glow(SceneFeedback.of(self), _sky(), 26.0, Plague.GREEN)


func _process(delta: float) -> void:
	if delta <= 0.0 or _gone:
		return
	_t += delta
	if _t >= life:
		cancel()
		return
	_steer(delta)
	global_position += dir * speed * delta
	if not _armed and ( not _valid(home) or global_position.distance_to(home.global_position) > arm_r):
		_armed = true
	_check()
	if _gone:
		return
	_look(delta)


func _valid(a) -> bool:
	return a != null and is_instance_valid(a) and not a.dead


func _steer(delta: float) -> void:
	if hunts and ( not _valid(target) or not target.targetable()):
		target = Combat.of(self).nearest(global_position, seek_r)
	if not _valid(target):
		return
	var want: Vector2 = target.global_position - global_position
	if want.length() < 1.0:
		return
	var a := dir.angle_to(want)
	dir = dir.rotated(clampf(a, - turn * delta, turn * delta))


func _check() -> void:
	if hunts:
		for e in Combat.of(self).in_circle(global_position, hit_r):
			_strike(e, false)
			return
		return
	if _armed and _valid(home) and global_position.distance_to(home.global_position) <= hit_r + float(home.radius):
		_strike(home, true)
		return
	if _valid(target) and global_position.distance_to(target.global_position) <= hit_r + float(target.radius):
		_strike(target, false)


func _strike(who, at_home: bool) -> void:
	if _gone:
		return
	_gone = true
	var cb := on_hit_home if at_home else on_hit_target
	if cb.is_valid() and is_instance_valid(who):
		cb.call(who)
	_blast()
	_end()


func cancel(quiet := false) -> void:
	if _gone:
		return
	_gone = true
	if is_inside_tree() and not quiet:
		_fizzle()
	_end()


func _end() -> void:
	if _ended:
		return
	_ended = true
	if is_instance_valid(_light):
		_light.stop()
	_light = null
	var cb := on_gone
	on_gone = Callable()
	on_hit_target = Callable()
	on_hit_home = Callable()
	queue_free()
	if cb.is_valid():
		cb.call(self)


func _exit_tree() -> void:
	if not _ended:
		_gone = true
		_end()


func _sky() -> Vector2:
	return global_position + Vector2(0, - HEIGHT - lift)


func _blast() -> void:
	if not is_inside_tree():
		return
	var at := global_position
	FxArt.explode(SceneFeedback.of(self), at, 1.4 * Monster.TILE, "poison", 1)
	FxArt.chunks(SceneFeedback.of(self), at + Vector2(0, - HEIGHT * 0.5), "bone", 7, Vector2(50.0, 120.0), Vector2(90.0, 160.0))
	if FxAtmos.spare(SceneFeedback.of(self)):
		FxAtmos.mist(SceneFeedback.of(self), at, 30.0, 6, FxAtmos.HAZE["toxic"], 0.3, 1.8)
	SceneFeedback.of(self).play(&"soul_orb_hit", 0.0, 0.08)
	SceneFeedback.of(self).shake(0.4)


func _fizzle() -> void:
	var at := global_position
	FxArt.bits(SceneFeedback.of(self), _sky(), "toxic", "spark", 8, Vector2(20.0, 60.0), Vector2(0.3, 0.5))
	if FxAtmos.spare(SceneFeedback.of(self)):
		FxAtmos.mist(SceneFeedback.of(self), at, 18.0, 4, FxAtmos.HAZE["toxic"], 0.2, 1.2)
		FxAtmos.motes(SceneFeedback.of(self), at, 12.0, 8, "spirit", 0.4, 30.0, HEIGHT + lift)
	SceneFeedback.of(self).play(&"bubble", -6.0, 0.1)


func _look(delta: float) -> void:
	lift = move_toward(lift, 0.0, LIFT_DROP * delta)
	var bob := roundf(sin(_t * 3.4) * 2.0) - roundf(lift)
	_sprite.position = Vector2(0, - HEIGHT + bob)
	var beat := 0.5 + 0.5 * sin(_t * 5.0)
	_halo.strength = 0.42 + 0.15 * beat
	_halo.position = _sprite.position
	_core.position = _sprite.position
	_halo.queue_redraw()
	_trail_t -= delta
	if _trail_t > 0.0 or not _near_player():
		return
	_trail_t = 0.05
	if not is_instance_valid(_trail) or _trail.is_queued_for_deletion():
		_trail = FxParticles.new()
		_trail.additive = true
		_trail.drag = 2.0
		Combat.of(self).add_air(_trail, Vector2.ZERO)
	var back := - dir
	for i in FxLib.n(SceneFeedback.of(self), 2):
		var at := global_position + Vector2(0, - HEIGHT + bob) + back * randf_range(8.0, 14.0) + Vector2(randf_range(-6.0, 6.0), randf_range(-6.0, 6.0))
		_trail.emit(at, back * randf_range(10.0, 30.0) + Vector2(0, - randf_range(8.0, 20.0)), randf_range(0.35, 0.6),
			Plague.GREEN_HI if i == 0 else Plague.GREEN, Plague.GREEN_DARK, 2.0 if i == 0 else 1.0)


func _near_player() -> bool:
	var p := Combat.of(self).player
	if p == null:
		return false
	var d := global_position - p.global_position
	return absf(d.x) < Monster.SCREEN_HALF.x + 40.0 and absf(d.y) < Monster.SCREEN_HALF.y + 40.0
