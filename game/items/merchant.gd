extends RefCounted

const POTION_UNITS := 2.0
const ITEM_UNITS := 8.0
const SOCKET_UNITS := 4.0
const POTION_MAX := Player.POTION_MAX
const BUYBACK_MAX := 10
enum Result { OK, FULL, INSUFFICIENT, MISSING }

const STOCK_SIZE := 9
const SOCKET_SLOTS := ["weapon", "offhand", "helm", "armor"]


static func refresh_stock(session: CharacterSession) -> void:
	session.stock = []
	var rng := RandomNumberGenerator.new()

	var lv := int(session.hero.get("level", 1)) if not session.hero.is_empty() else 1
	for i in STOCK_SIZE:
		var slot: String = SOCKET_SLOTS[i % SOCKET_SLOTS.size()] if i % 2 == 0 else ""
		var id := Items.pick_base(lv, rng, slot, true, ClassDefs.id_of(session.hero))
		if id == "":
			continue
		var it := Items.make(id, 0, maxi(lv + rng.randi_range(-1, 2), 1), rng, {}, session)
		var max_s := Items.max_sockets(it)
		var n := rng.randi_range(0, max_s) if max_s > 0 else 0
		it.socket_ids = []
		for k in n:
			it.socket_ids.append("")
		it.new = false
		Items.refresh(it, null, session.class_id())
		it.price = discounted(session, Progression.price(ITEM_UNITS + SOCKET_UNITS * n, int(it.ilvl)))
		session.stock.append(it)

	if session.journal.state(&"gravedigger") == "done" and not session.stock.any( func(x): return Items.slot_of(x) == "weapon" and (x.socket_ids as Array).size() == 2):
		for k in 20:
			var id := Items.pick_base(lv, rng, "weapon", true, ClassDefs.id_of(session.hero))
			if id == "":
				break
			var w := Items.make(id, 0, lv, rng, {}, session)
			if Items.max_sockets(w) < 2:
				continue
			w.socket_ids = ["", ""]
			w.new = false
			Items.refresh(w, null, session.class_id())
			w.price = discounted(session, Progression.price(6.0, int(w.ilvl)))
			session.stock.push_front(w)
			break


static func discounted(session: CharacterSession, price: int) -> int:
	return roundi(price * (1.0 - session.discount() / 100.0))


static func potion_price(session: CharacterSession) -> int:
	return discounted(session, Progression.price(POTION_UNITS, int(session.hero.get("level", 1))))


static func bulk_list(state: Dictionary, quality: int) -> Array:
	return state.backpack.filter(func(item):
		return not item.has("kind") and not item.get("locked", false) and (quality < 0 or int(item.get("quality", 0)) == quality))


static func sell(session: CharacterSession, items: Array) -> bool:
	var state := session.inventory()
	var indices := Items.Stacks.selection_indices(state.backpack, items)
	if indices.is_empty() or items.any(func(item): return item.get("locked", false) or item.has("kind")):
		return false
	var total := 0
	for item in items:
		total += Items.sell_price(item)
	indices.sort()
	indices.reverse()
	for index in indices:
		state.backpack.remove_at(index)
	for item in items:
		state.buyback.push_front(item)
	if state.buyback.size() > BUYBACK_MAX:
		state.buyback.resize(BUYBACK_MAX)
	session.hero.gold = int(session.hero.get("gold", 0)) + total
	session.mark_dirty()
	return true


static func buy(session: CharacterSession, item: Dictionary, buyback := false) -> Result:
	var state := session.inventory()
	var source: Array = state.buyback if buyback else session.stock
	var index := Items.Stacks.index_of(source, item)
	if index < 0:
		return Result.MISSING
	if state.backpack.size() >= Items.BACKPACK_SIZE:
		return Result.FULL
	var price := Items.sell_price(item) if buyback else int(item.price)
	var gold := int(session.hero.get("gold", 0))
	if gold < price:
		return Result.INSUFFICIENT
	var purchased := item if buyback else item.duplicate(true)
	purchased.erase("price")
	source.remove_at(index)
	state.backpack.append(purchased)
	session.hero.gold = gold - price
	session.mark_dirty()
	return Result.OK


# In a live level the actor may have used a potion since the last save.
static func buy_potions(session: CharacterSession, requested: int, current: int) -> int:
	var price := potion_price(session)
	var gold := int(session.hero.get("gold", 0))
	var count := mini(requested, POTION_MAX - current)
	if price > 0:
		count = mini(count, gold / price)
	if count <= 0:
		return 0
	session.hero.gold = gold - count * price
	session.hero.potions = current + count
	session.mark_dirty()
	return count
