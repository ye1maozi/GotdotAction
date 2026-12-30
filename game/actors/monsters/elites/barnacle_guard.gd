extends "res://game/actors/monsters/ai/charger.gd"


var shield := 0.0
var shield_max := 0.0
var _wet := false


func _setup() -> void:
	super._setup()
	shield_max = max_life * float(prm("shield", 0.5))
	shield = shield_max


func _think(delta: float, p: Actor) -> Vector2:
	var t := combat.tide
	_wet = t != null and t.wet(MapGrid.cell_of(global_position))
	if _wet and shield < shield_max:
		shield = minf(shield + shield_max * float(prm("shield_regen", 0.15)) * delta, shield_max)
		if int(_clock * 4.0) % 4 == 0 and randf() < 0.1:
			FxLib.bubbles(SceneFeedback.of(self), center(), 2, 6.0)
	return super._think(delta, p)


func _modify_incoming(amount: float, _from: Vector2) -> float:
	if shield <= 0.0:
		return amount
	var take := minf(shield, amount)
	shield -= take
	SceneFeedback.of(self).play(&"shield_block", -4.0, 0.1)
	FxLib.sparks(SceneFeedback.of(self), center() + Vector2(facing * 8.0, 0), Vector2(facing, -0.3), 5, 0.7)
	if shield <= 0.0:
		SceneFeedback.of(self).play(&"ice_shatter", -2.0, 0.05)
		FxLib.dust_ring(SceneFeedback.of(self), center(), 8, 10.0, 50.0)
	return amount - take


func _draw_overlay(o: Node2D) -> void:
	if dead or shield <= 0.0:
		return
	var top := - body_height + visual.position.y - 5.0
	var w := 18.0
	o.draw_rect(Rect2( - w * 0.5, top, w, 2.0), Color(0.05, 0.1, 0.12, 0.8))
	o.draw_rect(Rect2( - w * 0.5, top, roundf(w * shield / shield_max), 2.0), Color(0.55, 0.9, 1.0) if not _wet else Color(0.75, 1.0, 1.0))
