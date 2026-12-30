extends RefCounted

const Merchant = preload("res://game/items/merchant.gd")
const Inventory = preload("res://game/items/inventory_actions.gd")
const Stash = preload("res://game/items/stash_actions.gd")
const Training = preload("res://game/core/skill_training.gd")
const StatView = preload("res://game/ui/stat_view.gd")
const StatusView = preload("res://game/ui/hud/status_view.gd")


static func run(player: Player, check: Callable) -> void:
	var counts := [0]
	var counted := func(ok: bool, label: String):
		counts[0] += 1
		check.call(ok, label)
	_sessions(counted)
	_alchemy(counted)
	_quest_completion(counted)
	_combat_rules(counted)
	_world_rules(counted)
	_endgame(counted)
	_skill_triggers(player, counted)
	_skills(counted)
	_storage(counted)
	_status(player, counted)
	_feedback_free(counted)
	print("CHECK Game rules and presentation checks=", counts[0])


static func _skills(check: Callable) -> void:
	var hero := SaveManager.current
	var points := int(hero.skill_points)
	check.call(Training.invest(SaveManager.session, SkillDefs.basic_id(SaveManager.session.class_id()), {}) == Training.Result.INVALID, "Basic skill is fixed")
	check.call(Training.invest(SaveManager.session, "unknown", {}) == Training.Result.INVALID and hero.skill_points == points, "No point loss on invalid skill")


static func _storage(check: Callable) -> void:
	var hero := SaveManager.current
	var state := SaveManager.session.inventory()
	var gold := int(hero.gold)
	var count: int = state.stash.size()
	var price := Stash.page_price(SaveManager.session)
	hero.gold = price - 1
	check.call(Stash.buy_page(SaveManager.session, count, price) == Stash.Result.INSUFFICIENT and hero.gold == price - 1, "Page payment atomic")
	hero.gold = price
	check.call(Stash.buy_page(SaveManager.session, count, price) == Stash.Result.OK and hero.gold == 0, "Buy page without UI")
	check.call(Stash.buy_page(SaveManager.session, count, price) == Stash.Result.CHANGED and state.stash.size() == count + 1, "No double confirmation")
	state.stash.pop_back()

	var rng := RandomNumberGenerator.new()
	rng.seed = 591
	var item := Items.make("sword_1", 1, 5, rng)
	var copy := item.duplicate(true)
	state.stash[0].append(copy)
	state.stash[1].append(item)
	check.call(Stash.page_of(SaveManager.session, item) == 1, "Equal objects on different pages")
	check.call(Stash.move(SaveManager.session, item, 1, false) == Stash.Result.OK and is_same(state.backpack.back(), item), "Withdraw exact instance")
	state.stash[0].pop_back()
	Inventory.toggle_lock(SaveManager.session, item)
	check.call(not Merchant.sell(SaveManager.session, [item]) and Inventory.salvage(SaveManager.session, [item]).is_empty(), "Locked item cannot be consumed")
	Inventory.toggle_lock(SaveManager.session, item)
	check.call(not Merchant.sell(SaveManager.session, [item, item]) and hero.gold == 0, "Reject duplicate sale")
	check.call(Merchant.sell(SaveManager.session, [item]) and hero.gold == Items.sell_price(item), "Sale receipt")
	check.call(not Merchant.sell(SaveManager.session, [item]), "Reject stale sale")
	var bag: Array = state.backpack
	var old_size := bag.size()
	bag.resize(Items.BACKPACK_SIZE)
	check.call(Merchant.buy(SaveManager.session, item, true) == Merchant.Result.FULL and hero.gold == Items.sell_price(item), "Buyback capacity")
	bag.resize(old_size)
	check.call(Merchant.buy(SaveManager.session, item, true) == Merchant.Result.OK and hero.gold == 0, "Buyback cost")
	var mat := Items.salvage_result(item)
	var initial := SaveManager.session.material_count(mat)
	check.call(not Inventory.salvage(SaveManager.session, [item]).is_empty() and Inventory.salvage(SaveManager.session, [item]).is_empty(), "Reject stale salvage")
	check.call(SaveManager.session.material_count(mat) == initial + 1, "Single reward")
	SaveManager.session.add_material(mat, -1)
	hero.gold = gold


static func _status(player: Player, check: Callable) -> void:
	var mob := MonsterDefs.create(&"imp")
	mob.ignite(2, 3.0, 2.0)
	mob.shock(2.0)
	var snapshot := mob.status_list()
	check.call(snapshot.size() == 2 and not snapshot[0].has("color") and not snapshot[0].has("short"), "Status state contains no UI properties")
	var entries := StatusView.format_list(snapshot)
	check.call(entries[0].short == "燃" and entries[0].count == 2 and entries[1].short == "电", "Status presentation")
	check.call(not mob.status_list()[0].has("color"), "Presentation does not mutate actor")
	mob.curse_with(&"amplify", 1.0, 0.3)
	mob.curse_with(&"decrepify", 2.0, 0.2, Vector2.INF, true, 0.75)
	check.call(mob.curse2_left == 1.5 and mob.curse_pow(&"amplify") == 0.3, "Two independent curses")
	mob.curse_with(&"decrepify", 1.0, 0.6)
	check.call(mob.curse2 == &"" and mob.curse_pow(&"decrepify") == 0.6, "No duplicate curse")
	mob.burn_stacks = 0
	mob._tick_elements(1.0)
	check.call(mob.burn_stacks == 0 and mob.curse == &"" and mob.shock_left == 1.0, "Boss cleanse and independent expiry")
	mob.free()
	check.call(player.critical_hit.get_connections().size() == 1 and player.injury.get_connections().size() == 1, "Player feedback attached exactly once")
	var stats := player.stats.display()
	check.call(stats.has("spell_avg") and not stats.has("法术伤害"), "Language-neutral stats")
	var visible := StatView.format_values(stats)
	check.call(visible["法术伤害"] == stats.spell_avg and visible["生命"] == player.stats.life, "HUD stat formatting")
	check.call(StatView.format_values({"life": 0.4, "block": -0.5}, true) == {"格挡率": -0.5}, "Diff display precision")


# Exercise the rules with neither a scene tree nor any feedback listener.
static func _feedback_free(check: Callable) -> void:
	var mob := MonsterDefs.create(&"imp")
	var hero := Player.new()
	hero.stats = StatBlock.new()
	hero.stats.effects["elite_kill_power"] = 2
	mob.elite = true
	hero.on_monster_died(mob)
	check.call(hero.power_mult() > 1.0 and hero.status_list()[0].key == "abyss", "Elite kill buff without VFX")
	hero._tick_buffs(Player.ABYSS_TIME)
	check.call(hero.power_mult() == 1.0, "Elite power expires")
	hero.armor_break_left = 1.0
	hero.mana_shield_left = 2.0
	hero._tick_buffs(1.0)
	check.call(hero.armor_break_left == 0.0 and hero.mana_shield_left == 1.0, "Buff clock without animation")
	Poison.apply(hero, 0.03, 2.0, 4)
	Poison.apply(hero, 0.02, 4.0, 5, Poison.FIRE)
	var poison := hero.get_node(^"Poison") as Poison
	check.call(poison.left == 4.0 and poison.ratio == 0.03 and poison.level == 5, "Friendly DoT refresh")
	check.call(hero.status_list().back().key == "burn", "Burn replaces poison in shared slot")
	mob.shield_hp = 20.0
	check.call(mob.take_damage(10.0, false, Vector2.ZERO) == 0.0 and mob.shield_hp == 10.0, "Shield without overlay")
	mob.free()
	hero.free()


const Rewards = preload("res://game/quests/quest_rewards.gd")


static func _sessions(check: Callable) -> void:
	var callbacks := []
	var data := {"id": "same", "class": "necro", "level": 1, "skill_points": 1, "gold": 500}
	var a := CharacterSession.new(data, {}, func(): callbacks.append("dirty"), func(): callbacks.append("save"))
	var b := CharacterSession.new(data.duplicate(true), {})
	a.journal.set_flag("first")
	a.journal.set_flag("first")
	check.call(callbacks == ["dirty"] and a.hero.progress["0"].quests.flags.first, "First flag and single dirty callback")
	check.call(not b.journal.flags().has("first") and not is_same(a.inventory(), b.inventory()), "Same ID independent sessions")
	var skill := ""
	for id in SkillDefs.active_ids("necro"):
		if not SkillDefs.is_basic(id):
			skill = id
			break
	check.call(Training.invest(a, skill, {}) == Training.Result.OK and a.hero.skill_slots[1] == skill, "Train different class outside active save")
	check.call(b.hero.skill_points == 1 and not b.hero.has("skill_slots"), "Independent ranks")
	Merchant.refresh_stock(a)
	check.call(not a.stock.is_empty() and b.stock.is_empty(), "Independent merchant")
	var it: Dictionary = a.stock.front()
	check.call(Merchant.buy(b, it) == Merchant.Result.MISSING and b.hero.gold == 500, "Reject foreign stock")
	a.inventory().backpack.append(it)
	check.call(Inventory.set_locked(b, [it], true) == 0 and not it.get("locked", false), "Reject foreign item")
	a.journal.set_state(&"queen", "active")
	var receipt := {}
	var pay := Rewards.grant.bind(a, {}, receipt)
	check.call(a.journal.complete(&"queen", pay) and receipt.points == 1, "Quest reward without world")
	check.call(not a.journal.complete(&"queen", pay) and a.hero.skill_points == 1, "Prevent duplicate reward")
	a.journal.set_state(&"gravedigger", "active")
	check.call(a.journal.complete(&"gravedigger", pay) and a.hero.gold == 800 and receipt.xp == 200, "Gold and experience receipt")
	check.call(Items.Stacks.quantity(a.inventory().materials, "rune_ember") == 1 and b.inventory().materials.is_empty(), "Independent reward inventory")
	a.save()
	var n := callbacks.size()
	a.close()
	a.journal.set_flag("stale")
	a.save()
	check.call(callbacks.size() == n and callbacks.back() == "save" and not a.journal.flags().has("stale"), "Closed session cannot dirty or save current character")
	print("CHECK Character sessions and quest rewards")


const Drops = preload("res://game/items/world_drops.gd")
const Sequence = preload("res://game/quests/town_sequence.gd")


static func _combat_rules(check: Callable) -> void:
	var hero := Player.new()
	hero.stats = StatBlock.new()
	hero.stats.effects["kill_heal"] = 1
	hero.life = 10
	var mob := MonsterDefs.create(&"imp")
	hero._on_kill(mob)
	var hp := hero.life
	hero.stats.effects.clear()
	hero._on_kill(mob)
	check.call(hp > 10 and hero.life == hp, "Live equipment trigger removal")
	mob.shield_hp = 30.0
	mob.def = mob.def.duplicate(true)
	mob.def.elem_mult = {"fire": 2.0}
	var hit := Actor.Hit.new("sk:test", hero, "fire", "fire")
	mob.receive_hit(hit, 5, false, Vector2.ZERO)
	check.call(mob.shield_hp == 20.0 and mob.incoming_hit == null, "Element-aware shield hit")
	mob.combat.hit_as("ally:test", mob, 5, false, Vector2.ZERO)
	check.call(mob.shield_hp == 15.0, "Next hit has independent element")
	mob.invulnerable = true
	mob.receive_hit(Actor.Hit.new("sk:pass", hero, "", "", true), 5, false, Vector2.ZERO)
	check.call(mob.shield_hp == 15.0 and mob.incoming_hit == null, "Piercing hit bypasses shield")
	mob.free()
	hero.free()


static func _world_rules(check: Callable) -> void:
	var session := CharacterSession.new({"name": "test", "class": "mage", "gold": 1}, {})
	var hero := Player.new()
	var gold := {"type": "gold", "amount": 9}
	check.call(Drops.collect(session, gold, hero, false) and session.hero.gold == 10, "Drop settlement without scene")
	hero.potions = Player.POTION_MAX
	check.call(not Drops.collect(session, {"type": "potion"}, hero, false), "Full potion stack leaves drop")
	var item := {"unique_id": "test"}
	check.call(Drops.take_item(session, item, true) and session.profile.codex.has("test") and item.locked, "Pickup records discovery")
	check.call(not Drops.take_item(session, item, false), "Duplicate pickup rejected")
	check.call(Drops.quest_key(session, &"gravedigger") == "keys", "Quest key eligible")
	session.journal.add_item("keys")
	check.call(Drops.quest_key(session, &"gravedigger") == "", "Suppress duplicate quest key")
	var fired := []
	var scene := Sequence.new()
	var before := scene.generation
	var from: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ONE]
	scene.gather(&"town", {}, Rect2(), {}, [], from, 1.0, func(): fired.append("end"))
	var callback := scene.finish(&"town", {})
	callback.call()
	check.call(scene.generation > before and not scene.finish(&"town", {}).is_valid() and fired.back() == "end", "Town callback consumed once")
	hero.free()
	print("CHECK Impact, triggers, drops and town sequence")


const Endgame = preload("res://game/core/endgame_rewards.gd")


static func _endgame(check: Callable) -> void:
	var session := CharacterSession.new({"class": "mage", "tier": 1, "tier_open": 1, "skill_points": 0}, {})
	var result := Endgame.clear_tier(session)
	check.call(result.refresh and session.hero.tier_open == 2, "First clear opens next tier")
	var again := Endgame.clear_tier(session)
	check.call(not again.refresh and session.hero.skill_points == Tiers.CLEAR_SKILL, "No repeated tier points")
	var layer := Tiers.ABYSS + 3
	session.hero.tier = layer
	session.hero.tier_open = layer
	var abyss := Endgame.clear_abyss(session, layer, &"dark_god")
	check.call(abyss.advance and session.hero.tier == layer + 1 and session.hero.tier_open == layer + 1, "Advance abyss")
	check.call(abyss.gain > 0 and session.hero.power_free == abyss.gain and session.profile.abyss_records.mage.layer == 3, "Per-session abyss reward and record")
	var repeat := Endgame.clear_abyss(session, layer, &"dark_god")
	check.call(repeat.gain == 0 and session.hero.skill_points == 2 * Tiers.CLEAR_SKILL, "No duplicate milestone reward")
	session.hero.abyss_fail = 4
	session.hero.abyss_chances = 1
	var farm := Endgame.clear_abyss(session, layer, &"dark_god")
	check.call(farm.gain > 0 and session.hero.abyss_chances == 0 and farm.seen == 1, "Farm consumes exactly one chance")
	check.call(Endgame.clear_abyss(session, layer, &"dark_god").gain == 0, "Farm stops when attempts run out")
	session.close()


static func _skill_triggers(hero: Player, check: Callable) -> void:
	var previous := hero.stats.effects
	hero.stats.effects = {"demon_fireball": StatBlock.FULL, "chain_rapid": StatBlock.FULL}
	var fire := hero.skill("fireball")
	for i in 4:
		check.call(fire.trigger(&"fireball_cast") == 0, "Normal fireball before threshold")
	hero.stats.effects.erase("demon_fireball")
	check.call(fire.trigger(&"fireball_cast") == 0, "Unequipped skill modifier does not trigger")
	hero.stats.effects.demon_fireball = StatBlock.FULL
	check.call(fire.trigger(&"fireball_cast") == 1 and fire.trigger(&"fireball_cast") == 0, "Giant fireball resets its counter")
	for i in Player.CHAIN_RAPID_EVERY:
		check.call(hero.chain_rapid_extra() == int(i == Player.CHAIN_RAPID_EVERY - 1), "Chain cadence")
	hero.stats.effects = previous
	var owner := hero.combat.player
	check.call(owner == hero and hero.combat == Combat.of(hero), "Actor inherits world context")
	var other := CharacterSession.new({"class": "necro", "skills": {"bone_spear": 4}, "tier": 1, "tier_clears": [1]}, {})
	var before := StatBlock.compute_for(other, {}, 20)
	check.call(before.cls == "necro" and other.skill_rank("bone_spear") == 4 and other.skill_rank("bone_teeth") == 1, "Inactive class and skills")
	other.journal.set_state(&"sigil", "done")
	var after := StatBlock.compute_for(other, {}, 20)
	check.call(is_equal_approx(float(after.sum.res_all) - float(before.sum.res_all), Quests.RES_PER_SIGIL), "Permanent modifiers use isolated journal")
	check.call(hero.session.class_id() == "mage" and hero.combat.dummy != null, "Live encounter is not replaced by another session")
	other.close()


const Alchemy = preload("res://game/items/alchemy.gd")
const QuestCompletion = preload("res://game/quests/quest_completion.gd")


static func _alchemy(check: Callable) -> void:
	var saves := [0]
	var session := CharacterSession.new({"class": "mage", "level": 30, "gold": 200000}, {},
		Callable(), func(): saves[0] += 1)
	var rng := RandomNumberGenerator.new()
	rng.seed = 616
	var bag: Array = session.inventory().backpack
	var sword := Items.make("sword_1", 0, 12, rng)
	sword.socket_ids.clear()
	Items.refresh(sword, {}, session.class_id())
	bag.append(sword)
	var drill := Alchemy.Order.new("socket", [sword])
	check.call(Alchemy.quote(session, drill).error == &"locked", "Alchemy unlock checked on submit")
	session.journal.set_state(&"notes", "done")
	session.hero.socket_guide = true
	session.add_material("ess_magic", 1)
	var balance := int(session.hero.gold)
	var fake := sword.duplicate(true)
	var before := rng.state
	check.call(Alchemy.execute(session, Alchemy.Order.new("socket", [fake]), rng).error == &"stale_item", "Alchemy checks item identity")
	check.call(session.hero.gold == balance and session.material_count("ess_magic") == 1 and rng.state == before and saves[0] == 0, "Rejected craft changes nothing")
	var drilled := Alchemy.execute(session, drill, rng)
	check.call(drilled.error == &"" and drilled.holes > 0 and drilled.guide_finished and not session.hero.has("socket_guide")
		and session.hero.gold == balance and session.material_count("ess_magic") == 0 and saves[0] == 1, "Free socket guide applies and saves once")
	check.call(Alchemy.execute(session, drill, rng).error != &"" and saves[0] == 1, "Reject repeat drill")

	var spare := Items.make("sword_1", 1, 15, rng)
	bag.append(spare)
	check.call(Alchemy.execute(session, Alchemy.Order.new("salvage", [spare, spare]), rng).error == &"stale_item", "Reject duplicate salvage inputs")
	Inventory.toggle_lock(session, spare)
	check.call(Alchemy.execute(session, Alchemy.Order.new("salvage", [spare]), rng).error == &"stale_item", "Reject locked salvage input")
	Inventory.toggle_lock(session, spare)
	var salvage := Alchemy.execute(session, Alchemy.Order.new("salvage", [spare]), rng)
	check.call(salvage.error == &"" and salvage.yields.ess_magic == 1 and Items.Stacks.index_of(bag, spare) < 0, "Salvage receipt")

	var runes: Array = Items.table("runes")
	var rune_id := String(runes[3].id)
	var rune_target := String(runes[4].id)
	session.add_material(rune_id, 3)
	session.add_material("gem_ruby_1", 4)
	session.add_material("gem_ruby_2", 1)
	var wrong := Alchemy.Order.new("rune", [], rune_id, "gem_ruby_2")
	check.call(Alchemy.execute(session, wrong, rng).error == &"gem" and session.material_count(rune_id) == 3
		and session.material_count("gem_ruby_2") == 1, "Reject wrong rune catalyst grade")
	var rune_result := Alchemy.execute(session, Alchemy.Order.new("rune", [], rune_id, "gem_ruby_1"), rng)
	check.call(rune_result.error == &"" and rune_result.output == rune_target and session.material_count(rune_target) == 1
		and session.material_count(rune_id) == 0 and session.material_count("gem_ruby_1") == 3, "Rune recipe charges exact ingredients")
	var gem_result := Alchemy.execute(session, Alchemy.Order.new("gem", [], "gem_ruby_1"), rng)
	check.call(gem_result.error == &"" and gem_result.output == "gem_ruby_2"
		and session.material_count("gem_ruby_1") == 0 and session.material_count("gem_ruby_2") == 2, "Gem recipe exchanges three for one")

	var rare := Items.make("sword_1", 2, 24, rng, {}, session)
	bag.append(rare)
	session.add_material("ess_rare", 3)
	var reforge := Alchemy.Order.new("reforge", [rare], "", "", -1, true)
	var gold := int(session.hero.gold)
	check.call(Alchemy.execute(session, reforge, rng).error == &"" and session.hero.gold == gold
		and session.material_count("ess_rare") == 2, "Reforge offer waives only gold")
	var enchant := Alchemy.Order.new("enchant", [rare], "", "", 0)
	var cost := Alchemy.price(session, enchant)
	check.call(Alchemy.execute(session, enchant, rng).error == &"" and session.hero.gold == gold - cost
		and session.material_count("ess_rare") == 1, "Enchant charges quote before updating count")
	# An existing affix lock must be honored even if a stale menu submits another index.
	rare.enchant_affix = 0
	check.call(Alchemy.execute(session, Alchemy.Order.new("enchant", [rare], "", "", 1), rng).error == &"affix"
		and session.material_count("ess_rare") == 1, "Reject stale enchant choice")
	var unique := Items.make("gauntlets_2", 3, 65, rng, {"unique_id": "u_sleepless"}, session)
	bag.append(unique)
	session.hero.level = 69
	session.add_material("ess_legend", 2)
	var upgrade := Alchemy.Order.new("upgrade", [unique])
	check.call(int(Alchemy.upgrade_preview(session, upgrade).ilvl) == 70 and int(unique.ilvl) == 65, "Upgrade preview is read only")
	check.call(Alchemy.execute(session, upgrade, rng).error == &"" and int(unique.ilvl) == 70
		and session.material_count("ess_legend") == 0, "Unique upgrade consumes two essences")
	check.call(saves[0] == 7, "Only successful alchemy orders save")
	session.close()


static func _quest_completion(check: Callable) -> void:
	var events := []
	var active := CharacterSession.new({"class": "mage", "level": 1, "gold": 0, "tier": 1}, {},
		Callable(), func(): events.append("save"))
	var flow := QuestCompletion.new(active)
	active.journal.set_state(&"tusk", "active")
	active.journal.add_item("ring")
	check.call(flow.complete(&"tusk").is_empty() and active.hero.gold == 0, "Turn-in checks objectives")
	active.journal.record_boss(&"tusk")
	check.call(flow.request_refresh() and not flow.request_refresh(), "Quest updates coalesce")
	var result := flow.complete(&"tusk")
	check.call(result.get("gold") == 300 and not result.get("tusk_weapon", {}).is_empty(), "Quest receipt contains generated drop")
	check.call(flow.complete(&"tusk").is_empty() and active.hero.gold == 300, "Duplicate quest gives nothing")
	flow.refresh(func(receipt): events.append(receipt.quest), func(): events.append("sync"))
	check.call(not flow.pending and events.slice(-2) == ["sync", "save"], "Quest batch syncs and saves once")
	active.close()
	check.call(not flow.request_refresh() and flow.complete(&"tusk").is_empty(), "Closed quest flow ignores callbacks")
