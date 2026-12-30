class_name GambleScreen
extends UiScreen


const PARTS := [["weapon", "武器", 10.0], ["offhand", "副手", 9.0], ["helm", "头盔", 8.0],
	["armor", "衣服", 9.5], ["gloves", "手套", 7.0], ["belt", "腰带", 7.0],
	["boots", "鞋子", 7.0], ["amulet", "项链", 13.0], ["ring", "戒指", 12.0]]
const REVEAL := 0.9

var _last := -1
var _result: Dictionary = {}
var _card: Card
var _again: Button
var _info: Button
var _rng := RandomNumberGenerator.new()
var _part_btns: Array[Button] = []
var _ad: Button


func _init() -> void:
	title = "赌博"


func _build() -> void:
	var lv := int(_session.hero.get("level", 1))
	tabs_box.add_child(UiKit.label("%s · 物品等级 %d～%d" % [World.keeper_name(&"gamble", _session), maxi(1, lv - 2), lv + 2], 12, UiKit.DIM))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	body.add_child(row)
	var left := column(50, 8)
	row.add_child(left)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	left.add_child(grid)
	for i in PARTS.size():
		var b := UiKit.button("%s\n%s" % [PARTS[i][1], UiKit.gold_text(part_price(i))], 12, 76)
		b.custom_minimum_size.y = 40
		b.icon = load(Items.ICON_DIR + PARTS[i][0] + ".png")
		b.expand_icon = false
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.pressed.connect( func(): _gamble(i))
		grid.add_child(b)
		_part_btns.append(b)
	_ad = UiKit.ad_button("", 11)
	_ad.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_ad.pressed.connect(_watch_ad)
	left.add_child(_ad)
	_refresh_free()
	left.add_child(UiKit.spacer(true))
	var odds := UiKit.label("概率：魔法 75% · 稀有 21% · 暗金 2% · 套装 2%\n（占位数值，阶段 10 统一调）", 11, UiKit.DIM)
	odds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(odds)
	var right := column(50, 8)
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(right)
	var cc := CenterContainer.new()
	right.add_child(cc)
	_card = Card.new()
	cc.add_child(_card)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 8)
	right.add_child(btns)
	_again = UiKit.button("再来一次", 12)
	_again.pressed.connect( func(): _gamble(_last))
	_info = UiKit.button("查看详情", 12)
	_info.pressed.connect(_show_info)
	btns.add_child(_again)
	btns.add_child(_info)
	_again.visible = false
	_info.visible = false


func _gamble(i: int) -> void:
	if i < 0 or _card.revealing:
		return
	var st := _session.inventory()
	if st.backpack.size() >= Items.BACKPACK_SIZE:
		flash("背包满了，先清理背包")
		return
	var free := _free() > 0
	var price := 0 if free else part_price(i)
	var gold := int(_session.hero.get("gold", 0))
	if gold < price:
		flash("金币不够，还差 %s" % UiKit.gold_text(price - gold))
		return

	_session.hero.gold = gold - price
	if free:
		_session.hero.free_gamble = _free() - 1
	var lv := int(_session.hero.get("level", 1)) + _rng.randi_range(-2, 2)
	_result = _session.loot.make_item(maxi(lv, 1), "gamble", 0.0, _rng, 1, PARTS[i][0])
	st.backpack.append(_result)
	_session.save()
	refresh_gold()
	_refresh_free()
	_last = i
	_again.visible = false
	_info.visible = false
	SceneFeedback.of(self).play(&"coins", -4.0)
	SceneFeedback.of(self).play(&"gamble_reveal", -4.0, 0.0)
	_card.start(_result, PARTS[i][1])
	await get_tree().create_timer(REVEAL + 0.2).timeout
	if is_inside_tree():
		_again.text = "再来一次（%s）" % ("免费" if _free() > 0 else UiKit.gold_text(part_price(i)))
		_again.visible = true
		_info.visible = true


func _free() -> int:
	return int(_session.hero.get("free_gamble", 0))


func _refresh_free() -> void:
	var free := _free() > 0
	for i in _part_btns.size():
		_part_btns[i].text = "%s\n%s" % [PARTS[i][1], "免费" if free else UiKit.gold_text(part_price(i))]
	var left := _session.offers.left_today(&"gamble")
	_ad.visible = left != 0 and not free
	_ad.text = "◆ 看广告 · 免费赌一次（今天还剩 %d 次）" % left


func _watch_ad() -> void:
	if not _session.offers.can_show(&"gamble"):
		return
	_session.offers.ad_finished.connect(_on_ad_finished, CONNECT_ONE_SHOT)
	_session.offers.show_ad(&"gamble")


func _on_ad_finished(place: StringName, rewarded: bool) -> void:
	if place != &"gamble":
		return
	if not rewarded:
		flash("广告没看完，没有免费次数")
		return
	_session.hero.free_gamble = _free() + 1
	_session.save()
	_refresh_free()
	flash("下一次免费：挑一个部位")


func _show_info() -> void:
	var v := popup("物品详情", 280)
	var d := ItemDetail.new()
	d.custom_minimum_size = Vector2(260, 180)
	v.add_child(d)
	d.show_item(_result)
	var ok := UiKit.button("关闭", 12, 80)
	ok.pressed.connect( func(): UiScreen.close_popup(v))
	v.add_child(ok)


class Card extends Control:
	var item: Dictionary = {}
	var part := ""
	var t := 0.0
	var revealing := false

	func _init() -> void:
		custom_minimum_size = Vector2(150, 170)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func start(it: Dictionary, part_name: String) -> void:
		item = it
		part = part_name
		t = 0.0
		revealing = true

	func _process(delta: float) -> void:
		if not revealing:
			return
		t += delta
		if t >= GambleScreen.REVEAL:
			revealing = false
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var shake := Vector2.ZERO
		if revealing:
			shake = Vector2(sin(t * 60.0), cos(t * 47.0)) * 1.5
		r.position += shake
		draw_rect(r, Color(0.1, 0.07, 0.06))
		var font := ThemeDB.fallback_font
		draw_style_box(UiKit.frame_box(), r)
		if item.is_empty():
			draw_string(font, r.position + Vector2(0, size.y * 0.5), "选一个部位", HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, UiKit.DIM)
			return
		var q := int(item.quality)
		var col: Color = UiKit.DIM if revealing else UiKit.QUALITY[q]
		var w := 1.0 if revealing else 3.0
		draw_rect(r.grow(-2.0 - w * 0.5), col, false, w)
		if not revealing and q >= 3:

			draw_rect(r.grow(4), Color(col, 0.25), false, 3.0)
		var tex := Items.icon(item)
		var ir := Rect2(r.position + Vector2(size.x * 0.5 - 24, 30), Vector2(48, 48))
		draw_texture_rect(tex, ir, false)
		if not revealing and item.has("ilvl"):
			var lt := str(int(item.ilvl))
			var lw := font.get_string_size(lt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			draw_string_outline(font, ir.end - Vector2(lw, 0), lt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color.BLACK)
			draw_string(font, ir.end - Vector2(lw, 0), lt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiKit.TEXT)
		var name := "？？？" if revealing else String(item.name)
		draw_string(font, r.position + Vector2(0, 112), name, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, UiKit.TEXT if revealing else col)
		draw_string(font, r.position + Vector2(0, 132), part + " · " + String(item.get("base", "")), HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, UiKit.DIM)
		if not revealing:
			draw_string(font, r.position + Vector2(0, 150), Items.QUALITY_NAMES[q], HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, col)


func part_price(i: int) -> int:
	return Progression.price(float(PARTS[i][2]), int(_session.hero.get("level", 1)))
