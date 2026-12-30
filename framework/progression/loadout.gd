extends RefCounted

const Stacks = preload("res://framework/progression/item_stacks.gd")
enum Result { OK, MISSING, FULL, INVALID }


static func plan(equipped: Dictionary, item: Dictionary, slot: String, conflicts: Array) -> Dictionary:
	var after := equipped.duplicate()
	var returned := []
	if after.has(slot):
		returned.append(after[slot])
	for other in conflicts:
		if other != slot and after.has(other):
			returned.append(after[other])
			after.erase(other)
	after[slot] = item
	return {"slots": after, "returned": returned}


# Validate the entire exchange before touching either collection. Return the
# replaced item first, then conflicting slots in the order given by the game.
static func equip(bag: Array, equipped: Dictionary, item: Dictionary, slot: String,
		conflicts: Array, capacity: int) -> Result:
	if slot.is_empty() or item.is_empty():
		return Result.INVALID
	var index := Stacks.index_of(bag, item)
	if index < 0:
		return Result.MISSING
	var change := plan(equipped, item, slot, conflicts)
	if bag.size() - 1 + change.returned.size() > capacity:
		return Result.FULL
	bag.remove_at(index)
	equipped.assign(change.slots)
	bag.append_array(change.returned)
	return Result.OK


static func unequip(bag: Array, equipped: Dictionary, slot: String, capacity: int) -> Result:
	if not equipped.has(slot):
		return Result.MISSING
	if bag.size() >= capacity:
		return Result.FULL
	bag.append(equipped[slot])
	equipped.erase(slot)
	return Result.OK
