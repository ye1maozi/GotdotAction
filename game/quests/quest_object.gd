class_name QuestObject
extends Node2D


const RANGE := 26.0
const COLOR := Color(1.0, 0.5, 1.0)

var kind := ""
var used := false
var _t := 0.0
var _sprite: Sprite2D
var _used_tex: Texture2D
var _glow: SoftGlow


func _init(k: String) -> void:
	kind = k
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_to_group(&"quest_targets")


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/quest/%s.png" % kind)
	_sprite.centered = false
	var sz := _sprite.texture.get_size() if _sprite.texture != null else Vector2(32, 32)
	_sprite.offset = Vector2( - sz.x * 0.5, - sz.y + 4.0)
	_glow = SoftGlow.new()
	_glow.color = COLOR
	_glow.radius = 19.0
	_glow.squash = 0.45
	_glow.show_behind_parent = true
	add_child(_glow)
	move_child(_glow, 0)
	add_child(_sprite)
	var up := "res://assets/quest/%s_used.png" % kind
	if ResourceLoader.exists(up):
		_used_tex = load(up)


func set_look(tex_kind: String) -> void:
	var t := load("res://assets/quest/%s.png" % tex_kind) as Texture2D
	if t != null and _sprite != null:
		_sprite.texture = t


func use() -> void:
	used = true
	remove_from_group(&"quest_targets")
	_glow.visible = false
	if _used_tex != null:
		_sprite.texture = _used_tex
	queue_redraw()


func _process(delta: float) -> void:
	if used:
		return
	_t += delta
	_glow.strength = (0.3 + 0.15 * sin(_t * 4.0)) * 1.1
	_glow.queue_redraw()
