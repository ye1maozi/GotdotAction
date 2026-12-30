class_name Items


const AffixPool = preload("res://framework/progression/affix_pool.gd")
const Stacks = preload("res://framework/progression/item_stacks.gd")
const DATA := "res://data/items/"
const SLOTS := ["helm", "amulet", "weapon", "armor", "offhand", "gloves", "belt", "ring1", "boots", "ring2"]
const SLOT_NAMES := {
	"helm": "头盔", "amulet": "项链", "weapon": "武器", "armor": "衣服", "offhand": "副手",
	"gloves": "手套", "belt": "腰带", "ring1": "戒指 1", "ring2": "戒指 2", "boots": "鞋子", "ring": "戒指",
}
const QUALITY_NAMES := ["普通", "魔法", "稀有", "暗金", "套装"]
const ICON_DIR := "res://assets/icons/items/"
const RUNES := ["烬", "霜", "霆", "蚀", "锋", "迅", "噬", "怒", "运", "王"]
const BACKPACK_SIZE := 120
const STASH_PAGE := 100
const STASH_START_PAGES := 2
const SAVE_KEYS := ["uid", "base_id", "q", "ilvl", "name_seed", "rolls", "armor_roll", "socket_ids", "unique_id",
	"set_piece", "enchant_affix", "enchant_count", "locked", "new", "scale_lvl"]

const STATS := {
	"phys_flat": ["物理伤害", "+%d 物理伤害"], "phys_pct": ["增强伤害", "+%d%% 增强伤害"],
	"fire_dmg": ["火焰伤害", "+%d 火焰伤害"], "cold_dmg": ["冰冷伤害", "+%d 冰冷伤害"],
	"light_dmg": ["闪电伤害", "+%d 闪电伤害"], "poison_dmg": ["毒素伤害", "+%d 毒素伤害（3 秒）"],
	"armor_flat": ["护甲", "+%d 护甲"], "armor_pct": ["增强防御", "+%d%% 增强防御"],
	"life_max": ["生命", "+%d 生命"], "resource_max": ["怒气上限", "+%d 怒气上限"],
	"all_skills": ["全部技能", "所有技能效果 +%d 级"],
	"atk_speed": ["攻击速度", "+%d%% 攻击速度"], "crit_chance": ["暴击率", "+%d%% 暴击率"],
	"crit_dmg": ["暴击伤害", "+%d%% 暴击伤害"], "life_steal": ["生命偷取", "%d%% 生命偷取"],
	"resource_on_hit": ["击中获得怒气", "击中获得 %d 怒气"], "life_regen": ["生命回复", "+%d 生命回复"],
	"resource_regen": ["怒气回复", "+%d 怒气回复"], "cost_reduction": ["怒气消耗", "技能怒气消耗 -%d%%"],
	"res_fire": ["火焰抗性", "+%d%% 火焰抗性"], "res_cold": ["冰冷抗性", "+%d%% 冰冷抗性"],
	"res_light": ["闪电抗性", "+%d%% 闪电抗性"], "res_poison": ["毒素抗性", "+%d%% 毒素抗性"],
	"res_all": ["全抗性", "+%d%% 全抗性"], "block": ["格挡率", "+%d%% 格挡率"],
	"move_speed": ["移动速度", "+%d%% 移动速度"], "magic_find": ["寻宝", "+%d%% 寻宝"],
	"gold_find": ["金币获取", "+%d%% 金币获取"], "extra_drop": ["额外掉落", "击杀时 %d%% 几率额外掉落"],
	"cooldown": ["冷却缩减", "冷却缩减 %d%%"], "skill_area": ["技能范围", "技能范围 +%d%%"],


	"spell_dmg": ["法术增强", "+%d%% 法术增强"], "spell_flat": ["法术伤害", "+%d 法术伤害"],
	"proj_dmg": ["投射伤害", "+%d%% 投射技能伤害"],
	"extra_proj": ["多射一发", "投射技能多射 %d 发"], "proj_pierce": ["穿透", "投射技能多穿透 %d 个敌人"],
	"area_dmg": ["范围伤害", "+%d%% 范围技能伤害"], "duration": ["持续时间", "+%d%% 持续、地面、召唤技能的时间"],
	"dot_dmg": ["持续伤害", "+%d%% 持续、地面、召唤技能的伤害"], "cast_speed": ["施法速度", "+%d%% 施法速度"],
	"burn_dmg": ["燃烧伤害", "+%d%% 燃烧伤害"], "freeze_chance": ["冻住几率", "+%d%% 冻住几率"],
	"shock_jumps": ["感电导电", "感电的敌人多导 %d 个"],
	"regen_pct": ["法力回复", "+%d%% 法力回复"],

	"minion_life": ["召唤物生命", "+%d%% 召唤物生命"], "minion_dmg": ["召唤物伤害", "+%d%% 召唤物伤害"],
	"minion_speed": ["召唤物攻击速度", "+%d%% 召唤物攻击速度"],
	"minion_leech": ["召唤物吸血", "召唤物打中回 %d%% 伤害的生命"],
	"minion_count": ["召唤数量", "骷髅战士、骷髅弓手上限各 +%d"],
	"curse_area": ["诅咒范围", "+%d%% 诅咒范围"], "curse_time": ["诅咒时间", "+%d%% 诅咒时间"],
	"shout_time": ["战吼时间", "+%d%% 战吼时间"],
}


const UNIT_STATS := {"phys_flat": "hit", "spell_flat": "hit", "fire_dmg": "hit", "cold_dmg": "hit", "light_dmg": "hit", "poison_dmg": "hit",
	"life_max": "life", "life_regen": "life", "armor_flat": "armor"}

const TIER_MULT := {"normal": 1.0, "exceptional": 1.1, "elite": 1.2}
const TWO_HAND_MULT := 1.2

const CASTER_PHYS := 0.25
const MELEE_SPELL := 0.15
const FIST_SPELL := Vector2(1, 3)
const ARMOR_WHITE_PER_LEVEL := 9.0
const ARMOR_SHARE := {"armor": 0.35, "offhand": 0.2, "helm": 0.15, "gloves": 0.1, "belt": 0.1, "boots": 0.1}
const REQ_SLACK := 2
const REQ_CAP := 65
const WEAR_ABOVE := 0


static func level_ok(it: Dictionary, lv: int) -> bool:
	return int(it.get("req", 1)) <= lv + WEAR_ABOVE


const RESOURCE_STATS := ["resource_max", "resource_on_hit", "resource_regen", "cost_reduction"]

const OWN_SHARE := 0.8
const EFFECT_TEXT := {
	"kill_heal": "击杀时回复生命", "block_retaliate": "格挡时反击周围敌人", "bash_knockback_collision": "重击击退的敌人撞墙时受到伤害",
	"low_life_damage": "生命低于 30% 时伤害提高", "leap_double_cast": "跳斩落地后可以立即再跳一次",
	"slam_burning_ground": "地裂留下燃烧的地面", "whirlwind_hit_rage": "旋风斩命中获得怒气",
	"kill_auto_warcry": "击杀时有几率自动战吼（只让周围敌人破甲）", "rage_no_decay": "怒气不会自然衰减",
	"block_gain_rage": "格挡时获得怒气", "bash_lightning_strike": "重击召唤落雷", "stagger_immune": "不会被打出硬直",
	"whirlwind_chain_lightning": "旋风斩期间每 0.5 秒向附近 3 个敌人释放连锁闪电", "full_rage_damage": "怒气满时伤害提高",

	"teeth_extra": "骨牙多喷 2 颗，扇形收窄", "bolt_ignite": "魔弹打中时点燃 1 层",
	"frozen_shatter": "冻住的敌人死时碎开，伤害周围的敌人并让它们冰冷", "dig_corpse": "战斗中身边 3 秒没有尸体时，在脚下掘出一具",
	"low_life_steal": "生命低于一半时生命偷取翻倍", "corpse_pool": "尸爆留下一摊腐血，持续伤害站在里面的敌人",
	"burn_spread": "燃烧的敌人死时，把燃烧传给附近的一个敌人", "sacrifice_heal": "献祭炸开时，回复这只骷髅最大生命 25% 的生命",

	"hook_double": "链斧勾住普通敌人时，把它身边的一个也拖过来（多一份伤害和怒气）",
	"lance_freeze": "冰锥打中冰冷的敌人会把它冻住（精英、Boss 几率低）", "spear_corpse_blast": "骨矛穿过尸体时把它炸开（按尸爆的一半算）",
	"teleport_frost": "传送落地时炸开一圈寒气，推开身边的敌人并让它们冰冷", "fury_break_steal": "怒斩以后护甲归零的那几秒里，生命偷取 +8%",
	"archer_pierce_slow": "骷髅弓手的箭多穿透一个敌人，射中让敌人减速", "skel_shield": "骷髅战士多一只，举着盾：正面受到的伤害减半",
	"turret_three": "冰晶塔最多 3 座，冰片会穿透",

	"fury_fire_trail": "怒斩劈过的地上留一道火，怒气花得越多火烧得越久", "jet_walk": "烈焰喷射喷得更远",
	"spirit_split": "骨灵炸开的范围变大，炸完分出两个小骨灵", "golem_sparks": "骨魔像捶地时溅出火花伤害身边的敌人，被打碎时炸开",
	"execute_quake": "处决砍死目标时砸出一圈震波，晕住身边的普通敌人", "meteor_big_fire": "流星落地的火更大、烧得更久",
	"combust_reignite": "燃尽炸到的敌人重新点燃一层", "curse_pull": "挂诅咒时把那一圈的普通敌人往中间吸",

	"chain_decoy": "连锁闪电跳到最后一个敌人时留下一个假身，几秒里每秒电一下身边的敌人",
	"frenzy_phantom": "狂乱满层时，身后的虚影跟着砍一刀（伤害减半）", "reanimate_more": "尸变站起来的骷髅最多 4 只、站得更久",
	"elite_kill_power": "打倒精英、冠军、Boss 以后 6 秒里伤害提高 20%",
	"tri_element": "换一系施法时，这一招打中的同时挂上另外两系的状态（点燃、冰冷、感电）",
	"bone_robe": "骷髅战士、骷髅弓手的上限各多一只",
	"storm_jump": "雷暴的雷云更大，劈中感电的敌人时再跳一下",
	"ember_kill_mana": "火焰法术打死一个敌人回 3% 法力（同一下最多算 5 个）",
	"chain_rapid": "连锁闪电的法力消耗减半，每第 3 次多射一条", "two_curses": "一个敌人能同时挂两个诅咒",
	"bone_echo": "骨矛出手时 25% 几率紧跟着再射一根",
	"salt_brine": "击中让敌人冰冷 2 秒；打冰冷的敌人伤害 +15%",
	"late_bell": "每第 6 次施法敲响一声钟：身边 3 格的敌人晕 1 秒，受到法术伤害",
	"roll_call": "骷髅倒下时原地涌起一根水柱，冲击身边的敌人",
	"kamen_coins": "法术暴击时迸出一把冰钱，弹到身边最多 4 个敌人：冰冷，受到法术伤害",
	"pack_howl": "骷髅战士每打中 6 次嚎叫一声：身边的敌人晕眩 0.8 秒并受到伤害",
	"guide_axe": "每第 6 次攻击命中，朝敌人甩出一把斧头，穿过路上所有敌人",
	"watch_kill_mana": "白骨法术、尸爆打死一个敌人回 3% 法力（同一下最多算 5 个）",
	"frenzy_more": "狂乱的层数上限 +2，满层时每 2 下朝前放一道剑气（1.5 倍武器伤害，能穿过一排敌人）", "elem_ward": "受到某种元素伤害以后，5 秒里这种抗性 +25%（不超过上限）",
	"shield_more": "法力护盾每点法力多挡一半", "chill_longer": "冰冷的时间 +50%",
	"harvest_wide": "收魂回的法力多一半，尸爆范围大 25%",

	"echo_strike": "每 6 秒，下一次打中敌人时留下一个回响，0.5 秒后在原地再打一下（伤害一半）",
	"lockbreaker": "打中精英、冠军、Boss 时叠一层裂锁：每层受到的伤害 +3%，最多 10 层，5 秒不打就散",
	"star_burst": "每第 10 个元素法术伤害 ×3，打中时火、冰、电三种状态一起挂上",
	"minion_rebirth": "骷髅战士、骷髅弓手被打碎 3 秒后在原地重新站起来（每 4 秒最多一只）",

	"demon_fireball": "每第 5 发火球术变成炎魔巨火球：爆炸范围、伤害翻倍，炸到的点燃 3 层",
	"tide_form": "生命掉到 35% 以下时化成水 2 秒：不受伤害，冲开身边的敌人并冰冷（冷却 30 秒）",
	"spirit_frenzy": "击杀敌人后化成英魂 4 秒：攻击速度 +30%（再杀刷新时间）",
	"stone_rise": "骷髅战士、骷髅弓手被打碎时化成石像，3 秒后站起来：大一倍、生命翻倍、伤害 +50%（每 4 秒最多一只）",
	"demon_spire": "每第 5 个冰霜法术，天上砸下一根冰魔的冰柱砸向最近的敌人：一圈 2 倍法术伤害的冰冷伤害，冻住 1.5 秒",
	"plague_skull": "每第 5 个骨系法术或尸爆，放出一颗瘟疫法师的骷髅绿球追最近的敌人：炸开一圈 2.5 倍法术伤害的毒素伤害",
	"legion_count": "骷髅战士上限 +1（亡军统帅 3 件）；凑齐 4 件骷髅战士、骷髅弓手上限各 +1",
	"king_bones": "每花掉 100 点怒气，身边射出一圈保罗的白骨：穿过敌人，碰到的挨 2 倍武器伤害",
}

static var _db := {}
static var _icons := {}
static var _rng := RandomNumberGenerator.new()


static func table(name: String) -> Variant:
	if not _db.has(name):
		var text := FileAccess.get_file_as_string(DATA + name + ".json")
		_db[name] = JSON.parse_string(text) if text != "" else null

		if _db[name] is Array:
			var idx := {}
			for e in _db[name]:
				idx[String(e.id)] = e
			_db[name + "#"] = idx
	return _db[name]


static func by_id(name: String, id: String) -> Dictionary:
	table(name)
	return _db.get(name + "#", {}).get(id, {})


static func base(id: String) -> Dictionary:
	return by_id("bases", id)


static func affix(id: String) -> Dictionary:
	return by_id("affixes", id)


static func unique(id: String) -> Dictionary:
	return by_id("uniques", id)


static var _effect_owner := {}
static func effect_owner(effect: String) -> String:
	if _effect_owner.is_empty():
		for u: Dictionary in table("uniques"):
			_own_effect(u.get("effect"), str(u.get("name", "")))
		for s: Dictionary in table("sets"):
			for b: Dictionary in s.get("bonuses", []):
				_own_effect(b.get("effect"), str(s.get("name", "")))
		for r: Dictionary in table("runewords"):
			_own_effect(r.get("effect"), str(r.get("name", "")))
	return str(_effect_owner.get(effect, ""))


static func _own_effect(e: Variant, owner: String) -> void:
	if e is Array:
		for x in e:
			_own_effect(x, owner)
	elif e != null and str(e) != "" and not _effect_owner.has(str(e)):
		_effect_owner[str(e)] = owner


static func set_piece(id: String) -> Dictionary:
	for s in table("sets"):
		for p in s.pieces:
			if p.id == id:
				var out: Dictionary = p.duplicate()
				out.set_id = s.id
				out.set_name = s.name
				return out
	return {}


const KEY_MATS := {
	"key_frag_blood": "血钥碎片", "key_frag_bone": "骨钥碎片", "key_frag_fire": "炉钥碎片", "key_frag_gate": "门钥碎片",
	"key_blood": "血之钥", "key_bone": "骨之钥", "key_fire": "炉之钥", "key_gate": "门之钥",
	"key_heart_blood": "血之回响之心", "key_heart_bone": "骨之回响之心", "key_heart_fire": "炉之回响之心", "key_heart_gate": "门之回响之心",
	"key_beyond": "门后之钥",
}


static func material_def(id: String) -> Dictionary:
	if id.begins_with("key_"):
		return {"id": id, "name": KEY_MATS[id]} if KEY_MATS.has(id) else {}
	if id.begins_with("rune_"):
		return by_id("runes", id)
	if id.begins_with("gem_"):
		return by_id("gems", id)
	return {"ess_magic": {"id": "ess_magic", "name": "魔法精华"}, "ess_rare": {"id": "ess_rare", "name": "稀有精华"},
		"ess_legend": {"id": "ess_legend", "name": "传奇精华"}}.get(id, {})


static func material_kind(id: String) -> String:
	if id.begins_with("key_"):
		return "key"
	return "rune" if id.begins_with("rune_") else ("gem" if id.begins_with("gem_") else "essence")


static func icon(item: Dictionary) -> Texture2D:
	for key in ["unique_id", "set_piece"]:
		var sid := String(item.get(key, ""))
		if sid != "":
			var st := icon_named(sid)
			if st != null:
				return st
	var own := String(item.get("base_id", item.get("id", "")))
	if own != "":
		var t := icon_named(own)
		if t != null:
			return t
	var name := String(item.get("icon", ""))
	if name == "":
		name = "two_hand" if item.get("two_hand", false) else String(item.get("slot", "weapon"))
		if name.begins_with("ring"):
			name = "ring"
	return icon_named(name)


static func icon_named(name: String) -> Texture2D:
	if not _icons.has(name):
		var path := ICON_DIR + name + ".png"
		_icons[name] = load(path) if ResourceLoader.exists(path) else null
	return _icons[name]


static func slot_of(item: Dictionary) -> String:
	return String(item.get("slot", ""))


static func fits(item: Dictionary, slot: String) -> bool:
	var s := slot_of(item)
	return s == slot or (s == "ring" and slot.begins_with("ring"))


static func headline(item: Dictionary, cls := ClassDefs.DEFAULT) -> String:
	if cls in ["mage", "necro"] and slot_of(item) == "weapon":
		return "spell_avg"
	if cls in ["mage", "necro"] and "caster" in base(String(item.get("base_id", ""))).get("tags", []):
		return "spell_dmg"
	return "dps" if slot_of(item) in ["weapon", "gloves", "ring", "amulet"] else "armor"


static func _viewer(session: CharacterSession) -> String:
	return session.class_id() if session != null else ClassDefs.DEFAULT


static func make(base_id: String, quality: int, ilvl: int, rng: RandomNumberGenerator, extra := {}, session: CharacterSession = null) -> Dictionary:
	var b := base(base_id)
	var it := {
		"uid": "%d_%d" % [Time.get_ticks_usec(), rng.randi()], "base_id": base_id, "q": quality, "ilvl": ilvl,
		"name_seed": rng.randi() % 100000, "rolls": [], "armor_roll": 0, "socket_ids": [],
		"unique_id": String(extra.get("unique_id", "")), "set_piece": String(extra.get("set_piece", "")),
		"enchant_affix": -1, "enchant_count": 0, "locked": false, "new": true,
	}
	if b.has("armor_min"):
		it.armor_roll = roundi(armor_value(b, ilvl, rng.randf()))
	if quality == 1 or quality == 2:
		_roll_affixes(it, b, quality, ilvl, rng, session)
	var special := unique(it.unique_id) if it.unique_id != "" else set_piece(it.set_piece)
	if not special.is_empty():
		it.special_rolls = special.mods.map( func(m): return rng.randi_range(int(m.min), int(m.max)))

	var max_s := int(b.get("max_sockets", 0))
	if max_s > 0 and quality <= 1 and rng.randf() < (0.35 if quality == 0 else 0.15):
		it.socket_ids.resize(rng.randi_range(1, max_s))
		it.socket_ids.fill("")
	_refresh_for(it, session)
	return it


static func _class_ok(a: Dictionary, cls := "") -> bool:
	var only: Array = a.get("classes", [])
	if not only.is_empty() and not (cls if cls != "" else ClassDefs.id_of()) in only:
		return false
	for m in a.mods:
		var st := String(m.stat)
		if st.begins_with("skill_") and not SkillDefs.info(st.trim_prefix("skill_")).is_empty() and not SkillDefs.owns(st.trim_prefix("skill_"), cls):
			return false
	return true


static func item_class(b: Dictionary, me := ClassDefs.DEFAULT) -> String:
	var first := ""
	if b.get("users", []).is_empty() and b.has("weapon_art"):
		var art := String(b.weapon_art)
		if art in ClassDefs.def(me).get("weapons", []):
			return me
		for k in ClassDefs.ids():
			if art in ClassDefs.def(k).get("weapons", []):
				return k
	for u in b.get("users", []):
		if String(u) == me:
			return me
		if first == "" and ClassDefs.LIST.has(String(u)):
			first = String(u)
	return first if first != "" else me


static func weapon_group(b: Dictionary, cls: String) -> int:
	var tags: Array = b.get("tags", [])
	if not ("weapon" in tags or "caster" in tags):
		return 0
	for t in ClassDefs.def(cls).get("weapons", []):
		if t in tags:
			return 1
	return 2


static func _roll_affixes(it: Dictionary, b: Dictionary, quality: int, ilvl: int, rng: RandomNumberGenerator, session: CharacterSession) -> void:
	var tags: Array = b.get("tags", [])
	var limit := 1 if quality == 1 else 3
	var want := rng.randi_range(1, 2) if quality == 1 else rng.randi_range(3, 6)
	var cls := item_class(b, session.class_id() if session != null else ClassDefs.DEFAULT)
	var limits := {"prefix": limit, "suffix": limit}
	it.rolls.append_array(_draw_affixes(tags, ilvl, cls, want, limits, rng, {}, session != null and session.loot.key_affixes))


static func _draw_affixes(tags: Array, ilvl: int, cls: String, want: int,
		limits: Dictionary, rng: RandomNumberGenerator, used: Dictionary = {}, key_affixes := false) -> Array:
	var eligible := func(a): return affix_rollable(a, ilvl, cls, key_affixes) and _class_ok(a, cls)
	var values := func(a, random): return roll_values(a, ilvl, random)
	return AffixPool.roll(table("affixes"), tags, want, limits, eligible, values, rng, used)


static func affix_rollable(a: Dictionary, ilvl: int, cls := "", key_affixes := false) -> bool:
	if int(a.alvl) > ilvl:
		return false
	if int(a.tier) >= KEY_TIER and not key_affixes:
		return false
	return int(a.tier) >= _group_top(String(a.group), ilvl, cls, key_affixes) - 1


const KEY_TIER := 5

static var _group_tiers := {}


static func _group_top(group: String, ilvl: int, cls := "", key_affixes := false) -> int:
	if _group_tiers.is_empty():
		for a in table("affixes"):
			_group_tiers.get_or_add(String(a.group), []).append([int(a.alvl), int(a.tier), a.get("classes", [])])
	var who := cls if cls != "" else ClassDefs.id_of()
	var top := 0
	for e in _group_tiers.get(group, []):
		if int(e[0]) <= ilvl and (int(e[1]) < KEY_TIER or key_affixes) and ((e[2] as Array).is_empty() or who in e[2]):
			top = maxi(top, int(e[1]))
	return top


static func roll_values(a: Dictionary, ilvl: int, rng: RandomNumberGenerator) -> Array:
	var values: Array = []
	for m in a.mods:
		if m.has("unit"):
			values.append(maxi(1, roundi(rng.randf_range(float(m.min), float(m.max)) * Progression.unit(String(m.unit), ilvl))))
		else:
			values.append(rng.randi_range(int(m.min), int(m.max)))
	return values


static func item_armor(it: Dictionary) -> float:
	var pct := 0.0
	var mods: Array = it.mods if it.has("mods") else mods_of(it)
	for m in mods:
		if m.stat == "armor_pct":
			pct += float(m.value)
	return float(it.get("armor_roll", 0)) * (1.0 + pct / 100.0)


static func fixed_value(m: Dictionary, raw: float, level: int) -> float:
	if not m.has("unit"):
		return raw
	return float(maxi(1, roundi(raw * Progression.unit(String(m.unit), level))))


static func scaled(stat: String, value: float, from_level: int, to_level: int) -> float:
	var k := String(UNIT_STATS.get(stat, ""))
	if k == "" or from_level <= 0:
		return value
	return value * Progression.unit(k, to_level) / Progression.unit(k, from_level)


static func weapon_damage(b: Dictionary, ilvl: int) -> Vector2:
	if not b.has("dmg_min"):
		return Vector2.ZERO
	var avg := Progression.white_avg(ilvl) * Progression.WHITE_RATE / maxf(float(b.get("atk_speed", 1.0)), 0.1)
	if "two_hand" in b.get("tags", []):
		avg *= TWO_HAND_MULT
	avg *= float(TIER_MULT.get(String(b.get("tier", "normal")), 1.0))
	if "caster" in b.get("tags", []):
		avg *= CASTER_PHYS
	var mid := (float(b.dmg_min) + float(b.dmg_max)) * 0.5
	return Vector2(maxf(1.0, roundf(avg * float(b.dmg_min) / mid)), maxf(1.0, roundf(avg * float(b.dmg_max) / mid)))


static func spell_damage(b: Dictionary, ilvl: int) -> Vector2:
	if not b.has("dmg_min"):
		return Vector2.ZERO
	var avg := Progression.spell_base(ilvl)
	if "two_hand" in b.get("tags", []):
		avg *= TWO_HAND_MULT
	avg *= float(TIER_MULT.get(String(b.get("tier", "normal")), 1.0))
	if not "caster" in b.get("tags", []):
		avg *= MELEE_SPELL
	var mid := (float(b.dmg_min) + float(b.dmg_max)) * 0.5
	return Vector2(maxf(1.0, roundf(avg * float(b.dmg_min) / mid)), maxf(1.0, roundf(avg * float(b.dmg_max) / mid)))


static func armor_value(b: Dictionary, ilvl: int, t := 0.5) -> float:
	if not b.has("armor_min"):
		return 0.0
	var slot := String(b.slot)
	var mine := (float(b.armor_min) + float(b.armor_max)) * 0.5
	var n := 0
	var sum := 0.0
	for o in table("bases"):
		if o.slot == slot and o.has("armor_min") and o.get("tier", "normal") == b.get("tier", "normal"):
			sum += (float(o.armor_min) + float(o.armor_max)) * 0.5
			n += 1
	var variant := mine / (sum / n) if n > 0 and sum > 0.0 else 1.0
	return ARMOR_WHITE_PER_LEVEL * maxi(ilvl, 1) * float(ARMOR_SHARE.get(slot, 0.1)) * variant\
	* float(TIER_MULT.get(String(b.get("tier", "normal")), 1.0)) * lerpf(0.9, 1.1, t)


static func pick_special(quality: int, ilvl: int, rng: RandomNumberGenerator, slot := "", allow_exclusive := false, inventory: Dictionary = {}) -> Dictionary:
	var pool := special_pool(quality, ilvl, slot, allow_exclusive)
	if pool.is_empty():
		return {}
	if quality != 4:
		return pool[rng.randi() % pool.size()]
	var have := owned_set_pieces(inventory)
	var total := 0
	for p in pool:
		total += 1 if have.has(String(p.set_piece)) else SET_MISSING_WEIGHT
	var r := rng.randi_range(1, total)
	for p in pool:
		r -= 1 if have.has(String(p.set_piece)) else SET_MISSING_WEIGHT
		if r <= 0:
			return p
	return pool[-1]


const SET_MISSING_WEIGHT := 3


static func owned_set_pieces(inventory: Dictionary) -> Dictionary:
	var out := {}
	if inventory.is_empty():
		return out
	var lists: Array = [inventory.get("equipped", {}).values(), inventory.get("merc", {}).values(), inventory.get("backpack", [])]
	for page in inventory.get("stash", []):
		lists.append(page)
	for list in lists:
		for it in list:
			if it is Dictionary and String(it.get("set_piece", "")) != "":
				out[String(it.set_piece)] = true
	return out


static func special_pool(quality: int, ilvl: int, slot := "", allow_exclusive := false) -> Array:
	var pool: Array = []
	if quality == 3:
		for u in table("uniques"):
			if int(u.req_level) <= ilvl + 3 and (allow_exclusive or not u.get("exclusive", false)) and (slot == "" or base(u.base).slot == slot):
				pool.append({"base": u.base, "unique_id": u.id})
	else:
		for s in table("sets"):
			if s.get("exclusive", false) and not allow_exclusive:
				continue
			for p in s.pieces:
				if int(p.req_level) <= ilvl + 3 and (slot == "" or base(p.base).slot == slot):
					pool.append({"base": p.base, "set_piece": p.id})
	return pool


static func pick_base(ilvl: int, rng: RandomNumberGenerator, slot := "", white := false, cls := "") -> String:
	var pool: Array = []
	for b in table("bases"):
		if int(b.qlvl) <= maxi(ilvl, 1) and (slot == "" or b.slot == slot) and not (white and b.get("no_white", false)):
			pool.append(b)
	if pool.is_empty():
		return ""


	pool.sort_custom( func(a, b): return int(a.qlvl) > int(b.qlvl))
	if cls == "":
		cls = ClassDefs.id_of()
	var n := pool.size()
	var w: Array[float] = []
	var groups: Array[int] = []
	var mass := [0.0, 0.0, 0.0]
	for i in n:
		var g := weapon_group(pool[i], cls)
		var x := float(2 * (n - i) - 1) * (float(pool[i].get("drop_weight", 1.0)) if g == 2 else 1.0)
		w.append(x)
		groups.append(g)
		mass[g] += x
	if mass[1] > 0.0 and mass[2] > 0.0:
		var total: float = mass[1] + mass[2]
		var scale := [1.0, total * OWN_SHARE / mass[1], total * (1.0 - OWN_SHARE) / mass[2]]
		for i in n:
			w[i] *= scale[groups[i]]
	var sum := 0.0
	for x in w:
		sum += x
	var r := rng.randf() * sum
	for i in n:
		r -= w[i]
		if r <= 0.0:
			return String(pool[i].id)
	return String(pool[n - 1].id)


static func usable_by(item: Dictionary, who: String) -> bool:
	var users: Array = base(String(item.get("base_id", ""))).get("users", [])
	return users.is_empty() or who in users


static func mods_of(it: Dictionary) -> Array:
	var out: Array = []
	for r in it.get("rolls", []):
		var a := affix(String(r.id))
		for i in a.get("mods", []).size():
			out.append({"stat": a.mods[i].stat, "value": float(r["values"][i])})
	var ilvl := int(it.get("ilvl", 1))
	var special := special_of(it)
	var own := int(special.get("req_level", 1))
	var up := special_boost(it)
	var uniq := String(it.get("unique_id", "")) != ""
	for i in special.get("mods", []).size():
		var m: Dictionary = special.mods[i]
		var v: Variant = it.get("special_rolls", [])
		var raw := float(v[i]) if v is Array and i < v.size() else float(m.min + m.max) * 0.5
		var changed := false
		if up > 0:
			raw = special_scaled(String(m.stat), raw, own, up)
			changed = true
		if uniq and String(m.stat) in SCALE_FULL and not String(m.stat) in UNIQUE_SKIP:
			raw *= UNIQUE_POWER
			changed = true
		if changed and not m.has("unit"):
			raw = roundf(raw)
		out.append({"stat": m.stat, "value": fixed_value(m, raw, ilvl)})
	var b := base(String(it.base_id))
	var where := "weapon" if b.slot == "weapon" else ("shield" if b.slot == "offhand" else "armor")
	var rw := runeword_of(it)
	if not rw.is_empty():
		for m in rw.mods:
			out.append({"stat": m.stat, "value": fixed_value(m, float(m.value), ilvl)})


	for sid in it.get("socket_ids", []):
		if String(sid) == "":
			continue
		var d := material_def(String(sid))
		if d.has(where):
			out.append({"stat": d[where].stat, "value": fixed_value(d[where], float(d[where].value), ilvl)})
	return out


static func runeword_where(rw: Dictionary) -> String:
	var t := String(rw.tags[0])
	if t == "shield":
		return "shield"
	return "armor" if t in ["helm", "armor"] else "weapon"


static func runeword_lines(rw: Dictionary, ilvl: int) -> Array:
	var where := runeword_where(rw)
	var sum := {}
	var order: Array = []
	var all: Array = []
	for m in rw.mods:
		all.append(m)
	for sid in rw.runes:
		var d := material_def(String(sid))
		if d.has(where):
			all.append(d[where])
	for m in all:
		var st := String(m.stat)
		if not sum.has(st):
			sum[st] = 0.0
			order.append(st)
		sum[st] += fixed_value(m, float(m.value), ilvl)
	var out: Array = []
	for st in order:
		out.append(stat_text(st, sum[st]))
	if String(rw.get("effect", "")) != "":
		out.append(String(EFFECT_TEXT.get(String(rw.effect), String(rw.effect))))
	return out


static func runeword_recipe(rw: Dictionary) -> String:
	return " + ".join(rw.runes.map( func(r): return String(by_id("runes", String(r)).get("name", r))))


static func runewords_for(it: Dictionary) -> Array:
	var out: Array = []
	if int(it.get("q", 0)) != 0:
		return out
	var ids: Array = it.get("socket_ids", [])
	if ids.size() < 2 or not ids.has(""):
		return out
	var tags: Array = base(String(it.get("base_id", ""))).get("tags", [])
	for rw in table("runewords"):
		if int(rw.sockets) != ids.size() or not (rw.tags as Array).any( func(t): return t in tags):
			continue
		var ok := true
		for i in ids.size():
			if String(ids[i]) != "" and String(ids[i]) != String(rw.runes[i]):
				ok = false
		if ok:
			out.append(rw)
	return out


static func runeword_of(it: Dictionary) -> Dictionary:
	if int(it.get("q", 0)) != 0:
		return {}
	var ids: Array = it.get("socket_ids", [])
	if ids.is_empty() or ids.has(""):
		return {}
	var tags: Array = base(String(it.base_id)).get("tags", [])
	for rw in table("runewords"):
		if rw.runes == ids and int(rw.sockets) == ids.size():
			for t in rw.tags:
				if t in tags:
					return rw
	return {}


const SCALE_FULL := ["phys_pct", "phys_flat", "fire_dmg", "cold_dmg", "light_dmg", "poison_dmg", "atk_speed", "cast_speed",
	"crit_chance", "crit_dmg", "spell_dmg", "minion_dmg", "minion_life", "minion_speed", "proj_dmg", "area_dmg", "dot_dmg",
	"burn_dmg", "life_max", "life_regen", "armor_flat", "armor_pct", "block", "res_all", "res_fire", "res_cold", "res_light", "res_poison"]
const SCALE_NONE := ["all_skills", "extra_proj", "proj_pierce", "shock_jumps", "minion_count", "minion_leech"]


const UNIQUE_POWER := 1.5
const UNIQUE_SKIP := ["block", "minion_dmg", "minion_life", "minion_speed"]

const STORY_MAX_ILVL := 34
static var _curves := {}


static func special_of(it: Dictionary) -> Dictionary:
	if String(it.get("unique_id", "")) != "":
		return unique(String(it.unique_id))
	if String(it.get("set_piece", "")) != "":
		return set_piece(String(it.set_piece))
	return {}


static func stat_curve(stat: String, level: int) -> float:
	if _curves.is_empty():
		for a in table("affixes"):
			if int(a.tier) >= KEY_TIER or not a.get("curve", true):
				continue
			for m in a.mods:
				_curves.get_or_add(String(m.stat), []).append([int(a.alvl), float(m.max)])
	var list: Array = _curves.get(stat, [])
	if list.is_empty():
		return 0.0
	var first := 999
	for e in list:
		first = mini(first, int(e[0]))
	var best := 0.0
	for e in list:
		if int(e[0]) <= maxi(level, first):
			best = maxf(best, float(e[1]))
	return best


static func special_scaled(stat: String, raw: float, from: int, to: int) -> float:
	if to <= from or stat.begins_with("skill_") or stat in SCALE_NONE:
		return raw
	var c0 := stat_curve(stat, from)
	var c1 := stat_curve(stat, to)
	if c0 <= 0.0 or c1 <= c0:
		return raw
	var v := raw * c1 / c0
	if not stat in SCALE_FULL:
		v = minf(v, maxf(raw, c1))
	return v


static func special_boost(it: Dictionary) -> int:
	var sp := special_of(it)
	if sp.is_empty():
		return 0
	var ilvl := int(it.get("ilvl", 1))
	var up := maxi(int(it.get("scale_lvl", 0)), ilvl if ilvl > STORY_MAX_ILVL else 0)
	return up if up > int(sp.get("req_level", 1)) else 0


static func upgrade_target(it: Dictionary, player_level: int) -> int:
	if not int(it.get("q", 0)) in [3, 4]:
		return 0
	var to := mini(player_level + REQ_SLACK, Progression.MAX_LEVEL)
	return to if to > int(it.get("ilvl", 1)) else 0


static func upgrade_special(it: Dictionary, to: int, session: CharacterSession = null) -> void:
	var b := base(String(it.base_id))
	if b.has("armor_min"):
		var lo := armor_value(b, int(it.ilvl), 0.0)
		var hi := armor_value(b, int(it.ilvl), 1.0)
		var t := clampf((float(it.get("armor_roll", 0)) - lo) / maxf(hi - lo, 0.001), 0.0, 1.0)
		it.armor_roll = roundi(armor_value(b, to, t))
	it.ilvl = to
	it.scale_lvl = to
	_refresh_for(it, session)


static func _refresh_for(it: Dictionary, session: CharacterSession) -> void:
	refresh(it, session.inventory_cache.get("equipped", {}) if session != null else null, _viewer(session))


static func refresh(it: Dictionary, equipped: Variant = null, cls := ClassDefs.DEFAULT) -> void:
	var b := base(String(it.base_id))
	var q := int(it.q)
	var tags: Array = b.get("tags", [])
	it.quality = q
	it.slot = String(b.get("slot", ""))
	it.base = String(b.get("name", "?"))
	it.two_hand = "two_hand" in tags
	it.icon = String(b.get("icon", ""))
	it.mods = mods_of(it)
	var req := maxi(1, int(it.get("ilvl", 1)) - REQ_SLACK)

	var lines: Array = []
	if b.has("dmg_min"):
		var wd := weapon_damage(b, int(it.get("ilvl", 1)))
		it.dmg_min = wd.x
		it.dmg_max = wd.y
		lines.append("伤害 %d～%d" % [wd.x, wd.y])
		var sd := spell_damage(b, int(it.get("ilvl", 1)))
		it.spell_min = sd.x
		it.spell_max = sd.y
		lines.append("法术伤害 %d～%d" % [sd.x, sd.y])
		lines.append("攻速 %.2f" % float(b.atk_speed))
	if b.has("armor_min"):
		lines.append("护甲 %d" % roundi(item_armor(it)))
	if b.has("block"):
		lines.append("格挡 %d%%" % roundi(float(b.block) * 100.0))
	if b.has("spell"):
		lines.append("法术增强 +%d%%" % int(b.spell))
	it.base_stats = lines

	var mods: Array = it.mods
	var aff: Array = []
	for m in mods:
		aff.append(stat_text(String(m.stat), float(m.value), cls))
	var special := {}
	it.set_name = ""
	if String(it.get("unique_id", "")) != "":
		special = unique(String(it.unique_id))
	elif String(it.get("set_piece", "")) != "":
		special = set_piece(String(it.set_piece))
		var id := String(special.get("set_id", ""))
		var count := set_count_on(id, equipped) if equipped != null else 0
		it.set_name = "%s（%d/%d）" % [special.get("set_name", ""), count, set_size(id)]
	if special.get("effect") != null and String(special.get("effect", "")) != "":
		aff.append(EFFECT_TEXT.get(String(special.effect), String(special.effect)))
	if special.has("req_level"):
		req = maxi(req, int(special.req_level))
	var rw := runeword_of(it)
	if not rw.is_empty():
		req = maxi(req, int(rw.req_level))
		if rw.get("effect") != null:
			aff.append(EFFECT_TEXT.get(String(rw.effect), String(rw.effect)))
	it.affixes = aff
	it.req = mini(req, REQ_CAP)

	var ids: Array = it.get("socket_ids", [])
	it.sockets = ids.size()
	var names: Array = []
	for sid in ids:
		if String(sid) != "":
			names.append(String(material_def(String(sid)).get("name", "?")))
	it.socketed = names

	it.name = "%s(%d)" % [_name(it, b, special, rw), int(it.get("ilvl", 1))]

	var st := {}
	for m in mods:
		var k: String = stat_info(String(m.stat), cls)[0]
		st[k] = float(st.get(k, 0.0)) + float(m.value)
	if b.has("armor_min"):
		st["护甲"] = float(st.get("护甲", 0.0)) + item_armor(it)
	it.stats = st


static func stat_info(stat: String, cls := ClassDefs.DEFAULT) -> Array:
	if stat in RESOURCE_STATS:
		var rn := String(ClassDefs.def(cls).resource.name)
		return [String(STATS[stat][0]).replace("怒气", rn), String(STATS[stat][1]).replace("怒气", rn)]
	if STATS.has(stat):
		return STATS[stat]
	if stat.begins_with("skill_") and not SkillDefs.info(stat.trim_prefix("skill_")).is_empty():
		var n := SkillDefs.display_name(stat.trim_prefix("skill_"))
		return [n, n + "效果 +%d 级"]
	return [stat, stat + " %d"]


static func stat_text(stat: String, value: float, cls := ClassDefs.DEFAULT) -> String:
	return String(stat_info(stat, cls)[1]) % roundi(value)


static func _name(it: Dictionary, b: Dictionary, special: Dictionary, rw: Dictionary) -> String:
	if not rw.is_empty():
		return "%s（%s）" % [rw.name, b.name]
	if not special.is_empty():
		return String(special.name)
	match int(it.q):
		1:
			var pre := ""
			var suf := ""
			for r in it.rolls:
				var a := affix(String(r.id))
				if a.kind == "prefix":
					pre = a.name
				else:
					suf = a.name
			return pre + String(b.name) + suf
		2:
			var rn: Dictionary = table("rare_names")
			var first: Array = rn.first
			var second: Array = rn.second.get(String(b.slot), ["之物"])
			var seed := int(it.name_seed)
			return String(first[seed % first.size()]) + String(second[(seed / first.size()) % second.size()])
	return String(b.name)


static func lock_best_copies(st: Dictionary) -> int:
	var all: Array = []
	for d in [st.equipped, st.merc]:
		for slot in d:
			if d[slot] is Dictionary and not (d[slot] as Dictionary).is_empty():
				all.append(d[slot])
	all.append_array(st.backpack)
	for page in st.stash:
		all.append_array(page)
	var best := {}
	for it: Dictionary in all:
		var key := copy_key(it)
		if key == "":
			continue
		var lv := int(it.get("ilvl", 0))
		var b: Array = best.get(key, [-1, false, null])
		if lv > int(b[0]):
			b = [lv, bool(it.get("locked", false)), it]
		elif lv == int(b[0]) and it.get("locked", false):
			b[1] = true
		best[key] = b
	var n := 0
	for key in best:
		var b: Array = best[key]
		if not b[1]:
			(b[2] as Dictionary).locked = true
			n += 1
	return n


static func copy_key(it: Dictionary) -> String:
	if String(it.get("unique_id", "")) != "":
		return "u:" + String(it.unique_id)
	if String(it.get("set_piece", "")) != "":
		return "s:" + String(it.set_piece)
	var rw := runeword_of(it)
	if not rw.is_empty():
		return "rw:%s:%s" % [String(rw.id), String(it.get("base_id", ""))]
	return ""


static func sort_items(list: Array) -> void:
	list.sort_custom( func(a, b):
		if a.quality != b.quality:
			return a.quality > b.quality
		if a.slot != b.slot:
			return SLOTS.find(a.slot) < SLOTS.find(b.slot)
		return a.ilvl > b.ilvl)


static func set_size(set_id: String) -> int:
	return (by_id("sets", set_id).get("pieces", []) as Array).size()


static func set_count(set_id: String, session: CharacterSession) -> int:
	return _set_count(set_id, session.inventory_cache)


static func _set_count(set_id: String, inventory: Dictionary) -> int:
	return set_count_on(set_id, inventory.get("equipped", {}))


static func set_count_on(set_id: String, equipped: Dictionary) -> int:
	var n := 0
	for it in equipped.values():
		var p := set_piece(String(it.get("set_piece", "")))
		if p.get("set_id", "") == set_id:
			n += 1
	return n


static func to_save(it: Dictionary) -> Dictionary:
	var out := {}
	for k in SAVE_KEYS:
		if it.has(k):
			out[k] = it[k]
	if it.has("special_rolls"):
		out.special_rolls = it.special_rolls
	return out


static func from_save(d: Dictionary, cls := ClassDefs.DEFAULT) -> Dictionary:
	var it := d.duplicate(true)
	for k in ["q", "ilvl", "name_seed", "armor_roll", "enchant_affix", "enchant_count", "scale_lvl"]:
		if it.has(k):
			it[k] = int(it[k])
	if String(it.get("set_piece", "")) == "s_dance_blade":
		it.set_piece = "s_dance_helm"


	var sp := set_piece(String(it.get("set_piece", "")))
	if not sp.is_empty() and String(it.get("base_id", "")) != String(sp.base)\
	and String(base(String(it.get("base_id", ""))).get("slot", "")) != String(base(String(sp.base)).get("slot", "")):
		it.base_id = String(sp.base)
		it.armor_roll = roundi(armor_value(base(String(sp.base)), int(it.get("ilvl", 1)))) if base(String(sp.base)).has("armor_min") else 0
		it.socket_ids = []
	if base(String(it.get("base_id", ""))).is_empty():
		return {}
	refresh(it, null, cls)
	return it


static func state(session: CharacterSession) -> Dictionary:
	return session.inventory()


static func _load(c: Dictionary, profile: Dictionary) -> Dictionary:
	var inv: Dictionary = c.get("inventory", {})
	if inv.is_empty() and not c.is_empty():
		inv = starter_inventory(ClassDefs.id_of(c))
	var st := {"equipped": {}, "merc": {}, "backpack": [], "materials": [], "stash": [], "stash_mats": [], "buyback": []}
	var cls := String(c.get("class", ""))
	for slot in inv.get("equipped", {}):
		var it := from_save(inv.equipped[slot], cls)
		if not it.is_empty():
			if fits(it, slot) and (cls == "" or usable_by(it, cls)):
				st.equipped[slot] = it
			else:
				st.backpack.append(it)
	var merc_eq: Dictionary = c.get("merc", {}).get("equipped", {})
	for slot in merc_eq:
		var it := from_save(merc_eq[slot], cls)
		if not it.is_empty():
			if fits(it, slot):
				st.merc[slot] = it
			else:
				st.backpack.append(it)
	for d in inv.get("backpack", []):
		var it := from_save(d, cls)
		if not it.is_empty():
			st.backpack.append(it)
	st.materials = _mats_from(inv.get("materials", {}))
	var stash: Dictionary = profile.get("stash", {})
	for page in stash.get("pages", []):
		var arr: Array = []
		if page is Array:
			for d in page:
				var it := from_save(d, cls)
				if not it.is_empty():
					arr.append(it)
		st.stash.append(arr)
	while st.stash.size() < STASH_START_PAGES:
		st.stash.append([])
	st.stash_mats = _mats_from(stash.get("materials", {}))
	return st


static func _mats_from(d: Dictionary) -> Array:
	return Stacks.restore(d, func(id): return not material_def(id).is_empty(), material)


static func _mats_to(list: Array) -> Dictionary:
	return Stacks.serialize(list)


static func write_back(session: CharacterSession) -> void:
	var cached := session.inventory_cache
	if cached.is_empty() or session.hero.is_empty():
		return
	var eq := {}
	for slot in cached.equipped:
		eq[slot] = to_save(cached.equipped[slot])
	session.hero.inventory = {
		"equipped": eq, "backpack": cached.backpack.map(to_save), "materials": _mats_to(cached.materials),
	}
	if session.hero.has("merc"):
		var merc_eq := {}
		for slot in cached.merc:
			merc_eq[slot] = to_save(cached.merc[slot])
		session.hero.merc.equipped = merc_eq
	session.profile.stash = {
		"pages": cached.stash.map( func(p): return p.map(to_save)), "materials": _mats_to(cached.stash_mats),
	}


static func reset(session: CharacterSession) -> void:
	session.inventory_cache = {}


static func starter_inventory(cls := "") -> Dictionary:
	var rng := RandomNumberGenerator.new()
	var gear: Dictionary = ClassDefs.def(cls).get("starter", {"weapon": "sword_1", "offhand": "buckler_1"})
	var eq := {}
	for slot in gear:
		var it := make(String(gear[slot]), 0, 1, rng)
		it.new = false
		it.socket_ids = []
		eq[slot] = to_save(it)
	return {"equipped": eq, "backpack": [], "materials": {}}


static func material(id: String, count: int) -> Dictionary:
	var kind := material_kind(id)
	return {"kind": kind, "id": id, "name": String(material_def(id).get("name", id)), "count": count, "icon": kind}


static func material_count(id: String, materials: Array) -> int:
	return Stacks.quantity(materials, id)


static func add_material(id: String, n: int, to: Array) -> void:
	Stacks.change(to, id, n, material)


static func socket(it: Dictionary, mat_id: String, source: Dictionary, cls := ClassDefs.DEFAULT) -> bool:
	var i: int = it.get("socket_ids", []).find("")
	if i < 0 or Stacks.quantity(source.materials, mat_id) <= 0:
		return false
	it.socket_ids[i] = mat_id
	add_material(mat_id, -1, source.materials)
	refresh(it, source.equipped, cls)
	return true


static func salvage_result(it: Dictionary) -> String:
	return ["ess_magic", "ess_magic", "ess_rare", "ess_legend", "ess_legend"][int(it.get("quality", 0))]


const SELL_UNITS := [0.5, 1.0, 2.0, 4.0, 5.0]


static func sell_price(it: Dictionary) -> int:
	var q := clampi(int(it.get("quality", 0)), 0, SELL_UNITS.size() - 1)
	return Progression.price(SELL_UNITS[q], int(it.get("ilvl", 1)))


static func rng() -> RandomNumberGenerator:
	return _rng


static func roll_text(r: Dictionary, cls := ClassDefs.DEFAULT) -> String:
	var a := affix(String(r.id))
	var parts: Array = []
	for i in a.get("mods", []).size():
		parts.append(stat_text(String(a.mods[i].stat), float(r["values"][i]), cls))
	return "，".join(parts)


static func max_sockets(it: Dictionary) -> int:
	return int(base(String(it.base_id)).get("max_sockets", 0))


static func drill(it: Dictionary, r: RandomNumberGenerator, session: CharacterSession = null) -> int:
	var n := r.randi_range(1, max_sockets(it))
	it.socket_ids = []
	for i in n:
		it.socket_ids.append("")
	_refresh_for(it, session)
	return n


static func reforge(it: Dictionary, r: RandomNumberGenerator, session: CharacterSession = null) -> Array:
	var old: Array = it.rolls.map( func(x): return roll_text(x, _viewer(session)))
	it.rolls = []
	it.enchant_affix = -1
	it.enchant_count = 0
	_roll_affixes(it, base(String(it.base_id)), int(it.q), int(it.ilvl), r, session)
	it.name_seed = r.randi() % 100000
	_refresh_for(it, session)
	return [old, it.rolls.map( func(x): return roll_text(x, _viewer(session)))]


static func enchant(it: Dictionary, index: int, r: RandomNumberGenerator, session: CharacterSession = null) -> Array:
	var old_roll: Dictionary = it.rolls[index]
	var kind := String(affix(String(old_roll.id)).kind)
	var tags: Array = base(String(it.base_id)).get("tags", [])
	var used := {}
	for i in it.rolls.size():
		if i != index:
			used[affix(String(it.rolls[i].id)).group] = true
	var rolls := _draw_affixes(tags, int(it.ilvl), _viewer(session), 1, {kind: 1}, r, used, session != null and session.loot.key_affixes)
	if rolls.is_empty():
		return [roll_text(old_roll, _viewer(session)), roll_text(old_roll, _viewer(session))]
	it.rolls[index] = rolls[0]
	it.enchant_affix = index
	it.enchant_count = int(it.get("enchant_count", 0)) + 1
	_refresh_for(it, session)
	return [roll_text(old_roll, _viewer(session)), roll_text(it.rolls[index], _viewer(session))]


static func enchant_cost(it: Dictionary, base_cost: int) -> int:
	return base_cost * int(pow(2.0, int(it.get("enchant_count", 0))))


static func rune_recipe(rune_id: String) -> Dictionary:
	var runes: Array = table("runes")
	var k := -1
	for i in runes.size():
		if runes[i].id == rune_id:
			k = i
	if k < 0 or k + 1 >= runes.size():
		return {}
	var t := k + 1
	return {"target": String(runes[t].id), "gem_grade": 3 if t >= 7 else (1 if t >= 4 else 0), "legend": t >= 7}


static func gem_next(gem_id: String) -> String:
	var g := int(gem_id.right(1))
	return gem_id.left(gem_id.length() - 1) + str(g + 1) if g < 3 else ""
