extends "res://game/actors/monsters/ai/melee.gd"


func _setup() -> void:
	super._setup()
	revivable = false
	head_bar = false
	shadow.visible = false


func _think(delta: float, p: Actor) -> Vector2:
	visual.modulate.a = 0.5 if int(_clock * 7.0) % 2 == 0 else 0.68
	return super._think(delta, p)


func _modify_incoming(_amount: float, _from: Vector2) -> float:
	return max_life + 1.0


func _strike(_p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	anim.kick(5.0, -2.0)
	part_swing()
	_cd = float(prm("cooldown", 1.4))
	go(&"recover")
