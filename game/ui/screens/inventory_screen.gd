class_name InventoryScreen
extends UiScreen


const StatView = preload("res://game/ui/stat_view.gd")
const Gear = preload("res://game/items/equipment.gd")
const Inventory = preload("res://game/items/inventory_actions.gd")
const Merchant = preload("res://game/items/merchant.gd")

signal codex_requested

const EQUIP_LAYOUT := ["", "helm", "amulet", "weapon", "armor", "offhand", "gloves", "belt", "ring1", "", "boots", "ring2"]
const SLOT_ICONS := {"helm": "helm", "amulet": "amulet", "weapon": "weapon", "armor": "armor", "offhand": "offhand",
	"gloves": "gloves", "belt": "belt", "ring1": "ring", "ring2": "ring", "boots": "boots"}
const BP_COLS := 5
const BAG_CELL := 42.0
const EQUIP_CELL := 42.0
const CELL_GAP := 3
const LEFT_W := 170.0
const MAT_KINDS := {"rune": "符文", "gem": "宝石", "essence": "精华", "key": "钥匙"}

var in_town := false

var _tab := 0
var _sel: Dictionary = {}
var _sel_slot := ""
var _cmps: Array = []
var _cmp_i := 0
var _cmp_merc := false
var _equip_slots := {}
var _bag_slots: Array = []
var _stats: VBoxContainer
var _tab_title: Button
var _center: VBoxContainer
var _detail: ItemDetail
var _picking := false
var _checked: Array = []
var _pick_panel: VBoxContainer
var _pick_btn: Button


func _init() -> void:
	title = "背包"


func _build() -> void:
	var st := _session.inventory()
	var t := UiKit.tabs(["背包", "材料", "雇佣兵"], 0, func(i):
		_tab = i
		if i != 0 and _picking:
			_set_picking(false)
		_bag_slots.clear()
		_refresh())
	_tab_title = t.get_child(0)
	tabs_box.add_child(t)
	var codex := UiKit.button("图鉴", 11)
	codex.pressed.connect( func(): codex_requested.emit())
	var sort := UiKit.button("整理", 11)
	sort.pressed.connect(_sort)
	var lock_best := UiKit.button("整理上锁", 11)
	lock_best.pressed.connect(_lock_best)
	_pick_btn = UiKit.button("批量", 11)
	_pick_btn.pressed.connect( func(): _set_picking( not _picking))
	for b in [codex, sort, lock_best, _pick_btn]:
		actions_box.add_child(b)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(LEFT_W, 0)
	left.add_theme_constant_override("separation", 4)
	row.add_child(left)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 2)
	var gc := CenterContainer.new()
	gc.add_child(grid)
	left.add_child(gc)
	for slot in EQUIP_LAYOUT:
		if slot == "":
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(EQUIP_CELL, EQUIP_CELL)
			gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			grid.add_child(gap)
			continue
		var s := ItemSlot.new(EQUIP_CELL)
		s.empty_icon = load(Items.ICON_DIR + SLOT_ICONS[slot] + ".png")
		s.empty_text = Items.SLOT_NAMES[slot]
		s.tooltip_text = Items.SLOT_NAMES[slot]
		s.pressed.connect( func(): _pick_equipped(slot))
		s.long_pressed.connect( func(): _toggle_lock(st.equipped.get(slot, {})))
		grid.add_child(s)
		_equip_slots[slot] = s
	left.add_child(UiKit.rule())
	_stats = VBoxContainer.new()
	_stats.add_theme_constant_override("separation", -1)
	left.add_child(_stats)

	_center = VBoxContainer.new()
	_center.custom_minimum_size = Vector2(BP_COLS * BAG_CELL + (BP_COLS - 1) * CELL_GAP + 6.0, 0)
	_center.add_theme_constant_override("separation", 4)
	row.add_child(_center)

	var right := column(1)
	row.add_child(right)
	_detail = ItemDetail.new()
	_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail.compare_picked.connect( func(i):
		_cmp_i = i
		_refresh())
	right.add_child(_detail)
	_pick_panel = VBoxContainer.new()
	_pick_panel.add_theme_constant_override("separation", 6)
	_pick_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pick_panel.visible = false
	right.add_child(_pick_panel)
	_refresh()


func _refresh() -> void:
	var st := _session.inventory()
	var lv := int(_session.hero.get("level", 1))

	_cmps = []
	_cmp_merc = false
	if not _sel.is_empty() and _sel_slot == "":
		var hero_ok := Gear.allowed(_session, _sel, false)
		if hero_ok:
			_cmps = _compares(_sel)
		if _merc_can_wear(_sel) and ( not hero_ok or _tab == 2):
			_cmps = _merc_compares(_sel)
			_cmp_merc = true
	_cmp_i = clampi(_cmp_i, 0, maxi(_cmps.size() - 1, 0))
	var hero_cmp: Dictionary = _cmps[_cmp_i] if not _cmps.is_empty() and not _cmp_merc else {}
	var fits: Array = _fit_slots(_sel) if not hero_cmp.is_empty() else []
	for slot in _equip_slots:
		var s: ItemSlot = _equip_slots[slot]
		s.item = st.equipped.get(slot, {})
		s.selected = _sel_slot == slot
		s.unusable = false
		s.fit = slot in fits
		s.will_remove = not hero_cmp.is_empty() and st.equipped.has(slot) and _knocked_off(_sel, slot)
		s.badge = "比" if fits.size() > 1 and slot == fits[_cmp_i] else ""

	var sb := StatBlock.compute_for(_session, st.equipped, lv)
	var sum := StatView.format_values(sb.display())
	var delta: Dictionary = hero_cmp.get("delta", {})
	UiScreen.clear(_stats)
	var rows := [["伤害（每秒）", "护甲"], ["生命", "格挡率"], ["火焰抗性", "冰冷抗性"], ["闪电抗性", "毒素抗性"]]
	if sum.has("法术伤害"):
		rows[0] = ["法术伤害", "法术增强"]
		rows.insert(1, ["施法速度", "护甲"])
	for pair in rows:
		var h := HBoxContainer.new()
		for k in pair:
			var cell := HBoxContainer.new()
			cell.add_theme_constant_override("separation", 2)
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var pct := "%" if k in ["法术增强", "施法速度", "格挡率", "移动速度"] and sum.has("法术伤害") else ""
			var full := " 满" if String(k).ends_with("抗性") and float(sum.get(k, 0.0)) >= StatBlock.RES_CAP else ""
			cell.add_child(UiKit.label("%s %d%s%s" % [String(k).replace("（每秒）", "").replace("抗性", "抗"), int(sum.get(k, 0.0)), pct, full], 11))
			var d := float(delta.get(k, 0.0))
			if absf(d) >= 0.5:
				cell.add_child(UiKit.label("%s%d" % ["↑" if d > 0.0 else "↓", absi(roundi(d))], 11, UiKit.UP if d > 0.0 else UiKit.DOWN))
			h.add_child(cell)
		_stats.add_child(h)
	if sb.res_penalty != 0.0:
		_stats.add_child(UiKit.label("%s：抗性 %d（已算进上面）" % [Tiers.tier_name(_session.tier()), int(sb.res_penalty)], 11, UiKit.DIM))
	var lv_row := HBoxContainer.new()
	lv_row.add_theme_constant_override("separation", 6)
	lv_row.add_child(UiKit.label("Lv %d · 经验 %d%%" % [lv, roundi(Progression.exp_ratio(_session.hero) * 100.0)], 11, UiKit.DIM))
	lv_row.add_child(_abyss_power_row())
	_stats.add_child(lv_row)
	_tab_title.text = "背包 %d/%d" % [st.backpack.size(), Items.BACKPACK_SIZE]
	_sync_center()
	_show_detail()


func _abyss_power_row() -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var free := _session.power_free()
	b.text = "深渊之力 %d" % _session.power_total() + ("（%d 点没分）" % free if free > 0 else "")
	b.add_theme_font_size_override("font_size", 11)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, UiKit.GOLD)
	for k in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var s := StyleBoxEmpty.new()
		s.content_margin_top = 1
		s.content_margin_bottom = 1
		b.add_theme_stylebox_override(k, s)
	b.pressed.connect( func():
		SceneFeedback.of(self).play(&"ui_click", -10.0, 0.04)
		var bp := BossPowerPanel.new()
		bp.changed.connect(_refresh)
		add_child(bp))
	return b


static func _fit_slots(it: Dictionary) -> Array:
	return Gear.slots_for(it)


func _knocked_off(it: Dictionary, slot: String) -> bool:
	return slot in Gear.conflicts(_session.inventory().equipped, it, Items.slot_of(it))


func _sync_center() -> void:
	if _tab == 0:
		if _bag_slots.is_empty():
			_build_bag()
		_update_bag()
		return
	_refresh_center()


func _build_bag() -> void:
	UiScreen.clear(_center)
	_bag_slots.clear()
	var sc := DragScroll.new()
	_center.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = BP_COLS
	grid.add_theme_constant_override("h_separation", CELL_GAP)
	grid.add_theme_constant_override("v_separation", CELL_GAP)
	sc.add_child(grid)
	for i in Items.BACKPACK_SIZE:
		var s := ItemSlot.new(BAG_CELL)
		s.pressed.connect( func(): _pick_bag(i))
		s.long_pressed.connect( func(): _lock_bag(i))
		grid.add_child(s)
		_bag_slots.append(s)
	_center.add_child(UiKit.label("按住任何地方上下拖 · 长按锁定 / 解锁", 11, UiKit.DIM))


func _update_bag() -> void:
	var st := _session.inventory()
	for i in _bag_slots.size():
		var s: ItemSlot = _bag_slots[i]
		var it: Dictionary = st.backpack[i] if i < st.backpack.size() else {}
		s.item = it
		s.selected = not it.is_empty() and _sel_slot == "" and is_same(it, _sel)
		s.unusable = not it.is_empty() and not _picking and not _hero_can_wear(it)
		s.checked = _picking and not it.is_empty() and _is_checked(it)
		s.faded = false


func _hero_can_wear(it: Dictionary) -> bool:
	return Gear.level_ok(_session, it) and Gear.allowed(_session, it, false)


func _pick_bag(i: int) -> void:
	var bp: Array = _session.inventory().backpack
	if i >= bp.size():
		return
	if _picking:
		_toggle_check(bp[i])
		return
	_pick(bp[i])


func _lock_bag(i: int) -> void:
	var bp: Array = _session.inventory().backpack
	if i < bp.size():
		_toggle_lock(bp[i])
		if _picking:
			_update_pick()


func _refresh_center() -> void:
	UiScreen.clear(_center)
	var st := _session.inventory()
	var sl := scroll_list(4)
	_center.add_child(sl[0])
	if _tab == 2:
		_merc_page(sl[1])
		return

	for kind in MAT_KINDS:
		sl[1].add_child(UiKit.label(MAT_KINDS[kind], 12, UiKit.GOLD))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 6)
		flow.add_theme_constant_override("v_separation", 4)
		sl[1].add_child(flow)
		for m in st.materials:
			if m.kind != kind:
				continue
			var h := HBoxContainer.new()
			var s := ItemSlot.new(BAG_CELL)
			s.item = m
			s.count = int(m.count)
			h.add_child(s)
			h.add_child(UiKit.label(String(m.name), 11))
			flow.add_child(h)


func _merc_page(box: VBoxContainer) -> void:
	var data := MercDefs.current(_session)
	if data.is_empty():
		var none := UiKit.label("还没有雇佣兵。\n回城找老雷格（每个城镇都有他），花点金币雇一个。", 12, UiKit.DIM)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(none)
		return
	var st := _session.inventory()
	var lv := int(_session.hero.get("level", 1))
	var k: Dictionary = MercDefs.KINDS[data.kind]
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	var pic := TextureRect.new()
	pic.texture = load(k.texture)
	pic.custom_minimum_size = Vector2(48, 48)
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if data.get("down", false):
		pic.modulate = Color(0.5, 0.46, 0.46)
	head.add_child(pic)
	var who := VBoxContainer.new()
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.add_theme_constant_override("separation", 1)
	who.add_child(UiKit.label("%s · %s · Lv %d" % [k.name, k.tag, lv], 13, UiKit.GOLD))
	if data.get("down", false):
		who.add_child(UiKit.label("倒下了 · 回城找老雷格复活", 11, UiKit.RED))
	else:
		who.add_child(UiKit.label(String(k.role), 11, UiKit.DIM))
	head.add_child(who)
	box.add_child(head)
	var slots := GridContainer.new()
	slots.columns = BP_COLS
	slots.add_theme_constant_override("h_separation", CELL_GAP)
	slots.add_theme_constant_override("v_separation", 2)
	for slot: String in MercDefs.SLOTS:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 1)
		var s := ItemSlot.new(EQUIP_CELL)
		s.empty_icon = load(Items.ICON_DIR + SLOT_ICONS[slot] + ".png")
		s.item = st.merc.get(slot, {})
		s.selected = _sel_slot == "merc:" + slot
		s.pressed.connect( func(): _pick_merc(slot))
		s.long_pressed.connect( func(): _toggle_lock(st.merc.get(slot, {})))
		col.add_child(s)
		var name_l := UiKit.label(Items.SLOT_NAMES["ring" if slot.begins_with("ring") else slot], 11, UiKit.DIM)
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(name_l)
		slots.add_child(col)
	box.add_child(slots)
	var sb := MercDefs.compute(_session, String(data.kind), st.merc, lv)
	box.add_child(UiKit.label("生命 %d · 伤害 %d · 护甲 %d · 格挡 %d%%" % [roundi(sb.life), roundi(sb.dps()), roundi(sb.armor), roundi(sb.block)], 11))
	box.add_child(UiKit.rule("技能"))
	for pair: Array in k.skills:
		var line := UiKit.label("%s：%s" % [pair[0], pair[1]], 11)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(line)


func _pick_merc(slot: String) -> void:
	var it: Dictionary = _session.inventory().merc.get(slot, {})
	if it.is_empty():
		flash("这一格是空的 · 在背包页点一件装备，选「给雇佣兵」")
		return
	_sel = it
	_sel_slot = "merc:" + slot
	_refresh()


func _give_merc(it: Dictionary) -> void:
	var slot := MercDefs.slot_for(it, _session.inventory().merc)
	_show_exchange(Gear.equip(_session, it, slot, true), it, true)


func _merc_take_off(slot: String) -> void:
	_show_exchange(Gear.unequip(_session, slot, true))


func _merc_can_wear(it: Dictionary) -> bool:
	return Gear.allowed(_session, it, true)


func _merc_compares(it: Dictionary) -> Array:
	var kind := String(MercDefs.current(_session).kind)
	var lv := int(_session.hero.get("level", 1))
	var cur: Dictionary = _session.inventory().merc
	var slot := MercDefs.slot_for(it, cur)
	var plan := Gear.plan(cur, it, slot, true)
	var delta := StatBlock.diff(MercDefs.compute(_session, kind, plan.slots, lv), MercDefs.compute(_session, kind, cur, lv))
	return [{"label": "雇佣兵换上以后", "items": plan.returned,
		"delta": StatView.format_values(delta, true),
		"head": "伤害（每秒）" if slot == "weapon" else "护甲"}]


func _pick(it: Dictionary) -> void:
	var eq: Dictionary = _session.inventory().equipped
	_sel = it
	_sel_slot = ""
	_cmp_i = 1 if Items.slot_of(it) == "ring" and eq.has("ring1") and not eq.has("ring2") else 0
	it.new = false
	_refresh()


func _pick_equipped(slot: String) -> void:
	if _sel_slot == "" and not _cmp_merc and _cmps.size() > 1 and slot in _fit_slots(_sel):
		_cmp_i = _fit_slots(_sel).find(slot)
		_refresh()
		return
	var it: Dictionary = _session.inventory().equipped.get(slot, {})
	if it.is_empty():
		return
	_sel = it
	_sel_slot = slot
	_cmp_i = 0
	_refresh()


func _show_detail() -> void:
	if _sel.is_empty():
		_detail.show_hint("点一件装备查看详情\n点装备栏里的部位，看身上这件")
		return
	var it := _sel
	var lock_text := "解锁" if it.get("locked", false) else "锁定"
	var socket := []
	if int(it.get("sockets", 0)) > it.get("socketed", []).size():
		socket = [["镶嵌", func(): _socket(it)]]
	if _sel_slot.begins_with("merc:"):
		var mslot := _sel_slot.trim_prefix("merc:")
		_detail.show_item(it, [], [["卸下", func(): _merc_take_off(mslot)], [lock_text, func(): _toggle_lock(it)]] + socket)
		return
	if _sel_slot != "":
		_detail.show_item(it, [], [["卸下", func(): _unequip(_sel_slot)], [lock_text, func(): _toggle_lock(it)]] + socket)
		return
	var ok := _hero_can_wear(it)
	var wear := "穿上"
	if Items.slot_of(it) == "ring" and Items.usable_by(it, _session.class_id()):
		wear = "穿上（%s）" % Items.SLOT_NAMES[_ring_slot()]
	var buttons := [[wear, func(): _equip(it), ok], [lock_text, func(): _toggle_lock(it)], ["分解", func(): _salvage(it)]]
	if _merc_can_wear(it):
		buttons.insert(1, ["给雇佣兵", func(): _give_merc(it), Gear.level_ok(_session, it)])
	if in_town:
		buttons.append(["出售", func(): _sell(it)])

	_detail.show_item(it, _cmps, buttons + socket, [], _cmp_i)


func _ring_slot() -> String:
	return "ring2" if _cmp_i == 1 else "ring1"


func _compares(it: Dictionary) -> Array:
	var eq: Dictionary = _session.inventory().equipped
	var slot := Items.slot_of(it)
	if slot == "ring":
		return [
			{"label": "换上以后", "pick": "比戒指 1", "items": [eq.ring1] if eq.has("ring1") else [], "delta": _delta(it, "ring1"), "head": StatView.label(Items.headline(it, _session.class_id()))},
			{"label": "换上以后", "pick": "比戒指 2", "items": [eq.ring2] if eq.has("ring2") else [], "delta": _delta(it, "ring2"), "head": StatView.label(Items.headline(it, _session.class_id()))},
		]
	var worn: Array = Gear.plan(eq, it, slot).returned
	return [{"label": "换上以后", "items": worn, "delta": _delta(it, slot), "head": StatView.label(Items.headline(it, _session.class_id()))}]


func _delta(it: Dictionary, slot: String) -> Dictionary:
	var lv := int(_session.hero.get("level", 1))
	var cur: Dictionary = _session.inventory().equipped
	var eq := _equipped_after(cur, it, slot)
	return StatView.format_values(StatBlock.diff(StatBlock.compute_for(_session, eq, lv), StatBlock.compute_for(_session, cur, lv)), true)


static func _equipped_after(cur: Dictionary, it: Dictionary, slot: String) -> Dictionary:
	return Gear.plan(cur, it, slot).slots


func _equip(it: Dictionary) -> void:
	var slot := Items.slot_of(it)
	_put_on(it, _ring_slot() if slot == "ring" else slot)


func _put_on(it: Dictionary, slot: String) -> void:
	_show_exchange(Gear.equip(_session, it, slot), it)


func _unequip(slot: String) -> void:
	_show_exchange(Gear.unequip(_session, slot))


func _show_exchange(result: int, item: Dictionary = {}, merc := false) -> void:
	match result:
		Gear.Result.OK:
			SceneFeedback.of(self).play(&"item_equip", -6.0 if item.is_empty() else -4.0)
			_changed()
		Gear.Result.FULL:
			flash("背包满了")
		Gear.Result.INVALID:
			if not Gear.level_ok(_session, item):
				var who := "雇佣兵" if merc else "你"
				flash("需求等级 %d，%s现在 %d 级" % [int(item.req), who, int(_session.hero.get("level", 1))])
			else:
				flash("雇佣兵无法穿戴" if merc else "%s用不了，可以给雇佣兵" % ClassDefs.display_name(_session.class_id()))
		_:
			flash("装备已移动，请重新选择")


func _changed() -> void:
	_sel = {}
	_sel_slot = ""
	_cmp_i = 0
	_refresh()


func _toggle_lock(it: Dictionary) -> void:
	if it.is_empty():
		return
	Inventory.toggle_lock(_session, it)
	flash("已锁定" if it.locked else "已解锁")
	_refresh()


func _salvage(it: Dictionary) -> void:
	if it.get("locked", false):
		flash("先解锁")
		return
	UiKit.confirm(self, "分解「%s」？\n会得到 %s ×1" % [it.name, _essence_of(it)], func():
		if Inventory.salvage(_session, [it]).is_empty():
			flash("装备已移动或锁定")
			return
		_sel = {}
		flash("得到 %s ×1" % _essence_of(it))
		_refresh(), "分解")


func _sell(it: Dictionary) -> void:
	if it.get("locked", false):
		flash("先解锁")
		return
	var price := Items.sell_price(it)
	UiKit.confirm(self, "出售「%s」，得到 %d 金币？\n商人是奸商：卖价很低，分解通常更划算" % [it.name, price], func():
		if not Merchant.sell(_session, [it]):
			flash("装备已移动或锁定")
			return
		SceneFeedback.of(self).play(&"coins", -4.0)
		_sel = {}
		refresh_gold()
		_refresh(), "出售")


func _socket(it: Dictionary) -> void:
	var v := popup("选择要镶嵌的宝石或符文", 260)

	var sl := scroll_list(4)
	sl[0].custom_minimum_size = Vector2(0, 190)
	v.add_child(sl[0])
	var any := false
	for m in _session.inventory().materials:
		if not m.kind in ["rune", "gem"] or int(m.count) <= 0:
			continue
		any = true
		var b := UiKit.button("%s %s ×%d" % [MAT_KINDS[m.kind], m.name, int(m.count)], 12)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect( func():
			UiScreen.close_popup(v)
			UiKit.confirm(self, "把「%s」镶进「%s」？\n镶进去就取不出来。" % [m.name, it.name], func():
				if not Inventory.socket(_session, it, String(m.id)):
					flash("装备、孔位或材料已变更")
					return
				var rw := Items.runeword_of(it)
				flash("做成了符文之语「%s」！" % rw.name if not rw.is_empty() else "镶嵌完成")
				_refresh(), "镶嵌"))
		sl[1].add_child(b)
	if not any:
		sl[0].custom_minimum_size = Vector2.ZERO
		sl[1].add_child(UiKit.label("材料页里没有宝石或符文", 11, UiKit.DIM))


func _sort() -> void:
	Inventory.sort_bag(_session)
	_refresh()


func _lock_best() -> void:
	var n := Inventory.lock_best(_session)
	flash("锁上了 %d 件：同样的装备里装等最高的那件" % n if n > 0 else "没有要锁的：同样的装备里装等最高的那件都锁好了")
	_refresh()


func _salvage_list() -> Array:
	return _checked.filter( func(it): return not it.get("locked", false))


func _set_picking(on: bool) -> void:
	if on and _tab != 0:
		_tab_title.pressed.emit()
	_picking = on
	_checked = []
	if on:
		_sel = {}
		_sel_slot = ""
	_pick_btn.text = "退出批量" if on else "批量"
	_detail.visible = not on
	_pick_panel.visible = on
	_refresh()
	_update_pick()


func _is_checked(it: Dictionary) -> bool:
	return _checked.any( func(x): return is_same(x, it))


func _toggle_check(it: Dictionary) -> void:
	if _is_checked(it):
		_uncheck(it)
	else:
		_checked.append(it)
	_update_bag()
	_update_pick()


func _uncheck(it: Dictionary) -> void:
	for i in range(_checked.size() - 1, -1, -1):
		if is_same(_checked[i], it):
			_checked.remove_at(i)


func _all_checked(q: int) -> bool:
	var any := false
	for it in _session.inventory().backpack:
		if int(it.quality) == q:
			any = true
			if not _is_checked(it):
				return false
	return any


func _lock_checked(on: bool) -> void:
	var n := Inventory.set_locked(_session, _checked, on)
	flash(("锁定了 %d 件" if on else "解锁了 %d 件") % n)
	_update_bag()
	_update_pick()


func _update_pick() -> void:
	if not _picking:
		return
	UiScreen.clear(_pick_panel)
	var bp: Array = _session.inventory().backpack
	_checked = _checked.filter( func(x): return bp.any( func(y): return is_same(x, y)))
	_pick_panel.add_child(UiKit.label("批量", 14, UiKit.GOLD))
	_pick_panel.add_child(UiKit.label("点背包里的装备打勾 / 取消", 11, UiKit.DIM))
	var quick := HBoxContainer.new()
	quick.add_theme_constant_override("separation", 4)
	_pick_panel.add_child(quick)
	var quick2 := HBoxContainer.new()
	quick2.add_theme_constant_override("separation", 4)
	_pick_panel.add_child(quick2)
	for q in 5:
		var on := _all_checked(q)
		var b := UiKit.button(("取消%s" if on else "全选%s") % ["白", "绿", "蓝", "橙", "紫"][q], 11)
		b.add_theme_color_override("font_color", UiKit.QUALITY[q])
		b.pressed.connect( func():
			for it in _session.inventory().backpack:
				if int(it.quality) == q:
					_uncheck(it)
					if not on:
						_checked.append(it)
			_update_bag()
			_update_pick())
		(quick if q < 3 else quick2).add_child(b)
	var none := UiKit.button("全不选", 11)
	none.pressed.connect( func():
		_checked = []
		_update_bag()
		_update_pick())
	quick2.add_child(none)
	_pick_panel.add_child(UiKit.rule())
	var sv := _salvage_list()
	var locked_n := _checked.size() - sv.size()
	_pick_panel.add_child(UiKit.label("选了 %d 件%s" % [_checked.size(), "（上锁的 %d 件）" % locked_n if locked_n > 0 else ""], 13, UiKit.TEXT))
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 6)
	_pick_panel.add_child(lrow)
	var lk := UiKit.button("锁定", 12, 70)
	lk.disabled = sv.is_empty()
	lk.pressed.connect( func(): _lock_checked(true))
	lrow.add_child(lk)
	var ul := UiKit.button("解锁", 12, 70)
	ul.disabled = locked_n == 0
	ul.pressed.connect( func(): _lock_checked(false))
	lrow.add_child(ul)
	var got := {}
	for it in sv:
		var e := _essence_of(it)
		got[e] = int(got.get(e, 0)) + 1
	var parts: Array = []
	for e in got:
		parts.append("%s ×%d" % [e, got[e]])
	_pick_panel.add_child(UiKit.label("分解会得到：%s" % ("、".join(parts) if not parts.is_empty() else "无"), 11, UiKit.DIM))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_pick_panel.add_child(row)
	var go := UiKit.button("分解 %d 件" % sv.size(), 12, 90)
	go.disabled = sv.is_empty()
	go.pressed.connect( func():
		var list := _salvage_list()
		UiKit.confirm(self, "分解选中的 %d 件？%s\n分解了就没了。%s" % [list.size(), _gold_warn(list), "\n上锁的 %d 件不分解。" % (_checked.size() - list.size()) if _checked.size() > list.size() else ""], func():
			_salvage_all(list, 1)
			_set_picking(false), "分解"))
	row.add_child(go)
	var quit := UiKit.button("退出", 12)
	quit.pressed.connect( func(): _set_picking(false))
	row.add_child(quit)

	if _session.offers.left_today(&"salvage_double") != 0 and not sv.is_empty():
		var ad := UiKit.ad_button("看广告 · 精华翻倍（今天还剩 %d 次）" % _session.offers.left_today(&"salvage_double"), 11)
		var watch := func():
			var list := _salvage_list()
			if not _session.offers.can_show(&"salvage_double"):
				return
			_session.offers.ad_finished.connect( func(place: StringName, rewarded: bool):
				if place != &"salvage_double":
					return
				if not rewarded:
					flash("广告没看完，没有分解")
					return
				_salvage_all(list.filter( func(it): return _session.inventory().backpack.has(it) and not it.get("locked", false)), 2)
				_set_picking(false), CONNECT_ONE_SHOT)
			_session.offers.show_ad(&"salvage_double")
		ad.pressed.connect( func():
			var warn := _gold_warn(_salvage_list())
			if warn == "":
				watch.call()
			else:
				UiKit.confirm(self, "分解选中的 %d 件？%s\n分解了就没了。" % [_salvage_list().size(), warn], watch, "继续"))
		_pick_panel.add_child(ad)


func _gold_warn(list: Array) -> String:
	var u := list.filter( func(it): return int(it.get("quality", 0)) == 3).size()
	var st := list.filter( func(it): return int(it.get("quality", 0)) == 4).size()
	var parts: Array = []
	if u > 0:
		parts.append("暗金 %d 件" % u)
	if st > 0:
		parts.append("套装 %d 件" % st)
	return "" if parts.is_empty() else "\n注意：里面有%s！" % "、".join(parts)


func _salvage_all(list: Array, times: int) -> void:
	if Inventory.salvage(_session, list, times).is_empty():
		flash("装备已移动或锁定，请重新选择")
		return
	_sel = {}
	flash("分解了 %d 件%s" % [list.size(), "，精华翻倍" if times > 1 else ""])
	_refresh()


func _essence_of(it: Dictionary) -> String:
	return String(Items.material_def(Items.salvage_result(it)).get("name", ""))
