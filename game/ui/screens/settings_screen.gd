class_name SettingsScreen
extends UiScreen


const PAGES := GameOptions.PAGES
@onready var _controls := SceneFeedback.of(self).controls

var _page := "操作"
var _list: VBoxContainer
var _cats: VBoxContainer
var _preview: Preview


func _init() -> void:
	title = "设置"
	show_gold = false


func _build() -> void:
	tabs_box.add_child(UiKit.label("改动立即生效", 11, UiKit.DIM))
	var reset := UiKit.button("恢复本页默认", 11)
	reset.pressed.connect( func():
		UiKit.confirm(self, "把「%s」页的设置恢复成默认？" % _page, _reset_page, "恢复"))
	actions_box.add_child(reset)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	_cats = column(22, 3)
	row.add_child(_cats)
	var sl := scroll_list(6)
	sl[0].size_flags_stretch_ratio = 78
	row.add_child(sl[0])
	_list = sl[1]
	_refresh()


func value(key: String) -> int:
	return _session.options.value(key)


func _refresh() -> void:
	UiScreen.clear(_cats)
	for name in PAGES:
		var b := UiKit.button(("→ " if name == _page else "") + name, 12)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.button_pressed = name == _page
		b.pressed.connect( func():
			_page = name
			_refresh())
		_cats.add_child(b)
	UiScreen.clear(_list)
	_preview = null
	if _page == "关于":
		_list.add_child(UiKit.label("暗黑之神 · 桌面离线版", 14, UiKit.GOLD))
		_list.add_child(UiKit.label("WASD / 方向键 移动     J 普攻     空格 喝药", 12))
		_list.add_child(UiKit.label("K、L、U、I、O 释放对应技能", 12))
		_list.add_child(UiKit.label("存档保存在本机，不连接云端。", 12, UiKit.DIM))
		_crash_rows()
		return
	for e in PAGES[_page]:
		_list.add_child(_row(e))
	if _page == "操作":
		_list.add_child(UiKit.rule("按键预览"))
		_preview = Preview.new()
		_list.add_child(_preview)


func _row(e: Array) -> Control:
	var key: String = e[0]
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var name := UiKit.label(e[1], 12, UiKit.DIM if e[2] == "note" else UiKit.TEXT)
	name.custom_minimum_size = Vector2(130, 0)
	h.add_child(name)
	match e[2]:
		"slider":
			var s := HSlider.new()
			s.min_value = e[4][0]
			s.max_value = e[4][1]
			s.step = 5
			s.value = value(key)
			s.custom_minimum_size = Vector2(150, 16)
			s.focus_mode = Control.FOCUS_NONE
			UiKit.style_slider(s)
			var v := UiKit.label("%d%%" % value(key), 12)
			s.value_changed.connect( func(x):
				v.text = "%d%%" % int(x)
				_change(key, int(x)))
			h.add_child(s)
			h.add_child(v)
		"seg":
			h.add_child(UiKit.tabs(e[4], value(key), func(i): _change(key, i), 11))
		"fixed":
			h.add_child(UiKit.label("【锁】" + String(e[4]), 12, UiKit.DIM))
		"button":
			name.text = ""
			var b := UiKit.button(e[1], 12)
			b.pressed.connect( func(): _button(key))
			h.add_child(b)
			if key == "edit_layout":
				h.add_child(UiKit.label("拖动摇杆和技能键" + ("（已自定义）" if _controls.is_custom() else ""), 11, UiKit.DIM))
	return h


func _crash_rows() -> void:
	var text := CrashTrail.last()
	if text == "":
		return
	_list.add_child(UiKit.rule())
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.add_child(UiKit.label("上次闪退的记录", 12))
	var cp := UiKit.button("复制", 11)
	cp.pressed.connect( func():
		DisplayServer.clipboard_set(text)
		flash("已复制，发给开发者"))
	h.add_child(cp)
	var del := UiKit.button("删掉", 11)
	del.pressed.connect( func():
		CrashTrail.forget_last()
		_refresh())
	h.add_child(del)
	_list.add_child(h)


func _button(key: String) -> void:
	match key:
		"reset_tips":
			UiKit.confirm(self, "重置所有新手提示？之后会重新出现。", func(): Tips.reset(_session);_session.save();flash("提示已重置"), "重置")
		"edit_layout":
			var ed := ButtonLayoutEditor.new()
			ed.closed.connect(_refresh)
			add_child(ed)


func _change(key: String, v: int) -> void:
	_session.options.preferences[key] = v
	_apply(key, v)
	save_all()
	if _preview != null:
		_preview.queue_redraw()


func auto_pickup_on() -> bool:
	return _session.options.auto_pickup_on()


func pickup_wants(it: Dictionary, char_level: int) -> bool:
	return _session.options.pickup_wants(it, char_level)


func pickup_lock_on() -> bool:
	return _session.options.pickup_lock_on()


func load_all() -> void:
	_session.options.load_all()


func save_all() -> void:
	_session.options.save_all()


func vibrate(ms: int) -> void:
	_session.options.vibrate(ms)


func _apply(key: String, v: int) -> void:
	_session.options._apply(key, v)


func _bus_volume(bus: String, v: int) -> void:
	_session.options._bus_volume(bus, v)


func _reset_page() -> void:
	for e in PAGES[_page]:
		if e[2] in ["slider", "seg"]:
			_session.options.preferences.erase(e[0])
			_apply(e[0], int(e[3]))
	save_all()
	if _page == "操作":
		_controls.reset()
	_refresh()


class Preview extends Control:
	@onready var _controls := SceneFeedback.of(self).controls

	func _init() -> void:
		custom_minimum_size = Vector2(300, 0)
		size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

	func _ready() -> void:
		var vs := get_viewport_rect().size
		custom_minimum_size.y = roundf(300.0 * vs.y / vs.x)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r.grow(-2.0), Color(0.12, 0.1, 0.08))
		draw_style_box(UiKit.frame_box(), r)
		var vs := get_viewport_rect().size
		var k := size.x / vs.x
		var a := _controls.options.value("button_alpha") / 100.0
		var col := Color(0.9, 0.85, 0.75, a)
		for id in ButtonLayout.MOVABLE:
			var p := _controls.center(id, vs) * k
			var rr := _controls.radius(id) * k
			draw_arc(p, rr, 0, TAU, 32, col, 2.0 if id == &"attack" else 1.5)
			if id == &"stick":
				draw_circle(p, rr * 0.42, col)
		draw_arc(_controls.center(&"potion", vs) * k, _controls.radius(&"potion") * k, 0, TAU, 24, Color(0.9, 0.3, 0.25, a), 1.5)
