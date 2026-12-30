class_name TownNpc
extends Node2D


const WANDER := 40.0
const SPEED := 16.0
const IDLE := Vector2(1.5, 4.0)
const TALK_HOLD := 4.0
const RUN_SPEED := 64.0
const SIZE := Vector2(20, 30)

var id: StringName
var title := ""
var role := ""
var home := Vector2.ZERO
var base_home := Vector2.ZERO
var walk_speed := RUN_SPEED
var bubble := ""
var bubble_left := 0.0
var last_bark := ""
var grid: MapGrid
var still := false
var face_left := false

var _sprite: Sprite2D
var _target := Vector2.INF
var _wait := 0.0
var _walk_t := 0.0
var _rng := RandomNumberGenerator.new()
var _path := PackedVector2Array()
var _arrive := Callable()


func _init(npc_id: StringName, at: Vector2, map: MapGrid) -> void:
	id = npc_id
	home = at
	base_home = at
	grid = map
	position = at
	add_to_group(&"npcs")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.seed = hash([npc_id, "npc"])
	_wait = _rng.randf_range(0.0, IDLE.y)


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/placeholder/characters/npc_%s.png" % id)
	_sprite.centered = false
	_sprite.offset = Vector2(-16, -32)
	add_child(_sprite)
	if face_left:
		_face(-1.0)


func say(text: String) -> void:
	bubble = text
	last_bark = text
	bubble_left = clampf(1.6 + text.length() * 0.08, 2.0, 3.5)


func rect() -> Rect2:
	return Rect2(position - Vector2(SIZE.x * 0.5, SIZE.y), SIZE)


func go_to(to: Vector2, on_arrive := Callable()) -> void:
	_path = grid.find_path(position, to)
	if not _path.is_empty() and grid.walkable_at(to):
		_path[_path.size() - 1] = to
	_arrive = on_arrive
	_target = Vector2.INF
	if _path.is_empty():
		_arrived()


func _arrived() -> void:
	_path = PackedVector2Array()
	var cb := _arrive
	_arrive = Callable()
	_sprite.position.y = 0.0
	if cb.is_valid():
		cb.call()


func move_home(to: Vector2, sit: bool) -> void:
	home = to
	still = sit
	go_to(to)


func greet(from: Vector2) -> void:
	_target = Vector2.INF
	_wait = TALK_HOLD
	_face(from.x - position.x)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	if bubble_left > 0.0:
		bubble_left -= delta
	if not _path.is_empty():
		var to := _path[0] - position
		if to.length() <= walk_speed * delta:
			position = _path[0]
			_path.remove_at(0)
			if _path.is_empty():
				_arrived()
		else:
			position += to.normalized() * walk_speed * delta
			_face(to.x)
			_walk_t += delta * 1.6
			_sprite.position.y = - absf(sin(_walk_t * 8.0))
		queue_redraw()
		return
	if still:
		_target = Vector2.INF
		_sprite.position.y = 0.0
		queue_redraw()
		return
	if _target == Vector2.INF:
		_sprite.position.y = 0.0
		_wait -= delta
		if _wait <= 0.0 and position.distance_to(home) > WANDER * 1.5:
			go_to(home)
		elif _wait <= 0.0:
			_target = _pick()
			if _target == Vector2.INF:
				_wait = IDLE.x
		elif _rng.randf() < delta * 0.15:
			_face( - _sprite.scale.x)
	else:
		var to := _target - position
		if to.length() <= SPEED * delta:
			position = _target
			_target = Vector2.INF
			_wait = _rng.randf_range(IDLE.x, IDLE.y)
		else:
			position += to.normalized() * SPEED * delta
			_face(to.x)
			_walk_t += delta
			_sprite.position.y = - absf(sin(_walk_t * 8.0))
	queue_redraw()


func _pick() -> Vector2:
	for i in 8:
		var a := _rng.randf() * TAU
		var p := home + Vector2(cos(a), sin(a) * 0.6) * _rng.randf_range(WANDER * 0.3, WANDER)
		var ok := true
		var steps := int(position.distance_to(p) / (MapGrid.TILE * 0.5)) + 1
		for k in steps + 1:
			if not grid.walkable_at(position.lerp(p, float(k) / steps)):
				ok = false
				break
		if ok:
			return p.round()
	return Vector2.INF


func _face(dx: float) -> void:
	if absf(dx) > 0.5:
		_sprite.scale.x = signf(dx)
		_sprite.offset.x = -16.0


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.3))
