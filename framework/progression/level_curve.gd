extends RefCounted


static func interpolate(pts: Array, level: int) -> float:
	for i in range(1, pts.size()):
		if level <= int(pts[i][0]):
			var a: Array = pts[i - 1]
			var b: Array = pts[i]
			return lerpf(float(a[1]), float(b[1]), clampf(float(level - int(a[0])) / float(int(b[0]) - int(a[0])), 0.0, 1.0))
	return float(pts[-1][1])


static func grant(c: Dictionary, amount: int, max_level: int, threshold: Callable) -> int:
	var lv := int(c.get("level", 1))
	if lv >= max_level:
		return 0
	var e := int(c.get("exp", 0)) + amount
	var ups := 0
	while lv < max_level:
		var cost := int(threshold.call(lv))
		if cost <= 0 or e < cost:
			break
		e -= cost
		lv += 1
		ups += 1
	c.level = lv
	c.exp = e if lv < max_level else 0
	return ups
