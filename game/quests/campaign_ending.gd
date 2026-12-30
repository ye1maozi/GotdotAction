extends RefCounted

const Level = preload("res://game/world/level.gd")

var host: World


func _init(world: World) -> void:
	host = world


func _ending() -> void:
	if host._popup != null:
		host.after_delay(0.5, _ending)
		return
	var lines: Array = QuestDefs.ENDING_IN.duplicate()
	lines.append(QuestDefs.ENDING_BELL if host._session.quests.flag("bell_cast") else QuestDefs.ENDING_SONG)
	lines.append(QuestDefs.ENDING_WALK)
	host.combat.feedback.flash(Color(0.9, 0.85, 1.0), 0.4)
	host.open_dialog("门里", "", lines, "", Color(0.12, 0.08, 0.2), func(_c):
		host.go_to.call_deferred(&"wangmen")
		host.after_delay(0.8, _ending_town))


func _act5_ending() -> void:
	if host._popup != null:
		host.after_delay(0.5, _act5_ending)
		return
	var p := host._session.progress()
	if p.get("act5_ending", false):
		return
	p["act5_ending"] = true
	host._session.save()
	var t: Dictionary = QuestDefs.ODWIN_LAST
	host.open_dialog(t.who, t.role, t.lines, "", t.color, func(_c):
		host.combat.feedback.flash(Color(0.85, 0.92, 1.0), 0.4)
		var lines: Array = QuestDefs.ACT5_ENDING.duplicate()
		lines.append(QuestDefs.ACT5_ENDING_BOAT if host._session.quests.flag("boat_done") else QuestDefs.ACT5_ENDING_STAY)
		host.open_dialog("退潮", "", lines, "", Color(0.18, 0.26, 0.34), func(_c2):
			host.go_to.call_deferred(&"roofs")))


func _act6_ending() -> void:
	if host._popup != null:
		host.after_delay(0.5, _act6_ending)
		return
	var p := host._session.progress()
	if p.get("act6_ending", false):
		return
	p["act6_ending"] = true
	host._session.save()
	var t: Dictionary = QuestDefs.VASILY_LAST
	var lines: Array = t.lines.duplicate()
	if not Combat.scoped_nodes(host, &"shelter_grisha").is_empty():
		lines.append(QuestDefs.VASILY_LAST_GRISHA)
	host.open_dialog(t.who, t.role, lines, "", t.color, func(_c):
		_shelter_thaw()
		host.after_delay(1.4, func():
			var end: Array = QuestDefs.ACT6_ENDING.duplicate()
			end.append(QuestDefs.ACT6_ENDING_SIGNS if host._session.quests.flag("signposts_done") else QuestDefs.ACT6_ENDING_STAY)
			host.open_dialog("天亮", "", end, "", Color(0.3, 0.28, 0.3), func(_c2):
				host.go_to.call_deferred(&"hearth"))))


func _shelter_thaw() -> void:
	for h in Combat.scoped_nodes(host, &"shelter_hearth"):
		(h as Campfire).light_up()
	host.combat.feedback.play(&"fire_burst", -2.0, 0.05)
	host.combat.feedback.flash(Color(1.0, 0.8, 0.55), 0.4)
	var i := 0
	for n in Combat.scoped_nodes(host, &"shelter_frozen"):
		var statue_id := (n as Node2D).get_instance_id()
		host.after_delay(0.15 * i, func():
			var s := instance_from_id(statue_id) as Node2D
			if is_instance_valid(s):
				FxLib.dust(host.combat.feedback, s.global_position + Vector2(0, -6), 8, 7.0, Vector2.UP)
				FxLib.glow(host.combat.feedback, s.global_position + Vector2(0, -8), 14.0, Color(0.9, 0.95, 1.0))
				s.queue_free(), host.level)
		i += 1
	if host.level != null and host.level.frost != null:
		host.level.frost.storm_off = true
		host.level.frost.state = &"calm"
		if is_instance_valid(host.level.frost.overlay):
			host.level.frost.overlay.state = &"calm"
			host.level.frost.overlay.rain = true


func _ending_town() -> void:
	if host.level == null or host.level.region != &"wangmen":
		return
	var spots: Dictionary = QuestDefs.TRUTH_SPOTS
	host._town_show(spots, QuestDefs.ENDING_TOWN, World.GATE_FROM, _credits)


func _credits() -> void:
	var c := CreditsScreen.new()
	c.lines = ["暗黑之神", "", "洛温的歌", ""] + host._session.quests.song_lines() + ["", "", "感谢游玩"]
	c.finished.connect( func():
		host._close_popup()
		host.combat.feedback.music(host.region_music()))
	host._open_popup(c)
	host.hud.visible = false
	host.combat.feedback.music(&"ending")

func _on_stage_boss_died(a: Actor) -> void:
	var m := a as Monster
	host.hud.show_boss("")
	if host._session.hero.is_empty() or m == null:
		return
	host._revive_boss = null
	host._offer_boss_bonus(m)
	host._session.journal.record_boss(m.kind)
	if host.level != null and host.level.tier >= Tiers.ABYSS and RegionDefs.act_of(host.level.region) >= 3:
		host.hud.show_toast("击败了%s%s" % [String(m.def.name), host._abyss_cleared(host.level.tier, m.kind)], 4.0)
	else:
		host.hud.show_toast("击败了%s · 传送门已打开，点它回长夜酒馆" % String(m.def.name), 2.8)
	host._session.save()


func _on_boss_died(a: Actor) -> void:
	var b := a as Boss
	host.hud.show_boss("")
	if host._session.hero.is_empty() or b == null:
		return
	host._revive_boss = null
	host._offer_boss_bonus(b)
	if b.echo:
		_echo_boss_died(b)
		return
	var first := host._session.journal.record_boss(b.kind) and host._session.tier() == 0
	var bname := String(b.def.name)
	if b.prm("act_boss", false):
		var msg := "%s倒下了 · %s完成" % [bname, RegionDefs.act_name(RegionDefs.act_of(host.level.region))] if first else "%s倒下了" % bname
		if host.level.tier >= Tiers.ABYSS and RegionDefs.act_of(host.level.region) >= 3:
			msg += host._abyss_cleared(host.level.tier, b.kind)
		elif b.kind == RegionDefs.LAST_ACT_BOSS:
			msg += host._god_cleared()
		host.hud.show_toast(msg, 4.0 if host.level.tier >= Tiers.ABYSS else 3.0)
	else:
		host.hud.show_toast("击败了%s · 传送门已打开" % bname, 2.6)
	var queen_now := b.kind == &"blood_queen" and not host._session.quests.done(&"queen")
	var king_now := b.kind == &"bone_king" and not host._session.quests.done(&"bone_king")
	var lord_now := b.kind == &"furnace_lord" and not host._session.quests.done(&"furnace_lord")
	var god_now := b.kind == &"dark_god" and not host._session.quests.done(&"walk_in")
	var last: Array = {&"salt_hag": [&"salt_hag", QuestDefs.HAG_LAST], &"tide_caller": [&"late_bell", QuestDefs.ERIC_LAST],
		&"kamen": [&"the_ledger", QuestDefs.KAMEN_LAST]}.get(b.kind, [])
	var vasily_now := b.kind == &"vasily" and not host._session.quests.done(&"the_dawn")
	var odwin_now := b.kind == &"tide_lord" and not host._session.quests.done(&"ebb")
	host._quest_update()
	if god_now and not host._session.quests.auto_mode():
		host.after_delay(3.0, _ending)

	if lord_now and not host._session.quests.auto_mode():
		host.after_delay(1.6, func():
			var t: Dictionary = QuestDefs.FURNACE_LAST
			var lines: Array = t.lines.duplicate()
			if host._session.quests.flag("bellows_done"):
				lines.insert(lines.size() - 1, QuestDefs.FURNACE_ECHO)
			if host._popup == null and is_instance_valid(host.player):
				host.open_dialog(t.who, t.role, lines, "", t.color))

	if king_now and not host._session.quests.auto_mode():
		host.after_delay(1.6, func():
			var t: Dictionary = QuestDefs.KING_LAST
			var lines: Array = t.lines.duplicate()
			if host._session.quests.flag("letters_done"):
				lines.insert(lines.size() - 1, QuestDefs.KING_ECHO)
			if host._popup == null and is_instance_valid(host.player):
				host.open_dialog(t.who, t.role, lines, "", t.color))
	if odwin_now:
		host.after_delay(1.6, _act5_ending)
	if vasily_now and host._session.tier() == 0:
		host.after_delay(1.6, _act6_ending)

	if not last.is_empty() and not host._session.quests.done(last[0]):
		host.after_delay(1.6, func():
			var t: Dictionary = last[1]
			if host._popup == null and is_instance_valid(host.player):
				host.open_dialog(t.who, t.role, t.lines, "", t.color))

	if queen_now and not host._session.quests.auto_mode():
		host.after_delay(1.6, func():
			var t: Dictionary = QuestDefs.QUEEN_LAST
			var lines: Array = t.lines.duplicate()
			if host._session.quests.item_count("diary") >= QuestDefs.PAGES.size() or host._session.quests.done(&"diary"):
				lines.insert(lines.size() - 1, QuestDefs.QUEEN_ECHO)
			if host._popup == null and is_instance_valid(host.player):
				host.open_dialog(t.who, t.role, lines, "", t.color))


func _echo_boss_died(b: Boss) -> void:
	var kills: Array = host._session.progress().get_or_add("echo_kills", [])
	var first := not String(b.kind) in kills
	if first:
		kills.append(String(b.kind))
	var heart := String(EchoGate.door_of_boss(b.kind).get("heart", ""))
	var n := int(b.get_meta(&"hearts", 0))
	if heart != "" and n == 0 and (first or host._session.material_count(heart) == 0):
		n = 1
	var msg := "%s碎了" % b.title()
	if heart != "" and n > 0:
		host._session.add_material(heart, n)
		host.combat.feedback.play(&"pickup", -4.0)
		msg += " · %s%s 放进背包了" % [Items.KEY_MATS[heart], " ×%d" % n if n > 1 else ""]
	host.hud.show_toast(msg, 3.0)
	host._session.save()
