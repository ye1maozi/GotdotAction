extends RefCounted

# Implement cost policy, animation cleanup and hit logic in the game.
func cooldown_factor() -> float:
	return 1.0


func affordable() -> bool:
	return true


func spend(_cost: float) -> void:
	pass


func finish() -> void:
	if not active:
		return
	active = false
	recovering = false
	move_velocity = Vector2.ZERO
	_reset_pose()
	_end()


func _reset_pose() -> void:
	pass


enum Aim{TAP, POINT, DIRECTION, HOLD}

var id := ""
var display_name := ""
var short_name := ""
var aim := Aim.TAP
var cooldown := 0.0
var cd_left := 0.0
var resource_cost := 0.0
var glow_ready := false
var move_velocity := Vector2.ZERO
var active := false
var recovering := false
var time := 0.0
var reuse_left := 0.0


func current_cooldown() -> float:
	return cooldown


func total_cooldown() -> float:
	return current_cooldown() * cooldown_factor()


func can_use() -> bool:
	return cd_left <= 0.0 and affordable()


func free_cast() -> bool:
	return aim != Aim.HOLD and current_cooldown() <= 0.0


func reuse_blocked() -> bool:
	return reuse_left > 0.001


func full_time() -> float:
	return 0.0


func cooldown_ratio() -> float:
	var total := total_cooldown()
	return cd_left / total if total > 0.0 else 0.0


func tick_cooldown(delta: float) -> void:
	cd_left = maxf(cd_left - delta, 0.0)
	reuse_left = maxf(reuse_left - delta, 0.0)


func begin(aim_vec: Variant) -> void:
	active = true
	recovering = false
	time = 0.0
	move_velocity = Vector2.ZERO
	cd_left = total_cooldown()
	spend(resource_cost)
	_begin(aim_vec)
	reuse_left = full_time() if free_cast() else 0.0


func update(delta: float) -> void:
	time += delta
	_update(delta)


func steering() -> bool:
	return move_velocity != Vector2.ZERO


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return {}


static func shape_ring(at: Vector2, r: float) -> Dictionary:
	return {"kind": "ring", "at": at, "r": r}


static func shape_self(r: float) -> Dictionary:
	return {"kind": "self", "r": r}


static func shape_cone(dir: Vector2, r: float, half: float) -> Dictionary:
	return {"kind": "cone", "dir": dir, "r": r, "half": half}


static func shape_lane(dirs: Array, length: float, w: float) -> Dictionary:
	return {"kind": "lane", "dirs": dirs, "len": length, "w": w}


func is_self_centered() -> bool:
	return aim == Aim.TAP and String(aim_shape(null).get("kind", "")) == "self"


func aims_by_drag() -> bool:
	return false


static func drag_dir(aim_vec: Variant) -> Vector2:
	if aim_vec is Vector2 and (aim_vec as Vector2).length() > 0.1:
		return (aim_vec as Vector2).normalized()
	return Vector2.ZERO


func _begin(_aim_vec: Variant) -> void:
	pass


func _update(_delta: float) -> void:
	pass


func _end() -> void:
	pass
