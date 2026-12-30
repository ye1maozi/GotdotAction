extends RefCounted

const Inventory = preload("res://game/items/inventory_actions.gd")

const RECIPES := [
	{"id": "salvage", "name": "分解", "desc": "把不要的装备分解成精华。可以一次选多件，上锁的装备不会出现。", "slots": 4, "cost": 0},
	{"id": "rune", "name": "符文合成", "desc": "3 个同样的符文合成 1 个高一级的符文。锋、迅、噬还要 1 颗碎裂宝石；怒、运、王还要 1 颗完美宝石和 1 个传奇精华。", "slots": 3, "cost": 2.0},
	{"id": "gem", "name": "宝石升级", "desc": "3 颗同样的宝石合成 1 颗高一级的宝石。", "slots": 3, "cost": 1.0},
	{"id": "socket", "name": "打孔", "desc": "给没有孔的白装或绿装打孔，孔数随机，不超过该部位的上限。需要 1 个魔法精华。", "slots": 1, "cost": 7.0},
	{"id": "reforge", "name": "重铸", "desc": "重新随机稀有装备的全部词缀，保留底材和物品等级。需要 1 个稀有精华。", "slots": 1, "cost": 5.0},
	{"id": "enchant", "name": "附魔", "desc": "只重洗装备的一条词缀。第一次选定一条之后，只能附魔这一条；每次费用翻倍。暗金和套装不能附魔。", "slots": 1, "cost": 3.5},
	{"id": "upgrade", "name": "暗金套装升级", "desc": "把背包里的一件暗金或套装件升到你现在的等级：属性跟着变强，原来掷得好不好不变，需求等级变成你现在的等级。暗金要 2 个传奇精华，套装件要 1 个。", "slots": 1, "cost": 15.0},
]
const UNLOCKED_BEFORE_QUEST := ["salvage", "rune"]
const SALVAGE_MAX := 8

class Order:
	var recipe: Dictionary
	var items: Array
	var material: String
	var gem: String
	var affix: int
	var waive_gold: bool

	func _init(recipe_id: String, selection: Array, material_id := "", gem_id := "", affix_index := -1, waived := false) -> void:
		for candidate: Dictionary in RECIPES:
			if candidate.id == recipe_id:
				recipe = candidate
				break
		items = selection
		material = material_id
		gem = gem_id
		affix = affix_index
		waive_gold = waived

	func item() -> Dictionary:
		return items.front() if not items.is_empty() else {}


static func unlocked(session: CharacterSession, id: String) -> bool:
	return id in UNLOCKED_BEFORE_QUEST or session.journal.state(&"notes") == "done"


static func item_eligible(id: String, item: Dictionary, level: int) -> bool:
	var quality := int(item.get("quality", -1))
	if quality < 0 or item.has("kind"):
		return false
	match id:
		"salvage":
			return not item.get("locked", false)
		"socket":
			return quality <= 1 and int(item.get("sockets", 0)) == 0 and Items.max_sockets(item) > 0
		"reforge":
			return quality == 2
		"enchant":
			return quality in [1, 2] and not item.get("rolls", []).is_empty()
		"upgrade":
			return Items.upgrade_target(item, level) > 0
	return false


static func essence(order: Order) -> String:
	match order.recipe.get("id", ""):
		"socket": return "ess_magic"
		"reforge": return "ess_rare"
		"enchant":
			if not order.item().is_empty():
				return "ess_rare" if int(order.item().quality) == 2 else "ess_magic"
		"upgrade": return "ess_legend"
	return ""


static func essence_count(order: Order) -> int:
	return 2 if order.recipe.get("id") == "upgrade" and int(order.item().get("quality", 0)) == 3 else 1


static func _socket_guide(session: CharacterSession, order: Order) -> bool:
	return order.recipe.get("id") == "socket" and session.hero.get("socket_guide", false)


static func price(session: CharacterSession, order: Order) -> int:
	if order.recipe.is_empty() or _socket_guide(session, order):
		return 0
	var id: String = order.recipe.id
	if order.waive_gold and id in ["reforge", "enchant"]:
		return 0
	var base := Progression.price(float(order.recipe.cost), int(session.hero.get("level", 1))) if float(order.recipe.cost) > 0.0 else 0
	return Items.enchant_cost(order.item(), base) if id == "enchant" and not order.item().is_empty() else base


static func upgrade_preview(session: CharacterSession, order: Order) -> Dictionary:
	if order.item().is_empty():
		return {}
	var to := Items.upgrade_target(order.item(), int(session.hero.get("level", 1)))
	if to <= 0:
		return {}
	var copy := order.item().duplicate(true)
	Items.upgrade_special(copy, to, session)
	return copy


# Validate against live inventory. A rejected order consumes neither resources nor RNG.
static func quote(session: CharacterSession, order: Order) -> Dictionary:
	if session.closed or session.hero.is_empty() or order.recipe.is_empty():
		return {"error": &"unavailable"}
	var id: String = order.recipe.id
	if not unlocked(session, id):
		return {"error": &"locked"}
	var material_recipe := id in ["rune", "gem"]
	if (material_recipe and order.material == "") or (not material_recipe and order.items.is_empty()):
		return {"error": &"missing_selection"}
	if not material_recipe:
		var limit := SALVAGE_MAX if id == "salvage" else 1
		if order.items.size() > limit or Items.Stacks.selection_indices(session.inventory().backpack, order.items).is_empty():
			return {"error": &"stale_item"}
		for item: Dictionary in order.items:
			if not item_eligible(id, item, int(session.hero.get("level", 1))):
				return {"error": &"at_level" if id == "upgrade" else &"stale_item"}
	var cost := price(session, order)
	var gold := int(session.hero.get("gold", 0))
	if gold < cost:
		return {"error": &"gold", "shortfall": cost - gold}
	var materials := {}
	var essence_id := essence(order)
	if essence_id != "":
		var count := essence_count(order)
		if session.material_count(essence_id) < count:
			return {"error": &"essence", "material": essence_id, "count": count}
		materials[essence_id] = count
	var output := ""
	var index := -1
	match id:
		"rune", "gem":
			var recipe := Items.rune_recipe(order.material) if id == "rune" else {}
			if id == "rune" and not recipe.is_empty():
				output = recipe.target
			elif id == "gem" and Items.material_kind(order.material) == "gem" and not Items.material_def(order.material).is_empty():
				output = Items.gem_next(order.material)
			if output == "":
				return {"error": &"unavailable"}
			if session.material_count(order.material) < 3:
				return {"error": &"stack", "material": order.material}
			materials[order.material] = 3
			var grade := int(recipe.get("gem_grade", 0))
			if grade > 0:
				var def := Items.material_def(order.gem)
				if Items.material_kind(order.gem) != "gem" or int(def.get("grade", 0)) != grade or session.material_count(order.gem) < 1:
					return {"error": &"gem", "grade": grade}
				materials[order.gem] = 1
			if recipe.get("legend", false):
				if session.material_count("ess_legend") < 1:
					return {"error": &"essence", "material": "ess_legend", "count": 1}
				materials["ess_legend"] = 1
		"enchant":
			var locked := int(order.item().get("enchant_affix", -1))
			index = order.affix if order.affix >= 0 else locked
			if index < 0 or index >= order.item().rolls.size() or (locked >= 0 and locked != index):
				return {"error": &"affix"}
	return {"error": &"", "cost": cost, "materials": materials, "output": output, "index": index}


static func execute(session: CharacterSession, order: Order, rng: RandomNumberGenerator) -> Dictionary:
	var offer := quote(session, order)
	if offer.error != &"":
		return offer
	var id: String = order.recipe.id
	var item := order.item()
	var result := {"error": &""}
	match id:
		"salvage":
			var yields := Inventory.salvage(session, order.items)
			if yields.is_empty():
				return {"error": &"stale_item"}
			result.yields = yields
		"rune", "gem":
			result.output = offer.output
		"socket":
			result.holes = Items.drill(item, rng, session)
			result.guide_finished = _socket_guide(session, order)
			if result.guide_finished:
				session.hero.erase("socket_guide")
		"reforge":
			result.rolls = Items.reforge(item, rng, session)
		"enchant":
			result.rolls = Items.enchant(item, offer.index, rng, session)
		"upgrade":
			result.before = item.duplicate(true)
			Items.upgrade_special(item, Items.upgrade_target(item, int(session.hero.get("level", 1))), session)
	for material: String in offer.materials:
		session.add_material(material, -int(offer.materials[material]))
	if offer.output != "":
		session.add_material(offer.output, 1)
	session.hero.gold = int(session.hero.get("gold", 0)) - int(offer.cost)
	result.item = item
	session.save()
	return result
