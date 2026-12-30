extends RefCounted


# The state dictionary is owned by the caller and may also contain non-quest keys.
static func completed_prefix(order: Array, states: Dictionary) -> int:
	var completed := 0
	for id in order:
		if states.get(String(id), "") != "done":
			break
		completed += 1
	return completed


static func side_available(definition: Dictionary, completed: int) -> bool:
	return definition.get("kind", "") == "side" and completed >= int(definition.get("requires", 0))


static func open_list(current: StringName, sides: Array, definitions: Dictionary,
		states: Dictionary, completed: int) -> Array[StringName]:
	var result: Array[StringName] = []
	if current != &"":
		result.append(current)
	for id in sides:
		var status := String(states.get(String(id), ""))
		if status == "done":
			continue
		if status == "active" or side_available(definitions.get(id, {}), completed):
			result.append(id)
	return result


static func matches_state(status: String, required: String, id: StringName, met: Callable) -> bool:
	if required == "met":
		return status == "active" and met.call(id)
	return status == required
