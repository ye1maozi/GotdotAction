extends RefCounted

# Filter once per roll. Keep table order and consume value rolls immediately
# after the chosen entry, so a saved seed still produces the same equipment.
static func roll(entries: Array, tags: Array, wanted: int, limits: Dictionary,
		eligible: Callable, values: Callable, rng: RandomNumberGenerator,
		excluded: Dictionary = {}) -> Array:
	var pool := []
	for entry: Dictionary in entries:
		if int(limits.get(entry.kind, 0)) <= 0 or excluded.has(entry.group):
			continue
		for tag in entry.tags_allow:
			if tag in tags:
				if eligible.call(entry):
					pool.append(entry)
				break

	var remaining := limits.duplicate()
	var result := []
	for i in wanted:
		var total := 0
		for entry in pool:
			total += int(entry.weight)
		if total <= 0:
			break
		var ticket := rng.randi_range(1, total)
		var selected: Dictionary
		for entry in pool:
			ticket -= int(entry.weight)
			if ticket <= 0:
				selected = entry
				break
		result.append({"id": selected.id, "values": values.call(selected, rng)})
		remaining[selected.kind] -= 1
		for j in range(pool.size() - 1, -1, -1):
			var entry: Dictionary = pool[j]
			if entry.group == selected.group or remaining[entry.kind] <= 0:
				pool.remove_at(j)
	return result
