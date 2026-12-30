class_name AlchemyScreen
extends UiScreen

const Inventory = preload("res://game/items/inventory_actions.gd")


const Alchemy = preload("res://game/items/alchemy.gd")
const RECIPES := Alchemy.RECIPES
const SALVAGE_MAX := Alchemy.SALVAGE_MAX

var _sel := 0
var guide := false
var _items: Array = []
var _mat := ""
var _gem := ""
var _affix := -1
var _free := false
var _list: VBoxContainer
var _right: VBoxContainer
var _main: VBoxContainer
var _foot: VBoxContainer
var _ess: Label


func _init() -> void:
	title = "炼金台"


func _build() -> void:
	tabs_box.add_child(UiKit.label(World.keeper_name(&"alchemy", _session), 12, UiKit.DIM))
	_ess = UiKit.label("", 11)
	actions_box.add_child(_ess)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	_list = column(26, 4)
	row.add_child(_list)
	_right = column(74, 6)
	row.add_child(_right)
	var sl := scroll_list(8)
	_right.add_child(sl[0])
	_main = sl[1]
	_foot = VBoxContainer.new()
	_foot.add_theme_constant_override("separation", 4)
	_right.add_child(_foot)
	if guide:
		for i in RECIPES.size():
			if RECIPES[i].id == "socket":
				_sel = i
	_refresh()


func unlocked(id: String) -> bool:
	return Alchemy.unlocked(_session, id)


func _clear_pick() -> void:
	_items = []
	_mat = ""
	_gem = ""
	_affix = -1


func _refresh() -> void:
	_ess.text = "魔法精华 %d · 稀有精华 %d · 传奇精华 %d" % [_session.material_count("ess_magic"), _session.material_count("ess_rare"), _session.material_count("ess_legend")]
	UiScreen.clear(_list)
	for i in RECIPES.size():
		var r: Dictionary = RECIPES[i]
		var ok := unlocked(r.id)
		var b := UiKit.button(("" if ok else "【锁】") + String(r.name), 12)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.button_pressed = i == _sel
		if not ok:
			b.add_theme_color_override("font_color", UiKit.DIM)
		b.pressed.connect( func():
			_sel = i
			_clear_pick()
			_refresh())
		_list.add_child(b)
	_list.add_child(UiKit.spacer(true))
	if not unlocked("enchant"):
		var hint := UiKit.label("完成任务「炼金师的笔记」后\n解锁带锁的配方", 11, UiKit.DIM)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_list.add_child(hint)
	_show_recipe()


func _recipe() -> Dictionary:
	return RECIPES[_sel]


func _show_recipe() -> void:
	UiScreen.clear(_main)
	UiScreen.clear(_foot)
	var r := _recipe()
	_main.add_child(UiKit.label(r.name, 14, UiKit.GOLD))
	var d := UiKit.label(r.desc, 12)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_main.add_child(d)
	if not unlocked(r.id):
		_main.add_child(UiKit.label("【锁】完成任务「炼金师的笔记」后解锁", 12, UiKit.GOLD))
		return
	if guide and r.id == "socket":
		var step := "① 点下面左边的空格子，选一件没有孔的白装或绿装" if _items.is_empty() else "② 点「执行」打孔（这一次艾琳不收钱）"
		var g := UiKit.label("艾琳：" + step, 12, Color(1.0, 0.92, 0.6))
		g.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_main.add_child(g)
	if r.id == "rune":
		var counts: Array = []
		for m in _session.inventory().materials:
			if m.kind == "rune":
				counts.append("%s ×%d" % [m.name, int(m.count)])
		_main.add_child(UiKit.label("持有符文：" + ("、".join(counts) if not counts.is_empty() else "没有"), 11, UiKit.DIM))

	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 6)
	_main.add_child(line)
	match r.id:
		"salvage":
			for i in maxi(int(r.slots), mini(_items.size() + 1, SALVAGE_MAX)):
				_slot(line, _items[i] if i < _items.size() else {}, _pick_item.bind(i))
		"rune", "gem":
			for i in 3:
				_slot(line, Items.material(_mat, 1) if _mat != "" else {}, _pick_mat)
			var rec := Items.rune_recipe(_mat) if r.id == "rune" and _mat != "" else {}
			if int(rec.get("gem_grade", 0)) > 0:
				_slot(line, Items.material(_gem, 1) if _gem != "" else {}, _pick_gem.bind(int(rec.gem_grade)))
			if rec.get("legend", false):
				_slot(line, Items.material("ess_legend", 1), Callable())
		_:
			_slot(line, _items[0] if not _items.is_empty() else {}, _pick_item.bind(0))
			var ess := _essence()
			if ess != "":
				_slot(line, Items.material(ess, _ess_need()), Callable())
	line.add_child(UiKit.label("→", 16, UiKit.DIM))
	var res := ItemSlot.new(32)
	res.item = _result_preview()
	line.add_child(res)
	var rt := UiKit.label(_result_text(), 12, UiKit.UP)
	rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(rt)

	match r.id:
		"socket":
			if not _items.is_empty():
				_main.add_child(UiKit.label("该部位最多 %d 孔" % Items.max_sockets(_items[0]), 11, UiKit.DIM))
		"reforge":
			_main.add_child(UiKit.label("全部词缀都会被替换，结果可能更差", 12, UiKit.GOLD))
		"enchant":
			if not _items.is_empty():
				_enchant_list(_items[0])
		"upgrade":
			var after := _upgrade_preview()
			if not after.is_empty():
				_main.add_child(UiKit.label("升级以后：", 11, UiKit.DIM))
				for t in _changes(_items[0], after):
					var l := UiKit.label(t, 11, UiKit.UP)
					l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					_main.add_child(l)
	var cost := _cost()
	_foot.add_child(UiKit.label("费用 %s 金币" % UiKit.gold_text(cost) if cost > 0 else "不花金币", 12))
	var go := UiKit.button("执行", 13, 90)
	go.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	go.pressed.connect(_execute)
	var left := _session.offers.left_today(&"alchemy")
	if r.id in ["reforge", "enchant"] and cost > 0 and left != 0:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(go)
		var ad := UiKit.ad_button("看广告 · 这次免金币（今天还剩 %d 次）" % left, 11)
		ad.pressed.connect(_watch_ad)
		row.add_child(ad)
		_foot.add_child(row)
	else:
		_foot.add_child(go)


func _slot(parent: Control, it: Dictionary, on_tap: Callable) -> void:
	var s := ItemSlot.new(32)
	s.item = it
	if it.has("kind"):
		s.count = int(it.count)
	if on_tap.is_valid():
		s.pressed.connect(on_tap)
	parent.add_child(s)


func _essence() -> String:
	return Alchemy.essence(_order())


func _ess_need() -> int:
	return Alchemy.essence_count(_order())


func _upgrade_preview() -> Dictionary:
	return Alchemy.upgrade_preview(_session, _order())


func _changes(before: Dictionary, after: Dictionary) -> Array:
	var out: Array = []
	for key in ["base_stats", "affixes"]:
		var a: Array = before.get(key, [])
		var b: Array = after.get(key, [])
		for i in maxi(a.size(), b.size()):
			var x := String(a[i]) if i < a.size() else "（无）"
			var y := String(b[i]) if i < b.size() else "（无）"
			if x != y:
				out.append("%s → %s" % [x, y])
	return out


func _order() -> Alchemy.Order:
	return Alchemy.Order.new(_recipe().id, _items, _mat, _gem, _affix, _free)


func _cost() -> int:
	return Alchemy.price(_session, _order())


func _enchant_list(it: Dictionary) -> void:
	var chosen := int(it.get("enchant_affix", -1))
	var times := int(it.get("enchant_count", 0))
	_main.add_child(UiKit.label("第 %d 次附魔" % (times + 1), 11, UiKit.DIM))
	var rolls: Array = it.get("rolls", [])
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	_main.add_child(grid)
	for i in rolls.size():
		var locked := chosen >= 0 and chosen != i
		var b := UiKit.button(("【锁】" if locked else "") + Items.roll_text(rolls[i], _session.class_id()), 11)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.button_pressed = i == _affix or (chosen == i and _affix < 0)
		b.disabled = locked
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.pressed.connect( func():
			_affix = i
			_show_recipe())
		grid.add_child(b)


func _pick_item(i: int) -> void:
	var r := _recipe()
	var st := _session.inventory()
	var lv := int(_session.hero.get("level", 1))
	var cands: Array = st.backpack.filter(func(it):
		return Alchemy.item_eligible(r.id, it, lv) and (r.id != "salvage" or Items.Stacks.index_of(_items, it) < 0))
	_choose(cands, func(c):
		if i < _items.size():
			_items[i] = c
		else:
			_items.append(c)
		_affix = -1)


func _pick_mat() -> void:
	var kind := "rune" if _recipe().id == "rune" else "gem"
	var cands: Array = _session.inventory().materials.filter( func(m):
		if m.kind != kind or int(m.count) < 3:
			return false
		return not Items.rune_recipe(m.id).is_empty() if kind == "rune" else Items.gem_next(m.id) != "")
	_choose(cands, func(c):
		_mat = String(c.id)
		_gem = "")


func _pick_gem(grade: int) -> void:
	var cands: Array = _session.inventory().materials.filter( func(m): return m.kind == "gem" and String(m.id).ends_with(str(grade)))
	_choose(cands, func(c): _gem = String(c.id))


func _choose(cands: Array, on_pick: Callable) -> void:
	var v := popup("选择材料", 280)
	if cands.is_empty():
		v.add_child(UiKit.label("没有符合条件的东西", 11, UiKit.DIM))
		var ok := UiKit.button("好", 12, 80)
		ok.pressed.connect( func(): UiScreen.close_popup(v))
		v.add_child(ok)
		return
	var sl := scroll_list(3)
	sl[0].custom_minimum_size = Vector2(0, 170)
	v.add_child(sl[0])
	for c in cands:
		var text := "%s ×%d" % [c.name, int(c.count)] if c.has("kind") else String(c.name)
		var b := UiKit.button(text, 12)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if not c.has("kind"):
			b.add_theme_color_override("font_color", UiKit.QUALITY[int(c.quality)])
		b.pressed.connect( func():
			UiScreen.close_popup(v)
			on_pick.call(c)
			_show_recipe())
		sl[1].add_child(b)


func _salvage_yield() -> Dictionary:
	return Inventory.salvage_yield(_items)


func _result_preview() -> Dictionary:
	match _recipe().id:
		"salvage":
			var y := _salvage_yield()
			return Items.material(String(y.keys()[0]), int(y.values()[0])) if not y.is_empty() else {}
		"rune":
			return Items.material(String(Items.rune_recipe(_mat).target), 1) if _mat != "" else {}
		"gem":
			return Items.material(Items.gem_next(_mat), 1) if _mat != "" else {}
	return _items[0] if not _items.is_empty() else {}


func _result_text() -> String:
	var r := _recipe()
	if _items.is_empty() and _mat == "":
		return "点左边的格子放材料"
	match r.id:
		"salvage":
			var parts: Array = []
			var y := _salvage_yield()
			for id in y:
				parts.append("%s ×%d" % [Items.material_def(id).get("name", id), y[id]])
			return "得到 " + "、".join(parts)
		"rune":
			var def := Items.material_def(String(Items.rune_recipe(_mat).target))
			return "%s（%s档）" % [def.get("name", ""), def.get("grade", "")]
		"gem":
			return String(Items.material_def(Items.gem_next(_mat)).get("name", ""))
		"socket":
			return "随机 1～%d 个孔" % Items.max_sockets(_items[0])
		"upgrade":
			var after := _upgrade_preview()
			if after.is_empty():
				return "已经是你现在的等级"
			return "升到 %d 级（需求等级 %d）" % [int(after.ilvl), int(after.req)]
	return ""


func _missing() -> String:
	return _error_text(Alchemy.quote(_session, _order()))


func _error_text(result: Dictionary) -> String:
	match result.error:
		&"": return ""
		&"missing_selection": return "先放入材料"
		&"gold": return "金币不够，还差 %s" % UiKit.gold_text(result.shortfall)
		&"essence":
			var name_text := String(Items.material_def(result.material).get("name", result.material))
			return "缺少 1 个%s" % name_text if result.count == 1 else "%s不够，要 %d 个" % [name_text, result.count]
		&"stack":
			return "需要 3 %s%s" % ["个" if _recipe().id == "rune" else "颗", Items.material_def(result.material).get("name", "")]
		&"gem": return "还要 1 颗%s宝石（点第 4 个格子）" % ("碎裂的" if result.grade == 1 else "完美的")
		&"affix": return "先选一条要附魔的词缀"
		&"at_level": return "这件已经是你现在的等级了"
		&"stale_item": return "装备已移动或锁定，请重新选择"
		&"locked": return "【锁】完成任务「炼金师的笔记」后解锁"
	return "当前无法执行这个配方"


func _execute() -> void:
	var result := Alchemy.execute(_session, _order(), Items.rng())
	if result.error != &"":
		flash(_error_text(result))
		return
	var item: Dictionary = result.item
	var lines: Array = []
	match _recipe().id:
		"salvage":
			for id: String in result.yields:
				lines.append(["%s ×%d" % [Items.material_def(id).get("name", id), result.yields[id]], UiKit.UP])
		"rune", "gem":
			lines.append(["得到 %s" % Items.material_def(result.output).name, UiKit.UP])
			if _session.material_count(_mat) < 3:
				_mat = ""
		"socket":
			lines.append(["「%s」打出了 %d 个孔" % [item.name, result.holes], UiKit.UP])
			if result.guide_finished:
				lines.append(["艾琳：孔打好了。在「背包」里点这件装备，选「镶嵌」，就能把宝石或符文放进去。", Color(1.0, 0.92, 0.6)])
				guide = false
		"reforge":
			lines.append(["「%s」" % item.name, UiKit.QUALITY[2]])
			var rolls: Array = result.rolls
			for i in maxi(rolls[0].size(), rolls[1].size()):
				var before: String = rolls[0][i] if i < rolls[0].size() else "（无）"
				var after: String = rolls[1][i] if i < rolls[1].size() else "（无）"
				lines.append(["%s → %s" % [before, after], UiKit.TEXT])
		"enchant":
			lines.append(["%s → %s" % result.rolls, UiKit.UP])
		"upgrade":
			lines.append(["「%s」升到 %d 级，需求等级 %d" % [item.name, int(item.ilvl), int(item.req)], UiKit.QUALITY[int(item.quality)]])
			for text: String in _changes(result.before, item):
				lines.append([text, UiKit.UP])
	_finish(lines)


func _watch_ad() -> void:
	_free = true
	var why := _missing()
	_free = false
	if why != "":
		flash(why)
		return
	if not _session.offers.can_show(&"alchemy"):
		return
	_session.offers.ad_finished.connect(_on_ad_finished, CONNECT_ONE_SHOT)
	_session.offers.show_ad(&"alchemy")


func _on_ad_finished(place: StringName, rewarded: bool) -> void:
	if place != &"alchemy":
		return
	if not rewarded:
		flash("广告没看完，这次没有免金币")
		return
	_free = true
	_execute()
	_free = false


func _finish(lines: Array) -> void:
	refresh_gold()
	SceneFeedback.of(self).play(&"alchemy", -4.0, 0.0)
	var keep: Array = _items if _recipe().id in ["reforge", "enchant", "socket"] else []
	var v := popup("结果", 320)
	for l in lines:
		var lab := UiKit.label(l[0], 12, l[1])
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(lab)
	var ok := UiKit.button("好", 12, 80)
	ok.pressed.connect( func():
		UiScreen.close_popup(v)
		var m := _mat
		_clear_pick()
		_mat = m
		_items = keep.filter( func(it): return _recipe().id != "socket")
		_refresh())
	v.add_child(ok)
