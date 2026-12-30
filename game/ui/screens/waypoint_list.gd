class_name WaypointList
extends Control

@onready var _session := Combat.session_of(self)


signal travel(region: StringName, tier: int)
signal closed

var current_region: StringName
var focus: StringName = &""
var focus_note := ""

var _act := 0
var _act_buttons: Array[Button] = []
var _acts: DragStrip
const ACT_STRIP_W := 236.0
var _tier := 0
var _story_tier := -1
var _selected: StringName
var _tier_row: HBoxContainer
var _group_box: HBoxContainer
var _sub_box: HBoxContainer
var _tier_info: Label
var _list: VBoxContainer
var _title: Label
var _sub: Label
var _levels: Label
var _bonus: Label
var _note: Label
var _boss: Label
var _boss_list: Label
var _boss_mode := false
var _go: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := UiKit.dim(0.5)
	bg.gui_input.connect( func(e): if e is InputEventMouseButton and e.pressed: close())
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var tiers_on := _session.tier_open() > 0
	var p := UiKit.panel(Vector2(500, 320 if tiers_on else 260))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)


	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	v.add_child(top)
	top.add_child(UiKit.label("传送点", 14, UiKit.GOLD))
	var acts := DragStrip.new(ACT_STRIP_W)
	_acts = acts
	for i in RegionDefs.ACTS.size():
		var b := UiKit.button(String(RegionDefs.ACTS[i].name), 11)
		b.visible = not RegionDefs.ACTS[i].get("wip", false) or test_mode(_session)
		b.toggle_mode = true
		b.pressed.connect( func():
			_act = i
			_refresh())
		acts.add(b)
		_act_buttons.append(b)
	top.add_child(acts)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var bw := UiKit.button("Boss 在哪", 11)
	bw.toggle_mode = true
	bw.toggled.connect( func(on):
		_boss_mode = on
		_refresh())
	top.add_child(bw)
	var x := UiKit.button("×", 12)
	x.pressed.connect(close)
	top.add_child(x)


	_tier_row = HBoxContainer.new()
	_tier_row.add_theme_constant_override("separation", 6)
	_tier_row.visible = tiers_on
	v.add_child(_tier_row)
	_tier_row.add_child(UiKit.label("难度", 12, UiKit.DIM))
	_group_box = HBoxContainer.new()
	_group_box.add_theme_constant_override("separation", 2)
	_tier_row.add_child(_group_box)
	_sub_box = HBoxContainer.new()
	_sub_box.add_theme_constant_override("separation", 2)
	_tier_row.add_child(_sub_box)

	_tier_info = UiKit.label("", 11, UiKit.DIM)
	_tier_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tier_info.custom_minimum_size.x = 480
	_tier_info.visible = tiers_on
	v.add_child(_tier_info)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(body)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(200, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	var detail := VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 6)
	body.add_child(detail)
	_title = UiKit.label("", 14)
	_sub = UiKit.label("", 11, UiKit.DIM)
	_levels = UiKit.label("", 12)
	_bonus = UiKit.label("★ 加成区域：经验、寻宝、金币 +50%", 11, UiKit.GOLD)
	_bonus.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note = UiKit.label("", 11, UiKit.DIM)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boss = UiKit.label("", 12, UiKit.RED)
	_boss_list = UiKit.label("", 11)
	_boss_list.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boss_list.visible = false
	for l in [_title, _sub, _levels, _boss, _bonus, _note]:
		detail.add_child(l)
	detail.add_child(_boss_list)
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(fill)
	_go = UiKit.button("传送", 13, 90)
	_go.size_flags_horizontal = Control.SIZE_SHRINK_END
	_go.pressed.connect( func(): travel.emit(_selected, _tier))
	detail.add_child(_go)

	_tier = mini(_session.tier(), _session.tier_open())
	_selected = current_region
	_act = RegionDefs.act_of(current_region)
	if focus != &"":
		_selected = focus
		_act = RegionDefs.act_of(focus)
	_refresh()


static func quest_pick(session: CharacterSession, dest: StringName) -> Array:
	var act := RegionDefs.act_of(dest)
	if not _act_open(session, act):
		if RegionDefs.act_is_anthology(act):
			return [&"", "%s还没开放：打完剧情、到 %d 级开放" % [RegionDefs.act_name(act), Tiers.LATE_ACTS_LEVEL]]
		return [&"", "%s还没开放" % RegionDefs.act_name(act)]
	if _can_go(session, dest):
		return [dest, ""]
	var order: Array = RegionDefs.ACTS[act].order
	var at := order.find(dest)
	for j in range(at - 1, -1, -1):
		var id: StringName = order[j]
		if RegionDefs.in_list(id) and _can_go(session, id):
			return [id, "从这里往前走 %d 张图" % (at - j)]
	return [&"", "先到%s的城镇" % RegionDefs.act_name(act)]


static func _act_open(session: CharacterSession, i: int) -> bool:
	if i >= RegionDefs.ACTS.size():
		return false
	if test_mode(session):
		return true
	var a: Dictionary = RegionDefs.ACTS[i]
	if a.get("wip", false):
		return false
	if a.get("anthology", false):
		return session.quests.done(a.unlock_quest) and session.quests.late_level_reached()
	return session.waypoint_active(a.town)


static func test_mode(session: CharacterSession) -> bool:
	return bool(session.hero.get("temp", false))


func _act_maps(act: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in RegionDefs.ACTS[act].order:
		if RegionDefs.in_list(id) and not _session.floor_flooded(id):
			out.append(id)

	if test_mode(_session):
		for id: StringName in RegionDefs.SIDES:
			if RegionDefs.act_of(id) == act:
				out.append(id)
	return out


static func _can_go(session: CharacterSession, id: StringName) -> bool:
	if session.waypoint_active(id) or test_mode(session):
		return true
	var a: Dictionary = RegionDefs.ACTS[RegionDefs.act_of(id)]
	return a.get("anthology", false) and id == a.get("entry", &"") and _act_open(session, RegionDefs.act_of(id))


func close() -> void:
	closed.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _top_open(g: int) -> int:
	if g == 0:
		return 0
	if g == 2:
		return _session.tier_open() if _session.tier_open() >= Tiers.ABYSS else -1
	for s in range(2, -1, -1):
		if Tiers.index(g, s) <= _session.tier_open():
			return Tiers.index(g, s)
	return -1


func _unlock_hint(g: int) -> String:
	if g == 1:
		return "噩梦还没开：剧情里打倒暗黑之神就开放"
	var open_t := _session.tier_open()
	var now := "现在开到 %s" % Tiers.tier_name(open_t) if open_t > 0 else "噩梦还没开"
	return "深渊还没开：在噩梦 Ⅲ 打倒暗黑之神，或者到 %d 级就开放（%s · 现在 %d 级）" % [Tiers.ABYSS_OPEN_LEVEL, now, int(_session.hero.get("level", 1))]


func _group_ok(g: int) -> bool:
	if g == 2:
		return _act >= 3
	return not RegionDefs.act_is_anthology(_act)


func _fit_tier() -> void:
	var anth := RegionDefs.act_is_anthology(_act)
	if not anth and _story_tier >= 0:
		_tier = _story_tier
		_story_tier = -1
	var g := Tiers.group_of(_tier)
	if _group_ok(g):
		return
	if anth:
		if _top_open(2) >= 0:
			_story_tier = _tier
			_tier = Tiers.ABYSS
		else:
			_tier = 0
		return
	_tier = maxi(_top_open(1), 0)


func _refresh_tiers() -> void:
	for c in _group_box.get_children() + _sub_box.get_children():
		c.queue_free()
	var cur_g := Tiers.group_of(_tier)
	var anth := RegionDefs.act_is_anthology(_act)
	for g in Tiers.GROUPS.size():
		if anth:
			break
		var top := _top_open(g)
		var b := UiKit.button(Tiers.GROUPS[g], 11)
		b.toggle_mode = true
		b.button_pressed = g == cur_g

		if top < 0:
			b.modulate = Color(1, 1, 1, 0.45)
			b.button_pressed = false
			b.pressed.connect( func():
				b.set_pressed_no_signal(false)
				_tier_info.text = _unlock_hint(g))
			_group_box.add_child(b)
			continue
		b.pressed.connect( func():
			_tier = top
			if not _group_ok(g) and _act_open(_session, 3):
				_act = 3
			_refresh())
		_group_box.add_child(b)
	if cur_g == 2:
		var top_l := Tiers.layer(_session.tier_open())
		var cur_l := Tiers.layer(_tier)
		for step: int in [-10, -1, 0, 1, 10]:
			if step == 0:
				_sub_box.add_child(UiKit.label(("深渊 第 %d 层" if anth else "第 %d 层") % cur_l, 12, UiKit.GOLD))
				continue
			var to := clampi(cur_l + step, 0, top_l)
			var b := UiKit.button(("-" if step < 0 else "+") + ("10" if absi(step) == 10 else ""), 11, 30)
			var locked_up := step > 0 and to == cur_l
			b.disabled = to == cur_l and not locked_up
			if locked_up:
				b.modulate = Color(1, 1, 1, 0.45)
			b.pressed.connect( func():
				if locked_up:
					_tier_info.text = ("第 %d 层是深渊最深的一层。" % Tiers.ABYSS_MAX) if cur_l >= Tiers.ABYSS_MAX\
					else "第 %d 层还没开：在第 %d 层打倒第四幕起任意一幕的幕 Boss（比如门里的暗黑之神），就开下一层。" % [cur_l + 1, top_l]
					return
				_tier = Tiers.ABYSS + to
				_story_tier = -1
				_refresh())
			_sub_box.add_child(b)
	elif cur_g > 0:
		for s in 3:
			var t := Tiers.index(cur_g, s)
			var locked := t > _session.tier_open()
			var b := UiKit.button(Tiers.SUBS[s], 11, 26)
			b.toggle_mode = true
			b.button_pressed = t == _tier
			b.disabled = locked
			b.pressed.connect( func():
				_tier = t
				_refresh())
			_sub_box.add_child(b)
	if _tier >= Tiers.ABYSS:
		var lay := Tiers.layer(_tier)
		var next_m := -1
		for ml: int in Tiers.ABYSS_MILESTONES:
			if ml >= lay and not _session.tier_cleared(Tiers.MILESTONE_KEY + ml):
				next_m = ml
				break
		var tail := _abyss_power_hint(lay) + (" · 第 %d 层首次通关：技能点 +1、全抗 +5%%" % next_m if next_m >= 0 else "")
		var mult := _mult_text(AbyssConfig.life_mult(lay), AbyssConfig.dmg_mult(lay))
		_tier_info.text = "第四幕起 · 怪物 %d 级%s · 抗性 %d · %s" % [Tiers.level(_tier), mult, int(Tiers.res_penalty(_tier)), tail]
	elif RegionDefs.act_is_anthology(_act):
		_tier_info.text = "怪物 %d 级 · 抗性 %d · 和噩梦 Ⅲ 一样" % [Tiers.level(3), int(Tiers.res_penalty(3))]
	elif _tier > 0:
		var next := "深渊" if _tier == Tiers.ABYSS - 1 else Tiers.tier_name(_tier + 1)
		var opens := "、开放%s" % next if _tier + 1 > _session.tier_open() else ""
		var cleared := "已通关" if _session.tier_cleared(_tier) else "打倒暗黑之神：技能点 +1、全抗 +5%" + opens
		_tier_info.text = "怪物 %d 级 · 抗性 %d · %s" % [Tiers.level(_tier), int(Tiers.res_penalty(_tier)), cleared]
	else:
		_tier_info.text = "按区域的等级"


static func _mult_text(life: float, dmg: float) -> String:
	var f := func(x: float) -> String: return ("%.1f" % x) if x < 100.0 else str(roundi(x))
	if life <= 1.001 and dmg <= 1.001:
		return ""
	if f.call(life) == f.call(dmg):
		return " · 血量、伤害 ×%s" % f.call(life)
	return " · 血量 ×%s、伤害 ×%s" % [f.call(life), f.call(dmg)]


func _abyss_power_hint(lay: int) -> String:
	var top := Tiers.layer(_session.tier_open())
	if _session.abyss_challenge(lay):
		var r := AbyssConfig.record_range()
		return "挑战：打倒 Boss 开下一层、深渊之力 +%d～%d" % [r.x, r.y]
	var fail := _session.abyss_fail()
	var left := _session.abyss_chances()
	if fail < 0 or left <= 0:
		return "这层拿不到深渊之力：先去挑战第 %d 层" % top
	var r2 := AbyssConfig.farm_range(fail - lay)
	if r2 == Vector2i.ZERO:
		return "这层太浅，拿不到深渊之力"
	return "打倒 Boss：深渊之力 +%d～%d（还能拿 %d 次）" % [r2.x, r2.y, left]


func _refresh() -> void:
	if not _act_open(_session, _act):
		_act = 0
	if _tier_row.visible:
		_fit_tier()
		_refresh_tiers()
	for i in _act_buttons.size():
		_act_buttons[i].button_pressed = i == _act
		_act_buttons[i].disabled = not _act_open(_session, i)
	_acts.show_index(_act)
	for c in _list.get_children():
		c.queue_free()
	var bonus: Array = _session.hero.get("bonus_maps", []) if _tier > 0 else []
	for id: StringName in _act_maps(_act):
		var active := _can_go(_session, id)
		var here := id == current_region and _tier == _session.tier()
		var text := ("● " if active else "○ ") + ("支线 · " if RegionDefs.is_side(id) else "") + String(RegionDefs.get_def(id).title) + (" · Boss" if _boss_of(id) != "" else "")\
		+ (" · 支线" if _side_title(id) != "" else "")\
		+ (" ★" if String(id) in bonus else "") + ("　任务" if id == focus else "") + ("　当前" if here else "")
		var b := UiKit.button(text, 12)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.button_pressed = id == _selected
		b.disabled = not active
		if (String(id) in bonus or id == focus) and active:
			b.add_theme_color_override("font_color", UiKit.GOLD)
		b.pressed.connect( func():
			_selected = id
			_refresh())
		_list.add_child(b)
	if not _can_go(_session, _selected) or RegionDefs.act_of(_selected) != _act or (RegionDefs.is_side(_selected) and not test_mode(_session)):
		_selected = RegionDefs.act_town(_act)
		if not _can_go(_session, _selected):
			_selected = RegionDefs.ACTS[_act].get("entry", _selected)
	var def := RegionDefs.get_def(_selected)
	_title.text = def.title
	_sub.text = "%s · %s · %s" % [Tiers.tier_name(_tier), RegionDefs.act_name(_act), "城镇" if def.kind == "town" else ("支线" if RegionDefs.is_side(_selected) else "区域 %d" % RegionDefs.ACTS[_act].order.find(_selected))]
	var lv := RegionDefs.level_range(_selected, _tier)
	if lv.is_empty():
		_levels.text = "安全区域"
	elif int(lv[0]) == int(lv[1]):
		_levels.text = "怪物等级 %d" % int(lv[0])
	else:
		_levels.text = "怪物等级 %d～%d" % lv
	var bn := _boss_of(_selected)
	var sn := _side_title(_selected)
	var parts: Array[String] = []
	if bn != "":
		var b: StringName = RegionDefs.get_def(_selected).get("boss", &"")
		if _tier >= Tiers.ABYSS and not AbyssConfig.power_of(b).is_empty():
			var m := _session.power_variety(b)
			parts.append("Boss：%s · 深渊之力给 %d%%%s" % [bn, roundi(m * 100.0), "" if m >= 0.999 else "（最近打得多，换别的 Boss 拿得多）"])
		else:
			parts.append("Boss：%s" % bn)
	if sn != "":
		parts.append("支线：%s（%s，尽头有大宝箱）" % [sn, "打过了" if World.side_done(_selected, _session) else "还没打"])
	_boss.text = "\n".join(parts)
	_boss.visible = not parts.is_empty()
	_bonus.visible = String(_selected) in bonus
	if _tier > 0 and RegionDefs.act_is_anthology(_act):
		_note.text = "★ 加成区域每次回城重新挑。"
	elif _tier > 0:
		_note.text = "难度档位里每次进图都是新的布局。★ 加成区域每次回城重新挑。"
	else:
		_note.text = "传送后，现在的地图会作废，重新生成。"
	if focus != &"" and _selected == focus and focus_note != "":
		_note.text = focus_note
	_note.add_theme_color_override("font_color", UiKit.GOLD if focus != &"" and _selected == focus else UiKit.DIM)
	var same := _selected == current_region and _tier == _session.tier()
	_go.disabled = same
	_show_boss_list()


func _side_title(id: StringName) -> String:
	var sid: StringName = RegionDefs.get_def(id).get("side", &"")
	return String(RegionDefs.get_def(sid).get("title", "")) if RegionDefs.REGIONS.has(sid) else ""


func _boss_of(id: StringName) -> String:
	var b: StringName = RegionDefs.get_def(id).get("boss", &"")
	return String(MonsterDefs.DEFS[b].name) if b != &"" and MonsterDefs.DEFS.has(b) else ""


func _show_boss_list() -> void:
	for c in [_title, _sub, _levels, _note]:
		c.visible = not _boss_mode
	_boss.visible = not _boss_mode and _boss.text != ""
	if _boss_mode:
		_bonus.visible = false
	_boss_list.visible = _boss_mode
	_go.visible = not _boss_mode
	if not _boss_mode:
		return
	var order: Array = RegionDefs.ACTS[_act].order
	var lines: Array[String] = ["%s的 Boss：" % RegionDefs.act_name(_act)]
	for i in order.size():
		var id: StringName = order[i]
		if RegionDefs.is_stage(id):
			var sb: StringName = RegionDefs.get_def(id).get("stage_boss", &"")
			if MonsterDefs.DEFS.has(sb):
				lines.append("· %s —— 「%s」（在「%s」和篝火边的化身说话，选开战）" % [String(MonsterDefs.DEFS[sb].name),
					RegionDefs.get_def(id).title, RegionDefs.get_def(RegionDefs.ACTS[_act].town).title])
			continue
		var bn := _boss_of(id)
		if bn == "" or not RegionDefs.in_list(id):
			continue
		var where := "「%s」" % RegionDefs.get_def(id).title
		if not RegionDefs.has_waypoint(id) and i > 0:
			where += "（从「%s」的传送门进去）" % RegionDefs.get_def(order[i - 1]).title
		lines.append("· %s —— %s" % [bn, where])
	if lines.size() == 1:
		lines.append("这一幕没有 Boss")
	_boss_list.text = "\n".join(lines)
