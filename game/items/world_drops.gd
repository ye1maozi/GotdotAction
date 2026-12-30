extends RefCounted

const TABLES := {"elite": "elite", "champion": "champion", "normal": "monster"}
const QUEST_KEYS := {
	&"gravedigger": ["keys", &"gravedigger"], &"drown_hook": ["ferry_bell"],
	&"iron_jaw": ["sluice_key"], &"burn_throat": ["cable_hook"],
	&"anvil_boss": ["furnace_key"], &"thousand_face": ["watcher_badge"],
	&"kamen": ["caravan_ledger", &"the_ledger"], &"tide_caller": ["bell_clapper", &"late_bell"],
}


static func quest_key(session: CharacterSession, kind: StringName) -> String:
	var rule: Array = QUEST_KEYS.get(kind, [])
	if rule.is_empty() or (rule.size() > 1 and session.journal.state(rule[1]) == "done"):
		return ""
	return String(rule[0]) if int(session.journal.items().get(rule[0], 0)) == 0 else ""


static func experience(mob_level: int, hero_level: int, tier: String, count: int, shrine: float, altar: float, bonus: bool) -> int:
	var xp := Progression.monster_exp(mob_level, hero_level, tier)
	if count >= 0:
		xp = maxi(1, roundi(xp * MapSpawner.xp_mult(count, tier)))
	xp = roundi(xp * shrine)
	xp = roundi(xp * altar)
	return roundi(xp * Tiers.BONUS_EXP) if bonus else xp


static func monster(session: CharacterSession, m: Monster, tier: String, mf: float,
		rng: RandomNumberGenerator, stats: StatBlock) -> Array:
	var boss_table := ("echo_" if m is Boss and (m as Boss).echo else "boss_") + String(m.kind)
	var table: String = TABLES.get(tier, boss_table)
	var drops := session.loot.roll(table, m.level, mf, rng)
	if stats != null and rng.randf() * 100.0 < stats.extra_drop:
		drops.append_array(session.loot.roll(table, m.level, mf, rng))
	if m.elite and m.has_meta(&"deep"):
		drops.append_array(session.loot.roll(table, m.level, mf, rng))
	if m.prm("crate", false) and not m.has_meta(&"summoned"):
		drops.append({"type": "gold", "amount": roundi(Progression.gold_unit(m.level) * 2.0)})
	if m.stranded:
		drops.append_array(session.loot.roll(table, m.level, mf, rng))
	if m.has_meta(&"unique"):
		drops.append_array(session.loot.roll(table, m.level, mf, rng))
		drops.append({"type": "item", "item": session.loot.make_item(Loot.drop_ilvl(m.level, rng), "elite", mf, rng, 2)})
	if m is Boss or m.has_meta(&"stage_boss"):
		session.loot.boss_pity(drops, m.level, rng, session.hero)
	if m is Boss and (m as Boss).echo:
		var heart := String(EchoGate.door_of_boss(m.kind).get("heart", ""))
		var hearts := 0
		for i in range(drops.size() - 1, -1, -1):
			if heart != "" and drops[i].get("type") == "material" and String(drops[i].get("id", "")) == heart:
				drops.remove_at(i)
				hearts += 1
		m.set_meta(&"hearts", hearts)
	return drops


static func tier_of(m: Monster) -> String:
	if m.has_meta(&"stage_boss"):
		return "boss"
	if m is Boss:
		return "act_boss" if m.prm("act_boss", false) else "boss"
	if m.elite:
		return "elite"
	return "champion" if m.champion else "normal"


static func breakable(session: CharacterSession, out: Dictionary, ilvl: int, mf: float, rng: RandomNumberGenerator) -> Array:
	var drops: Array = []
	if out.has("loot"):
		drops.append_array(session.loot.roll(String(out.loot), ilvl, mf, rng))
	if out.get("rare", false):
		drops.append({"type": "item", "item": session.loot.make_item(Loot.drop_ilvl(ilvl, rng), "elite", mf, rng, 2)})
	var g: Dictionary = Items.table("loot").gold
	for i in int(out.get("gold", 0)):
		drops.append({"type": "gold", "amount": roundi(rng.randi_range(int(g.min), int(g.max)) * pow(float(g.per_level), maxi(ilvl, 1) - 1))})
	return drops


static func collect(session: CharacterSession, drop: Dictionary, player: Player, bonus: bool) -> bool:
	match String(drop.type):
		"gold":
			var gf := player.stats.gold_find if player.stats != null else 0.0
			if bonus:
				gf += Tiers.BONUS_GOLD
			session.hero.gold = int(session.hero.get("gold", 0)) + roundi(int(drop.amount) * (1.0 + gf / 100.0))
		"potion":
			if player.potions >= Player.POTION_MAX:
				return false
			player.potions += 1
		"material":
			Items.add_material(String(drop.id), 1, session.inventory().materials)
		_:
			return false
	session.mark_dirty()
	return true


static func take_item(session: CharacterSession, item: Dictionary, locked: bool) -> bool:
	var bag: Array = session.inventory().backpack
	if item.is_empty() or bag.size() >= Items.BACKPACK_SIZE or Items.Stacks.index_of(bag, item) >= 0:
		return false
	if locked:
		item.locked = true
	bag.append(item)
	record(session, item)
	session.mark_dirty()
	return true


static func record(session: CharacterSession, it: Dictionary) -> void:
	var key := String(it.get("unique_id", ""))
	if key == "":
		key = String(it.get("set_piece", ""))
	if key == "":
		return
	var codex: Dictionary = session.profile.get("codex", {})
	if not codex.has(key):
		codex[key] = {"char": String(session.hero.get("name", "")), "date": Time.get_date_string_from_system()}
		session.profile.codex = codex
