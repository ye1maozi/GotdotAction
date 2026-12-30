extends "res://game/actors/monsters/ai/melee.gd"


const OPEN_TEX := preload("res://assets/placeholder/monsters/ice_coffin_open.png")

var melt := 0.0
var thawed := false
var _warm := false
var _ting_t := 0.0


func _setup() -> void:
	super._setup()
	move_speed = tiles("ice_speed", 0.9)
	if combat.frost == null:
		_thaw(true)


func _think(delta: float, p: Actor) -> Vector2:
	_ting_t -= delta
	if not thawed and not statue:
		_warm = _in_warmth()
		if _warm:
			melt = minf(melt + delta / float(prm("melt_time", 3.5)), 1.0)
			if randf() < delta * 10.0:
				FxLib.dust(SceneFeedback.of(self), global_position + Vector2(randf_range(-9, 9), - randf_range(4, body_height)), 1, 2.0, Vector2.UP)
			if melt >= 1.0:
				_thaw(false)
				return Vector2.ZERO
		elif melt > 0.0:
			melt = maxf(melt - delta * float(prm("refreeze", 0.08)), 0.0)
	return super._think(delta, p)


func _in_warmth() -> bool:
	var fr := combat.frost
	if fr == null:
		return true
	for f in fr.fires:
		if is_instance_valid(f) and f.lit and f.doused <= 0.0\
		and f.global_position.distance_to(global_position) < f.warm_r():
			return true
	return false


func _thaw(quiet: bool) -> void:
	thawed = true
	melt = 1.0
	anim.set_base(OPEN_TEX)
	move_speed = tiles("open_speed", 1.9)
	if quiet:
		return
	FxLib.ice_shatter(SceneFeedback.of(self), center(), true, body_height)
	FxLib.dust_ring(SceneFeedback.of(self), global_position, 14, 10.0, 70.0)
	FxLib.glow(SceneFeedback.of(self), center(), 26.0, Color(0.75, 0.92, 1.0))
	SceneFeedback.of(self).shake(0.3)
	anim.flash(0.15, Color(0.85, 0.95, 1.0))
	stun(0.7)


func _modify_incoming(amount: float, _from: Vector2) -> float:
	if thawed:
		return amount
	if _ting_t <= 0.0:
		_ting_t = 0.25
		SceneFeedback.of(self).play(&"shield_block", -6.0, 0.15)
		FxLib.sparks(SceneFeedback.of(self), center() + Vector2(facing * 6.0, 0), Vector2(facing, -0.4), 4, 0.8)
	return amount * float(prm("ice_take", 0.1))


func _draw_overlay(o: Node2D) -> void:
	if dead or thawed:
		return
	var top := - body_height + visual.position.y - 5.0
	var w := 20.0
	o.draw_rect(Rect2( - w * 0.5, top, w, 2.0), Color(0.05, 0.1, 0.12, 0.8))
	var col := Color(1.0, 0.75, 0.45) if _warm else Color(0.6, 0.88, 1.0)
	o.draw_rect(Rect2( - w * 0.5, top, roundf(w * (1.0 - melt)), 2.0), col)
