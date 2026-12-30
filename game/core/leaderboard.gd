class_name Leaderboard


const ABYSS_BASE := 100
const NIGHTMARE_BASE := 10
static func score_of(c: Dictionary) -> int:
	if c.is_empty():
		return 0
	var open := int(c.get("tier_open", 0))
	var best := int(c.get("abyss_best", -1))
	if open > Tiers.ABYSS:
		best = maxi(best, open - Tiers.ABYSS - 1)
	if best >= 0:
		return ABYSS_BASE + best
	if open >= 1:
		var reached := 1
		for t in c.get("tier_clears", []):
			if int(t) >= 1 and int(t) < Tiers.ABYSS:
				reached = maxi(reached, int(t) + 1)
		return NIGHTMARE_BASE + mini(mini(open, Tiers.ABYSS), reached)
	var q: Dictionary = (c.get("progress", {}) as Dictionary).get("0", {}).get("quests", {})
	var n := preload("res://framework/quests/quest_progress.gd").completed_prefix(QuestDefs.ORDER, q)
	return 1 + int(n >= 5) + int(n >= 10) + int(n >= 15)


static func record_text(score: int) -> String:
	if score >= ABYSS_BASE:
		return "深渊 第 %d 层" % (score - ABYSS_BASE)
	if score >= NIGHTMARE_BASE + Tiers.ABYSS:
		return "噩梦 Ⅲ 通关"
	if score > NIGHTMARE_BASE:
		return Tiers.tier_name(score - NIGHTMARE_BASE)
	return "剧情 " + RegionDefs.act_name(clampi(score, 1, 4) - 1)


static func local_entries(session: CharacterSession) -> Array:
	var out: Array = []
	var cur := session.hero
	var chars: Array = []
	for c: Dictionary in session.list_characters():
		chars.append(cur if not cur.is_empty() and c.get("id") == cur.get("id") else c)
	if not cur.is_empty() and not cur in chars:
		chars.append(cur)
	for c: Dictionary in chars:
		out.append({"name": String(c.get("name", "")), "score": score_of(c), "rank": 0, "cls": String(c.get("class", ""))})
	out.sort_custom( func(a, b): return a.score > b.score)
	return out
