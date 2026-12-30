class_name BellWorks
extends Node2D


const CELL := Vector2i(19, 19)
const KILN := Vector2i(23, 20)

var _actors: Node2D
var _frame: Sprite2D
var _bell: Sprite2D
var _kiln: Sprite2D
var _lit := false
var _t := 0.0


func setup(actors: Node2D) -> void:
	_actors = actors
	_frame = _sprite("bell_frame", MapGrid.center(CELL))
	_bell = _sprite("great_bell", MapGrid.center(CELL) + Vector2(0, -14))
	_bell.z_index = 1
	_kiln = _sprite("bell_kiln", MapGrid.center(KILN))
	refresh()


func _sprite(tex: String, at: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/quest/%s.png" % tex)
	s.centered = false
	s.offset = Vector2( - s.texture.get_width() * 0.5, - s.texture.get_height() + 4.0)
	s.position = at
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_actors.add_child(s)
	return s


func refresh() -> void:
	_frame.visible = Combat.session_of(self).quests.flag("bell_part_0")
	_kiln.visible = Combat.session_of(self).quests.flag("bell_part_1") and not Combat.session_of(self).quests.flag("bell_part_2")
	_bell.visible = Combat.session_of(self).quests.flag("bell_part_2")
	if _kiln.visible and not _lit:
		_lit = true
		LightSource.attach(_kiln, Color(1.0, 0.6, 0.28), 90.0, 0.8, 0.15, Vector2(0, -12))


func _process(delta: float) -> void:
	if not _bell.visible or not Combat.session_of(self).quests.done(&"walk_in"):
		return
	_t += delta
	_bell.rotation = sin(_t * 1.4) * 0.05
