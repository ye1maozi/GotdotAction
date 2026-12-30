class_name UiKit


const BG := Color("0e0a09")
const PANEL := Color(0.09, 0.07, 0.06, 0.94)
const BORDER := Color("5a3a2a")
const TEXT := Color("d8ccb0")
const DIM := Color("8a7f6c")
const RED := Color("c0473a")
const GOLD := Color("d8b060")
const BLUE := Color("6ab0e8")
const GREEN := Color("60c060")
const UP := Color("70d070")
const DOWN := Color("e06050")


const QUALITY := [Color("d8d4cc"), Color("5ad25a"), Color("4a94f0"), Color("ff9a2e"), Color("b066f0")]
const QUALITY_RED := Color("e04848")

const DIR := "res://assets/ui/gothic/"
const PANEL_MARGIN := 12
const PANEL_CONTENT := 10
const CORNER_OUT := 5
static var _tex_cache := {}
static var _style_cache := {}


static func tex(name: String) -> Texture2D:
	if not _tex_cache.has(name):
		_tex_cache[name] = load(DIR + name + ".png")
	return _tex_cache[name]


static func nine(name: String, margin: int, content := -1) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex(name)
	s.set_texture_margin_all(margin)
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.set_content_margin_all(content if content >= 0 else margin + 1)
	return s


static func nine_cached(name: String, margin: int) -> StyleBoxTexture:
	var key := "%s/%d" % [name, margin]
	if not _style_cache.has(key):
		_style_cache[key] = nine(name, margin)
	return _style_cache[key]


static func box(bg := PANEL, border := BORDER, width := 1, radius := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(8)
	return s


static func panel(min_size := Vector2.ZERO) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_box())
	p.custom_minimum_size = min_size
	p.draw.connect( func(): draw_corners(p))
	return p


static func panel_box() -> StyleBoxTexture:
	return nine("panel", PANEL_MARGIN, PANEL_CONTENT)


static func draw_corners(c: Control) -> void:
	var t := tex("corner")
	var o := float(CORNER_OUT)
	for k in 4:
		var sx := -1.0 if k % 2 == 1 else 1.0
		var sy := -1.0 if k >= 2 else 1.0
		var pos := Vector2(c.size.x + o if sx < 0.0 else - o, c.size.y + o if sy < 0.0 else - o)
		c.draw_set_transform(pos, 0.0, Vector2(sx, sy))
		c.draw_texture(t, Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO)


static func inset(min_size := Vector2.ZERO) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", nine("inset", 4, 6))
	p.custom_minimum_size = min_size
	return p


static func label(text: String, size := 12, color := TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func button(text: String, size := 12, min_w := 0.0) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect( func(): SceneFeedback.of(b).play(&"ui_click", -10.0, 0.04))

	b.pressed.connect( func(): CrashTrail.note("点「%s」" % b.text.left(20)))
	b.custom_minimum_size = Vector2(min_w, 0)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(DIM, 0.6))
	b.add_theme_color_override("font_pressed_color", Color("ffe08a"))
	b.add_theme_color_override("font_hover_pressed_color", Color("ffe08a"))
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	b.add_theme_constant_override("outline_size", 3)

	for k in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var tex: String = {"normal": "button", "hover": "button_hover", "pressed": "button_pressed",
			"hover_pressed": "button_pressed", "disabled": "button_disabled"}[k]
		var s := nine(tex, 6)
		s.content_margin_left = 8
		s.content_margin_right = 8
		s.content_margin_top = 5
		s.content_margin_bottom = 5
		if k.ends_with("pressed"):
			s.content_margin_top = 6
			s.content_margin_bottom = 4
		b.add_theme_stylebox_override(k, s)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b


static func ad_button(text: String, size := 12, min_w := 0.0) -> Button:
	var b := button("◆ " + text, size, min_w)
	for k in ["font_color", "font_hover_color"]:
		b.add_theme_color_override(k, GOLD)
	return b


static func style_slider(s: Slider) -> void:
	var track := nine("inset", 4, 0)
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("a87c34")
	fill.border_color = Color("6a4a1c")
	fill.border_width_bottom = 1
	fill.expand_margin_top = -2.0
	fill.expand_margin_bottom = -2.0
	fill.expand_margin_left = -2.0
	fill.content_margin_top = 4
	fill.content_margin_bottom = 4
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	s.add_theme_icon_override("grabber", tex("slider_knob"))
	s.add_theme_icon_override("grabber_highlight", tex("slider_knob_down"))
	s.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


static func frame_box() -> StyleBoxTexture:
	return nine_cached("frame", 3)


static func tabs(names: Array, selected: int, on_pick: Callable, size := 11) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 2)
	for i in names.size():
		var b := button(String(names[i]), size)
		b.toggle_mode = true
		b.button_pressed = i == selected
		b.pressed.connect( func():
			for k in h.get_child_count():
				(h.get_child(k) as Button).set_pressed_no_signal(k == i)
			on_pick.call(i))
		h.add_child(b)
	return h


static func spacer(vertical := false) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if vertical:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	else:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func rule(text := "") -> Control:
	if text != "":
		var l := label("── %s ──" % text, 11, DIM)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return l

	var r := TextureRect.new()
	r.texture = tex("rule")
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_TILE
	r.custom_minimum_size = Vector2(0, 2)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func gold_text(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out


static func dim(alpha := 0.6) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(0, 0, 0, alpha)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return r


static func confirm(parent: Node, text: String, on_yes: Callable, yes_text := "确定", no_text := "取消") -> Control:
	var root := dim(0.55)
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var p := panel(Vector2(260, 0))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var l := label(text, 12)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(240, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	var no := button(no_text, 12, 80)
	var yes := button(yes_text, 12, 80)
	h.add_child(no)
	h.add_child(yes)
	no.pressed.connect(root.queue_free)
	yes.pressed.connect( func():
		root.queue_free()
		on_yes.call())
	parent.add_child(root)
	return root


static func notice(parent: Node, title: String, text: String, ok_text := "知道了") -> Control:
	var root := dim(0.55)
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var p := panel(Vector2(380, 0))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	if title != "":
		var t := label(title, 13, GOLD)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
	var l := label(text, 11)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(360, 0)
	v.add_child(l)
	var ok := button(ok_text, 12, 90)
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(root.queue_free)
	v.add_child(ok)
	parent.add_child(root)
	return root


static func flash(parent: Node, text: String, seconds := 1.8) -> void:
	var previous := parent.get_node_or_null("TransientMessage")
	if previous != null:
		parent.remove_child(previous)
		previous.queue_free()
	var l := label(text, 12, GOLD)
	l.name = "TransientMessage"
	parent.add_child(l)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = 70
	l.offset_bottom = 90
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.process_mode = Node.PROCESS_MODE_ALWAYS
	var tw := l.create_tween()
	tw.tween_interval(seconds)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)
