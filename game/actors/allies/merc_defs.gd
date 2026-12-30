class_name MercDefs


const KINDS := {
	"guard": {
		"name": "盾卫", "tag": "近战", "role": "挡在前面，把怪拉住",
		"skills": [["盾击", "把面前的一个敌人打晕 1 秒"], ["挑衅", "大喊一声，身边的普通敌人 3 秒内只打它"],
			["盾墙", "（被动）格挡率高，被围住时更高"]],
		"life": 2.1, "dmg": 0.6, "armor": 1.3, "block": 25.0, "reach": 20.0, "keep": 0.0, "range": 0.0,
		"weapons": ["sword", "axe", "mace"], "start": "sword_1",
		"texture": "res://assets/placeholder/characters/merc_guard.png", "art_height": 26.0, "hand": Vector2(8, -11), "shield": true,
	},
	"archer": {
		"name": "弓手", "tag": "远程", "role": "站在后面点射",
		"skills": [["连射", "对一个敌人连射 3 箭"], ["钉射", "一箭让目标减速"], ["后跳", "被贴身时往后跳开"]],
		"life": 1.35, "dmg": 0.5, "armor": 0.9, "block": 0.0, "reach": 0.0, "keep": 3.5, "range": 6.0,
		"weapons": ["bow"], "start": "bow_1",
		"texture": "res://assets/placeholder/characters/merc_archer.png", "art_height": 25.0, "hand": Vector2(5, -14),
		"part": "bow", "grip": Vector2(5, 10), "idle": -15.0,
	},
	"mage": {
		"name": "术士", "tag": "施法", "role": "站在后面放火球、冻住近身的",
		"skills": [["火球", "打中炸开一小圈"], ["冰霜新星", "身边一圈敌人减速"], ["闪现", "被贴身时闪到远处"]],
		"life": 1.1, "dmg": 0.55, "armor": 0.8, "block": 0.0, "reach": 0.0, "keep": 4.0, "range": 6.0,
		"weapons": ["staff"], "start": "staff_1",
		"texture": "res://assets/placeholder/characters/merc_mage.png", "art_height": 25.0, "hand": Vector2(5, -10),
		"part": "staff_skull", "grip": Vector2(5, 3), "idle": -75.0,
	},
}
const ORDER := ["guard", "archer", "mage"]
const SLOTS := ["weapon", "helm", "armor", "gloves", "belt", "boots", "amulet", "ring1", "ring2"]


static func current(session: CharacterSession) -> Dictionary:
	return session.hero.get("merc", {})


static func is_down(session: CharacterSession) -> bool:
	return current(session).get("down", false)


static func compute(session: CharacterSession, kind: String, equipped: Dictionary, level: int) -> StatBlock:
	var k: Dictionary = KINDS[kind]
	var sb := StatBlock.compute_for(session, equipped, level, true)
	sb.life *= float(k.life)
	sb.dmg_min *= float(k.dmg)
	sb.dmg_max *= float(k.dmg)
	sb.elem *= float(k.dmg)
	if "staff" in k.weapons and sb.weapon.has("spell_min"):
		var f := float(k.dmg) * Progression.WHITE_RATE / (Progression.SPELL_PER_WHITE * maxf(sb.base_aps, 0.1))
		sb.dmg_min = sb.spell_min * f
		sb.dmg_max = sb.spell_max * f
	sb.armor *= float(k.armor)
	sb.block = minf(sb.block + float(k.block), StatBlock.BLOCK_CAP)
	return sb


static func hire(session: CharacterSession, kind: String) -> String:
	var c := session.hero
	var lv := int(c.get("level", 1))
	var cost := hire_cost(lv)
	if int(c.get("gold", 0)) < cost:
		return "金币不够"
	var st := session.inventory()
	var room: int = Items.BACKPACK_SIZE - st.backpack.size()
	for page in st.stash:
		room += Items.STASH_PAGE - (page as Array).size()
	if room < st.merc.size():
		return "背包和仓库都满了，先腾点地方"
	for it in st.merc.values():
		if st.backpack.size() < Items.BACKPACK_SIZE:
			st.backpack.append(it)
			continue
		for page in st.stash:
			if (page as Array).size() < Items.STASH_PAGE:
				page.append(it)
				break
	st.merc.clear()
	c.gold = int(c.gold) - cost
	var weapon := Items.make(String(KINDS[kind].start), 0, lv, Items.rng(), {}, session)
	weapon.new = false
	weapon.socket_ids = []
	Items.refresh(weapon, null, session.class_id())
	st.merc["weapon"] = weapon
	c.merc = {"kind": kind, "down": false, "equipped": {}}
	session.save()
	return ""


static func revive(session: CharacterSession) -> String:
	var c := session.hero
	var cost := revive_cost(int(c.get("level", 1)))
	if int(c.get("gold", 0)) < cost:
		return "金币不够"
	c.gold = int(c.gold) - cost
	c.merc.down = false
	session.save()
	return ""


static func hire_cost(level: int) -> int:
	return Progression.price(20.0, level)


static func revive_cost(level: int) -> int:
	return Progression.price(5.0, level)


static func slot_for(item: Dictionary, equipped: Dictionary) -> String:
	var s := Items.slot_of(item)
	if s != "ring":
		return s
	if not equipped.has("ring1"):
		return "ring1"
	return "ring2" if not equipped.has("ring2") else "ring1"


static func allows(kind: String, slot: String, item: Dictionary) -> bool:
	if item.is_empty() or not Items.usable_by(item, "merc") or not Items.fits(item, slot) or not slot in SLOTS:
		return false
	if slot != "weapon":
		return true
	var b := Items.base(String(item.get("base_id", "")))
	if not String(b.get("weapon_art", "")) in KINDS[kind].weapons:
		return false
	return kind != "guard" or not item.get("two_hand", false)
