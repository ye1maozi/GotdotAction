extends RefCounted

const Points = preload("res://framework/progression/point_allocation.gd")
const Result = Points.Result


static func sync_slots(session: CharacterSession, bonus: Dictionary) -> void:
	var hero := session.hero
	if SkillSlots.sync_for(hero, func(id): return 1 if SkillDefs.is_basic(id) else int(hero.get("skills", {}).get(id, 0)) + int(bonus.get(id, 0))):
		session.mark_dirty()


static func invest(session: CharacterSession, id: String, bonus: Dictionary) -> int:
	var hero := session.hero
	if hero.is_empty() or not SkillDefs.owns(id, ClassDefs.id_of(hero)) or SkillDefs.is_basic(id):
		return Result.INVALID
	var available := int(hero.get("skill_points", 0))
	var ranks: Dictionary = hero.get("skills", {})
	var result := Points.invest(ranks, id, available, SkillDefs.MAX_LEVEL)
	if result == Result.OK:
		hero.skills = ranks
		hero.skill_points = available - 1
		sync_slots(session, bonus)
		session.mark_dirty()
	return result


static func reset_cost(session: CharacterSession) -> int:
	var hero := session.hero
	if not hero.get("free_reset_used", false):
		return 0
	return Progression.price(15.0, int(hero.get("level", 1)))


static func reset(session: CharacterSession, quote: int, bonus: Dictionary, rewarded := false) -> bool:
	var hero := session.hero
	var cost := 0 if rewarded else reset_cost(session)
	if hero.is_empty() or cost != quote or int(hero.get("gold", 0)) < cost:
		return false
	var refund := Points.refund(hero.get("skills", {}))
	hero.skill_points = int(hero.get("skill_points", 0)) + refund
	hero.gold = int(hero.get("gold", 0)) - cost
	hero.free_reset_used = true
	sync_slots(session, bonus)
	session.save()
	return true
