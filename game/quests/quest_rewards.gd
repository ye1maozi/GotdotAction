extends RefCounted

# The journal guards payment. Return a receipt for drops, messages and HUD updates.
static func grant(id: StringName, session: CharacterSession, reward: Dictionary, receipt: Dictionary) -> bool:
	var hero := session.hero
	if hero.is_empty() or session.journal.state(id) != "active":
		return false
	var level := int(hero.get("level", 1))
	var early := id in [&"tusk", &"gravedigger"]
	var gold := 300 if early else 0
	var xp := 200 if early else 0
	var points := 1 if id == &"queen" else 0
	if reward.has("gold"):
		gold += Progression.price(float(reward.gold), level)
	if reward.has("exp"):
		xp += roundi(float(reward.exp) * Progression.exp_kill(level))
	points += int(reward.get("skill", 0))
	if gold > 0:
		hero.gold = int(hero.get("gold", 0)) + gold
	if points > 0:
		hero.skill_points = int(hero.get("skill_points", 0)) + points
	receipt.gold = gold
	receipt.xp = xp
	receipt.points = points
	receipt.leveled = xp > 0 and Progression.add_exp(hero, xp) > 0
	if reward.has("item"):
		session.journal.add_item(String(reward.item))
	if id == &"gravedigger":
		for rune in ["rune_ember", "rune_thunder"]:
			Items.add_material(rune, 1, session.inventory().materials)
	if id == &"notes":
		hero.socket_guide = true
		var state := session.inventory()
		Items.add_material("ess_magic", 1, state.materials)
		receipt.guide_item = _guide_item(state.backpack, level, ClassDefs.id_of(hero))
	return true


static func _guide_item(bag: Array, level: int, cls: String) -> String:
	if bag.size() >= Items.BACKPACK_SIZE or bag.any(func(it):
		return int(it.quality) <= 1 and int(it.sockets) == 0 and Items.max_sockets(it) > 0):
		return ""
	var rng := Items.rng()
	for i in 20:
		var item := Items.make(Items.pick_base(level, rng, "", true, cls), 0, level, rng)
		if Items.max_sockets(item) >= 2:
			bag.append(item)
			return String(item.name)
	return ""


const RES_PER_SIGIL := 10.0


static func perm_mods(session: CharacterSession) -> Dictionary:
	var out := {}
	if session.hero.is_empty():
		return out
	if session.journal.state(&"sigil") == "done":
		out["res_all"] = float(out.get("res_all", 0.0)) + RES_PER_SIGIL
	for id in QuestDefs.SIDES + QuestDefs.ORDER:
		if session.journal.state(id) != "done":
			continue
		var r: Dictionary = QuestDefs.QUESTS.get(id, {}).get("reward", {})
		if r.has("life"):
			out["life_max"] = float(out.get("life_max", 0.0)) + float(r.life)
		if r.has("res"):
			out["res_all"] = float(out.get("res_all", 0.0)) + float(r.res)
	var clears := (session.hero.get("tier_clears", []) as Array).size()
	if clears > 0:
		out["res_all"] = float(out.get("res_all", 0.0)) + Tiers.CLEAR_RES * clears
	var pieces: Array = QuestDefs.CLASS_CHAINS.get(session.class_id(), {}).get("pieces", [])
	for i in session.hero.get("relics", []):
		if int(i) >= 0 and int(i) < pieces.size():
			var mods: Dictionary = pieces[int(i)].get("mods", {})
			for k in mods:
				out[String(k)] = float(out.get(String(k), 0.0)) + float(mods[k])
	return out
