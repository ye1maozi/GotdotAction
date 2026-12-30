extends RefCounted

const Rewards = preload("res://game/quests/quest_rewards.gd")
const Merchant = preload("res://game/items/merchant.gd")

var pending := false
var _updating := false
var _session: CharacterSession


func _init(active: CharacterSession) -> void:
	_session = active


# A burst of journal events schedules one refresh on the owning scene.
func request_refresh() -> bool:
	if pending or _updating or _session.closed:
		return false
	pending = true
	return true


func cancel_refresh() -> void:
	pending = false


func refresh(on_completed: Callable, synchronize: Callable) -> void:
	pending = false
	if _updating or _session.closed or _session.hero.is_empty():
		return
	_updating = true
	for i in QuestDefs.ORDER.size() + QuestDefs.SIDES.size():
		_session.quests.auto_accept()
		var ready := _session.quests.auto_completable()
		if ready.is_empty():
			break
		var receipt := complete(ready[0])
		if receipt.is_empty():
			break
		on_completed.call(receipt)
	_session.quests.auto_open_acts()
	synchronize.call()
	_updating = false
	_session.save()


func complete(id: StringName) -> Dictionary:
	var quests := _session.quests
	if _session.closed or quests.state(id) != "active" or not quests.objective_met(id):
		return {}
	var def := quests.def(id)
	var reward: Dictionary = def.get("reward", {})
	var receipt := {}
	if not _session.journal.complete(id, Rewards.grant.bind(_session, reward, receipt)):
		return {}

	var level := int(_session.hero.get("level", 1))
	var rng := Items.rng()
	receipt.quest = id
	receipt.reward = reward
	receipt.side = quests.is_side(id)
	receipt.title = String(def.title)
	receipt.done_toast = String(def.get("done_toast", ""))
	receipt.refresh_stats = receipt.leveled or reward.has("life") or reward.has("res") or id == &"sigil"
	if id == &"tusk":
		receipt.tusk_weapon = _session.loot.make_item(5, "gamble", 0.0, rng, 1, "weapon")
	if reward.has("weapon"):
		receipt.weapon = _session.loot.make_item(level, "gamble", 0.0, rng, 1, "weapon")
	if reward.has("unique"):
		var unique := Items.unique(String(reward.unique))
		if not unique.is_empty():
			receipt.unique = Items.make(String(unique.base), 3, maxi(int(unique.req_level), level), rng,
				{"unique_id": unique.id}, _session)
			receipt.unique_name = unique.name
	if id in [&"apprentice", &"last_cargo", &"stand_in", &"lost_watchers", &"gravedigger"]:
		Merchant.refresh_stock(_session)
	return receipt
