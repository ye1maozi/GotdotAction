extends RefCounted


# Requirements are [kind, key, optional count]. A provider returns a count or a flag.
static func matches(requirement: Array, providers: Dictionary) -> bool:
	if requirement.size() < 2:
		return false
	var provider: Callable = providers.get(String(requirement[0]), Callable())
	if not provider.is_valid():
		return false
	var current: Variant = provider.call(requirement[1])
	if current is bool:
		return current
	return int(current) >= (int(requirement[2]) if requirement.size() > 2 else 1)


static func satisfied(requirements: Array, predicate: Callable) -> bool:
	for requirement: Array in requirements:
		if not predicate.call(requirement):
			return false
	return not requirements.is_empty()


static func collect_once(items: Dictionary, key: String, token: Variant) -> bool:
	var list: Array = items.get_or_add(key, [])
	if list.has(token):
		return false
	list.append(token)
	return true
