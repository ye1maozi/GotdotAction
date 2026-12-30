extends RefCounted


# Keep the source order. All reached tiers stack, even when the table is unsorted.
static func unlocked(definition: Dictionary, pieces: int) -> Array:
	var result := []
	for tier: Dictionary in definition.get("bonuses", []):
		if pieces >= int(tier.count):
			result.append(tier)
	return result
