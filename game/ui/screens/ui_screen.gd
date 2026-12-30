class_name UiScreen
extends Control

@onready var _session := Combat.session_of(self)


signal closed

const MARGIN := 6.0

var title := ""
var show_gold := true
var top_bar: HBoxContainer
var tabs_box: HBoxContainer
var actions_box: HBoxContainer
var gold_label: Label
var body: Control
var panel: PanelContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SceneFeedback.of(self).play(&"ui_open", -8.0, 0.04)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := UiKit.dim(0.55)
	bg.gui_input.connect( func(e): if e is InputEventMouseButton and e.pressed: close())
	add_child(bg)
	panel = UiKit.panel()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in [SIDE_LEFT, SIDE_TOP]:
		panel.set_offset(side, MARGIN)
	for side in [SIDE_RIGHT, SIDE_BOTTOM]:
		panel.set_offset(side, - MARGIN)
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)
	top_bar = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	v.add_child(top_bar)
	top_bar.add_child(UiKit.label(title, 14, UiKit.GOLD))
	tabs_box = HBoxContainer.new()
	tabs_box.add_theme_constant_override("separation", 6)
	top_bar.add_child(tabs_box)
	top_bar.add_child(UiKit.spacer())
	actions_box = HBoxContainer.new()
	actions_box.add_theme_constant_override("separation", 4)
	top_bar.add_child(actions_box)
	gold_label = UiKit.label("", 12, UiKit.GOLD)
	gold_label.visible = show_gold
	top_bar.add_child(gold_label)
	var x := UiKit.button("×", 12)
	x.pressed.connect(close)
	top_bar.add_child(x)
	v.add_child(UiKit.rule())
	body = MarginContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(body)
	refresh_gold()
	_build()


func _build() -> void:
	pass


func close() -> void:
	SceneFeedback.of(self).play(&"ui_close", -8.0, 0.04)
	closed.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func refresh_gold() -> void:
	gold_label.text = "金币 " + UiKit.gold_text(int(_session.hero.get("gold", 0)))


const ERROR_WORDS := ["不够", "满了", "先解锁", "需求", "没有", "已经是", "是空的", "级解锁"]


func flash(text: String) -> void:
	if ERROR_WORDS.any( func(w): return w in text):
		SceneFeedback.of(self).play(&"ui_error", -6.0, 0.0)
	UiKit.flash(self, text)


static func column(ratio: float, sep := 6) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.add_theme_constant_override("separation", sep)
	return c


static func scroll_list(sep := 4) -> Array:
	var sc := DragScroll.new()
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", sep)
	sc.add_child(v)
	return [sc, v]


static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()


func popup(text: String, min_w := 280.0) -> VBoxContainer:
	var root := UiKit.dim(0.45)
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	root.gui_input.connect( func(e): if e is InputEventMouseButton and e.pressed: root.queue_free())
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)
	var p := UiKit.panel(Vector2(min_w, 0))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	v.add_child(UiKit.label(text, 13, UiKit.GOLD))
	add_child(root)
	v.set_meta("root", root)
	return v


static func close_popup(v: Control) -> void:
	(v.get_meta("root") as Node).queue_free()
