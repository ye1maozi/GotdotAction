extends RefCounted


static func quantity(stacks: Array, id: String) -> int:
	for stack in stacks:
		if stack.id == id:
			return int(stack.count)
	return 0


static func change(stacks: Array, id: String, delta: int, create: Callable) -> void:
	for stack in stacks:
		if stack.id == id:
			stack.count = int(stack.count) + delta
			if int(stack.count) <= 0:
				stacks.erase(stack)
			return
	if delta > 0:
		stacks.append(create.call(id, delta))
		stacks.sort_custom(func(a, b): return String(a.id) < String(b.id))


static func restore(counts: Dictionary, known: Callable, create: Callable) -> Array:
	var stacks := []
	for id in counts:
		if int(counts[id]) > 0 and known.call(String(id)):
			stacks.append(create.call(String(id), int(counts[id])))
	return stacks


static func serialize(stacks: Array) -> Dictionary:
	var result := {}
	for stack in stacks:
		if int(stack.count) > 0:
			result[String(stack.id)] = int(stack.count)
	return result


# Two independent items may have equal dictionaries. Move the selected instance.
static func index_of(items: Array, item: Dictionary) -> int:
	for i in items.size():
		if is_same(items[i], item):
			return i
	return -1


# An empty result means an invalid, duplicate or empty selection.
static func selection_indices(items: Array, selected: Array) -> Array[int]:
	var indices: Array[int] = []
	for item in selected:
		var index := index_of(items, item)
		if index < 0 or index in indices:
			return []
		indices.append(index)
	return indices


static func transfer(item: Dictionary, source: Array, destination: Array, capacity: int) -> bool:
	if is_same(source, destination) or destination.size() >= capacity:
		return false
	var index := index_of(source, item)
	if index < 0:
		return false
	source.remove_at(index)
	destination.append(item)
	return true


static func transfer_stack(stack: Dictionary, source: Array, destination: Array) -> bool:
	if is_same(source, destination):
		return false
	for i in source.size():
		if not is_same(source[i], stack):
			continue
		source.remove_at(i)
		for other in destination:
			if other.id == stack.id:
				other.count = int(other.count) + int(stack.count)
				return true
		destination.append(stack)
		return true
	return false
