extends RefCounted


# auto records once-off placement, so clearing a learned skill leaves its slot empty.
static func sync(s: Array, auto: Array, basic: String, active_ids: Array, fill_order: Array,
		is_basic: Callable, is_passive: Callable, owns: Callable, level_of: Callable) -> bool:
	var changed := false
	var k0 := String(s[0])
	if k0 != basic and (k0 == "" or is_basic.call(k0) or is_passive.call(k0) or not owns.call(k0) or int(level_of.call(k0)) <= 0):
		s[0] = basic
		auto.erase(k0)
		changed = true
	for i in range(1, s.size()):
		var k := String(s[i])
		if k != "" and (is_basic.call(k) or is_passive.call(k) or not owns.call(k) or int(level_of.call(k)) <= 0):
			s[i] = ""
			auto.erase(k)
			changed = true
	for k in active_ids:
		if is_basic.call(k):
			continue
		if int(level_of.call(k)) <= 0:
			auto.erase(k)
			continue
		if k in auto or s.has(k):
			continue
		auto.append(k)
		for i in fill_order:
			if String(s[i]) == "":
				s[i] = k
				break
		changed = true
	return changed


static func swap(s: Array, slot: int, old: int, id: String, basic: String, is_basic: Callable) -> void:
	var here := String(s[slot])
	if old == 0:
		s[0] = basic if here == "" or is_basic.call(here) else here
	elif old > 0:
		s[old] = "" if is_basic.call(here) else here
	s[slot] = id
