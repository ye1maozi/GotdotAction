extends Monster


var lord: Node


func _setup() -> void:
	revivable = false
	knockback_resist = 1.0
	head_bar = true
	walks = false
	collision_mask = 0


func _modify_incoming(_amount: float, _from: Vector2) -> float:
	return max_life / float(prm("hits", 4)) + 0.01


func _think(_delta: float, _p: Actor) -> Vector2:
	return Vector2.ZERO


func _on_died() -> void:
	if is_instance_valid(lord) and not lord.dead:
		lord.chain_broken()
	super._on_died()
