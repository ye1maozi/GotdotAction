class_name StashScreen
extends UiScreen


const Stash = preload("res://game/items/stash_actions.gd")
const Inventory = preload("res://game/items/inventory_actions.gd")
const MAX_PAGES := Stash.MAX_PAGES
const COLS := 7
const CELL := 24.0

var _page := 0
var _left: VBoxContainer
var _mid: VBoxContainer
var _detail: ItemDetail
var _page_box: HBoxContainer
var _take_box: HBoxContainer
var _bp_scroll := 0
var _st_scroll := 0
var _sel: Dictionary = {}
var _sel_in_stash := false


func _init() -> void:
	title = "共享仓库"


func _build() -> void:
	tabs_box.add_child(UiKit.label("所有角色共用", 11, UiKit.DIM))
	var sort := UiKit.button("整理", 11)
	sort.pressed.connect(_sort_stash)
	actions_box.add_child(sort)
	_take_box = HBoxContainer.new()
	actions_box.add_child(_take_box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(row)
	_left = column(1, 6)
	row.add_child(_left)
	_mid = column(1, 6)
	row.add_child(_mid)
	var right := column(1, 6)
	row.add_child(right)
	_detail = ItemDetail.new()
	_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_detail)
	_refresh()


func _refresh() -> void:
	_show_take_state()
	var st := _session.inventory()
	UiScreen.clear(_left)
	UiScreen.clear(_mid)

	_page_box = HBoxContainer.new()
	_page_box.add_theme_constant_override("separation", 2)
	_left.add_child(_page_box)
	for i in st.stash.size():
		_page_button("%d" % (i + 1), i)
	_page_button("材料", -1)
	var plus := UiKit.button("+", 11)
	plus.pressed.connect(_buy_page)
	_page_box.add_child(plus)
	if _page >= 0:
		var page: Array = st.stash[_page]
		_left.add_child(UiKit.label("仓库第 %d 页 %d/%d" % [_page + 1, page.size(), Items.STASH_PAGE], 11, UiKit.DIM))
		_left.add_child(_scroll(_grid(page, Items.STASH_PAGE, true), true))
	else:
		_left.add_child(UiKit.label("共享材料（点一下拿到背包）", 11, UiKit.DIM))
		_left.add_child(_mats(st.stash_mats, func(m):
			_move_mat(m, st.stash_mats, st.materials)))

	var head := HBoxContainer.new()
	head.add_child(UiKit.label("背包 %d/%d" % [st.backpack.size(), Items.BACKPACK_SIZE], 11, UiKit.DIM))
	head.add_child(UiKit.spacer())
	var all := UiKit.button("材料全部存入", 10)
	all.pressed.connect(_store_all_mats)
	head.add_child(all)
	_mid.add_child(head)
	if _page >= 0:
		_mid.add_child(_scroll(_grid(st.backpack, Items.BACKPACK_SIZE, false), false))
	else:
		_mid.add_child(_mats(st.materials, func(m): _move_mat(m, st.materials, st.stash_mats)))

	_show_detail()


func _sort_stash() -> void:
	match Stash.sort_pages(_session):
		Stash.Result.MISSING:
			flash("仓库里没有装备")
			return
		Stash.Result.FULL:
			flash("仓库空间不足，无法整理")
			return
	if _page >= 0:
		_page = 0
	_st_scroll = 0
	_refresh()
	flash("仓库整理好了")


func _scroll(grid: Control, stash: bool) -> DragScroll:
	var sc := DragScroll.new()
	sc.add_child(grid)
	sc.get_v_scroll_bar().value_changed.connect( func(v):
		if stash:
			_st_scroll = int(v)
		else:
			_bp_scroll = int(v))
	sc.set_deferred("scroll_vertical", _st_scroll if stash else _bp_scroll)
	return sc


func _grid(items: Array, cells: int, stash: bool) -> GridContainer:
	var g := GridContainer.new()
	g.columns = COLS
	g.add_theme_constant_override("h_separation", 2)
	g.add_theme_constant_override("v_separation", 2)
	for i in cells:
		var s := ItemSlot.new(CELL)
		if i < items.size():
			var it: Dictionary = items[i]
			s.item = it
			s.selected = is_same(it, _sel)
			s.pressed.connect( func():
				_sel = it
				_sel_in_stash = stash
				_refresh())
			s.long_pressed.connect( func():
				Inventory.toggle_lock(_session, it)
				flash("已锁定" if it.locked else "已解锁")
				_refresh())
		g.add_child(s)
	return g


func _show_detail() -> void:
	var still := not _sel.is_empty() and Stash.contains(_session, _sel, _sel_in_stash)
	if not still:
		_sel = {}
		_detail.show_hint("点一件装备，这里看属性\n\n放进仓库：点背包里的，再点「存入仓库」\n拿出来：点仓库里的，再点「取出到背包」\n长按锁定 / 解锁")
		return
	var it := _sel
	var lock_text := "解锁" if it.get("locked", false) else "锁定"
	var buttons: Array = []
	if _sel_in_stash:
		buttons.append(["取出到背包", func(): _take(it)])
	else:
		buttons.append(["存入仓库", func(): _store(it), _page >= 0])
	buttons.append([lock_text, func():
		Inventory.toggle_lock(_session, it)
		_refresh()])
	_detail.show_item(it, [], buttons)


func _take(it: Dictionary) -> void:
	_move(it, Stash.page_of(_session, it), false)


func _store(it: Dictionary) -> void:
	if _page < 0:
		flash("先选一个装备页")
		return
	_move(it, _page, true)


func _show_take_state() -> void:
	if not _take_box.get_child_count():
		_take_box.add_child(UiKit.label("本机角色共享", 11, UiKit.GREEN))


func _page_button(text: String, page: int) -> void:
	var b := UiKit.button(text, 11)
	b.toggle_mode = true
	b.button_pressed = page == _page
	b.pressed.connect( func():
		_page = page
		_st_scroll = 0
		_refresh())
	_page_box.add_child(b)


func _mats(list: Array, on_tap: Callable) -> Control:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 4)
	if list.is_empty():
		flow.add_child(UiKit.label("空的", 11, UiKit.DIM))
	for m in list:
		var h := HBoxContainer.new()
		var s := ItemSlot.new(CELL)
		s.item = m
		s.count = int(m.count)
		s.pressed.connect( func(): on_tap.call(m))
		h.add_child(s)
		h.add_child(UiKit.label(String(m.name), 11))
		flow.add_child(h)
	return flow


func _move(it: Dictionary, page: int, deposit: bool) -> void:
	match Stash.move(_session, it, page, deposit):
		Stash.Result.OK:
			_sel = {}
			_refresh()
		Stash.Result.FULL:
			flash("另一侧满了")
		_:
			flash("物品已移动，请重新选择")


func _move_mat(m: Dictionary, from: Array, to: Array) -> void:
	if Stash.move_material(_session, m, from, to):
		_refresh()


func _store_all_mats() -> void:
	if not Stash.store_all(_session):
		flash("材料页是空的")
		return
	_refresh()
	flash("材料已全部存入共享材料页")


func _buy_page() -> void:
	var count: int = _session.inventory().stash.size()
	if count >= MAX_PAGES:
		flash("已经是最多的 %d 页" % MAX_PAGES)
		return
	var price := Stash.page_price(_session)
	UiKit.confirm(self, "花 %s 金币购买第 %d 页？\n页数属于整个档案，所有角色都能用。" % [UiKit.gold_text(price), count + 1], _confirm_purchase.bind(count, price), "购买")


func _confirm_purchase(count: int, price: int) -> void:
	match Stash.buy_page(_session, count, price):
		Stash.Result.OK:
			SceneFeedback.of(self).play(&"coins", -4.0)
			_page = count
			refresh_gold()
			_refresh()
		Stash.Result.INSUFFICIENT:
			flash("金币不够，还差 %s" % UiKit.gold_text(price - int(_session.hero.get("gold", 0))))
		_:
			flash("仓库信息已变更，请重新确认")
