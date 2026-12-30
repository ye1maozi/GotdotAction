extends RefCounted

# Reduction and vulnerability are fractions. Resistance and steal use percentage points.
static func armor_reduction(armor: float, scale: float, cap: float) -> float:
	return minf(armor / (armor + scale), cap) if armor + scale > 0.0 else 0.0


static func mitigated(amount: float, armor_fraction: float, resist_pct: float) -> float:
	return amount * (1.0 - armor_fraction) * (1.0 - resist_pct / 100.0)


static func incoming(amount: float, multiplier: float, max_life: float, cap: float) -> float:
	var scaled := amount * multiplier
	return minf(scaled, max_life * cap) if cap > 0.0 else scaled


static func leech(life: float, maximum: float, dealt: float, percent: float) -> float:
	return minf(life + dealt * percent / 100.0, maximum)
