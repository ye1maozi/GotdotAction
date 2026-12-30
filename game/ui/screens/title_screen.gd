class_name TitleScreen
extends Control


signal start_pressed

const VERSION := "PC  ·  本地存档"
const HEALTH := "抵制不良游戏，拒绝盗版游戏。注意自我保护，谨防受骗上当。\n适度游戏益脑，沉迷游戏伤身。合理安排时间，享受健康生活。"

var _area: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_background()
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.06, 0.5)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var title := UiKit.label("暗黑之神", 44, Color("c8402e"))
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.0, 0.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 70
	title.offset_bottom = 130
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_area = VBoxContainer.new()
	_area.alignment = BoxContainer.ALIGNMENT_CENTER
	_area.add_theme_constant_override("separation", 8)
	_area.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_area.offset_top = 168
	_area.offset_bottom = 268
	add_child(_area)

	var health := UiKit.label(HEALTH, 10, UiKit.DIM)
	health.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	health.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	health.offset_top = -40
	health.offset_bottom = -6
	health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(health)

	var left := HBoxContainer.new()
	left.add_theme_constant_override("separation", 8)
	left.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	left.position = Vector2(10, 10)
	add_child(left)
	var ver := UiKit.label("Web · 浏览器存档" if OS.has_feature("web") else VERSION, 11, UiKit.DIM)
	ver.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	left.add_child(ver)

	_crash_row()
	_big("开始游戏", func(): start_pressed.emit())
	_line("WASD 移动    J 普攻    K L U I O 技能    空格 喝药", UiKit.TEXT)
	_line("F 交互    M 地图    B 背包    N 技能树    Esc 暂停", UiKit.DIM)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		start_pressed.emit()


func _line(text: String, color := UiKit.TEXT) -> void:
	var l := UiKit.label(text, 12, color)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_area.add_child(l)


func _big(text: String, on_press: Callable) -> void:
	var b := UiKit.button(text, 16, 200)
	b.custom_minimum_size.y = 42
	b.add_theme_color_override("font_color", Color("ffe2a0"))
	for k in ["normal", "hover"]:
		var gs := UiKit.nine("button_pressed", 6)
		gs.content_margin_left = 8
		gs.content_margin_right = 8
		b.add_theme_stylebox_override(k, gs)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect( func():
		SceneFeedback.of(self).play(&"ui_click", -10.0, 0.04)
		on_press.call())
	_area.add_child(b)


func _crash_row() -> void:
	var text := CrashTrail.last()
	if text == "":
		return
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var l := UiKit.label("上次游戏闪退了", 12, UiKit.GOLD)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	var cp := UiKit.button("复制报告", 11)
	cp.pressed.connect( func():
		DisplayServer.clipboard_set(text)
		l.text = "已复制，发给开发者"
		l.add_theme_color_override("font_color", UiKit.UP))
	row.add_child(cp)
	var close := UiKit.button("关掉", 11)
	close.pressed.connect( func():
		CrashTrail.forget_last()
		row.queue_free())
	row.add_child(close)
	_area.add_child(row)


func _build_background() -> void:
	var grid := MapGenerator.generate(&"town", 1)
	if grid == null:
		return
	var container := SubViewportContainer.new()
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.modulate = Color(0.55, 0.6, 0.85)
	add_child(container)
	var vp := SubViewport.new()
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	container.add_child(vp)
	var painter := MapPainter.new()
	vp.add_child(painter)
	var actors := Node2D.new()
	actors.y_sort_enabled = true
	vp.add_child(actors)
	var glows := Node2D.new()
	vp.add_child(glows)
	painter.paint(grid, actors, glows)
	var cam := Camera2D.new()
	cam.position = grid.waypoint_pos + Vector2(80, 40)
	vp.add_child(cam)
	cam.make_current()
