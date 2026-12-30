class_name CharSelect
extends Control


signal enter_game(c: Dictionary)
signal created(c: Dictionary)

const LIST_W := 204.0
const INFO_H := 92.0
const ART_FIRE := Vector2(480, 250)
const ART_INFO_TOP := 268.0
const FIRE_FRAME := Vector2(40, 48)
const FIRE_FPS := 9.0
const HERO_SCALE := 4
const STANDEE_DIR := "res://assets/ui/standees/"
const STANDEE_FEET := 132.0
const HERO_SPACING := 126.0
const FEET_FRONT := 252.0
const FEET_BACK := 214.0
const STEP := 5.0
const HOLD_TIME := 2.0
const FACE_REGION := Rect2(8, 0, 22, 22)
const LOOK_DIM := Color(0.3, 0.28, 0.33)
const LOOK_WAIT := Color(0.55, 0.52, 0.55)
const NEW := -1

var _chars: Array = []
var _sel := NEW
var _pick := ""
var _names := {}
var _hold := -1.0
var _t := 0.0
var _flick := 0.0

var _scene: Control
var _glow: TextureRect
var _fire: AtlasTexture
var _solo: TextureRect
var _heroes := {}
var _ask: Label
var _title: Label
var _slots: VBoxContainer
var _info: HBoxContainer
var _delete: Button
var _delete_fill: ColorRect


var store: CampaignStore


func _init(repository: CampaignStore) -> void:
	store = repository


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sky := ColorRect.new()
	sky.color = Color("05060c")
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(sky)
	_build_scene()
	_ask = UiKit.label("选一个角色", 15)
	_ask.add_theme_constant_override("outline_size", 4)
	_ask.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ask.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_ask.offset_left = LIST_W
	_ask.offset_top = 12
	add_child(_ask)
	_build_list()
	_build_info()
	resized.connect(_layout)
	_layout()
	store.recovered.connect(_on_recovered)
	_reload()
	if not store.corrupted.is_empty():
		UiKit.flash(self, "有 %d 个存档读不出来，文件已保留" % store.corrupted.size(), 3.0)
		_add_broken_button()


func _add_broken_button() -> void:
	var b := UiKit.button("存档读不出来 · 详情", 11)
	b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	b.offset_top = 8
	b.offset_right = -10
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	b.pressed.connect(_show_broken)
	add_child(b)


func _show_broken() -> void:
	var ids: Array = store.corrupted.map( func(f): return String(f).trim_prefix("char_").trim_suffix(".json"))
	UiKit.flash(self, "无法读取的角色文件：" + ", ".join(ids), 4.0)


func _on_recovered(char_name: String) -> void:
	UiKit.flash(self, "「%s」的存档已从备份恢复" % char_name, 3.0)


func _build_scene() -> void:
	_scene = Control.new()
	_scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_scene)
	var bg := _pixel_rect(load("res://assets/ui/camp_bg.png"))
	bg.size = bg.texture.get_size()
	_scene.add_child(bg)

	_glow = TextureRect.new()
	_glow.texture = _soft_light(Color(1.0, 0.59, 0.24, 0.3))
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.size = Vector2(300, 200)
	_glow.position = ART_FIRE - Vector2(150, 124)
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.material = _additive()
	_scene.add_child(_glow)

	_solo = _pixel_rect(null)
	_scene.add_child(_solo)

	var ids := ClassDefs.ids()
	for i in ids.size():
		if _spot(i, ids.size()).y < ART_FIRE.y:
			_add_hero(ids[i], i, ids.size())
	_fire = AtlasTexture.new()
	_fire.atlas = load("res://assets/ui/camp_fire.png")
	_fire.region = Rect2(Vector2.ZERO, FIRE_FRAME)
	var fire := _pixel_rect(_fire)
	fire.size = FIRE_FRAME
	fire.position = ART_FIRE - Vector2(FIRE_FRAME.x * 0.5, FIRE_FRAME.y)
	_scene.add_child(fire)
	_scene.add_child(_embers())
	for i in ids.size():
		if _spot(i, ids.size()).y >= ART_FIRE.y:
			_add_hero(ids[i], i, ids.size())


func _spot(i: int, n: int) -> Vector2:
	var half := (n - 1) * 0.5
	var t := float(i) - half
	var spacing := minf(HERO_SPACING, 400.0 / maxf(n - 1, 1))
	var back := 1.0 - absf(t) / maxf(half, 1.0)
	return Vector2(ART_FIRE.x + t * spacing, lerpf(FEET_FRONT, FEET_BACK, back))


func _standee(cls: String) -> Texture2D:
	var p := STANDEE_DIR + cls + ".png"
	return load(p) if ResourceLoader.exists(p) else null


func _hero_art(cls: String) -> Dictionary:
	var st := _standee(cls)
	if st != null:
		return {tex = st, size = st.get_size(), feet = STANDEE_FEET, standee = true}
	var side := 32.0 * HERO_SCALE
	return {tex = load(ClassDefs.def(cls).texture), size = Vector2(side, side), feet = side, standee = false}


func _add_hero(cls: String, i: int, n: int) -> void:
	var at := _spot(i, n)
	var art := _hero_art(cls)
	var sz: Vector2 = art.size
	var root := Button.new()
	root.flat = true
	root.focus_mode = Control.FOCUS_NONE
	root.size = Vector2(sz.x * 0.86, float(art.feet) + (10.0 if art.standee else 18.0))
	root.position = Vector2(at.x - root.size.x * 0.5, at.y - root.size.y)
	root.pressed.connect(_pick_class.bind(cls))
	_scene.add_child(root)
	var pool := TextureRect.new()
	pool.texture = _soft_light(Color(1.0, 0.68, 0.35, 0.55))
	pool.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pool.size = Vector2(96, 26)
	pool.position = Vector2(root.size.x * 0.5 - 48.0, root.size.y - 15.0)
	pool.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pool.material = _additive()
	root.add_child(pool)
	var pic := _pixel_rect(art.tex)
	pic.size = sz
	pic.position = Vector2(root.size.x * 0.5 - sz.x * 0.5, root.size.y - float(art.feet))
	pic.flip_h = not art.standee and at.x > ART_FIRE.x
	root.add_child(pic)
	var tag := UiKit.label(ClassDefs.display_name(cls), 12, Color("b8ac94"))
	tag.add_theme_constant_override("outline_size", 3)
	tag.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.position = Vector2(0, 0)
	tag.size = Vector2(root.size.x, 16)
	root.add_child(tag)
	_heroes[cls] = {root = root, pic = pic, tag = tag, pool = pool, y = root.position.y}


func _embers() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = ART_FIRE + Vector2(0, -26)
	p.amount = 6
	p.lifetime = 2.2
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(9, 3)
	p.direction = Vector2.UP
	p.spread = 16.0
	p.gravity = Vector2(0, -6)
	p.initial_velocity_min = 16.0
	p.initial_velocity_max = 30.0
	var fade := Gradient.new()
	fade.set_color(0, Color("ffc23c"))
	fade.set_color(1, Color(1.0, 0.4, 0.1, 0.0))
	p.color_ramp = fade
	return p


func _pixel_rect(tex: Texture2D) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _soft_light(col: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, col)
	g.set_color(1, Color(col, 0.0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t


func _additive() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


func _layout() -> void:
	_scene.position = Vector2(roundf((LIST_W + size.x) * 0.5 - ART_FIRE.x), size.y - INFO_H - ART_INFO_TOP)


func _build_list() -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiKit.panel_box())
	p.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	p.offset_right = LIST_W
	add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	_title = UiKit.label("", 14, UiKit.GOLD)
	v.add_child(_title)
	_slots = VBoxContainer.new()
	_slots.add_theme_constant_override("separation", 4)
	v.add_child(_slots)
	v.add_child(UiKit.spacer(true))
	var foot := HBoxContainer.new()
	v.add_child(foot)
	var settings := UiKit.button("设置", 12, 56)
	settings.custom_minimum_size.y = 30
	settings.pressed.connect( func():
		var st := SettingsScreen.new()
		st.closed.connect(st.queue_free)
		add_child(st))
	foot.add_child(settings)
	foot.add_child(UiKit.label("本地存档", 11, UiKit.DIM))


func _build_info() -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiKit.panel_box())
	p.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	p.offset_left = LIST_W
	p.offset_top = - INFO_H
	add_child(p)
	_info = HBoxContainer.new()
	_info.add_theme_constant_override("separation", 10)
	p.add_child(_info)


func _reload() -> void:
	_chars = store.list_characters()
	_sel = NEW
	_pick = ""
	for i in _chars.size():
		if _chars[i].id == store.profile.get("last_char", ""):
			_sel = i
	if _sel == NEW and not _chars.is_empty():
		_sel = 0
	_refresh()


func _refresh() -> void:
	_hold = -1.0
	_delete = null
	_delete_fill = null
	_title.text = "选择角色  %d/%d" % [_chars.size(), CampaignStore.MAX_CHARS]
	_refresh_slots()
	_refresh_heroes()
	_refresh_info()


func _refresh_slots() -> void:
	for c in _slots.get_children():
		_slots.remove_child(c)
		c.queue_free()
	var first_empty := true
	for i in CampaignStore.MAX_CHARS:
		var b: Button
		if i < _chars.size():
			b = _char_card(_chars[i], i == _sel)
			b.pressed.connect( func():
				_sel = i
				_pick = ""
				_refresh())
		else:
			var on := _sel == NEW and first_empty
			first_empty = false
			b = UiKit.button("+ 新建角色", 13)
			_style_card(b, on)
			b.add_theme_color_override("font_color", UiKit.GOLD if on else UiKit.DIM)
			b.pressed.connect( func():
				_sel = NEW
				_pick = ""
				_refresh())
		b.custom_minimum_size = Vector2(0, 68)
		_slots.add_child(b)


func _style_card(b: Button, on: bool) -> void:
	b.add_theme_stylebox_override("normal", UiKit.nine("button_pressed" if on else "button", 6))
	b.add_theme_stylebox_override("hover", UiKit.nine("button_pressed" if on else "button_hover", 6))
	b.add_theme_stylebox_override("pressed", UiKit.nine("button_pressed", 6))


func _char_card(c: Dictionary, on: bool) -> Button:
	var b := UiKit.button("")
	_style_card(b, on)
	var cls := ClassDefs.id_of(c)
	var d := ClassDefs.def(cls)
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 5
	h.offset_top = 5
	h.offset_right = -5
	h.offset_bottom = -5
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var frame := PanelContainer.new()
	var fb := UiKit.nine("inset", 4, 0)
	frame.add_theme_stylebox_override("panel", fb)
	frame.custom_minimum_size = Vector2(46, 46)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(frame)
	var face := AtlasTexture.new()
	face.atlas = load(d.texture)
	face.region = FACE_REGION
	frame.add_child(_pixel_rect(face))
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var lines := [
		UiKit.label(String(c.name), 13, UiKit.GOLD if on else UiKit.TEXT),
		UiKit.label("Lv %d · %s" % [int(c.level), d.name], 11),
		UiKit.label("%s · %s%s" % [String(d.tag).replace(" · ", ""), Tiers.tier_name(int(c.get("tier", 0))), RegionDefs.act_name(int(c.get("act", 1)) - 1)], 11, UiKit.DIM),
	]
	for l: Label in lines:
		l.clip_text = true
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	return b


func _refresh_heroes() -> void:
	var has_char := _sel != NEW
	_solo.visible = has_char
	if has_char:
		var art := _hero_art(ClassDefs.id_of(_chars[_sel]))
		_solo.texture = art.tex
		_solo.size = art.size
		_solo.position = Vector2(ART_FIRE.x - roundf(art.size.x * 0.5), FEET_BACK - float(art.feet))
	_ask.visible = not has_char and _pick == ""
	for cls: String in _heroes:
		var h: Dictionary = _heroes[cls]
		var root: Button = h.root
		root.visible = not has_char
		var on := cls == _pick
		var look := Color.WHITE if on else (LOOK_DIM if _pick != "" else LOOK_WAIT)
		(h.tag as Label).add_theme_color_override("font_color", UiKit.GOLD if on else Color("b8ac94"))
		(h.pool as TextureRect).visible = on
		var tw := root.create_tween().set_parallel()
		tw.tween_property(h.pic, "modulate", look, 0.22)
		tw.tween_property(root, "position:y", float(h.y) + (STEP if on else 0.0), 0.22)


func _pick_class(cls: String) -> void:
	SceneFeedback.of(self).play(&"ui_click", -10.0, 0.04)
	_pick = cls
	if not _names.has(cls):
		_names[cls] = ClassDefs.random_name(cls, store.name_taken)
	_refresh()


func _refresh_info() -> void:
	for c in _info.get_children():
		_info.remove_child(c)
		c.queue_free()
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 1)
	_info.add_child(left)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(130, 0)
	right.alignment = BoxContainer.ALIGNMENT_END
	right.add_theme_constant_override("separation", 5)
	_info.add_child(right)
	if _sel != NEW:
		_info_char(left, right)
	elif _pick != "":
		_info_new(left, right)
	else:
		var wait := UiKit.label("点营火边的一个人，看看是谁", 13, UiKit.DIM)
		wait.size_flags_vertical = Control.SIZE_EXPAND_FILL
		wait.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		left.add_child(wait)
	var go := UiKit.button("进入游戏", 15)
	go.custom_minimum_size.y = 38
	go.add_theme_color_override("font_color", Color("ffe2a0"))
	for k in ["normal", "hover"]:
		var gs := UiKit.nine("button_pressed", 6)
		gs.content_margin_left = 8
		gs.content_margin_right = 8
		go.add_theme_stylebox_override(k, gs)
	go.disabled = _sel == NEW and _pick == ""
	go.pressed.connect(_go)
	right.add_child(go)


func _head(parent: Control, title: String, sub: String) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	parent.add_child(h)
	h.add_child(UiKit.label(title, 16, UiKit.GOLD))
	var s := UiKit.label(sub, 11, UiKit.DIM)
	s.size_flags_vertical = Control.SIZE_SHRINK_END
	s.clip_text = true
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(s)


func _blurb(parent: Control, cls: String) -> void:
	var b := UiKit.label(String(ClassDefs.def(cls).blurb), 12)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(120, 0)
	parent.add_child(b)


func _info_char(left: Control, right: Control) -> void:
	var c: Dictionary = _chars[_sel]
	var cls := ClassDefs.id_of(c)
	_head(left, String(c.name), "Lv %d %s · %s · %s" % [int(c.level), ClassDefs.display_name(cls), Tiers.tier_name(int(c.get("tier", 0))), RegionDefs.act_name(int(c.get("act", 1)) - 1)])
	_blurb(left, cls)
	var t := int(c.get("play_time", 0.0))
	left.add_child(UiKit.label("游戏时长 %d 小时 %d 分 · 击杀 %d · 死亡 %d" % [t / 3600, t / 60 % 60, int(c.stats.kills), int(c.stats.deaths)], 11, UiKit.DIM))
	_delete = UiKit.button("长按删除", 12)
	_delete.custom_minimum_size.y = 28
	_delete.button_down.connect( func(): _hold = 0.0)
	_delete.button_up.connect( func(): _hold = -1.0)
	_delete_fill = ColorRect.new()
	_delete_fill.color = Color(UiKit.RED, 0.55)
	_delete_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_delete.add_child(_delete_fill)
	right.add_child(_delete)


func _info_new(left: Control, right: Control) -> void:
	var d := ClassDefs.def(_pick)
	_head(left, String(d.name), String(d.tag))
	_blurb(left, _pick)
	var n := HBoxContainer.new()
	n.add_theme_constant_override("separation", 6)
	n.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_child(n)
	n.add_child(UiKit.label("名字", 11, UiKit.DIM))
	n.add_child(UiKit.label(String(_names[_pick]), 13, UiKit.TEXT))


func _go() -> void:
	if _sel != NEW:
		enter_game.emit(_chars[_sel])
	elif _pick != "":
		created.emit(store.new_character(String(_names[_pick]), _pick))


func _process(delta: float) -> void:
	_t += delta
	_fire.region.position.x = FIRE_FRAME.x * (int(_t * FIRE_FPS) % 4)
	_flick -= delta
	if _flick <= 0.0:
		_flick = 0.12
		_glow.modulate.a = randf_range(0.82, 1.0)
	if _delete_fill == null:
		return
	_delete_fill.size = Vector2(_delete.size.x * clampf(_hold / HOLD_TIME, 0.0, 1.0) if _hold >= 0.0 else 0.0, _delete.size.y)
	if _hold < 0.0:
		return
	_hold += delta
	if _hold >= HOLD_TIME:
		_hold = -1.0
		var c: Dictionary = _chars[_sel]
		UiKit.confirm(self, "删除「%s」？\n存档会在 deleted 文件夹里保留 7 天。" % c.name, func():
			store.delete_character(c.id)
			_reload(), "删除")
