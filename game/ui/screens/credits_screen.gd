class_name CreditsScreen
extends Control


signal finished

const SPEED := 10.0
const FAST := 6.0
const LINE_H := 26.0

var lines: Array = []

var _roll: VBoxContainer
var _fast := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.015, 0.04)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.gui_input.connect(_on_input)
	add_child(bg)
	_roll = VBoxContainer.new()
	_roll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_roll.alignment = BoxContainer.ALIGNMENT_CENTER
	_roll.add_theme_constant_override("separation", 6)
	add_child(_roll)
	for l: String in lines:
		var lb := UiKit.label(l, 13, UiKit.GOLD if l.begins_with("～") else UiKit.DIM)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.custom_minimum_size.y = LINE_H if l != "" else LINE_H * 0.6
		_roll.add_child(lb)
	var end := UiKit.button("结束", 11)
	end.anchor_left = 1.0
	end.anchor_right = 1.0
	end.offset_left = -72
	end.offset_right = -12
	end.offset_top = 8
	end.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	end.pressed.connect( func(): finished.emit())
	add_child(end)
	_roll.position = Vector2(0, get_viewport_rect().size.y)
	_roll.size.x = get_viewport_rect().size.x


func _on_input(e: InputEvent) -> void:
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		_fast = e.is_pressed()


func _process(delta: float) -> void:
	_roll.position.y -= SPEED * (FAST if _fast else 1.0) * delta
	if _roll.position.y + _roll.size.y < 0.0:
		finished.emit()
		set_process(false)
