class_name LeaderboardScreen
extends UiScreen


const TIMEOUT := 10.0
const ROW_H := 18.0

var _tab := 0
var _status: Label
var _list: VBoxContainer
var _ask := 0


func _init() -> void:
	title = "排行榜 · 温德"
	show_gold = false


func _build() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	body.add_child(v)
	var me := _session.hero
	var mine := "你的记录：%s · %s" % [String(me.get("name", "")), Leaderboard.record_text(Leaderboard.score_of(me))]
	v.add_child(UiKit.label(mine, 12, UiKit.GOLD))
	_status = UiKit.label("", 11, UiKit.DIM)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_status)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 1)
	scroll.add_child(_list)
	_status.text = "本机角色 · 按深渊层数、噩梦难度和剧情进度排名"
	_fill(Leaderboard.local_entries(_session), true)


func _fill(entries: Array, local: bool) -> void:
	for ch in _list.get_children():
		ch.queue_free()
	var me := String(_session.hero.get("name", ""))
	var place := 0
	var last := -1
	for i in entries.size():
		var e: Dictionary = entries[i]
		if int(e.score) != last:
			place = i + 1
			last = int(e.score)
		var row := HBoxContainer.new()
		row.custom_minimum_size.y = ROW_H
		row.add_theme_constant_override("separation", 8)
		var col := UiKit.GOLD if place <= 3 else UiKit.TEXT
		if String(e.name) == me and me != "":
			col = UiKit.GREEN
		var n := UiKit.label("%d" % place, 12, col)
		n.custom_minimum_size.x = 28
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(n)
		var who := UiKit.label(String(e.name).left(12), 12, col)
		who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(who)
		if local and String(e.get("cls", "")) != "":
			row.add_child(UiKit.label(ClassDefs.display_name(String(e.cls)), 11, UiKit.DIM))
		var rec := UiKit.label(Leaderboard.record_text(int(e.score)), 12, col)
		rec.custom_minimum_size.x = 120
		row.add_child(rec)
		_list.add_child(row)
