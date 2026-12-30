class_name MercScreen
extends UiScreen


const CARD_SEP := 6


func _init() -> void:
	title = "雇佣 · 老雷格"


func _build() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", CARD_SEP)
	body.add_child(row)
	for kind: String in MercDefs.ORDER:
		row.add_child(_card(kind))


func _card(kind: String) -> Control:
	var k: Dictionary = MercDefs.KINDS[kind]
	var lv := int(_session.hero.get("level", 1))
	var data := MercDefs.current(_session)
	var mine: bool = data.get("kind", "") == kind
	var card := UiKit.panel()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_stretch_ratio = 1.0
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	card.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	var pic := TextureRect.new()
	pic.texture = load(k.texture)
	pic.custom_minimum_size = Vector2(48, 48)
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	head.add_child(pic)
	var who := VBoxContainer.new()
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.add_theme_constant_override("separation", 1)
	who.add_child(UiKit.label("%s · %s" % [k.name, k.tag], 13, UiKit.GOLD))
	var role := UiKit.label(String(k.role), 11, UiKit.DIM)
	role.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	who.add_child(role)
	head.add_child(who)
	v.add_child(head)

	var starter := {"weapon": Items.make(String(k.start), 0, lv, RandomNumberGenerator.new(), {}, _session)}
	var sb := MercDefs.compute(_session, kind, _session.inventory().merc if mine else starter, lv)
	v.add_child(UiKit.label("生命 %d · 伤害 %d" % [roundi(sb.life), roundi(sb.dps())], 11))
	v.add_child(UiKit.label("护甲 %d · 格挡 %d%%" % [roundi(sb.armor), roundi(sb.block)], 11))
	v.add_child(UiKit.rule())
	for pair: Array in k.skills:
		var line := UiKit.label("%s：%s" % [pair[0], pair[1]], 11)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(line)
	var gap := UiKit.spacer(true)
	v.add_child(gap)
	if mine:
		var state := "倒下了 · 在对话框里选「复活」" if data.get("down", false) else "正跟着你"
		v.add_child(UiKit.label(state, 11, UiKit.RED if data.get("down", false) else UiKit.GREEN))
	else:
		var cost := MercDefs.hire_cost(lv)
		var b := UiKit.button("雇佣 · %s 金币" % UiKit.gold_text(cost), 12)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect( func(): _hire(kind, cost))
		v.add_child(b)
	return card


func _hire(kind: String, cost: int) -> void:
	var k: Dictionary = MercDefs.KINDS[kind]
	var cur := MercDefs.current(_session)
	var text := "花 %s 金币雇一个%s？" % [UiKit.gold_text(cost), k.name]
	if not cur.is_empty():
		text += "\n现在的%s会走，身上的装备退回背包。" % MercDefs.KINDS[cur.kind].name
	UiKit.confirm(self, text, func():
		var err := MercDefs.hire(_session, kind)
		if err != "":
			flash(err)
			return
		SceneFeedback.of(self).play(&"coins", -4.0)
		close(), "雇佣")
