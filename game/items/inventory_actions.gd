extends RefCounted


static func toggle_lock(session: CharacterSession, item: Dictionary) -> void:
	set_locked(session, [item], not item.get("locked", false))


static func set_locked(session: CharacterSession, items: Array, locked: bool) -> int:
	var state := session.inventory()
	var owned: Array = state.backpack + state.equipped.values() + state.merc.values()
	for page in state.stash:
		owned.append_array(page)
	if Items.Stacks.selection_indices(owned, items).is_empty():
		return 0
	var count := 0
	for item in items:
		if bool(item.get("locked", false)) != locked:
			item.locked = locked
			count += 1
	if count > 0:
		session.mark_dirty()
	return count


static func sort_bag(session: CharacterSession) -> void:
	Items.sort_items(session.inventory().backpack)
	session.mark_dirty()


static func lock_best(session: CharacterSession) -> int:
	var count := Items.lock_best_copies(session.inventory())
	if count > 0:
		session.mark_dirty()
	return count


static func socket(session: CharacterSession, item: Dictionary, material: String) -> bool:
	var state := session.inventory()
	var owned := Items.Stacks.index_of(state.backpack, item) >= 0 \
		or Items.Stacks.index_of(state.equipped.values(), item) >= 0 \
		or Items.Stacks.index_of(state.merc.values(), item) >= 0
	if not owned:
		return false
	if Items.material_kind(material) not in ["rune", "gem"] or not Items.socket(item, material, state, session.class_id()):
		return false
	session.save()
	return true


static func salvage_yield(items: Array, times := 1) -> Dictionary:
	var out := {}
	for item in items:
		var id := Items.salvage_result(item)
		out[id] = int(out.get(id, 0)) + times
	return out


# Revalidate confirmation dialogs against the live bag. Remove in reverse order
# so no index shifts and no stale selection can duplicate a reward.
static func salvage(session: CharacterSession, items: Array, times := 1) -> Dictionary:
	if times <= 0 or items.is_empty():
		return {}
	var bag: Array = session.inventory().backpack
	var indices := Items.Stacks.selection_indices(bag, items)
	if indices.is_empty() or items.any(func(item): return item.get("locked", false)):
		return {}
	var result := salvage_yield(items, times)
	indices.sort()
	indices.reverse()
	for index in indices:
		bag.remove_at(index)
	for id in result:
		Items.add_material(id, int(result[id]), session.inventory().materials)
	session.mark_dirty()
	return result
