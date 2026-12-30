extends Boss


const SWEEP_RANGE := 82.0
const SWEEP_HALF := PI / 3.0
const SWEEP_WARN := 0.85
const SWEEP_COOLDOWN := 3.0
const GRAVE_SHOCK_RADIUS := 60.0
const SHOCK_WARN := 1.25
const SHOCK_COOLDOWN := 8.0
const SHOCK_RECOVERY := 1.7
const RAISE_WARN := 1.35
const RAISE_AT := 0.55

var _sweep_left := 0.0
var _shock_left := 0.0
var _dir := Vector2.DOWN
var _shock_at := Vector2.ZERO
var _raised := false
var _graves: Array[Vector2] = []


func _setup() -> void:
	_sweep_left = 0.6
	_shock_left = 3.0
	_raised = false
	_graves.clear()


func _think(delta: float, p: Actor) -> Vector2:
	if not player_in_arena() and state in [&"sweep", &"shock", &"raise", &"recover"]:
		clear_telegraphs()
		_reset_ai()
	return super._think(delta, p)


func _fight(delta: float, p: Actor) -> Vector2:
	_sweep_left -= delta
	_shock_left -= delta
	match state:
		&"sweep":
			if state_t >= SWEEP_WARN:
				part_swing(70.0)
				combat.feedback.play(&"skeleton_attack")
				FxLib.enemy_cleave(combat.feedback, global_position, _dir, SWEEP_RANGE, SWEEP_HALF)
				hit_cone(_dir, SWEEP_RANGE, SWEEP_HALF, 0.075)
				go(&"idle")
			return Vector2.ZERO
		&"shock":
			if state_t >= SHOCK_WARN:
				part_swing(70.0)
				combat.feedback.play(&"burrow_burst")
				FxLib.enemy_slam(combat.feedback, _shock_at, GRAVE_SHOCK_RADIUS)
				FxBoss.grave_burst(combat.feedback, _shock_at, GRAVE_SHOCK_RADIUS)
				hit_circle(_shock_at, GRAVE_SHOCK_RADIUS, 0.13)
				apply_vulnerable(0.35, SHOCK_RECOVERY)
				anim.pose_lean = 4.0
				go(&"recover")
			return Vector2.ZERO
		&"raise":
			if state_t >= RAISE_WARN:
				combat.feedback.play(&"revive")
				for grave in _graves:
					call_minion(&"skeleton", grave, 2)
				_raised = true
				anim.pose_lean = 0.0
				go(&"idle")
			return Vector2.ZERO
		&"recover":
			if state_t >= SHOCK_RECOVERY:
				anim.pose_lean = 0.0
				go(&"idle")
			return Vector2.ZERO
	if not _raised and life <= max_life * RAISE_AT:
		_begin_raise()
		return Vector2.ZERO
	if _shock_left <= 0.0:
		_shock_left = SHOCK_COOLDOWN
		_shock_at = p.global_position
		telegraph_circle(_shock_at, GRAVE_SHOCK_RADIUS, SHOCK_WARN)
		part_raise(SHOCK_WARN, -130.0)
		big_warning("shock")
		go(&"shock")
		return Vector2.ZERO
	if _sweep_left <= 0.0 and dist_to(p) <= SWEEP_RANGE - 14.0:
		_sweep_left = SWEEP_COOLDOWN
		_dir = global_position.direction_to(p.global_position)
		face(p.global_position)
		telegraph_cone(_dir, SWEEP_RANGE, SWEEP_HALF, SWEEP_WARN)
		part_raise(SWEEP_WARN)
		big_warning("sweep")
		go(&"sweep")
		return Vector2.ZERO
	return dir_to(p.global_position) * move_speed if dist_to(p) > 52.0 else Vector2.ZERO


func _begin_raise() -> void:
	_graves.assign([arena_point(PI, 0.35), arena_point(0.0, 0.35)])
	for grave in _graves:
		telegraph_circle(grave, 22.0, RAISE_WARN)
	combat.feedback.play(&"chant")
	part_raise(RAISE_WARN, -130.0)
	big_warning("raise")
	go(&"raise")


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	go(&"idle")
