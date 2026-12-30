extends RefCounted

const MAX_PAGES := 6
const PAGE_UNITS := 60.0
enum Result { OK, FULL, MISSING, INSUFFICIENT, CHANGED }


static func page_of(session: CharacterSession, item: Dictionary) -> int:
	var pages: Array = session.inventory().stash
	for i in pages.size():
		if Items.Stacks.index_of(pages[i], item) >= 0:
			return i
	return -1


static func contains(session: CharacterSession, item: Dictionary, stored: bool) -> bool:
	return page_of(session, item) >= 0 if stored else Items.Stacks.index_of(session.inventory().backpack, item) >= 0


static func move(session: CharacterSession, item: Dictionary, page: int, deposit: bool) -> Result:
	var state := session.inventory()
	if page < 0 or page >= state.stash.size():
		return Result.MISSING
	var source: Array = state.backpack if deposit else state.stash[page]
	var target: Array = state.stash[page] if deposit else state.backpack
	var capacity := Items.STASH_PAGE if deposit else Items.BACKPACK_SIZE
	if target.size() >= capacity:
		return Result.FULL
	if not Items.Stacks.transfer(item, source, target, capacity):
		return Result.MISSING
	session.mark_dirty()
	return Result.OK


static func move_material(session: CharacterSession, item: Dictionary, source: Array, target: Array) -> bool:
	var state := session.inventory()
	var deposit := is_same(source, state.materials) and is_same(target, state.stash_mats)
	var withdraw := is_same(source, state.stash_mats) and is_same(target, state.materials)
	if not (deposit or withdraw) or not Items.Stacks.transfer_stack(item, source, target):
		return false
	session.mark_dirty()
	return true


static func store_all(session: CharacterSession) -> bool:
	var state := session.inventory()
	if state.materials.is_empty():
		return false
	for item in state.materials.duplicate():
		Items.Stacks.transfer_stack(item, state.materials, state.stash_mats)
	session.mark_dirty()
	return true


static func sort_pages(session: CharacterSession) -> Result:
	var pages: Array = session.inventory().stash
	var all := []
	for page in pages:
		all.append_array(page)
	if all.is_empty():
		return Result.MISSING
	if all.size() > pages.size() * Items.STASH_PAGE:
		return Result.FULL
	Items.sort_items(all)
	for i in pages.size():
		pages[i].assign(all.slice(i * Items.STASH_PAGE, (i + 1) * Items.STASH_PAGE))
	session.mark_dirty()
	return Result.OK


static func page_price(session: CharacterSession) -> int:
	return Progression.price(PAGE_UNITS, int(session.hero.get("level", 1)))


static func buy_page(session: CharacterSession, expected_pages: int, quoted_price: int) -> Result:
	var pages: Array = session.inventory().stash
	if pages.size() >= MAX_PAGES:
		return Result.FULL
	if pages.size() != expected_pages or page_price(session) != quoted_price:
		return Result.CHANGED
	var gold := int(session.hero.get("gold", 0))
	if gold < quoted_price:
		return Result.INSUFFICIENT
	session.hero.gold = gold - quoted_price
	pages.append([])
	session.mark_dirty()
	return Result.OK
