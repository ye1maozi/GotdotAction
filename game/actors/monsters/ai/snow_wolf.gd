extends "res://game/actors/monsters/ai/swarm.gd"


const RING_OUT := 22.0

var _side := 1.0


func _setup() -> void:
	super._setup()
	_side = 1.0 if randf() < 0.5 else -1.0


func _think(delta: float, p: Actor) -> Vector2:
	var fr := combat.frost
	if fr == null or not fr.wolf_night:
		return super._think(delta, p)
	fr.mark_eyes(global_position + Vector2(facing * 6.0, -10.0), 3.0)
	if state != &"idle" or not aware or p == null or fr.wolves_bold():
		return super._think(delta, p)

	var to := p.global_position - global_position
	var d := to.length()
	var ring := fr.light_radius() * Frost.LIT_K + RING_OUT
	var radial := to.normalized() * clampf((d - ring) / TILE, -1.0, 1.0)
	var tangent := to.normalized().orthogonal() * _side
	var want := (tangent * 0.6 + radial).normalized()
	if fr.lit_by_fire(global_position):
		want = (want - to.normalized()).normalized()
	if randf() < delta * 0.3:
		_side = - _side
	face(p.global_position)
	return want * move_speed * 0.8
