extends "res://game/actors/monsters/ai/melee.gd"


var _split_cd := 0.0
var _decoys: Array[Monster] = []


func _setup() -> void:
	super._setup()
	_split_cd = randf() * 0.5


func _think(delta: float, p: Actor) -> Vector2:
	_split_cd -= delta
	if state == &"idle" and aware and p != null and _split_cd <= 0.0 and dist_to(p) <= tiles("split_range", 6.0) and on_screen():
		_split()
	return super._think(delta, p)


func _split() -> void:
	_split_cd = float(prm("split_cd", 6.0))
	_clear_decoys()
	SceneFeedback.of(self).play(&"shade_split", -3.0, 0.1)
	FxLib.void_puff(SceneFeedback.of(self), center(), 10)
	for i in int(prm("copies", 2)):
		var at := global_position + Vector2.from_angle(TAU * i / float(prm("copies", 2)) + randf()) * tiles("split_gap", 1.6)
		var d := summon(StringName(prm("decoy", "shade_decoy")), at)
		FxLib.void_puff(SceneFeedback.of(self), d.center(), 6)
		_decoys.append(d)


func _clear_decoys() -> void:
	for d in _decoys:
		if is_instance_valid(d) and not d.dead:
			FxLib.void_puff(SceneFeedback.of(self), d.center(), 6)
			d.queue_free()
	_decoys.clear()


func _on_damaged(dmg: float, crit: bool, from: Vector2) -> void:
	super._on_damaged(dmg, crit, from)
	if not _decoys.is_empty():
		_split_cd = float(prm("split_cd", 6.0))
		_clear_decoys()


func _on_died() -> void:
	_clear_decoys()
	super._on_died()
