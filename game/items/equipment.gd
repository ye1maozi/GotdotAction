extends RefCounted

const Loadout = preload("res://framework/progression/loadout.gd")
const Result = Loadout.Result


static func slots_for(item: Dictionary) -> Array:
	var slot := Items.slot_of(item)
	return ["ring1", "ring2"] if slot == "ring" else [slot]


static func conflicts(current: Dictionary, item: Dictionary, slot: String) -> Array:
	if item.get("two_hand", false):
		return ["offhand"]
	if slot == "offhand" and current.get("weapon", {}).get("two_hand", false):
		return ["weapon"]
	return []


static func plan(current: Dictionary, item: Dictionary, slot: String, merc := false) -> Dictionary:
	return Loadout.plan(current, item, slot, [] if merc else conflicts(current, item, slot))


static func allowed(session: CharacterSession, item: Dictionary, merc: bool) -> bool:
	if not merc:
		return Items.usable_by(item, ClassDefs.id_of(session.hero))
	var data: Dictionary = session.hero.get("merc", {})
	return not data.is_empty() and MercDefs.allows(String(data.kind), MercDefs.slot_for(item, session.inventory().merc), item)


static func level_ok(session: CharacterSession, item: Dictionary) -> bool:
	return Items.level_ok(item, int(session.hero.get("level", 1)))


static func equip(session: CharacterSession, item: Dictionary, slot: String, merc := false) -> int:
	if not allowed(session, item, merc) or not level_ok(session, item) or slot not in Items.SLOTS or not Items.fits(item, slot):
		return Result.INVALID
	var state := session.inventory()
	var worn: Dictionary = state.merc if merc else state.equipped
	if merc and slot != MercDefs.slot_for(item, worn):
		return Result.INVALID
	var extra := [] if merc else conflicts(worn, item, slot)
	var result := Loadout.equip(state.backpack, worn, item, slot, extra, Items.BACKPACK_SIZE)
	if result == Result.OK:
		_refresh_sets(session, state)
	return result


static func unequip(session: CharacterSession, slot: String, merc := false) -> int:
	var state := session.inventory()
	var result := Loadout.unequip(state.backpack, state.merc if merc else state.equipped, slot, Items.BACKPACK_SIZE)
	if result == Result.OK:
		_refresh_sets(session, state)
	return result


static func _refresh_sets(session: CharacterSession, state: Dictionary) -> void:
	for item in state.equipped.values() + state.backpack:
		if String(item.get("set_piece", "")) != "":
			Items.refresh(item, state.equipped, session.class_id())
	session.mark_dirty()
