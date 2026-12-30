class_name Ferry
extends Node2D


const DOCK := 3.0
const SPEED := 2.4
const BOARD := 0.9
const NEAR := 24.0
const TEX := "res://assets/quest/ferry.png"

var player: Player
var a := Vector2.ZERO
var b := Vector2.ZERO
var land_a := Vector2.ZERO
var land_b := Vector2.ZERO
var _at_a := true
var _moving := false
var _t := 0.0
var _rider: Player
var _away := true
var _sprite: Sprite2D


func setup(pa: Vector2, pb: Vector2, la: Vector2, lb: Vector2) -> void:
	a = pa
	b = pb
	land_a = la
	land_b = lb
	position = a


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = load(TEX)
	_sprite.centered = false
	_sprite.offset = Vector2( - roundf(_sprite.texture.get_width() * 0.5), - _sprite.texture.get_height() + 6)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)


func seat() -> Vector2:
	var bow := -1.0 if _sprite != null and _sprite.flip_h else 1.0
	return global_position + Vector2(6.0 * bow, -3)


func carrying(p: Player) -> bool:
	return _rider == p


func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	if _rider == null and player.global_position.distance_to(global_position) > NEAR * MapGrid.TILE:
		return
	if _rider != null and _rider.dead:
		_drop(land_a if global_position.distance_to(land_a) < global_position.distance_to(land_b) else land_b)
	var land := land_a if _at_a else land_b
	if not _moving:
		_t += delta
		_bob(delta)
		if _rider == null and not player.dead and player.riding == null:
			var d := player.global_position.distance_to(land.lerp(global_position, 0.5))
			if d > BOARD * MapGrid.TILE * 2.0:
				_away = true
			elif _away and d <= BOARD * MapGrid.TILE:
				_board()
		if _t >= DOCK:
			_t = 0.0
			_moving = true
			_at_a = not _at_a
			if _rider != null:
				SceneFeedback.of(self).play(&"water_splash", -10.0, 0.1)
		return
	var to := a if _at_a else b
	var step := SPEED * MapGrid.TILE * delta
	var dv := to - global_position
	if dv.length() <= step:
		global_position = to
		_moving = false
		_t = 0.0
		if _rider != null:
			_drop(land_a if _at_a else land_b)
	else:
		global_position += dv.normalized() * step
		_sprite.flip_h = dv.x < 0.0
		_bob(delta)


func _bob(_delta: float) -> void:
	_sprite.position.y = roundf(sin(Time.get_ticks_msec() * 0.003) * 1.0)


func _board() -> void:
	_rider = player
	_away = false
	player.board(self)
	SceneFeedback.of(self).play(&"water_splash", -8.0, 0.1)
	FxLib.splash(SceneFeedback.of(self), global_position, 0.8)


func _drop(at: Vector2) -> void:
	var p := _rider
	_rider = null
	if is_instance_valid(p):
		p.unboard(at)
	FxLib.splash(SceneFeedback.of(self), at, 0.6)
