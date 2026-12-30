class_name Hud
extends CanvasLayer


signal menu_pressed
signal skills_pressed
signal portal_pressed
signal bag_pressed
signal place_picked(key: StringName)
signal world_tapped(world_pos: Vector2)
signal loot_tapped(loot: Node2D)
signal quest_tapped(line: int)
signal pickup_pressed
signal talk_pressed
signal toast_shown(text: String)

const SLOT_ACTIONS: Array[StringName] = [&"attack", &"skill_1", &"skill_2", &"skill_3", &"skill_4", &"skill_5"]
const KEY_HINTS := ["K", "L", "U", "I", "O"]
const MENU_LABELS := ["技能", "回城", "背包", "菜单"]
const QUEST_BTN_SIZE := Vector2(30, 18)
const QUEST_HIDDEN_KEY := "quest_hidden"
const AUTO_PICK_W := 80.0
const BOSS_LEFT := 204.0
const AIM_DRAG_MAX := 70.0
const AIM_DEADZONE := 10.0
const LONG_PRESS := 0.25
const AUTO_STOP_ENEMY := 5.0 * 32.0
const AUTO_REPATH := 1.0
const AUTO_STUCK_EVERY := 0.25
const AUTO_STUCK_MOVE := 4.0
const AUTO_SIDE_TIME := 0.3
const AUTO_GIVE_UP := 4
const AUTO_BEST_NONE := 1 << 30

var player: Player
var world_viewport: SubViewport
var blockers: Array[Control] = []

var bars: StatusBars
var joystick: AdventureJoystick
var attack_btn: VirtualButton
var _attack_use: Skill = null
var skill_btns: Array[VirtualButton] = []
var potion_btn: VirtualButton
var pickup_btn: VirtualButton
var talk_btn: VirtualButton
var menu_btns: Array[VirtualButton] = []
var quest_btn: VirtualButton
var auto_pick_btn: VirtualButton
var minimap: Minimap
var cast_progress := -1.0:
	set(v):
		cast_progress = v
		if _cast_bar != null:
			_cast_bar.visible = v >= 0.0
			_cast_bar.queue_redraw()
var _cast_bar: CastBar
var big_map: BigMap
var boss_bar: BossBar
var dummy_meter: DummyMeter
var loot_labels: LootLabels
var monster_labels: MonsterLabels
var npc_labels: NpcLabels
var _arrive := Callable()
var _arrive_near := 0.0
var _auto_path := PackedVector2Array()
var _auto_repath := 0.0
var _auto_from := Vector2.INF
var _auto_check_t := 0.0
var _auto_side_t := 0.0
var _auto_side_sign := 1.0
var _auto_best := AUTO_BEST_NONE
var _auto_stall := 0

var _root: Control
var _toast: Label
var _toast_left := 0.0


const OFFER_MAIN := &"main"
const OFFER_POWER := &"power"
const OFFER_ROWS := [OFFER_MAIN, OFFER_POWER]
var _offers := {}
var _tide: Label
var _replay_row: HBoxContainer
var _replay_go: Button
var _replay_merc: Button
var _replay_tap := Callable()
var _replay_merc_tap := Callable()
var _tip: Label
var _gain: VBoxContainer
var _gain_title: Label
var _gain_sub: Label
var _gain_left := 0.0
const GAIN_FADE := 0.6
var _tip_left := 0.0
var _fingers := {}


var input_blocked := false
var _block_gen := 0
var _slots_shown: Array = []
var _sync_t := 0.0


@onready var _controls := SceneFeedback.of(self).controls


func _ready() -> void:
	layer = 1
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	bars = StatusBars.new()
	bars.position = Vector2(8, 6)
	_root.add_child(bars)
	joystick = AdventureJoystick.new()
	_root.add_child(joystick)

	attack_btn = _make_button("攻击", "J", 15)
	for i in 5:
		skill_btns.append(_make_button("", KEY_HINTS[i], 17))
	potion_btn = _make_button("药", "", 14)
	pickup_btn = _make_button("拾取", "F", 11)
	pickup_btn.visible = false
	talk_btn = _make_button("交谈", "F", 11)
	talk_btn.visible = false
	for text in MENU_LABELS:
		var m := _make_button(text, "", 11)
		m.square = true
		menu_btns.append(m)
	quest_btn = _make_button("", "", 10)
	quest_btn.square = true
	quest_btn.visible = false
	_show_quest(int(_controls.options.preferences.get(QUEST_HIDDEN_KEY, 0)) == 0)
	auto_pick_btn = _make_button("", "", 11)
	auto_pick_btn.square = true
	_show_auto_pick()

	monster_labels = MonsterLabels.new()
	monster_labels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(monster_labels)
	_root.move_child(monster_labels, 0)
	loot_labels = LootLabels.new()
	loot_labels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(loot_labels)
	_root.move_child(loot_labels, 0)
	npc_labels = NpcLabels.new()
	npc_labels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(npc_labels)
	_root.move_child(npc_labels, 0)

	minimap = Minimap.new()
	minimap.visible = false
	_root.add_child(minimap)

	_cast_bar = CastBar.new()
	_cast_bar.hud = self
	_cast_bar.visible = false
	_cast_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cast_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_cast_bar)

	big_map = BigMap.new()
	big_map.minimap = minimap
	big_map.z_index = 1
	big_map.visible = false
	big_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	big_map.destination_picked.connect(_on_destination_picked)
	big_map.close_requested.connect(toggle_big_map)
	big_map.place_picked.connect( func(key):
		big_map.visible = false
		place_picked.emit(key))
	_root.add_child(big_map)
	blockers.append(big_map)

	boss_bar = BossBar.new()
	boss_bar.visible = false
	_root.add_child(boss_bar)
	dummy_meter = DummyMeter.new()
	_root.add_child(dummy_meter)


	_toast = Label.new()
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 12)
	_toast.add_theme_constant_override("outline_size", 4)
	_toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_toast)
	_tip = Label.new()
	_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip.add_theme_font_size_override("font_size", 11)
	_tip.add_theme_color_override("font_color", Color(1.0, 0.92, 0.6))
	_tip.add_theme_constant_override("outline_size", 4)
	_tip.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.visible = false
	_root.add_child(_tip)

	get_viewport().size_changed.connect(_layout)
	_controls.options.changed.connect(_on_tuning_changed)
	_layout()


func bind(p_player: Player, p_world_viewport: SubViewport) -> void:
	player = p_player
	world_viewport = p_world_viewport
	bars.player = player
	loot_labels.world_viewport = world_viewport
	monster_labels.world_viewport = world_viewport
	npc_labels.world_viewport = world_viewport
	minimap.player = player
	minimap.world_viewport = world_viewport
	_refresh_slots()


func slot_btn(i: int) -> VirtualButton:
	return attack_btn if i == 0 else skill_btns[i - 1]


func slot_skill(i: int) -> Skill:
	var k := SkillSlots.at(player.session, i)
	return player.skills.get(k) if player != null and k != "" else null


func _use_skill(i: int) -> Skill:
	if i == 0 and _attack_use != null:
		return _attack_use
	return slot_skill(i)


func _basic_skill() -> Skill:
	return player.skills.get(SkillDefs.basic_id(player.session.class_id())) if player != null else null


func _attack_pick(s: Skill) -> Skill:
	if s == null or SkillDefs.is_basic(s.id) or s.can_use():
		return s
	return _basic_skill()


func _update_attack_use(b: VirtualButton) -> void:
	var s := slot_skill(0)
	if not b.is_down() or s == null or SkillDefs.is_basic(s.id):
		_attack_use = null
		return
	if _attack_use == null:
		_attack_use = _attack_pick(s)
	elif not b.release_cast:
		if s.aim == Skill.Aim.TAP and s.free_cast():
			_attack_use = _attack_pick(s)
		elif (s.aim == Skill.Aim.TAP or s.aim == Skill.Aim.HOLD) and _attack_use == s and not s.can_use():
			_attack_use = _basic_skill()


func _skill_level(k: String) -> int:
	var s: Skill = player.skills.get(k)
	return s.level() if s != null else 0


func _refresh_slots() -> void:
	if player == null:
		return
	SkillSlots.sync(player.session, _skill_level)
	_slots_shown = SkillSlots.slots(player.session).duplicate()
	for i in SkillSlots.COUNT:
		var s := slot_skill(i)
		var b := slot_btn(i)
		b.skill = s
		var basic := s != null and SkillDefs.is_basic(s.id)
		b.label = "" if s == null else (s.display_name if basic else s.short_name)
		b.label_size = 15 if basic else 17
		b.glow_when_affordable = s != null and s.glow_ready


func set_map(grid: MapGrid, seen := PackedByteArray(), exit_found := false, origin := Vector2.ZERO, walking := false) -> void:
	minimap.set_map(grid, seen, exit_found, origin, walking)
	minimap.visible = grid != null
	if not walking:
		big_map.visible = false
		stop_auto_walk()


class Offer:
	var btn: Button
	var x: Button
	var text := ""
	var left := 0.0
	var tap := Callable()

	func shown() -> bool:
		return btn.visible

	func close() -> void:
		btn.visible = false
		x.visible = false
		left = 0.0
		tap = Callable()


func offer_ad(text: String, seconds: float, on_tap: Callable, row: StringName = OFFER_MAIN) -> void:
	var o: Offer = _offers.get(row)
	if o == null:
		o = Offer.new()
		o.btn = UiKit.ad_button("", 12)
		o.btn.pressed.connect( func():
			var tap := o.tap
			o.close()
			if tap.is_valid():
				tap.call())
		_root.add_child(o.btn)
		blockers.append(o.btn)
		o.x = UiKit.button("取消", 12)
		o.x.pressed.connect(o.close)
		_root.add_child(o.x)
		blockers.append(o.x)
		_offers[row] = o
	o.text = text
	o.tap = on_tap
	o.left = seconds
	o.btn.text = "◆ %s（%d）" % [text, ceili(seconds)]
	o.btn.size = Vector2.ZERO
	o.btn.visible = true
	o.x.visible = true


func offer_replay(on_replay: Callable, merc_text: String, on_merc: Callable) -> void:
	if _replay_row == null:
		_replay_row = HBoxContainer.new()
		_replay_row.add_theme_constant_override("separation", 6)
		_root.add_child(_replay_row)
		_replay_go = UiKit.button("再刷一次（满状态）", 12)
		_replay_go.pressed.connect( func():
			if _replay_tap.is_valid():
				_replay_tap.call())
		_replay_row.add_child(_replay_go)
		_replay_merc = UiKit.button("", 12)
		_replay_merc.pressed.connect( func():
			if _replay_merc_tap.is_valid():
				_replay_merc_tap.call())
		_replay_row.add_child(_replay_merc)
		var x := UiKit.button("收起", 12)
		x.pressed.connect(close_replay)
		_replay_row.add_child(x)
		for b in _replay_row.get_children():
			blockers.append(b)
	_replay_tap = on_replay
	set_replay_merc(merc_text, on_merc)
	_replay_row.visible = true


func set_replay_merc(text: String, on_merc := Callable()) -> void:
	if _replay_row == null:
		return
	_replay_merc_tap = on_merc
	_replay_merc.text = text
	_replay_merc.visible = text != ""
	_replay_row.size = Vector2.ZERO


func close_replay() -> void:
	if _replay_row == null:
		return
	_replay_row.visible = false
	_replay_tap = Callable()
	_replay_merc_tap = Callable()


func replay_visible() -> bool:
	return _replay_row != null and _replay_row.visible


func close_offer(row: StringName = OFFER_MAIN) -> void:
	var o: Offer = _offers.get(row)
	if o != null:
		o.close()


func offer_text(row: StringName = OFFER_MAIN) -> String:
	var o: Offer = _offers.get(row)
	return o.btn.text if o != null and o.shown() else ""


func press_offer(row: StringName = OFFER_MAIN) -> void:
	var o: Offer = _offers.get(row)
	if o != null and o.shown():
		o.btn.pressed.emit()


func set_tide(text: String, color := Color.WHITE) -> void:
	if _tide == null:
		if text == "":
			return
		_tide = Label.new()
		_tide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_tide.add_theme_font_size_override("font_size", 11)
		_tide.add_theme_constant_override("outline_size", 4)
		_tide.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		_tide.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(_tide)
	_tide.visible = text != ""
	if text == "":
		return
	if _tide.text != text:
		_tide.text = text
	_tide.add_theme_color_override("font_color", color)
	_tide.size = Vector2(minimap.size.x + 40.0, 16.0 * (text.count("\n") + 1))
	_tide.position = Vector2(minimap.position.x - 20.0, minimap.position.y + minimap.size.y + 3.0)


func auto_walking() -> bool:
	return not _auto_path.is_empty()


func auto_path_ahead(n: int) -> Array:
	var out: Array = []
	for i in mini(n, _auto_path.size()):
		out.append(_auto_path[i])
	return out


func offer_visible(row: StringName = OFFER_MAIN) -> bool:
	var o: Offer = _offers.get(row)
	return o != null and o.shown()


func show_boss(boss_name: String, boss: Actor = null) -> void:
	boss_bar.visible = boss_name != ""
	bars.companion_y = StatusBars.BOSS_DROP if boss_bar.visible else 0.0
	boss_bar.boss_name = boss_name
	boss_bar.boss = boss


func walk_to(world_pos: Vector2, on_arrive: Callable, near := 0.0) -> void:
	if minimap.grid == null:
		return
	if near > 0.0 and player.global_position.distance_to(world_pos) < near:
		stop_auto_walk()
		on_arrive.call()
		return
	big_map.visible = false
	minimap.auto_target = world_pos
	_auto_reset()
	_auto_path = player.combat.navigation.find_path(player.global_position, world_pos)
	_auto_repath = AUTO_REPATH
	_arrive = on_arrive
	_arrive_near = near
	if _auto_path.is_empty():
		if player.global_position.distance_to(world_pos) < 24.0:
			_arrived()
		else:
			stop_auto_walk()
			show_toast("走不过去")


func _arrived() -> void:
	var f := _arrive
	stop_auto_walk()
	if f.is_valid():
		f.call()


func toggle_big_map() -> void:
	if minimap.grid == null:
		return
	big_map.visible = not big_map.visible
	if big_map.visible:
		big_map.reset_view()


func _on_destination_picked(world_pos: Vector2) -> void:
	big_map.visible = false
	_arrive = Callable()
	minimap.auto_target = world_pos
	_auto_reset()
	_auto_path = player.combat.navigation.find_path(player.global_position, world_pos)
	_auto_repath = AUTO_REPATH
	if _auto_path.is_empty():
		stop_auto_walk()
		show_toast("走不过去")


func stop_auto_walk() -> void:
	_auto_path = PackedVector2Array()
	_auto_reset()
	_arrive = Callable()
	_arrive_near = 0.0
	minimap.auto_target = Vector2.INF


func _auto_reset() -> void:
	_auto_from = Vector2.INF
	_auto_side_t = 0.0
	_auto_best = AUTO_BEST_NONE
	_auto_stall = 0


func _auto_walk_vec(delta: float) -> Vector2:
	if _auto_path.is_empty() or player.dead:
		return Vector2.ZERO
	var near := Combat.of(self).nearest(player.global_position, AUTO_STOP_ENEMY)
	if near != null and not near is TrainingDummy:
		stop_auto_walk()
		show_toast("附近有怪物")
		return Vector2.ZERO
	_auto_repath -= delta
	if _auto_repath <= 0.0:
		_auto_repath = AUTO_REPATH
		_auto_path = player.combat.navigation.find_path(player.global_position, minimap.auto_target)
		if _auto_blocked():
			return Vector2.ZERO
	while _auto_path.size() > 0 and player.global_position.distance_to(_auto_path[0]) < 6.0:
		_auto_path.remove_at(0)
	if _auto_path.is_empty() or (_arrive_near > 0.0 and player.global_position.distance_to(minimap.auto_target) < _arrive_near):
		_arrived()
		return Vector2.ZERO
	return _auto_unstick((_auto_path[0] - player.global_position).normalized(), delta)


func _auto_blocked() -> bool:
	if _auto_path.size() < _auto_best:
		_auto_best = _auto_path.size()
		_auto_stall = 0
		return false
	_auto_stall += 1
	if _auto_stall < AUTO_GIVE_UP:
		return false
	stop_auto_walk()
	show_toast("前面被挡住了")
	return true


func _auto_unstick(dir: Vector2, delta: float) -> Vector2:
	if _auto_side_t > 0.0:
		_auto_side_t -= delta
		return (dir + dir.orthogonal() * _auto_side_sign * 2.0).normalized()
	_auto_check_t -= delta
	if _auto_from == Vector2.INF:
		_auto_from = player.global_position
		_auto_check_t = AUTO_STUCK_EVERY
	if _auto_check_t > 0.0:
		return dir
	_auto_check_t = AUTO_STUCK_EVERY
	var moved := player.global_position.distance_to(_auto_from)
	_auto_from = player.global_position
	if moved >= AUTO_STUCK_MOVE:
		return dir
	_auto_side_sign = - _auto_side_sign
	_auto_side_t = AUTO_SIDE_TIME
	if _auto_path.size() > 1 and player.global_position.distance_to(_auto_path[0]) < 32.0:
		_auto_path.remove_at(0)
	return dir


func show_tip(text: String, seconds := 4.0) -> void:
	_tip.text = "提示：" + text
	_tip_left = seconds


func show_gain(title: String, sub: String, color := UiKit.GOLD, seconds := 4.5) -> void:
	if _gain == null:
		_gain = VBoxContainer.new()
		_gain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_gain.add_theme_constant_override("separation", 0)
		_gain_title = _gain_label(17)
		_gain_sub = _gain_label(11)
		_gain_sub.add_theme_color_override("font_color", UiKit.TEXT)
		_gain.add_child(_gain_title)
		_gain.add_child(_gain_sub)
		_root.add_child(_gain)
		_layout()
	_gain_title.text = title
	_gain_title.add_theme_color_override("font_color", color)
	_gain_sub.text = sub
	_gain_sub.visible = sub != ""
	_gain_left = seconds
	_gain.modulate.a = 1.0
	_gain.visible = true


func gain_text() -> String:
	return "%s|%s" % [_gain_title.text, _gain_sub.text] if _gain != null and _gain.visible else ""


func _gain_label(size: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func show_toast(text: String, seconds := 1.6, color := Color.WHITE) -> void:
	_toast.text = text
	_toast.add_theme_color_override("font_color", color)
	_toast.add_theme_font_size_override("font_size", 12 if color == Color.WHITE else 15)
	_toast_left = seconds
	toast_shown.emit(text)


func _make_button(text: String, hint: String, font_size: int) -> VirtualButton:
	var b := VirtualButton.new()
	b.label = text
	b.key_hint = hint
	b.label_size = font_size
	_root.add_child(b)
	return b


func _all_buttons() -> Array[VirtualButton]:
	var out: Array[VirtualButton] = [attack_btn, potion_btn, pickup_btn, talk_btn]
	out.append_array(skill_btns)
	out.append_array(menu_btns)
	out.append(quest_btn)
	out.append(auto_pick_btn)
	return out


func _on_tuning_changed(key: StringName) -> void:
	if key in [&"button_scale", &"button_alpha", &"left_hand", &"joystick_follow", &"button_layout"]:
		_layout()


func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	var s := _controls.options.f(&"button_scale")
	var mirror := _controls.options.b(&"left_hand")
	var alpha := _controls.options.f(&"button_alpha")


	attack_btn.place(_controls.center(&"attack", vs), _controls.radius(&"attack"))
	for i in 5:
		var id := ButtonLayout.MOVABLE[i + 2]
		skill_btns[i].place(_controls.center(id, vs), _controls.radius(id))
	potion_btn.place(_controls.center(&"potion", vs), _controls.radius(&"potion"))
	pickup_btn.place(_controls.center(&"pickup", vs), _controls.radius(&"pickup"))
	talk_btn.place(_controls.center(&"talk", vs), _controls.radius(&"talk"))
	joystick.place(_controls.center(&"stick", vs), _controls.radius(&"stick"))
	joystick.follow = _controls.options.b(&"joystick_follow")
	joystick.mirrored = mirror
	joystick.alpha = alpha

	var m := 28.0 * s
	for k in menu_btns.size():
		var x := vs.x - 6.0 - (m + 4.0) * (menu_btns.size() - k) + 4.0
		menu_btns[k].place(Vector2(x + m * 0.5, 6.0 + m * 0.5), m * 0.5)

	quest_btn.size = QUEST_BTN_SIZE * s
	quest_btn.position = Vector2(bars.position.x, bars.position.y + StatusBars.QUEST_Y - 13.0)
	bars.quest_x = quest_btn.size.x + 5.0
	for b in _all_buttons():
		b.alpha = alpha

	minimap.size = Vector2(96, 64)
	minimap.position = Vector2(vs.x - 6.0 - minimap.size.x, 6.0 + m + 6.0)
	var ap := auto_pick_rect(vs, s)
	auto_pick_btn.position = ap.position
	auto_pick_btn.size = ap.size


	var right := ap.position.x - 6.0
	var bw := minf(BossBar.W, right - BOSS_LEFT)
	boss_bar.width = bw
	boss_bar.position = Vector2(clampf(roundf((vs.x - bw) * 0.5), BOSS_LEFT, right - bw), 8.0)
	dummy_meter.width = minf(DummyMeter.W, right - BOSS_LEFT)
	dummy_meter.position = Vector2(clampf(roundf((vs.x - dummy_meter.width) * 0.5), BOSS_LEFT, right - dummy_meter.width), 6.0)
	_toast.position = Vector2(0, 64)
	_toast.size = Vector2(vs.x, 20)
	_tip.position = Vector2(vs.x * 0.2, 86)
	_tip.size = Vector2(vs.x * 0.6, 32)
	if _gain != null:
		_gain.position = Vector2(0, roundf(vs.y * 0.5 + 22.0))
		_gain.size = Vector2(vs.x, 0)


func _offer_y() -> float:
	return roundf(_toast.position.y + _toast.size.y + 4.0)


func _process(delta: float) -> void:
	_toast_left -= delta
	_toast.visible = _toast_left > 0.0
	if _gain != null and _gain.visible:
		_gain_left -= delta
		_gain.modulate.a = clampf(_gain_left / GAIN_FADE, 0.0, 1.0)
		_gain.visible = _gain_left > 0.0

	var oy := _offer_y()
	for row: StringName in OFFER_ROWS:
		var o: Offer = _offers.get(row)
		if o == null or not o.shown():
			continue
		o.left -= delta
		if o.left <= 0.0:
			o.close()
			continue
		o.btn.text = "◆ %s（%d）" % [o.text, ceili(o.left)]
		var gap := 6.0
		var row_w := o.btn.size.x + gap + o.x.size.x
		o.btn.position = Vector2(roundf((get_viewport().get_visible_rect().size.x - row_w) * 0.5), oy)
		o.x.position = Vector2(o.btn.position.x + o.btn.size.x + gap, oy)
		o.x.size.y = o.btn.size.y
		oy += o.btn.size.y + 4.0
	if _replay_row != null and _replay_row.visible:
		var y := 122.0
		_replay_row.size = _replay_row.get_combined_minimum_size()
		_replay_row.position = Vector2(roundf((get_viewport().get_visible_rect().size.x - _replay_row.size.x) * 0.5), y)
	_tip_left -= delta
	_tip.visible = _tip_left > 0.0
	quest_btn.visible = bars.quest_text != ""
	_show_auto_pick()
	if player == null:
		return
	var kb := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	joystick.keyboard_vec = kb
	var manual: Vector2 = joystick.value if joystick.active else kb
	if manual != Vector2.ZERO and not _auto_path.is_empty():
		stop_auto_walk()
	player.input_move = manual if manual != Vector2.ZERO else _auto_walk_vec(delta)
	_sync_t -= delta
	if _sync_t <= 0.0:
		_sync_t = 0.25
		if SkillSlots.sync(player.session, _skill_level):
			_refresh_slots()
	if SkillSlots.slots(player.session) != _slots_shown:
		_refresh_slots()
	var held: Array = []
	var held_aim := {}
	for i in SkillSlots.COUNT:
		var b := slot_btn(i)
		b.key_held = Input.is_action_pressed(SLOT_ACTIONS[i])
		if i == 0:
			_update_attack_use(b)
		var s := _use_skill(i)
		if s == null or not b.is_down():
			continue
		var dragged := b.drag_vec.length() >= AIM_DEADZONE
		if b.release_cast and not b.key_held:
			var showing := String(player.aim_preview.get("skill", "")) == s.id
			if s.aims_by_drag():
				if b.drag_vec.length() >= AIM_DEADZONE:
					player.aim_preview = {"skill": s.id, "vec": (b.drag_vec / AIM_DRAG_MAX).limit_length(1.0)}
				elif showing:
					player.aim_preview = {}
			elif b.held_time >= LONG_PRESS and not showing:
				player.aim_preview = {"skill": s.id, "vec": Vector2.ZERO}
			continue
		held.append(s.id)
		if dragged:
			held_aim[s.id] = (b.drag_vec / AIM_DRAG_MAX).limit_length(1.0)

		var draws: bool = _controls.options.value("attack_preview") == 0 if SkillDefs.is_basic(s.id) else s.aims_by_drag()
		if s.aim == Skill.Aim.TAP and draws:
			var showing_h := String(player.aim_preview.get("skill", "")) == s.id
			if dragged:
				player.aim_preview = {"skill": s.id, "vec": held_aim[s.id]}
			elif showing_h:
				player.aim_preview = {}
	player.held = held
	player.held_aim = held_aim
	player.input_attack = attack_btn.is_down()
	potion_btn.key_held = Input.is_action_pressed(&"potion")
	potion_btn.count = player.potions
	potion_btn.cooldown_left = player.potion_cd
	potion_btn.cooldown_total = Player.POTION_COOLDOWN


func _unhandled_input(event: InputEvent) -> void:
	if player == null or not (event is InputEventKey) or not event.is_pressed() or event.is_echo():
		return
	for i in SkillSlots.COUNT:
		if i == 0 and event.is_action_pressed(SLOT_ACTIONS[0]):
			_attack_use = _attack_pick(slot_skill(0))
		var s := _use_skill(i)
		if s != null and s.aim != Skill.Aim.HOLD and event.is_action_pressed(SLOT_ACTIONS[i]):
			player.request_skill(s.id, null)
	if event.is_action_pressed(&"potion"):
		player.request_potion()
	if event is InputEventKey and event.keycode == KEY_M:
		toggle_big_map()
	if event is InputEventKey and event.keycode == KEY_F:
		if pickup_btn.visible:
			pickup_pressed.emit()
		elif talk_btn.visible:
			talk_pressed.emit()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_down(event.index, event.position)
		else:
			_touch_up(event.index)
	elif event is InputEventScreenDrag:
		_touch_move(event.index, event.position)


func _touch_down(index: int, pos: Vector2) -> void:
	if input_blocked:
		return
	if _fingers.has(index):
		_drop_finger(index)
	if joystick.active and not joystick in _fingers.values():
		joystick.touch_up()
	for b in blockers:
		if b.is_visible_in_tree() and b.get_global_rect().has_point(pos):
			return
	for b in _all_buttons():
		if b.visible and b.hit(pos):
			_fingers[index] = b
			_button_down(b)
			get_viewport().set_input_as_handled()
			return
	var ql := bars.quest_line_at(pos)
	if ql >= 0:
		quest_tapped.emit(ql)
		get_viewport().set_input_as_handled()
		return
	if minimap.visible and minimap.get_global_rect().has_point(pos):
		toggle_big_map()
		get_viewport().set_input_as_handled()
		return
	var loot := loot_labels.pick(pos)
	if loot != null:
		loot_tapped.emit(loot)
		get_viewport().set_input_as_handled()
		return
	if not joystick.active and joystick.zone_contains(pos):
		_fingers[index] = joystick
		joystick.touch_down(pos)
		get_viewport().set_input_as_handled()
		return
	_tap_world(pos)


func _touch_move(index: int, pos: Vector2) -> void:
	var owner_node: Variant = _fingers.get(index)
	if owner_node == joystick:
		joystick.touch_move(pos)
	elif owner_node is VirtualButton:
		var b: VirtualButton = owner_node
		b.drag_vec = pos - b.center_global()
		if _slot_index(b) >= 0 and player != null and not player.aim_preview.is_empty():
			player.aim_preview["vec"] = (b.drag_vec / AIM_DRAG_MAX).limit_length(1.0)


func set_blocked(on: bool) -> void:
	_block_gen += 1
	if on:
		input_blocked = true
	else:
		_unblock.call_deferred(_block_gen)
	release_all()


func release_all() -> void:
	for i in _fingers.keys():
		_drop_finger(i)
	joystick.touch_up()
	if player != null:
		player.aim_preview = {}


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_IN,
			NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		release_all()


func _unblock(gen: int) -> void:
	if gen == _block_gen:
		input_blocked = false


func _drop_finger(index: int) -> void:
	var owner_node: Variant = _fingers.get(index)
	_fingers.erase(index)
	if owner_node == joystick:
		joystick.touch_up()
	elif owner_node is VirtualButton:
		var b: VirtualButton = owner_node
		b.held = false
		b.drag_vec = Vector2.ZERO
		b.release_cast = false
		_clear_preview(b)


func _clear_preview(b: VirtualButton) -> void:
	var i := _slot_index(b)
	if i < 0 or player == null:
		return
	for s: Skill in [slot_skill(i), _use_skill(i)]:
		if s != null and String(player.aim_preview.get("skill", "")) == s.id:
			player.aim_preview = {}


func _touch_up(index: int) -> void:
	var owner_node: Variant = _fingers.get(index)
	_fingers.erase(index)
	if owner_node == joystick:
		joystick.touch_up()
	elif owner_node is VirtualButton:
		var b: VirtualButton = owner_node
		b.held = false
		var i := _slot_index(b)
		var s := _use_skill(i) if i >= 0 else null
		if s != null:
			if s.aim == Skill.Aim.POINT or s.aim == Skill.Aim.DIRECTION:
				var aim: Variant = null
				if b.drag_vec.length() >= AIM_DEADZONE:
					aim = (b.drag_vec / AIM_DRAG_MAX).limit_length(1.0)
				player.request_skill(s.id, aim)
				player.aim_preview = {}
			elif b.release_cast:
				var aim: Variant = null
				if (SkillDefs.is_basic(s.id) or s.aims_by_drag()) and b.drag_vec.length() >= AIM_DEADZONE:
					aim = (b.drag_vec / AIM_DRAG_MAX).limit_length(1.0)
				player.request_skill(s.id, aim)
			_clear_preview(b)
		b.release_cast = false
		b.drag_vec = Vector2.ZERO


func _button_down(b: VirtualButton) -> void:
	b.held = true
	b.drag_vec = Vector2.ZERO
	b.release_cast = false
	if player == null:
		return
	var i := _slot_index(b)
	if i >= 0:
		if i == 0:
			_attack_use = _attack_pick(slot_skill(0))
		var s := _use_skill(i)
		if s == null:
			return
		match s.aim:
			Skill.Aim.TAP:


				if s.is_self_centered() or (s.aims_by_drag() and not s.free_cast()):
					b.release_cast = true
				elif SkillDefs.is_basic(s.id) and not (s is Spell):
					pass
				else:
					player.request_skill(s.id, null)
			Skill.Aim.POINT, Skill.Aim.DIRECTION:

				player.aim_preview = {"skill": s.id, "vec": Vector2.ZERO}
	elif b == potion_btn:
		player.request_potion()
	elif b == pickup_btn:
		pickup_pressed.emit()
	elif b == talk_btn:
		talk_pressed.emit()
	elif b == quest_btn:
		toggle_quest()
	elif b == auto_pick_btn:
		toggle_auto_pickup()
	elif b in menu_btns:
		match MENU_LABELS[menu_btns.find(b)]:
			"技能": skills_pressed.emit()
			"回城": portal_pressed.emit()
			"背包": bag_pressed.emit()
			"菜单": menu_pressed.emit()


func skills_btn() -> VirtualButton:
	return menu_btns[MENU_LABELS.find("技能")]


func toggle_quest() -> void:
	_show_quest(bars.quest_hidden)
	_controls.options.preferences[QUEST_HIDDEN_KEY] = 1 if bars.quest_hidden else 0
	_controls.options.save_all()
	SceneFeedback.of(self).play(&"ui_click", -10.0, 0.04)


func _show_quest(on: bool) -> void:
	bars.quest_hidden = not on
	quest_btn.label = "隐藏" if on else "任务"


static func auto_pick_rect(vs: Vector2, s: float) -> Rect2:
	var m := 28.0 * s
	var row_left := vs.x - 6.0 - (m + 4.0) * MENU_LABELS.size() + 4.0
	var w := AUTO_PICK_W * maxf(s, 1.0)
	return Rect2(row_left - 4.0 - w, 6.0, w, m)


func toggle_auto_pickup() -> void:
	var on := not _controls.options.auto_pickup_on()
	_controls.options.preferences["auto_pickup"] = 0 if on else 1
	_controls.options.save_all()
	_show_auto_pick()
	SceneFeedback.of(self).play(&"ui_click", -10.0, 0.04)
	show_toast("走到装备旁边会自动捡起" if on else "装备改成手动捡：点名字或按「拾取」", 2.0)


func _show_auto_pick() -> void:
	var on := _controls.options.auto_pickup_on()
	auto_pick_btn.label = "自动拾取：开" if on else "自动拾取：关"
	auto_pick_btn.label_color = Color(0.62, 0.95, 0.55) if on else Color(0.6, 0.58, 0.55)


func _slot_index(b: VirtualButton) -> int:
	if b == attack_btn:
		return 0
	var i := skill_btns.find(b)
	return i + 1 if i >= 0 else -1


func _tap_world(screen_pos: Vector2) -> void:
	if player == null or world_viewport == null:
		return
	var world_pos := world_viewport.get_canvas_transform().affine_inverse() * screen_pos
	player.lock_at(world_pos)
	world_tapped.emit(world_pos)


class CastBar extends Control:
	const W := 40.0
	const H := 5.0
	var hud: Hud

	func _process(_delta: float) -> void:
		if visible:
			queue_redraw()

	func _draw() -> void:
		if hud.player == null or hud.world_viewport == null:
			return
		var p := hud.world_viewport.get_canvas_transform() * hud.player.global_position + Vector2( - W * 0.5, -48.0)
		draw_rect(Rect2(p - Vector2.ONE, Vector2(W, H) + Vector2.ONE * 2.0), Color(0, 0, 0, 0.75))
		draw_rect(Rect2(p, Vector2(W * clampf(hud.cast_progress, 0.0, 1.0), H)), Color(0.85, 0.2, 0.15))
		draw_string(ThemeDB.fallback_font, p + Vector2(0, -3), "回城", HORIZONTAL_ALIGNMENT_CENTER, W, 10, Color(1, 0.9, 0.8))
