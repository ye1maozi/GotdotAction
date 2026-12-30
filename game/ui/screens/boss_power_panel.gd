class_name BossPowerPanel
extends Control

@onready var _session := Combat.session_of(self)


signal changed

const STAT_COLS := 3
const BOSS_COLS := 3

var _head: Label
var _free: Label
var _body: VBoxContainer
var _scroll: ScrollContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(UiKit.dim(0.6))
	var p := UiKit.panel()
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.offset_left = 30
	p.offset_right = -30
	p.offset_top = 10
	p.offset_bottom = -10
	add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	_head = UiKit.label("", 14, UiKit.GOLD)
	head.add_child(_head)
	_free = UiKit.label("", 12, UiKit.UP)
	_free.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_free.clip_text = true
	head.add_child(_free)
	var reset := UiKit.button("重置", 12, 56)
	reset.pressed.connect(_ask_reset)
	head.add_child(reset)
	var close := UiKit.button("知道了", 12, 64)
	close.pressed.connect( func():
		SceneFeedback.of(self).play(&"ui_click", -10.0, 0.04)
		_session.save()
		queue_free())
	head.add_child(close)
	v.add_child(head)
	_scroll = DragScroll.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 4)
	_scroll.add_child(_body)
	_rebuild()


func _rebuild() -> void:
	var keep := _scroll.scroll_vertical
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	_head.text = "深渊之力 %d 点" % _session.power_total()
	var free := _session.power_free()
	_free.text = "没分配 %d 点" % free if free > 0 else "都分好了"
	_free.add_theme_color_override("font_color", UiKit.UP if free > 0 else UiKit.DIM)
	_fill(_body)
	await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = keep


func _fill(body: VBoxContainer) -> void:

	body.add_child(UiKit.rule("分配（每点加多少）"))
	var kinds := AbyssConfig.power_kinds()
	for kind: StringName in kinds:
		body.add_child(_power_row(kind))
	for k: String in (_session.hero.get("boss_power", {}) as Dictionary):
		if not StringName(k) in kinds and _session.boss_power(StringName(k)) > 0:
			body.add_child(_wrap(UiKit.label("「%s」上的 %d 点现在不加属性了，点「重置」拿回来重新分。" % [k, _session.boss_power(StringName(k))], 10, UiKit.DIM)))

	body.add_child(UiKit.rule("现在加的属性"))
	var mods := _session.power_mods()
	var keys: Array = AbyssConfig.POWER_STATS.filter( func(k: String) -> bool: return absf(float(mods.get(k, 0.0))) > 0.0)
	if keys.is_empty():
		body.add_child(_wrap(UiKit.label("还没有。把点数分到上面的力上，就加对应的属性。", 11, UiKit.DIM)))
	else:
		var grid := GridContainer.new()
		grid.columns = STAT_COLS
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 2)
		for k: String in keys:
			var l := UiKit.label(AbyssConfig.stat_line(k, float(mods[k])), 11, UiKit.UP)
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(l)
		body.add_child(grid)
		body.add_child(_wrap(UiKit.label("已经算进属性栏的数里（和装备上的同一种属性加在一起）；雇佣兵没有。", 10, UiKit.DIM)))

	body.add_child(UiKit.rule("这次打哪个 Boss 拿得多"))
	var g2 := GridContainer.new()
	g2.columns = BOSS_COLS
	g2.add_theme_constant_override("h_separation", 10)
	g2.add_theme_constant_override("v_separation", 2)
	for kind: StringName in kinds:
		var m := _session.power_variety(kind)
		var boss := String(MonsterDefs.DEFS.get(kind, {}).get("name", String(kind)))
		var l := UiKit.label("%s %d%%" % [boss, roundi(m * 100.0)], 11, UiKit.GOLD if m >= 0.999 else (UiKit.TEXT if m >= 0.3 else UiKit.DIM))
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g2.add_child(l)
	body.add_child(g2)
	body.add_child(_wrap(UiKit.label(variety_text(), 10, UiKit.DIM)))

	body.add_child(UiKit.rule("怎么拿"))
	var how := UiKit.label(rules_text(), 11)
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	how.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(how)


static func _wrap(l: Label) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _power_row(kind: StringName) -> Control:
	var pw := AbyssConfig.power_of(kind)
	var n := _session.boss_power(kind)
	var free := _session.power_free()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	var name_l := UiKit.label("%s %d" % [String(pw.name), n], 11, UiKit.GOLD if n > 0 else UiKit.DIM)
	name_l.custom_minimum_size = Vector2(84, 0)
	h.add_child(name_l)
	var parts: Array = []
	for s: Array in pw.stats:
		parts.append(AbyssConfig.stat_line(String(s[0]), float(s[1])))
	var per := UiKit.label("、".join(parts), 10, UiKit.TEXT if n > 0 else UiKit.DIM)
	per.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	per.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(per)
	for step in [-1, 1, 10]:
		var b := UiKit.button(("+%d" % step if step > 1 else ("+" if step > 0 else "-")), 11, 30 if step != 10 else 36)
		b.disabled = (step < 0 and n <= 0) or (step > 0 and free <= 0)
		b.pressed.connect(_alloc.bind(kind, step))
		h.add_child(b)
	return h


func _alloc(kind: StringName, step: int) -> void:
	if _session.alloc_power(kind, step) == 0:
		return
	SceneFeedback.of(self).play(&"ui_click", -10.0, 0.04)
	_session.mark_dirty()
	changed.emit()
	_rebuild()


func _ask_reset() -> void:
	SceneFeedback.of(self).play(&"ui_click", -10.0, 0.04)
	if _session.power_spent() <= 0:
		UiKit.flash(self, "还没有分出去的点数", 1.5)
		return
	UiKit.confirm(self, "把分出去的 %d 点全部退回，重新分？" % _session.power_spent(), func():
		var n := _session.reset_power()
		_session.save()
		changed.emit()
		_rebuild()
		UiKit.flash(self, "退回了 %d 点，重新分吧" % n, 1.8), "重置")


static func variety_text() -> String:
	var tb := AbyssConfig.variety_table()
	var parts: Array[String] = []
	for i in tb.size():
		parts.append(("打过 %d 次以上 %d%%" if i == tb.size() - 1 and i > 0 else "打过 %d 次 %d%%") % [i, roundi(float(tb[i]))])
	return "看最近 %d 次拿力打的是哪些 Boss：%s。换着打不同的 Boss 才拿得满。" % [AbyssConfig.variety_n(), "、".join(parts)]


func rules_text() -> String:
	var lines: Array[String] = []
	lines.append("在深渊里打倒暗黑之神、潮主奥德温、向导瓦西里、第七幕的所有 Boss 给点数，自己分到上面的力上；随时能重置重新分。")
	var rec := AbyssConfig.record_range()
	lines.append("· 第一次打通新的一层：+%d～%d" % [rec.x, rec.y])
	var parts: Array[String] = []
	for gap in range(1, AbyssConfig.farm_gaps() + 1):
		var r := AbyssConfig.farm_range(gap)
		if r != Vector2i.ZERO:
			parts.append("浅 %d 层 +%d～%d" % [gap, r.x, r.y])
	lines.append("· 挑战没打通过的那一层失败了：在比它浅的层打倒 Boss 给（%s），一共 %d 次（哪个 Boss 都算）。" % ["、".join(parts), AbyssConfig.chances()])
	lines.append("· 上面的点数还要乘这个 Boss 这次给的几成（见上面），零头攒着。")
	lines.append("· 没挑战过、次数用完了、太浅：不给，要先去挑战。")
	if _session.tier_open() < Tiers.ABYSS:
		lines.append("现在：深渊还没开。")
	else:
		var top := Tiers.layer(_session.tier_open())
		var best := _session.abyss_best()
		var fail := _session.abyss_fail()
		var left := _session.abyss_chances()
		var now := "现在：打通到第 %d 层，" % best if best >= 0 else "现在：还没打通过，"
		if fail >= 0 and left > 0 and _session.abyss_challenge(fail):
			var lo := maxi(fail - AbyssConfig.farm_gaps(), 0)
			now += "挑战第 %d 层失败了，第 %d～%d 层还能拿 %d 次。" % [fail, lo, fail - 1, left] if lo < fail - 1 else "挑战第 %d 层失败了，第 %d 层还能拿 %d 次。" % [fail, fail - 1, left]
		else:
			now += "去挑战第 %d 层。" % top
		lines.append(now)
	return "\n".join(lines)
