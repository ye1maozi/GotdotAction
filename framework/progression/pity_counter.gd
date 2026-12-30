extends RefCounted


# One counter per reward category. A failed grant leaves the counter ready to retry.
static func advance(counters: Dictionary, thresholds: Dictionary, categories: Array,
		received: Callable, eligible: Callable, grant: Callable) -> void:
	for key in categories:
		if received.call(key):
			counters[key] = 0
			continue
		if not eligible.call(key):
			continue
		var count := int(counters.get(key, 0)) + 1
		counters[key] = count
		if count >= int(thresholds.get(key, 999)) and grant.call(key):
			counters[key] = 0
