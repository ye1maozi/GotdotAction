class_name HearthTown
extends Node2D


const PORTRAIT_AT := Vector2i(18, 9)
const SIGN_AT: Array[Vector2i] = [Vector2i(16, 21), Vector2i(21, 21), Vector2i(15, 19), Vector2i(22, 19)]
const RESCUED_AT: Array[Vector2i] = [Vector2i(15, 11), Vector2i(21, 10), Vector2i(16, 13), Vector2i(20, 14)]

var hud: Node
var _portrait: Sprite2D
var _signs: Array[Sprite2D] = []
var _rain: FrostOverlay


func setup(actors: Node2D, p_hud: Node) -> void:
	hud = p_hud
	_portrait = _sprite(actors, PORTRAIT_AT, false)
	for i in SIGN_AT.size():
		_signs.append(_sprite(actors, SIGN_AT[i], i % 2 == 1))
	var saved := Combat.session_of(self).quests.item_count("ice_saved") - (1 if Combat.session_of(self).quests.flag("ice_brother") else 0)
	for n in mini(saved, RESCUED_AT.size()):
		var s := _sprite(actors, RESCUED_AT[n], RESCUED_AT[n].x > 18)
		s.texture = load("res://assets/quest/rescued_%d.png" % n)
		_fit(s)
	if Combat.session_of(self).quests.done(&"the_dawn"):
		_rain = FrostOverlay.new()
		_rain.rain = true
		hud.add_child(_rain)
		hud.move_child(_rain, 0)
	refresh()


func refresh() -> void:
	var st := 0
	if Combat.session_of(self).quests.done(&"the_dawn"):
		st = 3
	elif Combat.session_of(self).quests.done(&"hunter_cabin"):
		st = 2
	elif Combat.session_of(self).quests.done(&"the_ledger"):
		st = 1
	_portrait.texture = load("res://assets/quest/portrait_%d.png" % st)
	_fit(_portrait)
	var given := Combat.session_of(self).quests.parts_given(&"signposts")
	for i in _signs.size():
		_signs[i].visible = i < given
		if _signs[i].texture == null:
			_signs[i].texture = load("res://assets/quest/town_signpost.png")
			_fit(_signs[i])


func _sprite(actors: Node2D, c: Vector2i, flip: bool) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.centered = false
	s.position = MapGrid.center(c)
	s.flip_h = flip
	actors.add_child(s)
	return s


func _fit(s: Sprite2D) -> void:
	if s.texture != null:
		s.offset = Vector2( - s.texture.get_width() * 0.5, - s.texture.get_height() + 4.0).round()


func _exit_tree() -> void:
	if is_instance_valid(_rain):
		_rain.queue_free()
