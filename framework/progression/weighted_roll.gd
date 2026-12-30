extends RefCounted


static func pick(entries: Array, rng: RandomNumberGenerator) -> String:
	if entries.is_empty():
		return ""
	var total := 0
	for e in entries:
		total += int(e[1])
	var r := rng.randi_range(1, maxi(total, 1))
	for e in entries:
		r -= int(e[1])
		if r <= 0:
			return String(e[0])
	return String(entries[0][0])


# Preserve floating weights and one randf draw for continuous distributions.
static func pick_index(weights: Array, rng: RandomNumberGenerator) -> int:
	var total := 0.0
	for weight in weights:
		total += float(weight)
	if total <= 0.0:
		return -1
	var ticket := rng.randf() * total
	for i in weights.size():
		ticket -= float(weights[i])
		if ticket < 0.0:
			return i
	return weights.size() - 1
