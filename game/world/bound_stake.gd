class_name BoundStake
extends Node2D


signal freed(stake: BoundStake)
signal drowned(stake: BoundStake)

const HOLD := 1.0
const NEAR := 1.5 * 32.0
const STILL := 8.0
const RUN_TIME := 2.6
const RUN_SPEED := 70.0

var left := 3
var state := "bound"
var home := Vector2.ZERO
var _hold := 0.0
var _sprite: Sprite2D
var _label: Label


func setup(p_left: int, p_home: Vector2) -> void:
	left = p_left
	home = p_home
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite = Sprite2D.new()
	_sprite.centered = false
	add_child(_sprite)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 9)
	_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_label.add_theme_constant_override("outline_size", 3)
	_label.position = Vector2(-40, -62)
	_label.size = Vector2(80, 12)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_label)
	_refresh()


func _tex(n: String) -> void:
	_sprite.texture = load("res://assets/quest/%s.png" % n)
	var sz := _sprite.texture.get_size()
	_sprite.offset = Vector2( - sz.x * 0.5, - sz.y + 4.0)


func _refresh() -> void:
	match state:
		"bound":
			_tex("stake_bound")
			_label.text = "还能撑 %d 次涨潮" % left
			_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5) if left > 1 else Color(1.0, 0.45, 0.35))
		"freed":
			_tex("stake_freed")
			_label.text = ""
		"drowned":
			_tex("stake_drowned")
			_label.text = ""
	queue_redraw()


func tick(delta: float, player: Player) -> void:
	if state != "bound":
		return
	var near := player != null and not player.dead and player.global_position.distance_to(global_position) < NEAR\
	and player.velocity.length() < STILL
	var before := _hold
	_hold = _hold + delta if near else 0.0
	if _hold >= HOLD:
		_free()
	elif before != _hold:
		queue_redraw()


func interrupt() -> void:
	if _hold > 0.0:
		_hold = 0.0
		queue_redraw()


func flood() -> void:
	if state != "bound":
		return
	left -= 1
	if left <= 0:
		state = "drowned"
		_hold = 0.0
		drowned.emit(self)
	_refresh()


func _free() -> void:
	state = "freed"
	_hold = 0.0
	_refresh()
	_run_home()
	freed.emit(self)


func _run_home() -> void:
	var at := AtlasTexture.new()
	at.atlas = load("res://assets/quest/stake_bound.png")
	at.region = Rect2(5, 2, 14, 26)
	var s := Sprite2D.new()
	s.texture = at
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = global_position + Vector2(0, -16)
	get_parent().add_child(s)
	var dir := (home - global_position).normalized() if home.distance_to(global_position) > 1.0 else Vector2.LEFT
	s.flip_h = dir.x < 0.0
	var tw := s.create_tween()
	tw.set_parallel(true)
	tw.tween_property(s, "position", s.position + dir * RUN_SPEED * RUN_TIME, RUN_TIME)
	tw.tween_property(s, "modulate:a", 0.0, RUN_TIME).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(s.queue_free)


func _draw() -> void:
	if state == "bound" and _hold > 0.0:
		draw_arc(Vector2(0, -52), 7.0, - PI * 0.5, - PI * 0.5 + TAU * _hold / HOLD, 20, Color(1.0, 0.9, 0.55), 2.0)
