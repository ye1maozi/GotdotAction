extends RefCounted

enum Result { OK, INVALID, EMPTY, MAXED }


static func invest(ranks: Dictionary, id: String, available: int, limit: int) -> Result:
	if id.is_empty():
		return Result.INVALID
	if available <= 0:
		return Result.EMPTY
	var current := int(ranks.get(id, 0))
	if current >= limit:
		return Result.MAXED
	ranks[id] = current + 1
	return Result.OK


static func refund(ranks: Dictionary) -> int:
	var total := 0
	for id in ranks:
		total += int(ranks[id])
	ranks.clear()
	return total
