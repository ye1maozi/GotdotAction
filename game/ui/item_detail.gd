class_name ItemDetail
extends VBoxContainer

@onready var _session := Combat.session_of(self)


signal compare_picked(index: int)

enum Tag{NONE, NEW, UP, DOWN, SAME}

var _scroll: DragScroll
var _lines: VBoxContainer
var _buttons: HFlowContainer
var _more: Control

static var _num_re: RegEx


func _init() -> void:
	add_theme_constant_override("separation", 6)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var wrap := Control.new()
	wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wrap)
	_scroll = DragScroll.new()
	_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(_scroll)
	_lines = VBoxContainer.new()
	_lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lines.add_theme_constant_override("separation", 2)
	_scroll.add_child(_lines)
	_more = MoreHint.new()
	_more.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_more.offset_top = -22.0
	wrap.add_child(_more)
	var bar := _scroll.get_v_scroll_bar()
	bar.changed.connect(_update_more)
	bar.value_changed.connect( func(_v): _update_more())
	_buttons = HFlowContainer.new()
	_buttons.add_theme_constant_override("h_separation", 4)
	_buttons.add_theme_constant_override("v_separation", 4)
	add_child(_buttons)


func show_hint(text: String) -> void:
	_clear()
	var l := _line(text, 11, UiKit.DIM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func add_button(text: String, on_press: Callable) -> Button:
	var b := _button(text)
	b.pressed.connect(on_press)
	return b


func show_item(item: Dictionary, compares: Array = [], buttons: Array = [], hints: Array = [], active := 0) -> void:
	_clear()
	if item.is_empty():
		show_hint("点一件装备查看详情")
		return
	var q := int(item.get("quality", 0))
	_line(String(item.name), 13, UiKit.QUALITY[q])
	var kind := String(item.get("base", ""))
	if item.get("two_hand", false):
		kind += "（双手）"
	_line("%s · %s · 物品等级 %d" % [Items.QUALITY_NAMES[q], kind, int(item.get("ilvl", 1))], 11, UiKit.DIM)
	var boost := Items.special_boost(item)
	if boost > 0:
		_line("属性按 %d 级强化" % boost, 11, UiKit.GOLD)
	var lv := int(_session.hero.get("level", 1))
	var req := int(item.get("req", 1))
	_line("需求等级 %d" % req, 11, UiKit.DOWN if not Items.level_ok(item, lv) else UiKit.TEXT)
	var base: Array = item.get("base_stats", [])
	if not base.is_empty():
		_line("　".join(base), 12)
	if compares.is_empty():
		for a in item.get("affixes", []):
			_line(String(a), 12, UiKit.BLUE)
		_sockets(item)
	else:
		_compare(item, compares, clampi(active, 0, compares.size() - 1))

	if item.get("two_hand", false) and _session.inventory().equipped.has("offhand") and Items.slot_of(item) == "weapon"\
	and Items.usable_by(item, _session.class_id()) and not _session.inventory().merc.values().any( func(m): return is_same(m, item))\
	and not _session.inventory().equipped.values().any( func(m): return is_same(m, item)):
		_line("双手武器：穿上会卸下副手「%s」" % _session.inventory().equipped.offhand.name, 11, UiKit.GOLD)
	if not Items.level_ok(item, lv):
		_line("需求等级 %d，你现在 %d 级" % [req, lv], 11, UiKit.GOLD)
	var rw := Items.runeword_of(item)
	if not rw.is_empty():
		_line("符文之语「%s」" % rw.name, 12, UiKit.GOLD)
	else:
		for r in Items.runewords_for(item):
			_line("可做符文之语「%s」：%s（需求等级 %d）" % [r.name, Items.runeword_recipe(r), int(r.req_level)], 11, UiKit.GOLD)
			_line("做成以后：" + "，".join(Items.runeword_lines(r, int(item.get("ilvl", 1)))), 11, UiKit.BLUE)
	var sp := Items.set_piece(String(item.get("set_piece", "")))
	if not sp.is_empty():
		var sid := String(sp.set_id)

		var on_merc: bool = _session.inventory().merc.values().any( func(m): return is_same(m, item))
		var n := Items.set_count_on(sid, _session.inventory().merc) if on_merc else Items.set_count(sid, _session)
		_line("%s · %s身上穿了 %d/%d 件" % [sp.set_name, "雇佣兵" if on_merc else "", n, Items.set_size(sid)], 11, UiKit.GREEN)
		for b: Dictionary in Items.by_id("sets", sid).get("bonuses", []):
			var useless: bool = on_merc and not StatBlock.merc_uses(b)
			var on: bool = n >= int(b.count) and not useless
			_line("%d 件：%s%s" % [int(b.count), String(b.get("text", "")), "（雇佣兵用不上）" if useless else ("（生效中）" if on else "")],
				11, UiKit.GREEN if on else UiKit.DIM)
	for h in hints:
		_line(String(h), 11, UiKit.GOLD)
	for b in buttons:
		var btn := _button(String(b[0]))
		if b.size() > 2 and not b[2]:
			btn.modulate = Color(1, 1, 1, 0.45)
		btn.pressed.connect(b[1])


func _clear() -> void:
	UiScreen.clear(_lines)
	UiScreen.clear(_buttons)
	_scroll.scroll_vertical = 0


func _sockets(item: Dictionary) -> void:
	var n := int(item.get("sockets", 0))
	if n <= 0:
		return
	var parts: Array = []
	var sk: Array = item.get("socketed", [])
	for i in n:
		parts.append("[%s]" % sk[i] if i < sk.size() else "[ ]")
	_line("孔 %s" % " ".join(parts), 12, UiKit.TEXT)


func _compare(item: Dictionary, compares: Array, active: int) -> void:
	var c: Dictionary = compares[active]
	if compares.size() > 1:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 4)
		for i in compares.size():
			var b := UiKit.button(String(compares[i].get("pick", "第 %d 组" % (i + 1))), 11)
			if i == active:
				b.add_theme_color_override("font_color", UiKit.UP)
				b.add_theme_stylebox_override("normal", _box(Color(0.1, 0.2, 0.1), UiKit.GREEN))
			b.pressed.connect( func(): compare_picked.emit(i))
			h.add_child(b)
		_lines.add_child(h)

	var worn: Array = c.get("items", [])
	var names: Array = []
	for w in worn:
		names.append("[color=#%s]%s[/color]" % [UiKit.QUALITY[int(w.get("quality", 0))].to_html(false), _esc(String(w.name))])
	_section(String(c.get("label", "换上以后")), ("比 " + " + ".join(names)) if not names.is_empty() else "这个位置空着")
	var delta: Dictionary = c.get("delta", {})
	var head := String(c.get("head", ""))
	if head != "":
		var d0 := float(delta.get(head, 0.0))
		_line("%s %s %+.0f" % [_arrow(d0), head, d0], 13, _col(d0))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 0)
	for k in delta:
		if k == head:
			continue
		var d := float(delta[k])
		var kn := String(k).replace("（每秒）", "")
		var good := - d if kn == "技能消耗%" else d
		var l := UiKit.label(("%s %s %+.0f%%" % [_arrow(good), kn.trim_suffix("%"), d]) if kn.ends_with("%")
			else ("%s %s %+.0f" % [_arrow(good), kn, d]), 11, _col(good))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(l)
	if grid.get_child_count() > 0:
		_lines.add_child(grid)
	else:
		grid.free()

	_section("词缀", "右边是和身上那件比")
	var nm := _sums([item])
	var om := _sums(worn)
	var mods: Array = item.get("mods", [])
	var aff: Array = item.get("affixes", [])
	var done := {}
	for i in aff.size():
		var text := String(aff[i])
		if i < mods.size():
			var st := String(mods[i].stat)
			var tag := Tag.NONE
			var old := ""
			if not done.has(st):
				done[st] = true
				if not om.has(st):
					tag = Tag.NEW
				elif absf(float(nm[st]) - float(om[st])) < 0.05:
					tag = Tag.SAME
				else:
					tag = Tag.UP if float(nm[st]) > float(om[st]) else Tag.DOWN
					old = "原" + _num(Items.stat_text(st, float(om[st]), _session.class_id()))
			_affix(text, UiKit.BLUE, tag, old)
		else:
			var same := worn.any( func(w): return text in _effects(w))
			_affix(text, UiKit.QUALITY[3], Tag.SAME if same else Tag.NEW, "")
	_sockets(item)

	var lost: Array = []
	for st in om:
		if not nm.has(st):
			lost.append(Items.stat_text(String(st), float(om[st]), _session.class_id()))
	for w in worn:
		for e in _effects(w):
			if not e in aff:
				lost.append(e)
	if not lost.is_empty():
		_section("会失去", "身上那件有、这件没有", UiKit.DOWN)
		for t in lost:
			_rich("[color=#%s]－ [s]%s[/s][/color]" % [UiKit.DOWN.to_html(false), _esc(String(t))], 11)


static func _sums(items: Array) -> Dictionary:
	var out := {}
	for it in items:
		for m in it.get("mods", []):
			out[String(m.stat)] = float(out.get(String(m.stat), 0.0)) + float(m.value)
	return out


static func _effects(it: Dictionary) -> Array:
	var aff: Array = it.get("affixes", [])
	return aff.slice(it.get("mods", []).size())


static func _num(text: String) -> String:
	if _num_re == null:
		_num_re = RegEx.create_from_string("[+-]?\\d+(\\.\\d+)?%?")
	var m := _num_re.search(text)
	return m.get_string() if m != null else text


static func _arrow(d: float) -> String:
	return "↑" if d > 0.0 else ("↓" if d < 0.0 else "＝")


static func _col(d: float) -> Color:
	return UiKit.UP if d > 0.0 else (UiKit.DOWN if d < 0.0 else UiKit.DIM)


static func _esc(t: String) -> String:
	return t.replace("[", "[lb]")


static func _box(bg: Color, border: Color) -> StyleBoxFlat:
	var s := UiKit.box(bg, border)
	s.set_content_margin_all(5)
	return s


func _section(title: String, note: String, color := UiKit.GOLD) -> void:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 2)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lines.add_child(gap)
	var r := UiKit.rule()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lines.add_child(r)
	_rich("[color=#%s]%s[/color]  [color=#%s]%s[/color]" % [color.to_html(false), title, UiKit.DIM.to_html(false), note], 11)


func _affix(text: String, color: Color, tag: Tag, old: String) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	var l := UiKit.label(text, 12, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(40, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	if tag != Tag.NONE:
		var p := PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(2)
		s.content_margin_left = 3
		s.content_margin_right = 3
		var t := UiKit.label("", 11)
		match tag:
			Tag.NEW:
				s.bg_color = UiKit.UP
				t.text = "新"
				t.add_theme_color_override("font_color", Color("10200e"))
			Tag.UP, Tag.DOWN:
				s.bg_color = Color(0, 0, 0, 0)
				s.set_border_width_all(1)
				s.border_color = Color("3a6a3a") if tag == Tag.UP else Color("6a3a30")
				t.text = ("↑ " if tag == Tag.UP else "↓ ") + old
				t.add_theme_color_override("font_color", UiKit.UP if tag == Tag.UP else UiKit.DOWN)
			Tag.SAME:
				s.bg_color = Color(0, 0, 0, 0)
				t.text = "一样"
				t.add_theme_color_override("font_color", Color(UiKit.DIM, 0.8))
		p.add_theme_stylebox_override("panel", s)
		p.add_child(t)
		h.add_child(p)
	_lines.add_child(h)


func _rich(bb: String, size: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.custom_minimum_size = Vector2(60, 0)
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_color_override("default_color", UiKit.TEXT)
	r.text = bb
	_lines.add_child(r)
	return r


func _button(text: String) -> Button:
	var b := UiKit.button(text, 12, 52)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_buttons.add_child(b)
	return b


func _line(text: String, size: int, color := UiKit.TEXT) -> Label:
	var l := UiKit.label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(60, 0)
	_lines.add_child(l)
	return l


func _update_more() -> void:
	var bar := _scroll.get_v_scroll_bar()
	_more.visible = bar.max_value - bar.page > 2.0 and bar.value < bar.max_value - bar.page - 2.0


class MoreHint extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func _draw() -> void:
		var bg := Color(0.09, 0.07, 0.06)
		var n := 8
		for i in n:
			var y0 := size.y * float(i) / n
			draw_rect(Rect2(0, y0, size.x, size.y / n + 0.5), Color(bg, minf(1.0, float(i + 1) / n * 1.6)))
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y - 3), "往上拖看更多", HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, UiKit.DIM)
