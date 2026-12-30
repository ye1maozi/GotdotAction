extends "res://game/actors/monsters/ai/reviver.gd"


var _rally_cd := 0.0


func _setup() -> void:
	super._setup()
	_rally_cd = 2.0


func _think(delta: float, p: Actor) -> Vector2:
	_rally_cd -= delta
	if aware and _rally_cd <= 0.0 and state == &"idle":
		_wail()
	return super._think(delta, p)


func _wail() -> void:
	_rally_cd = float(prm("rally_cd", 7.0))
	var r := tiles("rally_range", 5.0)
	var col: Color = prm("rally_color", Color(0.75, 0.85, 0.9))
	anim.kick(-2.0, 2.0)
	SceneFeedback.of(self).play(StringName(prm("sfx_rally", "zealot_shriek")), -4.0)
	FxLib.rally(SceneFeedback.of(self), self, r, col)
	rally_left = float(prm("rally_time", 4.0))
	for m in nearby_monsters(r):
		if m.family == family:
			m.rally_left = float(prm("rally_time", 4.0))
			m.notice(false)
			FxLib.glow(SceneFeedback.of(self), m.center(), 8.0, col)
