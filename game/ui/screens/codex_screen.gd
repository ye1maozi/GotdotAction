class_name CodexScreen
extends UiScreen


signal back_requested


const RW_TAGS := {"weapon": ["任意武器", "weapon"], "shield": ["盾牌", "offhand"], "two_hand": ["双手武器", "two_hand"],
	"helm": ["头盔", "helm"], "armor": ["衣服", "armor"], "staff": ["法杖", "two_hand"], "wand": ["魔杖", "weapon"]}
const STORY_TOP := 30
const TAB_NAMES := ["暗金", "套装", "符文之语"]
const TAB_QUALITY := [3, 4, 3]
var _lists: Array = []
var _tab := 0
var _sel := 0
var _grid: GridContainer
var _detail: VBoxContainer


func _init() -> void:
	title = "图鉴"
	show_gold = false


static func entries() -> Array:
	var boss_only := {}
	for t in Items.table("loot").tables.values():
		for uid in t.get("exclusive", []):
			boss_only[String(uid)] = true
	var uniq: Array = []
	for u in Items.table("uniques"):
		if not u.get("exclusive", false) or boss_only.has(String(u.id)):
			uniq.append(_entry(String(u.name), String(u.base), int(u.req_level), String(u.get("source", "全地图")), uniq.size()))
	var sets: Array = []
	for st in Items.table("sets"):
		for p in st.pieces:
			sets.append(_entry(String(p.name), String(p.base), int(p.req_level), "全地图", sets.size()) + [String(st.id)])
	var rws: Array = []
	for rw in Items.table("runewords"):
		var tag: Array = RW_TAGS.get(String(rw.tags[0]), ["任意", "weapon"])
		var runes: Array = rw.runes.map( func(r): return String(Items.by_id("runes", String(r)).get("name", r)))
		rws.append([String(rw.name), tag[1], "%s %d 孔" % [tag[0], int(rw.sockets)], int(rw.req_level), earliest(int(rw.req_level)),
			" + ".join(runes), "", rws.size()])
	for l in [uniq, rws]:
		l.sort_custom( func(a, b): return a[3] < b[3] or (a[3] == b[3] and a[7] < b[7]))

	var set_req := {}
	for e in sets:
		set_req[e[8]] = mini(int(set_req.get(e[8], e[3])), int(e[3]))
	sets.sort_custom( func(a, b):
		var ra := int(set_req[a[8]])
		var rb := int(set_req[b[8]])
		return ra < rb or (ra == rb and a[7] < b[7]))
	return [uniq, sets, rws]


static func _entry(name: String, base_id: String, req: int, source: String, i: int) -> Array:
	var b := Items.base(base_id)
	var slot := "two_hand" if "two_hand" in b.get("tags", []) else String(b.get("slot", "weapon"))
	return [name, slot, String(b.get("name", "")), req, earliest(req), source, base_id, i]


static func earliest(req: int) -> String:
	if req <= STORY_TOP + 3:
		return "剧情"
	for t in Tiers.LIST:
		if int(t.level) + 3 >= req:
			return String(t.name)
	return String(Tiers.LIST.back().name)


func _build() -> void:
	_lists = entries()
	var names: Array = []
	var total := 0
	var all := 0
	for t in 3:
		var n := 0
		for e in _lists[t]:
			if found(e[0]):
				n += 1
		total += n
		all += _lists[t].size()
		names.append("%s %d/%d" % [TAB_NAMES[t], n, _lists[t].size()])
	tabs_box.add_child(UiKit.tabs(names, 0, func(i):
		_tab = i
		_sel = 0
		_refresh()))
	actions_box.add_child(UiKit.label("共 %d/%d" % [total, all], 12, UiKit.GOLD))
	var back := UiKit.button("← 背包", 11)
	back.pressed.connect( func(): back_requested.emit())
	actions_box.add_child(back)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	var left := column(50)
	row.add_child(left)
	var sl := scroll_list(0)
	(sl[0] as Control).size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(sl[0])
	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	(sl[1] as Control).add_child(_grid)
	_detail = column(50, 4)
	row.add_child(_detail)
	_refresh()


static func id_of(name: String) -> String:
	for u in Items.table("uniques"):
		if u.name == name:
			return String(u.id)
	for st in Items.table("sets"):
		for p in st.pieces:
			if p.name == name:
				return String(p.id)
	for rw in Items.table("runewords"):
		if rw.name == name:
			return String(rw.id)
	return name


func fixed_lines(name: String) -> Array:
	var out: Array = []
	var id := id_of(name)
	var def := Items.unique(id)
	if def.is_empty():
		def = Items.set_piece(id)
	if def.is_empty():
		def = Items.by_id("runewords", id)
	var lv := int(def.get("req_level", 1))
	for m in def.get("mods", []):
		var stat_name: String = Items.stat_info(String(m.stat), _session.class_id())[0]
		var grow := "（按需求等级算，物品等级越高越多）" if m.has("unit") else ""
		if m.has("value"):
			out.append([Items.stat_text(String(m.stat), Items.fixed_value(m, float(m.value), lv), _session.class_id()) + grow, UiKit.BLUE])
		elif int(m.min) == int(m.max):
			out.append([Items.stat_text(String(m.stat), Items.fixed_value(m, float(m.min), lv), _session.class_id()) + grow, UiKit.BLUE])
		else:
			out.append(["%s %d～%d%s" % [stat_name, int(Items.fixed_value(m, float(m.min), lv)), int(Items.fixed_value(m, float(m.max), lv)), grow], UiKit.BLUE])
	if def.get("effect") != null and String(def.get("effect", "")) != "":
		out.append([Items.EFFECT_TEXT.get(String(def.effect), String(def.effect)), UiKit.GOLD])
	if def.has("set_id"):
		for st in Items.table("sets"):
			if st.id == def.set_id:
				for b in st.bonuses:
					out.append(["（%d 件）%s" % [int(b.count), b.text], UiKit.GREEN])
	return out


func record(name: String) -> Dictionary:
	return _session.profile.get("codex", {}).get(id_of(name), {})


func found(name: String) -> bool:
	return not record(name).is_empty()


func _refresh() -> void:
	UiScreen.clear(_grid)
	var list: Array = _lists[_tab]
	var n := 0
	for i in list.size():
		var e: Array = list[i]


		if _tab == 1 and i > 0 and e[8] != list[i - 1][8]:
			while n % _grid.columns != 0:
				_grid.add_child(Control.new())
				n += 1
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 1)
		var s := ItemSlot.new(36)
		s.item = {"name": e[0], "slot": e[1], "quality": TAB_QUALITY[_tab], "icon": e[1]}
		if String(e[6]) != "":
			s.item["base_id"] = e[6]
		if _tab < 2:
			s.item["unique_id" if _tab == 0 else "set_piece"] = id_of(e[0])
		s.silhouette = not found(e[0])
		s.selected = i == _sel
		s.pressed.connect( func():
			_sel = i
			_refresh())
		v.add_child(s)
		var l := UiKit.label(e[0] if found(e[0]) else "？？？", 11, UiKit.QUALITY[TAB_QUALITY[_tab]] if found(e[0]) else UiKit.DIM)
		l.custom_minimum_size = Vector2(60, 0)
		l.clip_text = true
		v.add_child(l)
		_grid.add_child(v)
		n += 1
	_show_detail()


func _show_detail() -> void:
	UiScreen.clear(_detail)
	var e: Array = _lists[_tab][_sel]
	var got := found(e[0])
	var q: int = TAB_QUALITY[_tab]
	_detail.add_child(UiKit.label(e[0] if got else "？？？", 14, UiKit.QUALITY[q] if got else UiKit.DIM))
	_detail.add_child(UiKit.label("%s · %s · 需求等级 %d" % [TAB_NAMES[_tab], e[2], e[3]], 11, UiKit.DIM))
	if _tab == 2:

		_detail.add_child(UiKit.label("符文（按顺序）：%s" % e[5], 12, UiKit.GOLD))
		_detail.add_child(UiKit.label("最早出现：%s" % e[4], 11))
	else:
		_detail.add_child(UiKit.label("最早出现：%s · 掉落：%s" % [e[4], e[5]], 11))
	_detail.add_child(UiKit.rule())
	if _tab == 2:
		var rw := Items.by_id("runewords", id_of(e[0]))
		_detail.add_child(UiKit.label("做成以后（按需求等级算）：", 11, UiKit.DIM))
		for t in Items.runeword_lines(rw, int(rw.req_level)):
			var l := UiKit.label(String(t), 12, UiKit.BLUE)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_detail.add_child(l)
		if got:
			var r := record(e[0])
			_detail.add_child(UiKit.label("第一次获得：%s · %s" % [r.get("char", ""), r.get("date", "")], 11, UiKit.DIM))
		else:
			var hint := UiKit.label("还没做过。凑齐符文、找到对应的底材，按顺序镶进去就行。", 11, UiKit.DIM)
			hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_detail.add_child(hint)
	elif got:
		for l in fixed_lines(e[0]):
			_detail.add_child(UiKit.label(l[0], 12, l[1]))
		var r := record(e[0])
		_detail.add_child(UiKit.label("第一次获得：%s · %s" % [r.get("char", ""), r.get("date", "")], 11, UiKit.DIM))
	else:
		var l := UiKit.label("还没获得过。" + ("凑齐符文、找到对应的底材就能做出来。" if _tab == 2 else "去上面写的地方刷。"), 11, UiKit.DIM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_detail.add_child(l)
