extends Monster


const MAX_TIME := 6.0

var _t := 0.0


func _setup() -> void:
	revivable = false
	knockback_resist = 1.0
	head_bar = true
	walks = false
	collision_layer = 0
	collision_mask = 0
	_t = 0.0


func _modify_incoming(_amount: float, _from: Vector2) -> float:
	return max_life / float(prm("hits", 3)) + 0.01


func _think(delta: float, p: Actor) -> Vector2:
	_t += delta
	if p == null:
		queue_free()
		return Vector2.ZERO
	if p is Player:
		(p as Player).caged = true
	if _t >= MAX_TIME:
		take_damage(max_life * 10.0, false, global_position)
	return Vector2.ZERO


func _after_move(_delta: float) -> void:
	var p := _player()
	if p != null and not dead:
		global_position = p.global_position + Vector2(0, 1)


func _release() -> void:
	var p := combat.player
	if p is Player:
		(p as Player).caged = false


func _on_died() -> void:
	_release()
	super._on_died()


func _exit_tree() -> void:
	_release()
	super._exit_tree()
