class_name MerchantScreen
extends UiScreen


const Merchant = preload("res://game/items/merchant.gd")
const POTION_MAX := Merchant.POTION_MAX
const BUYBACK_MAX := Merchant.BUYBACK_MAX
const SELL_HINT := "商人是奸商：再好的装备也卖不上价，分解通常更划算"
const BULK_NAMES := ["白装", "绿装", "蓝装", "暗金（橙装）", "套装（紫装）"]

var _tab := 0
var _sel: Dictionary = {}
var _list: GridContainer
var _detail: ItemDetail
var _potions: Label
var _restock: Button


func _init() -> void:
	title = "商人"


func refresh_stock() -> void:
	Merchant.refresh_stock(_session)


func _build() -> void:
	if _session.stock.is_empty():
		refresh_stock()
	tabs_box.add_child(UiKit.label(World.keeper_name(&"merchant", _session), 12, UiKit.DIM))
	tabs_box.add_child(UiKit.tabs(["购买", "出售", "回购"], 0, func(i):
		_tab = i
		_sel = {}
		_refresh()))


	var sell_all := UiKit.button("一键售卖", 11)
	sell_all.pressed.connect( func():
		if _bulk_list(_session.inventory(), -1).is_empty():
			flash("背包里没有可以卖的装备（上锁的不卖）")
			return
		_bulk_sell(-1))
	tabs_box.add_child(sell_all)
	_potions = UiKit.label("", 12)
	actions_box.add_child(_potions)

	_restock = UiKit.ad_button("", 11)
	_restock.pressed.connect( func():
		if not _session.offers.can_show(&"shop_refresh"):
			return
		_session.offers.ad_finished.connect(_on_restock_ad, CONNECT_ONE_SHOT)
		_session.offers.show_ad(&"shop_refresh"))
	actions_box.add_child(_restock)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	var left := column(62, 6)
	row.add_child(left)
	var sl := scroll_list()
	left.add_child(sl[0])
	_list = GridContainer.new()
	_list.columns = 2
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("h_separation", 6)
	_list.add_theme_constant_override("v_separation", 4)
	sl[1].add_child(_list)
	var right := column(38, 6)
	row.add_child(right)
	_detail = ItemDetail.new()
	_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_detail)
	_refresh()


func _sell_price(it: Dictionary) -> int:
	return Items.sell_price(it)


func _on_restock_ad(place: StringName, rewarded: bool) -> void:
	if place != &"shop_refresh":
		return
	if not rewarded:
		flash("广告没看完，货没有换")
		return
	refresh_stock()
	_sel = {}
	_tab = 0
	flash("换了一批新货")
	_refresh()


func _refresh() -> void:
	var c := _session.hero
	_potions.text = "药水 %d/%d" % [int(c.get("potions", 0)), POTION_MAX]
	var left := _session.offers.left_today(&"shop_refresh")
	_restock.visible = left != 0
	_restock.text = "◆ 看广告 · 换一批货（今天还剩 %d 次）" % left
	refresh_gold()
	UiScreen.clear(_list)
	var st := _session.inventory()
	match _tab:
		0:
			_row({"name": "治疗药水", "potion": true, "icon": "potion", "kind": "potion", "count": 1}, "药水  %d" % potion_price())
			for it in _session.stock:
				_row(it, "%s%s  %s" % [it.name, " %d孔" % it.sockets if int(it.sockets) > 0 else "", UiKit.gold_text(int(it.price))])
		1:
			for it in st.backpack:
				_row(it, "%s%s  %s" % ["【锁】" if it.get("locked", false) else "", it.name, UiKit.gold_text(_sell_price(it))])
		2:
			for it in st.buyback:
				_row(it, "%s  %s" % [it.name, UiKit.gold_text(_sell_price(it))])
	if _list.get_child_count() == 0:
		_list.add_child(UiKit.label("没有东西" if _tab != 2 else "最近没有卖掉的东西（退出游戏后清空）", 11, UiKit.DIM))
	_show_detail()


func _row(it: Dictionary, text: String) -> void:
	var h := HBoxContainer.new()
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var s := ItemSlot.new(24)
	s.item = it
	s.pressed.connect( func(): _pick(it))
	h.add_child(s)
	var b := UiKit.button(text, 11)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.toggle_mode = true
	b.button_pressed = is_same(it, _sel)
	if not it.has("kind"):
		b.add_theme_color_override("font_color", UiKit.QUALITY[int(it.quality)])
	b.pressed.connect( func(): _pick(it))
	h.add_child(b)
	_list.add_child(h)


func _pick(it: Dictionary) -> void:
	_sel = it
	_refresh()


func _show_detail() -> void:
	if _sel.is_empty():
		_detail.show_hint(["选一件看详情", SELL_HINT, "按卖出价买回"][_tab])
		if _tab == 1:
			_detail.add_button("按品质出售", _bulk_menu)
		return
	if _sel.get("potion", false):
		_detail.show_hint("治疗药水\n立即回复生命，冷却 3 秒\n每瓶 %d 金币" % potion_price())
		_detail.add_button("买 1 瓶", func(): _buy_potions(1))
		_detail.add_button("补满", func(): _buy_potions(POTION_MAX))
		return
	match _tab:
		0:
			var hint := []
			if int(_sel.sockets) > 0:
				hint.append("带孔的白色底材，可以做符文之语")
			_detail.show_item(_sel, [], [["购买 %s" % UiKit.gold_text(int(_sel.price)), _buy]], hint)
		1:
			_detail.show_item(_sel, [], [["出售 %s" % UiKit.gold_text(_sell_price(_sel)), _sell]], [SELL_HINT])
		2:
			_detail.show_item(_sel, [], [["买回 %s" % UiKit.gold_text(_sell_price(_sel)), _buy_back]])


func _pay(result: int, price: int) -> bool:
	match result:
		Merchant.Result.OK:
			SceneFeedback.of(self).play(&"coins", -4.0)
			return true
		Merchant.Result.FULL:
			flash("背包满了")
		Merchant.Result.INSUFFICIENT:
			flash("金币不够，还差 %s" % UiKit.gold_text(price - int(_session.hero.get("gold", 0))))
		_:
			flash("货物已变更，请重新选择")
	return false


func discounted(price: int) -> int:
	return Merchant.discounted(_session, price)


func potion_price() -> int:
	return Merchant.potion_price(_session)


func _buy_potions(n: int) -> void:
	var current := int(_session.hero.get("potions", 0))
	if current >= POTION_MAX:
		flash("药水已经满了")
		return
	var count := Merchant.buy_potions(_session, n, current)
	if _pay(Merchant.Result.OK if count > 0 else Merchant.Result.INSUFFICIENT, potion_price()):
		flash("买了 %d 瓶" % count)
		_refresh()


func _buy() -> void:
	if _pay(Merchant.buy(_session, _sel), int(_sel.get("price", 0))):
		_sel = {}
		_refresh()


func _sell() -> void:
	if not Merchant.sell(_session, [_sel]):
		flash("装备已移动或锁定")
		return
	SceneFeedback.of(self).play(&"coins", -4.0)
	_sel = {}
	_refresh()


func _buy_back() -> void:
	if _pay(Merchant.buy(_session, _sel, true), _sell_price(_sel)):
		_sel = {}
		_refresh()


func _bulk_menu() -> void:
	var st := _session.inventory()
	var v := popup("一键出售（上锁的不卖）", 260)
	var any := false
	for q in range(-1, BULK_NAMES.size()):
		var list := _bulk_list(st, q)
		if list.is_empty():
			continue
		any = true
		var total := 0
		for it in list:
			total += _sell_price(it)
		var b := UiKit.button("%s  %d 件  %s" % [_bulk_name(q), list.size(), UiKit.gold_text(total)], 12)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if q >= 0:
			b.add_theme_color_override("font_color", UiKit.QUALITY[q])
		b.pressed.connect( func():
			UiScreen.close_popup(v)
			_bulk_sell(q))
		v.add_child(b)
	if not any:
		v.add_child(UiKit.label("背包里没有可以出售的装备（上锁的不卖）", 11, UiKit.DIM))
	v.add_child(UiKit.label(SELL_HINT, 10, UiKit.DIM))


func _bulk_name(q: int) -> String:
	return "全部未上锁的" if q < 0 else String(BULK_NAMES[q])


func _bulk_list(st: Dictionary, q: int) -> Array:
	return Merchant.bulk_list(st, q)


func _bulk_sell(q: int) -> void:
	var st := _session.inventory()
	var list := _bulk_list(st, q)
	if list.is_empty():
		return
	var total := 0
	for it in list:
		total += _sell_price(it)
	var gold := list.filter( func(it): return int(it.get("quality", 0)) >= 3)
	var warn := "\n卖掉以后只能买回最近 %d 件。" % BUYBACK_MAX if list.size() > BUYBACK_MAX or not gold.is_empty() else ""
	if q < 0 and not gold.is_empty():
		warn = "\n注意：里面有暗金、套装 %d 件！" % gold.size() + warn
	var what := "出售全部未上锁的装备 %d 件" % list.size() if q < 0 else "出售 %d 件%s" % [list.size(), _bulk_name(q)]
	UiKit.confirm(self, "%s，得到 %s 金币？\n上锁的不受影响。%s" % [what, UiKit.gold_text(total), warn], func():
		if not Merchant.sell(_session, list):
			flash("装备已移动或锁定，请重新选择")
			return
		SceneFeedback.of(self).play(&"coins", -4.0)
		_refresh(), "出售")
