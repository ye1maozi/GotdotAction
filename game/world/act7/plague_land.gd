class_name PlagueLand
extends Node


const BUBBLE := preload("res://assets/tiles/plague_land/bubble.png")
const HAZE_ALPHA := 0.14


var hud: Node
var stage: Node2D
var overlay: ColorRect
var _water := PackedVector2Array()
var _near := PackedVector2Array()
var _near_at := 0
var _bub_t := 0.0
var _mist_t := 0.0
var _haze := 0.0
var _haze_to := 0.0


static func attach(p_stage: Node2D, p_hud: Node) -> PlagueLand:
	var l := PlagueLand.new()
	l.name = "PlagueLand"
	l.hud = p_hud
	l.stage = p_stage
	p_stage.add_child(l)
	return l


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		ctx.plague_land = self
	if _water.is_empty() and stage != null:
		var md = stage.get(&"map_data")
		var t := 32.0
		if md is Dictionary:
			t = float(md.get("tile", 32))
			for c: Array in md.get("water", []):
				_water.append(Vector2((float(c[0]) + 0.5) * t, (float(c[1]) + 0.5) * t))
	if overlay == null and is_instance_valid(hud):
		overlay = ColorRect.new()
		overlay.name = "PlagueHaze"
		overlay.color = Color(0.3, 0.75, 0.1, 0.0)
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		hud.add_child(overlay)
		hud.move_child(overlay, 0)


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.plague_land == self:
		ctx.plague_land = null
	if is_instance_valid(overlay):
		overlay.queue_free()
	overlay = null


func haze(k: float) -> void:
	_haze_to = clampf(k, 0.0, 1.0)


func _process(delta: float) -> void:
	if _haze != _haze_to:
		_haze = move_toward(_haze, _haze_to, delta * (2.5 if _haze_to > _haze else 1.2))
		if is_instance_valid(overlay):
			overlay.color.a = HAZE_ALPHA * _haze
	if _water.is_empty():
		return
	var p := Combat.of(self).player
	if p == null:
		return
	_bub_t -= delta
	if _bub_t <= 0.0:
		_bub_t = 0.09
		var at := _water_on_screen(p.global_position)
		if at != Vector2.INF:
			var s := FxArt.sheet(SceneFeedback.of(self), BUBBLE, 4, at + Vector2(randf_range(-12.0, 12.0), randf_range(-12.0, 12.0)), true, randf_range(5.0, 8.0), false)
			s.flip_x = randf() < 0.5
	_mist_t -= delta
	if _mist_t <= 0.0:
		_mist_t = randf_range(0.8, 1.6)
		var at := _water_on_screen(p.global_position)
		if at != Vector2.INF and FxAtmos.spare(SceneFeedback.of(self)):
			FxAtmos.mist(SceneFeedback.of(self), at, 16.0, 2, FxAtmos.HAZE["toxic"], 0.4, 2.4)


func _water_on_screen(center: Vector2) -> Vector2:
	var now := Time.get_ticks_msec()
	if now >= _near_at:
		_near_at = now + 500
		_near.clear()
		for w in _water:
			var d := w - center
			if absf(d.x) < Monster.SCREEN_HALF.x and absf(d.y) < Monster.SCREEN_HALF.y:
				_near.append(w)
	if _near.is_empty():
		return Vector2.INF
	return _near[randi() % _near.size()]
