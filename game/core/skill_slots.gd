class_name SkillSlots


const Bar = preload("res://framework/combat/skill_bar.gd")
const COUNT := 6
const NAMES := ["攻", "1", "2", "3", "4", "5"]
const FILL_ORDER := [1, 2, 3, 4, 5]

static func default_slots(cls := "") -> Array:
	return [SkillDefs.basic_id(cls), "", "", "", "", ""]


static func slots(session: CharacterSession) -> Array:
	var c := session.hero
	if c.is_empty():
		return SkillDefs.table(session.class_id()).SANDBOX_SLOTS
	if not c.has("skill_slots") or (c.skill_slots as Array).size() != COUNT:
		c.skill_slots = default_slots(session.class_id())
	return c.skill_slots


static func at(session: CharacterSession, slot: int) -> String:
	var k := String(slots(session)[slot])
	if slot == 0:
		return SkillDefs.basic_id(session.class_id()) if k == "" or SkillDefs.is_basic(k) else k
	return "" if SkillDefs.is_basic(k) else k


static func slot_of(session: CharacterSession, id: String) -> int:
	if SkillDefs.is_basic(id):
		return 0 if id == SkillDefs.basic_id(session.class_id()) and at(session, 0) == id else -1
	var s := slots(session)
	for i in COUNT:
		if String(s[i]) == id:
			return i
	return -1


static func sync(session: CharacterSession, level_of: Callable) -> bool:
	var changed := sync_for(session.hero, level_of)
	if changed:
		session.mark_dirty()
	return changed


static func sync_for(hero: Dictionary, level_of: Callable) -> bool:
	if hero.is_empty():
		return false
	var cls := ClassDefs.id_of(hero)
	if not hero.has("skill_slots") or (hero.skill_slots as Array).size() != COUNT:
		hero.skill_slots = default_slots(cls)
	var auto: Array = hero.get_or_add("skill_auto", [])
	return Bar.sync(hero.skill_slots, auto, SkillDefs.basic_id(cls), SkillDefs.active_ids(cls), FILL_ORDER,
		SkillDefs.is_basic, SkillDefs.is_passive, SkillDefs.owns.bind(cls), level_of)


static func assign(session: CharacterSession, slot: int, id: String) -> bool:
	if slot < 0 or slot >= COUNT or SkillDefs.is_passive(id):
		return false
	if SkillDefs.is_basic(id):
		if slot != 0:
			return false
		clear(session, 0)
		return true
	var s := slots(session)
	var old := slot_of(session, id)
	if old == slot:
		return true
	Bar.swap(s, slot, old, id, SkillDefs.basic_id(session.class_id()), SkillDefs.is_basic)
	var auto: Array = session.hero.get_or_add("skill_auto", [])
	if not id in auto:
		auto.append(id)
	session.mark_dirty()
	return true


static func clear(session: CharacterSession, slot: int) -> void:
	if slot < 0 or slot >= COUNT:
		return
	slots(session)[slot] = SkillDefs.basic_id(session.class_id()) if slot == 0 else ""
	session.mark_dirty()
