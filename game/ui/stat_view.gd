extends RefCounted

const LABELS := {
	"dps": "伤害（每秒）",
	"armor": "护甲",
	"life": "生命",
	"block": "格挡率",
	"res_fire": "火焰抗性",
	"res_cold": "冰冷抗性",
	"res_light": "闪电抗性",
	"res_poison": "毒素抗性",
	"atk_speed": "攻击速度",
	"crit_chance": "暴击率",
	"move_speed": "移动速度",
	"magic_find": "寻宝",
	"spell_avg": "法术伤害",
	"spell_dmg": "法术增强",
	"cast_speed": "施法速度",
	"regen_pct": "法力回复%",
	"cost_pct": "技能消耗%",
	"all_skills": "全部技能",
	"minion_dmg": "召唤物伤害%",
	"minion_life": "召唤物生命%",
	"minion_count": "召唤数量",
}


static func label(id: String) -> String:
	return LABELS.get(id, id)


static func format_values(values: Dictionary, changes_only := false) -> Dictionary:
	var out := {}
	for key in values:
		if changes_only and absf(float(values[key])) < 0.5:
			continue
		out[label(key)] = values[key]
	return out
