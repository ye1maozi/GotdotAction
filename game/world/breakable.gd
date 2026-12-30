class_name Breakable
extends Node2D


signal opened(b: Breakable, dir: Vector2)

const SHAKE_TIME := 0.18

var kind: StringName
var def: Dictionary
var radius := 10.0
var done := false
var fade := false
var flip := false

var _tex: Texture2D
var _tex_open: Texture2D
var _sprite: Sprite2D
var _hits := 1
var _shake := 0.0


func _init(k: StringName, e: Dictionary, open_e: Dictionary) -> void:
	kind = k
	def = BreakableDefs.get_def(k)
	_hits = int(def.get("hits", 1))
	_tex = load(e.path)
	if not open_e.is_empty():
		_tex_open = load(open_e.path)
	var bw := int(e.get("base", [1, 1])[0])
	radius = 9.0 + (bw - 1) * 14.0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	if fade:
		var tall := MapProps.PropSprite.new()
		tall.fade = true
		tall.half_w = _tex.get_width() * 0.5
		tall.height = _tex.get_height()
		_sprite = tall
	else:
		_sprite = Sprite2D.new()
	_sprite.texture = _tex
	_sprite.centered = false
	_sprite.offset = _origin(_tex)
	if flip:
		_sprite.flip_h = true
		_sprite.offset.x = - _tex.get_width() - _sprite.offset.x
	add_child(_sprite)
	set_process(false)


static func _origin(tex: Texture2D) -> Vector2:
	return Vector2( - roundf(tex.get_width() * 0.5), - tex.get_height())


func special() -> bool:
	return def.get("special", false)


func hit(dir: Vector2) -> bool:
	if done:
		return false
	_hits -= 1
	_shake = SHAKE_TIME
	set_process(true)
	_sprite.modulate = Color(2.2, 2.2, 2.2, _sprite.modulate.a)
	SceneFeedback.of(self).play(&"hit_light", -6.0, 0.15)
	FxLib.dust(SceneFeedback.of(self), global_position + Vector2(0, -4), 3, 6.0, dir * 20.0)
	if _hits > 0:
		return false
	done = true
	var combat := Combat.of(self)
	var room := combat.streamed_map.level_at(global_position) if combat.streamed_map != null else null
	var grid := room.grid if room != null else combat.map
	if grid != null:
		grid.remove_breakable(self)
	if special():
		_sprite.texture = _tex_open if _tex_open != null else _tex
		_sprite.offset = _origin(_sprite.texture)
		SceneFeedback.of(self).play(&"body_thud", -2.0, 0.1)
		FxLib.dust_ring(SceneFeedback.of(self), global_position, 8, radius + 6.0, 40.0)
	else:
		SceneFeedback.of(self).play(&"kill_shatter", -4.0, 0.15)
		FxShards.burst_texture(SceneFeedback.of(self), _tex, global_position, _origin(_tex), -1.0 if flip else 1.0, 0.0, dir, 0.8)
		_sprite.visible = false
		get_tree().create_timer(1.0).timeout.connect(queue_free)
	opened.emit(self, dir)
	return true


func _process(delta: float) -> void:
	_shake = maxf(_shake - delta, 0.0)
	var k := _shake / SHAKE_TIME
	_sprite.position.x = roundf(sin(_shake * 90.0) * 2.0 * k)
	var c := Color(1, 1, 1).lerp(Color(2.2, 2.2, 2.2), k * k)
	_sprite.modulate = Color(c.r, c.g, c.b, _sprite.modulate.a)
	if _shake <= 0.0:
		set_process(false)
