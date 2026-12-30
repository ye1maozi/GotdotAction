class_name SkillScreen
extends UiScreen


const Training = preload("res://game/core/skill_training.gd")
const MAX_LEVEL := SkillDefs.MAX_LEVEL
const HOLD_START := 0.4
const HOLD_REPEAT := 0.12
const GRID_COLS := 6
const INFO := "技能键\n点键：看键上的技能\n图标拖到键上：放上去\n键上的拖出去：取下\n攻击键也能放技能\n拖走变回「%s」"

var _page: int:
	get: return _session.skill_page
	set(value): _session.skill_page = value
var _sel := ""
var _grid: VBoxContainer
var _detail: VBoxContainer
var _keys: Array[SkillTile] = []
var _cells: Array[SkillTile] = []
var _tabs: Array[Button] = []
var _points: Label
var _plus: Button
var _where: Label
var _info: Label
var _mini: MiniMap
var _ghost: SkillTile
var _hold := -1.0
var _flash_key := -1
var _bonus := {}


func _init() -> void:
	title = "技能"


func _build() -> void:
	var c := _session.hero
	_bonus = StatBlock.compute_for(_session, _session.inventory().equipped, int(c.get("level", 1))).skill_bonus if not c.is_empty() else {}
	Training.sync_slots(_session, _bonus)
	_page = clampi(_page, 0, SkillDefs.pages(_session.class_id()).size() - 1)
	tabs_box.add_child(UiKit.label("%s Lv %d" % [ClassDefs.display_name(_session.class_id()), int(c.get("level", 1))], 12))
	for i in SkillDefs.pages(_session.class_id()).size():
		var t := UiKit.button(SkillDefs.pages(_session.class_id())[i], 12)
		t.toggle_mode = true
		t.pressed.connect( func():
			_page = i
			_sel = _first_of(i)
			_refresh())
		tabs_box.add_child(t)
		_tabs.append(t)
	_points = UiKit.label("", 12, UiKit.GOLD)
	actions_box.add_child(_points)
	var reset := UiKit.button("重置技能点", 11)
	reset.pressed.connect(_reset)
	actions_box.add_child(reset)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	body.add_child(v)
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)

	_grid = VBoxContainer.new()
	_grid.custom_minimum_size = Vector2(326, 0)
	_grid.add_theme_constant_override("separation", 2)
	row.add_child(_grid)
	var sep := TextureRect.new()
	sep.texture = UiKit.tex("rule")
	sep.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sep.stretch_mode = TextureRect.STRETCH_TILE
	sep.custom_minimum_size = Vector2(2, 0)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(sep)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 4)
	row.add_child(right)
	var sc := DragScroll.new()
	right.add_child(sc)
	_detail = VBoxContainer.new()
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail.add_theme_constant_override("separation", 3)
	sc.add_child(_detail)
	_where = UiKit.label("", 10, UiKit.DIM)
	right.add_child(_where)
	_plus = UiKit.button("学习 +1", 13, 96)
	_plus.button_down.connect(_add_point)
	right.add_child(_plus)
	v.add_child(UiKit.rule())

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	v.add_child(bar)
	_info = UiKit.label(_info_text(), 10, UiKit.DIM)
	_info.custom_minimum_size = Vector2(120, 0)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_child(_info)
	var keys := HBoxContainer.new()
	keys.alignment = BoxContainer.ALIGNMENT_CENTER
	keys.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keys.add_theme_constant_override("separation", 8)
	bar.add_child(keys)
	for i in SkillSlots.COUNT:
		var k := SkillTile.new()
		k.slot = i
		k.caption = "攻击键" if i == 0 else "%d 号键" % i
		k.setup(SkillTile.Mode.KEY, "")
		k.size_flags_vertical = Control.SIZE_SHRINK_END
		k.tapped.connect(_on_key_tapped)
		k.drag_moved.connect(_on_drag_moved)
		k.drag_ended.connect(_on_drag_ended)
		keys.add_child(k)
		_keys.append(k)
	_mini = MiniMap.new()
	bar.add_child(_mini)
	_sel = _first_of(_page)
	_refresh()


func _info_text() -> String:
	return INFO % SkillDefs.display_name(SkillDefs.basic_id(_session.class_id()))


func _first_of(page: int) -> String:
	for id: String in SkillDefs.page_ids(_session.class_id())[page]:
		if not SkillDefs.is_basic(id):
			return id
	return SkillDefs.page_ids(_session.class_id())[page][0]


func _process(delta: float) -> void:

	if _plus == null or not _plus.is_pressed():
		_hold = -1.0
		return
	if _hold < 0.0:
		_hold = 0.0
	_hold += delta
	if _hold >= HOLD_START:
		_hold -= HOLD_REPEAT
		_add_point()


func points_of(id: String) -> int:
	return SkillDefs.points(_session, id)


func bonus_of(id: String) -> int:
	return int(_bonus.get(id, 0))


func level_of(id: String) -> int:
	return SkillDefs.level_of(_session, id, _bonus)


func _refresh() -> void:
	var c := _session.hero
	_points.text = "剩余技能点 %d" % int(c.get("skill_points", 0))
	for i in _tabs.size():
		_tabs[i].set_pressed_no_signal(i == _page)
	_build_grid()
	_show_detail()
	_refresh_keys()


func _build_grid() -> void:
	UiScreen.clear(_grid)
	_cells.clear()
	var ids: Array = SkillDefs.page_ids(_session.class_id())[_page]
	var act := ids.filter( func(i): return not SkillDefs.is_passive(i) and not SkillDefs.is_basic(i))
	var pas := ids.filter( func(i): return SkillDefs.is_passive(i))
	if not act.is_empty():
		_grid.add_child(UiKit.label("主动 · 能放到键上", 10, UiKit.DIM))
		_grid.add_child(_cell_rows(act))
	if not pas.is_empty():
		_grid.add_child(UiKit.label("被动 · 一直生效", 10, UiKit.DIM))
		_grid.add_child(_cell_rows(pas))


func _cell_rows(ids: Array) -> Control:
	var g := GridContainer.new()
	g.columns = GRID_COLS
	g.add_theme_constant_override("h_separation", 4)
	g.add_theme_constant_override("v_separation", 2)
	var pts := int(_session.hero.get("skill_points", 0))
	for id: String in ids:
		var t := SkillTile.new()
		var lv := level_of(id)
		var basic := SkillDefs.is_basic(id)
		t.caption = SkillDefs.display_name(id)
		t.learned = lv > 0
		t.level = -1 if basic else lv
		var k := SkillSlots.slot_of(_session, id)
		t.slot_badge = SkillSlots.NAMES[k] if k >= 0 else ""
		t.can_learn = pts > 0 and not basic and points_of(id) < MAX_LEVEL
		t.selected = id == _sel
		t.setup(SkillTile.Mode.CELL, id)
		t.tapped.connect(_on_cell_tapped)
		t.drag_moved.connect(_on_drag_moved)
		t.drag_ended.connect(_on_drag_ended)
		g.add_child(t)
		_cells.append(t)
	return g


func _refresh_keys() -> void:
	for i in SkillSlots.COUNT:
		var k := _keys[i]
		k.set_skill(SkillSlots.at(_session, i))
		k.selected = k.skill_id != "" and k.skill_id == _sel
		k.hot = false
		k.dragging_out = false
		if i == _flash_key:
			k.flash()
		k.queue_redraw()
	_flash_key = -1
	_mini.lit = SkillSlots.slot_of(_session, _sel)
	_mini.queue_redraw()


func _level_text(id: String) -> String:
	var bonus := bonus_of(id)
	if bonus > 0:
		return "%d（投入 %d/%d + 装备 %d）" % [level_of(id), points_of(id), MAX_LEVEL, bonus]
	return "%d / %d" % [points_of(id), MAX_LEVEL]


func _show_detail() -> void:
	UiScreen.clear(_detail)
	var id := _sel
	var info := SkillDefs.info(id)
	var lv := level_of(id)
	var basic := SkillDefs.is_basic(id)
	var passive := SkillDefs.is_passive(id)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	var tex := Skill.icon_for(id)
	var pic := TextureRect.new()
	pic.texture = tex
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	pic.custom_minimum_size = Vector2(40, 40)
	head.add_child(pic)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.add_child(UiKit.label(info.name, 14, UiKit.GOLD))
	names.add_child(UiKit.label("基础技能 · 一直会，不能升级" if basic else "等级 " + _level_text(id), 11, UiKit.UP if lv > 0 and not basic else UiKit.TEXT))
	var kind := "被动 · 一直生效，不占键" if passive else String(info.get("cost", ""))
	if kind != "":
		names.add_child(UiKit.label(kind, 10, UiKit.DIM))
	head.add_child(names)
	_detail.add_child(head)
	var d := UiKit.label(String(info.desc), 11)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.add_child(d)
	var tags: Array = (info.get("tags", []) as Array).duplicate()
	if info.get("corpse", false):
		tags.append("要一具尸体")
	if not tags.is_empty():
		_detail.add_child(UiKit.label("打法：" + " · ".join(tags), 10, UiKit.DIM))
	var grow: Array = info.get("grow", [])
	if not grow.is_empty():
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 0)
		grid.add_child(UiKit.label("", 10))
		grid.add_child(UiKit.label("当前 %d 级" % lv if lv > 0 else "当前", 10, UiKit.DIM))
		grid.add_child(UiKit.label("下一级", 10, UiKit.DIM))
		for g: Array in grow:
			grid.add_child(UiKit.label(String(g[0]), 10, UiKit.DIM))
			grid.add_child(UiKit.label(SkillDefs.grow_text(_session, id, g, lv) if lv > 0 else "未学", 11))
			grid.add_child(UiKit.label(SkillDefs.grow_text(_session, id, g, lv + 1) if points_of(id) < MAX_LEVEL else "已满", 11, UiKit.UP))
		_detail.add_child(grid)
	var where := ""
	if not passive:
		var k := SkillSlots.slot_of(_session, id)
		if lv <= 0:
			where = "学会以后才能放到键上"
		elif basic:
			where = "在攻击键上 · 别的技能拖到攻击键上就换掉它，拖走就变回来" if k == 0 else "攻击键上放着别的技能 · 把它拖走就变回来"
		elif k == 0:
			where = "在攻击键上 · 拖到外面就取下，攻击键变回「%s」" % SkillDefs.display_name(SkillDefs.basic_id(_session.class_id()))
		elif k > 0:
			where = "在 %d 号键上 · 把键上的图标拖到外面就取下" % k
		else:
			where = "按住左边的图标，拖到下面的键上（攻击键也行）"
	_where.text = where
	_where.visible = where != ""
	_plus.visible = not basic
	_plus.disabled = int(_session.hero.get("skill_points", 0)) <= 0 or points_of(id) >= MAX_LEVEL


func _on_cell_tapped(t: SkillTile) -> void:
	_sel = t.skill_id
	SceneFeedback.of(self).play(&"ui_click", -10.0, 0.05)
	_refresh.call_deferred()


func _on_key_tapped(t: SkillTile) -> void:
	if t.skill_id == "":
		flash("这个键是空的：把技能图标拖到这里")
		return
	_sel = t.skill_id
	SceneFeedback.of(self).play(&"ui_click", -10.0, 0.05)
	_refresh.call_deferred()


func _key_under(p: Vector2) -> int:
	for i in _keys.size():
		if _keys[i].get_global_rect().grow(4.0).has_point(p):
			return i
	return -1


func _on_drag_moved(t: SkillTile, p: Vector2) -> void:
	var from := t.slot if t.mode == SkillTile.Mode.KEY else -1
	if SkillDefs.is_basic(t.skill_id):
		_info.text = "「%s」拖不走\n把别的技能拖到攻击键上就换掉它" % SkillDefs.display_name(SkillDefs.basic_id(_session.class_id()))
		_info.add_theme_color_override("font_color", UiKit.UP)
		return
	if _ghost == null:
		_ghost = SkillTile.new().setup(SkillTile.Mode.GHOST, t.skill_id)
		add_child(_ghost)
		_info.add_theme_color_override("font_color", UiKit.UP)
		if from >= 0:
			_keys[from].dragging_out = true
			_keys[from].queue_redraw()
			_info.text = "拖到别的键上：两个对调\n拖到外面松手：取下" + ("\n攻击键变回「%s」" % SkillDefs.display_name(SkillDefs.basic_id(_session.class_id())) if from == 0 else "")
		else:
			_info.text = "拖到一个键上松手" if level_of(t.skill_id) > 0 else "还没学会，放不上去"
	_ghost.global_position = (p - _ghost.size * 0.5).round()
	var hk := _key_under(p)
	for i in _keys.size():
		var h := i == hk and i != from
		if _keys[i].hot != h:
			_keys[i].hot = h
			_keys[i].queue_redraw()
	var rm := from >= 0 and hk < 0
	if _ghost.remove != rm:
		_ghost.remove = rm
		_ghost.queue_redraw()


func _on_drag_ended(t: SkillTile, p: Vector2) -> void:
	var from := t.slot if t.mode == SkillTile.Mode.KEY else -1
	var id := t.skill_id
	if is_instance_valid(_ghost):
		_ghost.queue_free()
	_ghost = null
	_info.text = _info_text()
	_info.add_theme_color_override("font_color", UiKit.DIM)
	var hk := _key_under(p)
	if SkillDefs.is_basic(id):
		if hk != from:
			flash("「%s」拖不走：把别的技能拖到攻击键上就换掉它" % SkillDefs.display_name(SkillDefs.basic_id(_session.class_id())))
	elif hk >= 0 and hk != from:
		_place(hk, id)
	elif hk < 0 and from >= 0:
		_take_off(from)
	_refresh.call_deferred()


func _place(slot: int, id: String) -> void:
	if SkillDefs.is_passive(id):
		return
	if level_of(id) <= 0:
		flash("还没学会，放不上去")
		return
	if SkillDefs.is_basic(id):
		return
	var was := SkillSlots.at(_session, slot)
	var from := SkillSlots.slot_of(_session, id)
	SkillSlots.assign(_session, slot, id)
	_sel = id
	_flash_key = slot
	SceneFeedback.of(self).play(&"item_equip", -8.0, 0.05)
	if SkillDefs.is_basic(was):
		flash("放到攻击键上了 · 拖走就变回「%s」" % SkillDefs.display_name(was))
	elif from == 0 and was == "":
		flash("攻击键变回「%s」了" % SkillDefs.display_name(SkillDefs.basic_id(_session.class_id())))
	elif was != "" and from >= 0:
		flash("和「%s」对调了" % SkillDefs.display_name(was))
	elif was != "":
		flash("「%s」换下来了" % SkillDefs.display_name(was))


func _take_off(slot: int) -> void:
	var id := SkillSlots.at(_session, slot)
	if SkillDefs.is_basic(id):
		flash("「%s」拖不走：把别的技能拖到攻击键上就换掉它" % SkillDefs.display_name(id))
		return
	SkillSlots.clear(_session, slot)
	if slot == 0:
		_sel = SkillDefs.basic_id(_session.class_id())
		_flash_key = 0
		flash("「%s」取下了 · 攻击键变回「%s」" % [SkillDefs.display_name(id), SkillDefs.display_name(SkillDefs.basic_id(_session.class_id()))])
	else:
		flash("「%s」取下了" % SkillDefs.display_name(id))
	SceneFeedback.of(self).play(&"ui_close", -10.0, 0.05)


func _add_point() -> void:
	var before := SkillSlots.slots(_session).duplicate()
	match Training.invest(_session, _sel, _bonus):
		Training.Result.OK:
			var after := SkillSlots.slots(_session)
			for i in SkillSlots.COUNT:
				if String(before[i]) == "" and String(after[i]) != "":
					_flash_key = i
					flash("学会了，自动放到%s上" % ("攻击键" if i == 0 else "%d 号键" % i))
			SceneFeedback.of(self).play(&"ui_click", -8.0, 0.1)
			_refresh()
		Training.Result.EMPTY:
			flash("没有剩余技能点")
		Training.Result.MAXED:
			flash("已经是最高等级")


func _reset() -> void:
	var cost := reset_cost()
	if cost == 0 or not _session.offers.can_show(&"respec"):
		var text := "第一次重置免费。\n所有技能点将退回。" if cost == 0 else "花费 %s 金币重置技能点？\n所有技能点将退回。" % UiKit.gold_text(cost)
		UiKit.confirm(self, text, func(): _do_reset(cost), "重置")
		return

	var v := popup("重置技能点", 280)
	var info := UiKit.label("所有技能点将退回。", 12)
	v.add_child(info)
	var pay := UiKit.button("花 %s 金币重置" % UiKit.gold_text(cost), 12)
	pay.pressed.connect( func():
		UiScreen.close_popup(v)
		_do_reset(cost))
	v.add_child(pay)
	var ad := UiKit.ad_button("看广告 · 免费重置（今天还剩 %d 次）" % _session.offers.left_today(&"respec"), 12)
	ad.pressed.connect( func():
		UiScreen.close_popup(v)
		if not _session.offers.can_show(&"respec"):
			return
		_session.offers.ad_finished.connect( func(place: StringName, rewarded: bool):
			if place != &"respec":
				return
			if not rewarded:
				flash("广告没看完，没有重置")
				return
			_do_reset(0, true), CONNECT_ONE_SHOT)
		_session.offers.show_ad(&"respec"))
	v.add_child(ad)
	var no := UiKit.button("取消", 12)
	no.pressed.connect( func(): UiScreen.close_popup(v))
	v.add_child(no)


func _do_reset(cost: int, rewarded := false) -> void:
	if not Training.reset(_session, cost, _bonus, rewarded):
		var missing := cost - int(_session.hero.get("gold", 0))
		flash("金币不够，还差 %s" % UiKit.gold_text(missing) if missing > 0 else "重置费用已变更，请重新确认")
		return
	refresh_gold()
	_refresh()


func reset_cost() -> int:
	return Training.reset_cost(_session)


class MiniMap extends Control:
	var lit := -1

	func _init() -> void:
		custom_minimum_size = Vector2(104, 74)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var font := get_theme_default_font()
		draw_style_box(UiKit.frame_box(), Rect2(Vector2.ZERO, size))
		draw_string(font, Vector2(4, 10), "战斗界面右下", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("8a7f6c"))
		var s := 26.0 / ButtonLayout.SKILL_ARC
		var center := Vector2(size.x - 30.0, size.y - 28.0)
		for i in SkillSlots.COUNT:
			var p := center
			var r := ButtonLayout.ATTACK_R * s
			if i > 0:
				p = center + Vector2.from_angle(deg_to_rad(ButtonLayout.SKILL_ANGLES[i - 1])) * ButtonLayout.SKILL_ARC * s
				r = ButtonLayout.SKILL_R * s
			var on := i == lit
			if on:
				draw_circle(p, r, Color("3a2a1488"))
			draw_arc(p, r, 0.0, TAU, 20, Color("d8b060") if on else Color("6a5848"), 1.0)
			draw_string(font, p + Vector2(-6, 3), SkillSlots.NAMES[i], HORIZONTAL_ALIGNMENT_CENTER, 12, 8,
				Color("d8b060") if on else Color("8a7f6c"))
