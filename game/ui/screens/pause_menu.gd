class_name PauseMenu
extends Control

@onready var _session := Combat.session_of(self)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		resumed.emit()


signal resumed
signal settings_requested
signal to_char_select
signal quit_game

var region_title := ""
var session_time := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(UiKit.dim(0.55))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var p := UiKit.panel(Vector2(240, 0))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	p.add_child(v)
	var c := _session.hero
	for l in [
		UiKit.label("已暂停", 15, UiKit.GOLD),
		UiKit.label("%s · %s Lv %d · %s" % [c.get("name", ""), ClassDefs.display_name(_session.class_id()), int(c.get("level", 1)), _session.tier_name()], 11),
		UiKit.label("%s · 本次 %d 分钟" % [region_title, int(session_time / 60.0)], 11, UiKit.DIM),
	]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var resume := UiKit.button("继续", 13)
	resume.pressed.connect( func(): resumed.emit())
	var settings := UiKit.button("设置", 13)
	settings.pressed.connect( func(): settings_requested.emit())
	var back := UiKit.button("回到角色选择", 13)
	back.pressed.connect( func():

		UiKit.confirm(self, """等级、装备、任务和传送点都会保存。
这张地图的怪会重新刷，下次从「%s」出发。""" %String(RegionDefs.get_def(RegionDefs.load_town(c)).title),
			func(): to_char_select.emit(), "回到角色选择"))
	var quit := UiKit.button("退出游戏", 13)
	quit.pressed.connect( func(): quit_game.emit())
	for b in [resume, settings, back, quit]:
		v.add_child(b)
