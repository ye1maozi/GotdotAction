@tool
class_name BlockMarker
extends Marker2D


const COLORS := {
	&"Spawn": Color(0.9, 0.2, 0.2), &"Elite": Color(1.0, 0.75, 0.2), &"Chest": Color(0.95, 0.85, 0.3),
	&"Waypoint": Color(0.4, 0.7, 1.0), &"Exit": Color(0.3, 1.0, 0.5), &"Quest": Color(1.0, 0.5, 1.0),
	&"Boss": Color(1.0, 0.1, 0.4), &"Deco": Color(0.6, 0.6, 0.6), &"Prop": Color(0.8, 0.6, 0.4),
}

@export var type: StringName = &"Spawn":
	set(v):
		type = v
		queue_redraw()
@export var arg := "":
	set(v):
		arg = v
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var c: Color = COLORS.get(type, Color.WHITE)
	draw_rect(Rect2(-10, -10, 20, 20), Color(c, 0.35))
	draw_rect(Rect2(-10, -10, 20, 20), c, false, 1.0)
	var label := String(type).left(2) if arg == "" else arg.left(6)
	draw_string(ThemeDB.fallback_font, Vector2(-9, 4), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
