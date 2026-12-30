class_name EchoGateScreen
extends UiScreen


signal enter(door_id: String)

var open_door := ""
var _list: VBoxContainer


func _init() -> void:
	title = "断锁之门"
	show_gold = false


func _build() -> void:
	var sl := scroll_list(6)
	(sl[0] as Control).size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(sl[0])
	_list = sl[1]
	_refresh()


func _refresh() -> void:
	UiScreen.clear(_list)
	var intro := UiKit.label(_intro_text(), 11, UiKit.DIM)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list.add_child(intro)
	for d in EchoGate.DOORS:
		_list.add_child(UiKit.rule())
		_list.add_child(_row(d))


static func _intro_text() -> String:
	return "锁断了，回响还在锁里。拿钥匙进去，打碎它。\n在噩梦和深渊中，血之女王、骸骨君王、熔炉之主、暗黑之神分别掉落血、骨、炉、门碎片。回响也会掉落碎片。"


func _row(d: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 1)
	row.add_child(left)
	var opened: bool = open_door == d.id
	left.add_child(UiKit.label(String(d.name) + ("　· 门开着" if opened else ""), 13, d.color))
	var info := UiKit.label(_info(d), 11, UiKit.TEXT if not opened else UiKit.GREEN)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(info)
	var craft := UiKit.button("合门后之钥" if d.id == "beyond" else "合钥匙", 11)
	craft.disabled = not _can_craft(d)
	craft.pressed.connect( func(): _craft(d))
	row.add_child(craft)
	var go := UiKit.button("进去" if not opened else "接着打", 11)
	go.disabled = not opened and _session.material_count(String(d.key)) <= 0
	go.pressed.connect( func(): enter.emit(String(d.id)))
	row.add_child(go)
	if String(d.frag) != "" and _session.offers.left_today(&"key_frag") != 0:
		var ad := UiKit.ad_button("领碎片", 11)
		ad.pressed.connect(_watch_ad.bind(d))
		row.add_child(ad)
	return row


func _watch_ad(d: Dictionary) -> void:
	if not _session.offers.can_show(&"key_frag"):
		return
	_session.offers.ad_finished.connect(_on_ad_finished.bind(d), CONNECT_ONE_SHOT)
	_session.offers.show_ad(&"key_frag")


func _on_ad_finished(place: StringName, rewarded: bool, d: Dictionary) -> void:
	if place != &"key_frag":
		return
	if not rewarded:
		flash("广告没看完，没有碎片")
		return
	_session.add_material(String(d.frag), 1)
	_session.save()
	SceneFeedback.of(self).play(&"coins", -4.0)
	flash("得到 1 块%s" % Items.material_def(String(d.frag)).get("name", d.frag))
	_refresh()


func _info(d: Dictionary) -> String:
	if open_door == d.id:
		return "回城、死了以后副本还留着，进去不用钥匙。去了别的地图、退出游戏，门就关了。"
	if d.id == "beyond":
		var parts: Array = []
		for o in EchoGate.DOORS:
			if String(o.heart) != "":
				parts.append("%s %d" % [_short(o), _session.material_count(String(o.heart))])
		return "回响之心：%s · 门后之钥 %d　（四种回响之心各一块合一把）" % [" ".join(parts), _session.material_count(String(d.key))]
	return "碎片 %d/%d · 钥匙 %d · 传奇精华 %d" % [_session.material_count(String(d.frag)), EchoGate.FRAGS_PER_KEY,
		_session.material_count(String(d.key)), _session.material_count(EchoGate.KEY_ESSENCE)]


func _short(d: Dictionary) -> String:
	return String(d.name).left(1)


func _can_craft(d: Dictionary) -> bool:
	if d.id == "beyond":
		return EchoGate.DOORS.all( func(o): return String(o.heart) == "" or _session.material_count(String(o.heart)) > 0)
	return _session.material_count(String(d.frag)) >= EchoGate.FRAGS_PER_KEY and _session.material_count(EchoGate.KEY_ESSENCE) > 0


func _craft(d: Dictionary) -> void:
	if not _can_craft(d):
		flash("材料不够")
		return
	if d.id == "beyond":
		for o in EchoGate.DOORS:
			if String(o.heart) != "":
				_session.add_material(String(o.heart), -1)
	else:
		_session.add_material(String(d.frag), - EchoGate.FRAGS_PER_KEY)
		_session.add_material(EchoGate.KEY_ESSENCE, -1)
	_session.add_material(String(d.key), 1)
	_session.save()
	SceneFeedback.of(self).play(&"alchemy", -4.0, 0.0)
	flash("得到 %s" % Items.material_def(String(d.key)).get("name", d.key))
	_refresh()
