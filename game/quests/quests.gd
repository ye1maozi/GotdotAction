class_name Quests

# Kept by the owning session. A weak backlink avoids a reference cycle.
var _owner: WeakRef
var session: CharacterSession:
	get: return _owner.get_ref()


func _init(owner: CharacterSession) -> void:
	_owner = weakref(owner)



const Progress = preload("res://framework/quests/quest_progress.gd")
const Objectives = preload("res://framework/quests/objective_rules.gd")
const SIGIL_NEED := 3
const Rewards = preload("res://game/quests/quest_rewards.gd")
const RES_PER_SIGIL := Rewards.RES_PER_SIGIL


func _q() -> Dictionary:
	return session.journal.states


func state(id: StringName) -> String:
	return session.journal.state(id)


func set_state(id: StringName, s: String) -> void:
	session.journal.set_state(id, s)


func done(id: StringName) -> bool:
	return state(id) == "done"


func items() -> Dictionary:
	var it := session.journal.items()
	if it.get("notes") is bool:
		it.notes = 1 if it.notes else 0
	return it


func item_count(kind: String) -> int:
	if kind == "relic":
		return relics().size()
	if kind == "diary":
		return (items().get("diary_pages", []) as Array).size()
	if kind == "letter":
		return (items().get("letters", []) as Array).size()
	for c: StringName in QuestDefs.PART_CHAINS:
		if kind == QuestDefs.PART_CHAINS[c].item:
			return (items().get(QuestDefs.PART_CHAINS[c].key, []) as Array).size()
	return int(items().get(kind, 0))


func add_item(kind: String, n := 1) -> void:
	session.journal.add_item(kind, n)


func flags() -> Dictionary:
	return session.journal.flags()


func flag(f: String) -> bool:
	return flags().get(f, false)


func set_flag(f: String) -> void:
	session.journal.set_flag(f)


func has_page(i: int) -> bool:
	return i in (items().get("diary_pages", []) as Array)


func add_page(i: int) -> void:
	session.journal.collect("diary_pages", i)


func has_letter(i: int) -> bool:
	return i in (items().get("letters", []) as Array)


func add_letter(i: int) -> void:
	session.journal.collect("letters", i)


func letter_for(npc: StringName) -> int:
	for i in QuestDefs.LETTERS.size():
		if QuestDefs.LETTERS[i].to == npc and has_letter(i) and not flag("letter_%d" % i):
			return i
	return -1


func deliver_letter(i: int) -> void:
	set_flag("letter_%d" % i)
	if letters_sent() >= QuestDefs.LETTERS.size():
		set_flag("letters_done")


func letters_sent() -> int:
	var n := 0
	for i in QuestDefs.LETTERS.size():
		if flag("letter_%d" % i):
			n += 1
	return n


func has_part(chain: StringName, i: int) -> bool:
	return i in (items().get(QuestDefs.PART_CHAINS[chain].key, []) as Array)


func add_part(chain: StringName, i: int) -> void:
	session.journal.collect(QuestDefs.PART_CHAINS[chain].key, i)


func part_given(chain: StringName, i: int) -> bool:
	return flag(String(QuestDefs.PART_CHAINS[chain].flag) + str(i))


func part_for(npc: StringName) -> Array:
	for chain: StringName in QuestDefs.PART_CHAINS:
		if npc != QuestDefs.PART_CHAINS[chain].get("to", QuestDefs.BELLOWS_TO):
			continue
		for i in (QuestDefs.PART_CHAINS[chain].list as Array).size():
			if has_part(chain, i) and not part_given(chain, i):
				return [chain, i]
	return []


func deliver_part(chain: StringName, i: int) -> void:
	var c: Dictionary = QuestDefs.PART_CHAINS[chain]
	set_flag(String(c.flag) + str(i))
	if parts_given(chain) >= (c.list as Array).size():
		set_flag(String(c.done))


func parts_given(chain: StringName) -> int:
	var n := 0
	for i in (QuestDefs.PART_CHAINS[chain].list as Array).size():
		if part_given(chain, i):
			n += 1
	return n


func song_lines() -> Array:
	var out: Array = []
	for e in QuestDefs.SONG:
		if cond(e[0]):
			out.append(e[1])
	return out


func relics() -> Array:
	if session.hero.is_empty():
		return []
	return session.hero.get_or_add("relics", [])


func class_chain() -> Dictionary:
	if session.hero.is_empty():
		return {}
	return QuestDefs.CLASS_CHAINS.get(String(session.hero.get("class", "")), {})


func chain_piece_for(region: StringName) -> int:
	var pieces: Array = class_chain().get("pieces", [])
	for i in pieces.size():
		if pieces[i].get("region", &"") == region and not i in relics():
			return i
	return -1


func current() -> StringName:
	var index := stage()
	if index >= QuestDefs.ORDER.size():
		return &""
	var id: StringName = QuestDefs.ORDER[index]
	return &"" if _wip(id) else id


func late_level_reached() -> bool:
	if session.hero.is_empty():
		return false
	return int(session.hero.get("level", 1)) >= Tiers.LATE_ACTS_LEVEL or session.tier_open() >= Tiers.ABYSS


func _wip(id: StringName) -> bool:
	var a := int(def(id).get("act", 0))
	return a < RegionDefs.ACTS.size() and bool(RegionDefs.ACTS[a].get("wip", false))\
	and not bool(session.hero.get("temp", false))


func stage() -> int:
	return Progress.completed_prefix(QuestDefs.ORDER, _q())


func auto_mode() -> bool:
	return false


func def(id: StringName) -> Dictionary:
	var d: Dictionary = QuestDefs.QUESTS.get(id, {})
	if id == &"relic":
		var c := class_chain()
		if not c.is_empty():
			d = d.duplicate()
			d["title"] = c.title
			d["goal"] = c.goal
	return d


func is_side(id: StringName) -> bool:
	return id in QuestDefs.SIDES


func side_open(id: StringName) -> bool:
	return Progress.side_available(def(id), stage())


func open_quests() -> Array[StringName]:
	return Progress.open_list(current(), QuestDefs.SIDES, QuestDefs.QUESTS, _q(), stage())


func auto_accept() -> bool:
	var any := false
	for id in open_quests():
		if state(id) != "":
			continue
		var d := def(id)
		if d.get("kind", "") == "chain":
			continue
		if d.giver == &"" or auto_mode():
			set_state(id, "active")
			any = true
			if id == &"fourth_seal":
				set_flag("truth")
	return any


func _need_met(n: Array) -> bool:
	return Objectives.matches(n, {"boss": session.journal.boss_killed, "item": item_count, "flag": flag})


func objective_met(id: StringName) -> bool:
	return Objectives.satisfied(def(id).get("need", []), _need_met)


func progress_of(id: StringName) -> Array:
	for n in def(id).get("need", []):
		if String(n[0]) == "item" and int(n[2]) > 1:
			return [mini(item_count(String(n[1])), int(n[2])), int(n[2])]
	return []


func auto_completable() -> Array[StringName]:
	var out: Array[StringName] = []
	for id in open_quests():
		if state(id) == "active" and objective_met(id) and (def(id).turn_in == &"" or auto_mode()):
			out.append(id)
	return out


func npc_mark(npc: StringName) -> String:
	if session.hero.is_empty():
		return ""
	if auto_mode():
		return NEWS_MARK if not news_for(npc).is_empty() else ""
	var mark := ""
	for id in open_quests():
		var d := def(id)
		if state(id) == "active" and objective_met(id) and d.turn_in == npc:
			return "?"
		if state(id) == "" and d.giver == npc and d.get("kind", "") != "chain":
			mark = "!"
	if letter_for(npc) >= 0 or not part_for(npc).is_empty():
		return "?"
	if mark == "" and npc == QuestDefs.SAIL_NPC and sail_target() != &"":
		mark = "!"
	if mark == "" and not news_for(npc).is_empty():
		mark = NEWS_MARK
	return mark


const NEWS_MARK := "…"


func heard() -> Array:
	if session.hero.is_empty():
		return []
	return session.hero.get_or_add("heard", [])


func news_for(npc: StringName) -> Dictionary:
	if session.hero.is_empty():
		return {}
	var h := heard()
	for e: Dictionary in QuestDefs.STORIES.get(npc, []):
		if not ("%s:%s" % [npc, e.id]) in h and cond(e.get("if", {})):
			return e
	return {}


func heard_stories(npc: StringName) -> Array:
	var h := heard()
	return QuestDefs.STORIES.get(npc, []).filter( func(e: Dictionary): return ("%s:%s" % [npc, e.id]) in h)


func mark_heard(npc: StringName, id: String) -> void:
	var key := "%s:%s" % [npc, id]
	var h := heard()
	if not key in h:
		h.append(key)
		session.mark_dirty()


func talk(npc: StringName) -> Dictionary:
	var manual := not auto_mode() and not session.hero.is_empty()
	var open: Array[StringName] = []
	if manual:
		open = open_quests()
	if manual:
		for id in open:
			var d := def(id)
			if state(id) == "active" and objective_met(id) and d.turn_in == npc and d.has("ready"):
				return {"lines": d.ready, "step": "ready", "quest": id}
		var li := letter_for(npc)
		if li >= 0:
			return {"lines": QuestDefs.LETTERS[li].give, "step": "letter", "quest": &"", "letter": li}
		var pt := part_for(npc)
		if not pt.is_empty():
			return {"lines": QuestDefs.PART_CHAINS[pt[0]].list[pt[1]].give, "step": "part", "quest": &"", "chain": pt[0], "part": pt[1]}
		for id in open:
			var d := def(id)
			if state(id) == "" and d.giver == npc and d.has("offer"):
				return {"lines": d.offer, "step": "offer", "quest": id}
		if npc == QuestDefs.SAIL_NPC and sail_target() != &"":
			return {"lines": QuestDefs.SAIL_LINES.get(sail_target(), []), "step": "sail", "quest": &""}
	var nw := news_for(npc)
	if not nw.is_empty():
		return {"lines": nw.lines, "step": "news", "quest": &"", "npc": npc, "news": String(nw.id)}
	if manual:
		for id in open:
			var d := def(id)
			if state(id) != "active" or d.giver != npc:
				continue
			if objective_met(id) and d.has("ready_giver"):
				return {"lines": d.ready_giver, "step": "", "quest": id}
			if not objective_met(id) and d.has("active"):
				return {"lines": d.active, "step": "", "quest": id}
	return {"lines": idle(npc), "step": "", "quest": &""}


func sail_target() -> StringName:
	if session.hero.is_empty():
		return &""
	for a in RegionDefs.ACTS:
		if a.get("anthology", false):
			continue
		if a.has("unlock_quest") and done(a.unlock_quest) and not session.waypoint_active(a.town):
			return a.town
	return &""


func auto_open_acts() -> void:
	if not auto_mode() or session.hero.is_empty():
		return
	for a in RegionDefs.ACTS:
		if a.has("unlock_quest") and done(a.unlock_quest) and not a.get("anthology", false):
			session.activate_waypoint(a.town)


func idle(npc: StringName) -> Array:
	var over: Array = []
	for e in QuestDefs.IDLE_IF.get(npc, []):
		if cond(e[0]):
			over = e[1]
	if not over.is_empty():
		return over
	var table: Dictionary = QuestDefs.IDLE.get(npc, {})
	var best := -1
	var s := stage()
	for k in table:
		if int(k) <= s and int(k) > best:
			best = int(k)
	return table.get(best, [])


func has_quest_talk(npc: StringName, news := true) -> bool:
	var st := String(talk(npc).step)
	return st != "" and (news or st != "news")


func cond(c: Dictionary) -> bool:
	if session.hero.is_empty():
		return c.is_empty()
	if c.has("stage") and stage() < int(c.stage):
		return false
	if c.has("before") and stage() >= int(c.before):
		return false
	if c.has("flag") and not flag(String(c.flag)):
		return false
	if c.has("not_flag") and flag(String(c.not_flag)):
		return false
	if c.has("heard") and not String(c.heard) in heard():
		return false
	if c.has("abyss") and session.abyss_best() < int(c.abyss):
		return false
	if c.has("tier_open") and session.tier_open() < int(c.tier_open):
		return false
	if c.has("q"):
		return Progress.matches_state(state(c.q), String(c.get("is", "")), c.q, objective_met)
	return true


func barks(npc: StringName) -> Array:
	var out: Array = []
	for e in QuestDefs.BARKS.get(npc, []):
		if cond(e[0]):
			out = e[1]
	return out


func tracker(region: StringName) -> Array[String]:
	var out: Array[String] = []
	for e: Array in tracker_entries(region):
		out.append(String(e[0]))
	return out


func tracker_entries(region: StringName) -> Array:
	var out: Array = []
	if session.hero.is_empty():
		return out
	var id := current()
	if sail_target() != &"" and not auto_mode():
		var finished := RegionDefs.act_name(RegionDefs.act_of(sail_target()) - 1) + "完成"
		out.append(["%s · 找洛温，他知道去「%s」的路" % [finished, RegionDefs.get_def(sail_target()).title],
			{"npc": QuestDefs.SAIL_NPC, "town": RegionDefs.act_town(RegionDefs.act_of(sail_target()) - 1)}])
	elif id == &"" and session.tier() > 0:
		if session.is_bonus(region):
			out.append(["%s · ★ 加成区域：经验、寻宝、金币 +50%%" % session.tier_name(), {}])
		else:
			out.append(["%s · ★ 加成：%s" % [session.tier_name(), Tiers.bonus_names(session)], {}])
	elif id == &"":
		var last := int(def(QuestDefs.ORDER[-1]).get("act", 0))
		var act_done := RegionDefs.act_name(last) + "完成"
		out.append([act_done + (" · 在传送点选难度档位" if session.tier_open() > 0 else ""), {}])
	elif RegionDefs.act_is_anthology(int(def(id).get("act", 0))) and not late_level_reached():
		out.append(["%s：到 %d 级开放" % [RegionDefs.act_name(int(def(id).get("act", 0))), Tiers.LATE_ACTS_LEVEL], {}])
	else:
		var t := _line(id, region)
		if t != "":
			out.append(["当前目标：" + t, line_target(id, region)])
	var sides: Array = []

	var here: Array[StringName] = []
	var rest: Array[StringName] = []
	for q in open_quests():
		if q == id or (state(q) == "" and auto_mode()):
			continue
		if def(q).get("kind", "") == "chain" and q != &"diary" and q != &"letters" and not QuestDefs.PART_CHAINS.has(q):
			continue
		if region in _regions(q):
			here.append(q)
		else:
			rest.append(q)
	for q in here + rest:
		if state(q) != "active":
			continue
		var t := _line(q, region)
		if t != "":
			sides.append(["· %s：%s" % [def(q).title, t], line_target(q, region)])
	out.append_array(sides.slice(0, 2))
	return out


func _regions(id: StringName) -> Array:
	var r: Variant = def(id).get("region", &"")
	if id == &"diary":
		return QuestDefs.PAGES.map( func(p): return p.region)
	if id == &"letters":
		return QuestDefs.LETTERS.map( func(p): return p.region)
	if QuestDefs.PART_CHAINS.has(id):
		return QuestDefs.PART_CHAINS[id].list.map( func(p): return p.region)
	return r if r is Array else [r]


func step_line(id: StringName, region: StringName) -> String:
	return _line(id, region)


func _line(id: StringName, region: StringName) -> String:
	var d := def(id)
	var town := quest_town(id)
	var in_town := region == town
	var town_name := String(RegionDefs.get_def(town).title)
	if state(id) == "":
		var who := npc_name(d.giver)
		return "和%s谈谈" % who if in_town else "回%s，和%s谈谈" % [town_name, who]
	if objective_met(id):
		if d.turn_in == &"" or auto_mode():
			return ""
		var who := npc_name(d.turn_in)
		return "把好消息告诉%s" % who if in_town else "回%s找%s" % [town_name, who]
	if id == &"diary":
		var have := item_count("diary")
		for i in QuestDefs.PAGES.size():
			if not has_page(i):
				return "%d/%d · 下一页：%s" % [have, QuestDefs.PAGES.size(), QuestDefs.PAGES[i].where]
		return ""
	if id == &"letters":
		var total := QuestDefs.LETTERS.size()
		for i in total:
			if has_letter(i) and not flag("letter_%d" % i):
				var who := npc_name(QuestDefs.LETTERS[i].to)
				return "把信交给%s" % who if in_town else "回%s，把信交给%s" % [town_name, who]
		for i in total:
			if not has_letter(i):
				return "%d/%d · 下一封：%s" % [letters_sent(), total, QuestDefs.LETTERS[i].where]
		return ""
	if QuestDefs.PART_CHAINS.has(id):
		var list: Array = QuestDefs.PART_CHAINS[id].list
		var who := npc_name(QuestDefs.PART_CHAINS[id].get("to", QuestDefs.BELLOWS_TO))
		for i in list.size():
			if has_part(id, i) and not part_given(id, i):
				return "交给%s" % who if in_town else "回%s，交给%s" % [town_name, who]
		for i in list.size():
			if not has_part(id, i):
				return "%d/%d · 下一件：%s" % [parts_given(id), list.size(), list[i].where]
		return ""
	var regs := _regions(id)
	if d.has("steps"):
		for s: Array in d.steps:
			if not flag(String(s[1])) and item_count(String(s[1])) == 0:
				regs = [s[0]]
				break
	if region in regs:
		var pg := progress_of(id)
		if id == &"bats" and _clear_left >= 0:
			return "%s（还剩 %d 只）" % [d.goal, _clear_left]
		return "%s（%d/%d）" % [d.goal, pg[0], pg[1]] if not pg.is_empty() else String(d.goal)
	var title: String = RegionDefs.get_def(regs[0]).get("title", "")
	if String(d.get("where", "")) != "":
		return "前往「%s」（%s）" % [title, d.where]
	return "前往「%s」" % title


func quest_town(id: StringName) -> StringName:
	var d := def(id)
	if d.has("act"):
		return RegionDefs.act_town(int(d.act))
	var regs := _regions(id)
	if not regs.is_empty() and RegionDefs.REGIONS.has(regs[0]):
		return RegionDefs.town_of(regs[0])
	return RegionDefs.act_town(0)


func line_target(id: StringName, region: StringName) -> Dictionary:
	var d := def(id)
	var town := quest_town(id)
	if state(id) == "":
		return {"npc": d.giver, "town": town} if d.giver != &"" else {}
	if objective_met(id):
		return {"npc": d.turn_in, "town": town} if d.turn_in != &"" and not auto_mode() else {}
	if id == &"diary":
		for i in QuestDefs.PAGES.size():
			if not has_page(i):
				return {"region": QuestDefs.PAGES[i].region}
		return {}
	if id == &"letters":
		for i in QuestDefs.LETTERS.size():
			if has_letter(i) and not flag("letter_%d" % i):
				return {"npc": QuestDefs.LETTERS[i].to, "town": town}
		for i in QuestDefs.LETTERS.size():
			if not has_letter(i):
				return {"region": QuestDefs.LETTERS[i].region}
		return {}
	if QuestDefs.PART_CHAINS.has(id):
		var list: Array = QuestDefs.PART_CHAINS[id].list
		for i in list.size():
			if has_part(id, i) and not part_given(id, i):
				return {"npc": QuestDefs.PART_CHAINS[id].get("to", QuestDefs.BELLOWS_TO), "town": town}
		for i in list.size():
			if not has_part(id, i):
				return {"region": list[i].region}
		return {}
	var regs := _regions(id)
	if d.has("steps"):
		for s: Array in d.steps:
			if not flag(String(s[1])) and item_count(String(s[1])) == 0:
				regs = [s[0]]
				break
	if region in regs:
		return {"region": region}
	return {"region": regs[0]} if not regs.is_empty() and RegionDefs.REGIONS.has(regs[0]) else {}


var _clear_left := -1


func set_clear_left(n: int) -> void:
	_clear_left = n


func npc_name(npc: StringName) -> String:
	var names := {&"lia": "莉娅", &"gregor": "格雷戈", &"eileen": "艾琳", &"mara": "玛拉", &"kuber": "独眼库伯",
		&"sal": "萨尔", &"nora": "诺拉", &"shell": "贝壳婆婆", &"brun": "老布伦", &"vera": "薇拉", &"knocker": "敲石人",
		&"koban": "科班", &"kailo": "凯洛", &"sag": "老萨格",
		&"fyodor": "费多尔", &"dasha": "达莎", &"savely": "老萨韦利"}
	if names.has(npc):
		return names[npc]
	if DemonAvatars.has(npc):
		return String(DemonAvatars.info(npc).who)
	var info: Dictionary = QuestDefs.TOWNSFOLK.get(npc, {})
	if info.has("who_done") and done(StringName(info.who_done[0])):
		return String(info.who_done[1])
	return String(info.get("who", ""))


func perm_mods() -> Dictionary:
	return Rewards.perm_mods(session)


func discount() -> float:
	return session.discount()
