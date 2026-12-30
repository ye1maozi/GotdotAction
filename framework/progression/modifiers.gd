extends RefCounted

# Caller owns the accumulators. Never mutate source tables or change iteration order.
static func add(totals: Dictionary, key: String, value: float) -> void:
	totals[key] = float(totals.get(key, 0.0)) + value


static func merge(totals: Dictionary, source: Dictionary) -> void:
	for key in source:
		add(totals, key, float(source[key]))


static func strongest(levels: Dictionary, key: String, level: int) -> void:
	levels[key] = maxi(int(levels.get(key, 0)), level)


static func scaled(base: float, flat: float, percent: float) -> float:
	return (base + flat) * (1.0 + percent / 100.0)
