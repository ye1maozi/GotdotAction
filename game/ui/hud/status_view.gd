extends RefCounted

const STYLES := {
	"spirit": ["魂", Color(0.16, 0.38, 0.45)],
	"tide": ["水", Color(0.12, 0.3, 0.5)],
	"tide_cd": ["潮", Color(0.18, 0.2, 0.26)],
	"frenzy": ["狂", Color(0.6, 0.14, 0.06)],
	"armor_break": ["破", Color(0.35, 0.06, 0.06)],
	"taunt_armor": ["挑", Color(0.5, 0.3, 0.08)],
	"unbroken": ["倒", Color(0.25, 0.22, 0.2)],
	"mana_shield": ["盾", Color(0.16, 0.24, 0.55)],
	"abyss": ["渊", Color(0.32, 0.14, 0.5)],
	"storm": ["暴", Color(0.3, 0.2, 0.5)],
	"incubate": ["潜", Color(0.16, 0.3, 0.08)],
	"plague": ["疫", Color(0.22, 0.42, 0.08)],
	"curse": ["咒", Color(0.32, 0.14, 0.38)],
	"poison": ["毒", Color(0.25, 0.45, 0.1)],
	"burn": ["燃", Color(0.62, 0.16, 0.05)],
	"freeze": ["冻", Color(0.22, 0.48, 0.72)],
	"prison": ["牢", Color(0.22, 0.48, 0.72)],
	"stun": ["晕", Color(0.52, 0.42, 0.1)],
	"chill": ["寒", Color(0.16, 0.36, 0.58)],
	"slow": ["缓", Color(0.24, 0.3, 0.4)],
	"shock": ["电", Color(0.55, 0.5, 0.08)],
	"fear": ["惧", Color(0.36, 0.14, 0.42)],
	"vuln": ["破", Color(0.5, 0.2, 0.1)],
	"taunt": ["挑", Color(0.45, 0.32, 0.12)],
}
const WARDS := {&"fire": "火", &"cold": "冰", &"light": "电", &"poison": "毒"}
const UNKNOWN := ["?", Color.GRAY]


# Takes ownership of a fresh snapshot, never the actor's live state.
static func format_list(snapshot: Array) -> Array:
	for entry: Dictionary in snapshot:
		var key := String(entry.key)
		if key.begins_with("ward_"):
			var element := StringName(key.trim_prefix("ward_"))
			entry.short = WARDS.get(element, "抗")
			entry.color = Combat.ELEM_COLORS.get(element, Color.GRAY).darkened(0.55)
			continue
		if key.begins_with("curse_"):
			entry.icon = Skill.icon_for(key.trim_prefix("curse_"))
			key = "curse"
		elif key == "prison":
			entry.icon = Skill.icon_for("ice_prison")
		var style: Array = STYLES.get(key, UNKNOWN)
		entry.short = style[0]
		entry.color = style[1]
	return snapshot
