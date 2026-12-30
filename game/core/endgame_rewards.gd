extends RefCounted


static func tier(c: Dictionary) -> int:
	return int(c.get("tier", 0))


static func tier_open(c: Dictionary) -> int:
	return int(c.get("tier_open", 0))


static func tier_cleared(c: Dictionary, t: int) -> bool:
	for x in c.get("tier_clears", []):
		if int(x) == t:
			return true
	return false


static func abyss_fail(c: Dictionary) -> int:
	return int(c.get("abyss_fail", -1))


static func abyss_chances(c: Dictionary) -> int:
	return int(c.get("abyss_chances", 0))


static func abyss_best(c: Dictionary) -> int:
	var b := int(c.get("abyss_best", -1))
	if tier_open(c) > Tiers.ABYSS:
		b = maxi(b, Tiers.layer(tier_open(c)) - 1)
	return b


static func abyss_challenge(c: Dictionary, lay: int) -> bool:
	if lay >= Tiers.ABYSS_MAX and abyss_best(c) >= Tiers.ABYSS_MAX:
		return false
	return lay > abyss_best(c) or Tiers.ABYSS + lay >= tier_open(c)


static func power_recent_count(c: Dictionary, kind: StringName) -> int:
	var list: Array = c.get("power_recent", [])
	return list.slice(maxi(list.size() - AbyssConfig.variety_n(), 0)).count(String(kind))


static func power_variety(c: Dictionary, kind: StringName) -> float:
	return AbyssConfig.variety_mult(power_recent_count(c, kind))


static func note_power_kill(c: Dictionary, kind: StringName) -> void:
	var list: Array = c.get_or_add("power_recent", [])
	list.append(String(kind))
	while list.size() > AbyssConfig.variety_n():
		list.pop_front()


static func add_power(c: Dictionary, x: float) -> void:
	c.power_free = power_free_exact(c) + maxf(x, 0.0)


static func power_free_exact(c: Dictionary) -> float:
	return float(c.get("power_free", 0.0))


static func note_abyss(c: Dictionary, profile: Dictionary, lay: int) -> void:
	if lay > int(c.get("abyss_best", -1)):
		c.abyss_best = lay
	if c.get("temp", false):
		return
	var recs: Dictionary = profile.get_or_add("abyss_records", {})
	var cls := String(c.get("class", ""))
	var r: Dictionary = recs.get(cls, {})
	if lay > int(r.get("layer", -1)):
		recs[cls] = {"layer": lay, "name": String(c.get("name", ""))}


static func _layers_text(lo: int, hi: int) -> String:
	lo = maxi(lo, 0)
	return "第 %d 层" % hi if lo >= hi else "第 %d～%d 层" % [lo, hi]


static func clear_tier(session: CharacterSession) -> Dictionary:
	var c := session.hero
	var t := tier(c)
	var msg := ""
	var refresh := false
	if t > 0 and not tier_cleared(c, t):
		(c.get_or_add("tier_clears", []) as Array).append(t)
		c.skill_points = int(c.get("skill_points", 0)) + Tiers.CLEAR_SKILL
		refresh = true
		msg += " · %s首次通关：技能点 +%d、全抗 +%d%%" % [Tiers.tier_name(t), Tiers.CLEAR_SKILL, int(Tiers.CLEAR_RES)]
	if t >= tier_open(c) and t + 1 <= Tiers.ABYSS:
		c.tier_open = t + 1
		if t + 1 == Tiers.ABYSS:
			msg += " · 开放「深渊」和%s（在传送点选）" % RegionDefs.late_acts_label()
		else:
			msg += " · 开放「%s」（在传送点选）" % Tiers.tier_name(t + 1)
	return {"message": msg, "refresh": refresh}


static func clear_abyss(session: CharacterSession, t: int, kind: StringName) -> Dictionary:
	var c := session.hero
	var profile := session.profile
	var lay := Tiers.layer(t)
	var msg := ""
	var pname := String(AbyssConfig.power_of(kind).get("name", ""))
	var key := Tiers.MILESTONE_KEY + lay
	if lay in Tiers.ABYSS_MILESTONES and not tier_cleared(c, key):
		(c.get_or_add("tier_clears", []) as Array).append(key)
		c.skill_points = int(c.get("skill_points", 0)) + Tiers.CLEAR_SKILL
		msg += " · 第 %d 层首次通关：技能点 +%d、全抗 +%d%%" % [lay, Tiers.CLEAR_SKILL, int(Tiers.CLEAR_RES)]
	var gain := 0
	var why := ""
	var mult := power_variety(c, kind)
	var exact := 0.0
	if abyss_challenge(c, lay):
		gain = AbyssConfig.roll(AbyssConfig.record_range()) if pname != "" else 0
		exact = gain * mult
		if pname == "":
			why = "这个 Boss 还没有力"
		c.abyss_fail = -1
		c.abyss_chances = 0
		if t >= tier_open(c) and lay < Tiers.ABYSS_MAX:
			c.tier_open = t + 1
		msg += " · 打通第 %d 层：深渊之力 +%s" % [lay, AbyssConfig.pts(exact)] if pname != "" else " · 打通第 %d 层（这个 Boss 没有力）" % lay
		if lay >= Tiers.ABYSS_MAX:
			msg += " · 第 %d 层是深渊最深的一层" % Tiers.ABYSS_MAX
	elif pname == "":
		msg += " · 这个 Boss 没有力"
		why = "这个 Boss 还没有力"
	else:
		var fail := abyss_fail(c)
		var left := abyss_chances(c)
		var r := AbyssConfig.farm_range(fail - lay)
		var top := Tiers.layer(tier_open(c))
		if fail < 0 or left <= 0:
			why = "先去挑战第 %d 层，打不过再回来刷深渊之力" % top if abyss_best(c) < Tiers.ABYSS_MAX\
			else "已经打通了最深的第 %d 层" % Tiers.ABYSS_MAX
			msg += " · " + why
		elif r == Vector2i.ZERO:
			why = "这层太浅，%s才给深渊之力" % _layers_text(fail - AbyssConfig.farm_gaps(), fail - 1)
			msg += " · 这层太浅，拿不到深渊之力（%s才给）" % _layers_text(fail - AbyssConfig.farm_gaps(), fail - 1)
		else:
			gain = AbyssConfig.roll(r)
			exact = gain * mult
			c.abyss_chances = left - 1
			msg += " · 深渊之力 +%s（%s）" % [AbyssConfig.pts(exact), "还能拿 %d 次" % (left - 1) if left > 1 else "次数用完了，再去挑战第 %d 层" % top]
	note_abyss(c, profile, lay)
	var seen := 0
	if gain > 0:
		seen = power_recent_count(c, kind)
		note_power_kill(c, kind)
		add_power(c, exact)
	var advance := tier(c) == t and t + 1 <= tier_open(c)
	if advance:
		c.tier = t + 1
	return {"message": msg, "gain": exact, "mult": mult, "seen": seen, "why": why, "advance": advance}


static func power_mods(c: Dictionary) -> Dictionary:
	var out := {}
	for k in c.get("boss_power", {}):
		var n := int(c.boss_power[k])
		for s: Array in AbyssConfig.power_of(StringName(k)).get("stats", []):
			out[s[0]] = float(out.get(s[0], 0.0)) + float(s[1]) * n
	return out
