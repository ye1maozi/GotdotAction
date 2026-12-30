extends "res://game/actors/monsters/ai/swarm.gd"


var _rally_cd := 0.0


func _setup() -> void:
	super._setup()
	_rally_cd = 1.5


func _think(delta: float, p: Actor) -> Vector2:
	_rally_cd -= delta
	if aware and _rally_cd <= 0.0 and state == &"idle":
		_rally()
	return super._think(delta, p)


func _rally() -> void:
	_rally_cd = float(prm("rally_cd", 8.0))
	var r := tiles("rally_range", 5.0)
	anim.kick(-3.0, 3.0)
	part_raise(0.15, -140.0)
	part_swing(60.0)
	SceneFeedback.of(self).play(StringName(prm("sfx_rally", "overseer_roar")))
	var col: Color = prm("rally_color", Color(1.0, 0.4, 0.15))
	FxLib.rally(SceneFeedback.of(self), self, r, col)
	rally_left = float(prm("rally_time", 5.0))
	for m in nearby_monsters(r):
		if m.family == family:
			m.rally_left = float(prm("rally_time", 5.0))
			m.notice(false)
			m.anim.flash(0.1, col)
			FxLib.glow(SceneFeedback.of(self), m.center(), 8.0, col)
