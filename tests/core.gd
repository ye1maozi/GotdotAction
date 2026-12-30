extends SceneTree

const Body = preload("res://framework/combat/combat_body.gd")
const Pool = preload("res://framework/progression/affix_pool.gd")
const Stacks = preload("res://framework/progression/item_stacks.gd")
const Pity = preload("res://framework/progression/pity_counter.gd")
const Progress = preload("res://framework/quests/quest_progress.gd")

const Gate = preload("res://framework/combat/trigger_gate.gd")
const Timed = preload("res://framework/combat/timed_stacks.gd")
const Damage = preload("res://framework/combat/damage_rules.gd")
const Mods = preload("res://framework/progression/modifiers.gd")
const Loadout = preload("res://framework/progression/loadout.gd")
const Points = preload("res://framework/progression/point_allocation.gd")

var failures := 0
var checks := 0


func _initialize() -> void:
	_test_body()
	_test_impact()
	_test_triggers()
	_test_effects()
	_test_slots()
	_test_executor()
	_test_journal()
	_test_scaling()
	_test_loadout()
	_test_points()
	_test_inventory()
	_test_rewards()
	_test_progress()
	if failures == 0:
		print("CORE_PASS checks=", checks)
	quit(0 if failures == 0 else 1)


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		push_error(label)
		failures += 1


func _test_body() -> void:
	var body := Body.new()
	var hits := []
	body.damaged.connect(func(amount): hits.append([amount, body.life, body.dead]))
	body.apply_slow(0.5, 0.5)
	body.apply_slow(0.25, 1.0)
	body.apply_vulnerable(0.5, 0.5)
	body.hit_cap = 0.2
	check(body.take_damage(20, true, Vector2.LEFT) == 20 and body.life == 80, "Cap after vulnerability")
	body.hit_cap = 0
	check(body.take_damage(10, false, Vector2.LEFT) == 15 and body.life == 65, "Vulnerability")
	body.knockback_resist = 0.5
	body.knockback(Vector2.RIGHT, 10)
	check(is_equal_approx(body.knock_speed(), 60), "Knockback resistance")
	body._advance_motion(0.6, Body.KNOCK_DAMP)
	check(body.slow_factor() == 0.5 and not body.is_vulnerable(), "Independent expiration")
	body._advance_motion(0.5, Body.KNOCK_DAMP)
	check(not body.is_slowed() and body.knock_speed() == 0, "Motion decay")
	body.invulnerable = true
	check(body.take_damage(100, false, Vector2.ZERO) == 0 and hits.size() == 2, "Invulnerability")
	body.invulnerable = false
	body.take_damage(70, false, Vector2.ZERO)
	check(hits.back() == [70.0, -5.0, false] and body.dead and body.life == 0, "Hit event precedes death")
	check(body.take_damage(10, false, Vector2.ZERO) == 0 and hits.size() == 3, "Dead units ignore damage")
	body.free()


func _test_inventory() -> void:
	var create := func(id, count): return {"id": id, "name": "same", "count": count}
	var source := Stacks.restore({"b": 2, "x": 3}, func(id): return id != "x", create)
	var target := [create.call("a", 1)]
	check(Stacks.transfer_stack(source[0], source, target) and source.is_empty(), "Transfer")
	check(Stacks.serialize(target) == {"a": 1, "b": 2}, "Use stable IDs")
	Stacks.change(source, "b", 2, create)
	Stacks.transfer_stack(source[0], source, target)
	check(Stacks.quantity(target, "b") == 4, "Merge counts")
	Stacks.change(target, "b", -4, create)
	check(target.size() == 1, "Empty stack removed")
	var items := [{"id": 1}, {"id": 1}]
	var selected: Dictionary = items[1]
	check(not Stacks.transfer(selected, items, target, 1) and items.size() == 2, "Full stash")
	check(Stacks.transfer(selected, items, target, 2) and is_same(target[1], selected) and not is_same(items[0], selected), "Instance identity")
	check(not Stacks.transfer(selected, items, target, 3), "Prevent double transfer")


func _test_rewards() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 710
	var entries := []
	for i in 6:
		entries.append({"id": i, "kind": "one" if i < 4 else "two", "group": i / 2,
			"weight": 1, "tags_allow": ["blade"]})
	var all := func(_entry): return true
	var values := func(entry, _rng): return [entry.id]
	var rolls := Pool.roll(entries, ["blade"], 6, {"one": 2, "two": 1}, all, values, rng)
	check(rolls.size() == 3 and rolls[0].id / 2 != rolls[1].id / 2 and rolls[0].id / 2 != rolls[2].id / 2 and rolls[1].id / 2 != rolls[2].id / 2, "No duplicate groups")
	check(Pool.roll(entries, ["blade"], 6, {"one": 1}, all, values, rng, {0: true}).size() == 1, "Kind quota")
	check(Pool.roll(entries, ["bow"], 1, {"one": 1}, all, values, rng).is_empty(), "Tag restriction")
	var counters := {"a": 1, "b": 1, "c": 1, "d": 1}
	var thresholds := {"a": 2, "b": 2, "c": 2, "d": 2}
	var grants := []
	var grant := func(key):
		grants.append(key)
		return key == "c"
	Pity.advance(counters, thresholds, thresholds.keys(), func(k): return k == "a", func(k): return k != "b", grant)
	check(grants == ["c", "d"] and counters == {"a": 0, "b": 1, "c": 0, "d": 2}, "Reset, skip, grant and retry")


func _test_progress() -> void:
	var states := {"start": "done", "end": "done", "early": "active", "paid": "done"}
	var count := Progress.completed_prefix(["start", "middle", "end"], states)
	check(count == 1, "Main quest gap")
	var defs := {"early": {"kind": "side", "requires": 5}, "next": {"kind": "side", "requires": 1},
		"paid": {"kind": "side"}, "locked": {"kind": "side", "requires": 2}}
	check(Progress.open_list(&"middle", defs.keys(), defs, states, count) == [&"middle", &"early", &"next"], "Active and available sides")
	check(Progress.matches_state("active", "met", &"early", func(id): return id == &"early"), "Ready to turn in")
	check(not Progress.matches_state("done", "met", &"early", func(_id): return true), "No repeat turn-in")


func _test_effects() -> void:
	var buff := Timed.new()
	buff.apply(1, 2, 1.0)
	buff.advance(0.5)
	buff.apply(2, 2, 1.0)
	check(buff.count == 2 and buff.remaining == 1.0, "Refresh duration and cap")
	buff.advance(1.0)
	check(buff.count == 0, "Non-periodic buff expires")
	var dot := Timed.new(0.5)
	var ticks := []
	dot.tick.connect(func(amount): ticks.append(amount))
	dot.apply(2, 5, 1.0, 10.0)
	dot.advance(0.25)
	dot.apply(4, 5, 0.25, 6.0)
	dot.advance(0.25)
	check(ticks == [25.0] and dot.remaining == 0.5, "Stack, strongest rate and tick phase")
	dot.advance(0.5)
	check(ticks == [25.0, 25.0] and dot.count == 0, "Final tick then expiry")
	dot.apply(2, 5, 2.0, 3.0)
	dot.advance(0.25)
	check(dot.consume() == [2, 10.5] and dot.count == 0, "Consume remaining effect")
	dot.advance(1.0)
	check(ticks.size() == 2, "No phantom ticks")
	var quota := Gate.new()
	var cadence := Gate.new()
	var key := Vector2i(4, 3)
	check(quota.allow(key, 2) and quota.allow(key, 2) and not quota.allow(key, 2), "Quota per window")
	check(quota.allow(Vector2i(4, 4)) and quota.allow(Vector2i(5, 4)), "Both frame counters matter")
	check(not cadence.allow(key, 1, 2) and not cadence.allow(key, 1, 2), "One eligible event per window")
	check(cadence.allow(key + Vector2i.ONE, 1, 2), "Every second distinct event")


func _test_scaling() -> void:
	var totals := {"life": 1}
	Mods.merge(totals, {"life": 2.5, "armor": 4})
	Mods.add(totals, "life", 1.5)
	check(totals == {"life": 5.0, "armor": 4.0}, "Additive modifiers")
	var effects := {}
	Mods.strongest(effects, "trigger", 2)
	Mods.strongest(effects, "trigger", 1)
	check(effects.trigger == 2 and Mods.scaled(100, 20, 25) == 150, "Highest tier, flat before percent")
	check(Damage.armor_reduction(10000, 10, 0.75) == 0.75, "Armor cap")
	check(Damage.mitigated(100, 0.5, -20) == 60.0, "Negative resistance")
	check(Damage.incoming(100, 1.5, 1000, 0.1) == 100.0, "Incoming cap")
	check(Damage.leech(99, 100, 40, 25) == 100, "Leech cannot overheal")


func _test_loadout() -> void:
	var old := {"id": "old"}
	var shield := {"id": "shield"}
	var item := {"id": "large"}
	var copy := item.duplicate()
	var bag := [copy, item]
	var worn := {"hand": old, "other": shield}
	var conflicts := ["other", "other"]
	var preview := Loadout.plan(worn, item, "hand", conflicts)
	check(worn.hand == old and preview.returned == [old, shield], "Side-effect free preview")
	check(Loadout.equip(bag, worn, item, "hand", conflicts, 2) == Loadout.Result.FULL, "No space for both returns")
	check(is_same(bag[1], item) and worn.other == shield and worn.hand == old, "Failed equip is atomic")
	check(Loadout.equip(bag, worn, item, "hand", conflicts, 3) == Loadout.Result.OK, "Two-slot equip")
	check(worn == preview.slots and is_same(worn.hand, item) and is_same(bag[0], copy), "Plan matches exact instance")
	check(Loadout.equip(bag, worn, item, "hand", [], 3) == Loadout.Result.MISSING, "No duplicate equip")
	check(Loadout.unequip(bag, worn, "hand", 3) == Loadout.Result.FULL and worn.has("hand"), "Full bag on removal")
	check(Loadout.unequip(bag, worn, "hand", 4) == Loadout.Result.OK and is_same(bag.back(), item), "Return equipped instance")
	check(Stacks.selection_indices(bag, [item, item]).is_empty() and Stacks.selection_indices(bag, [item, copy]) == [3, 0], "Duplicate and equal selections")


func _test_points() -> void:
	var ranks := {"a": 1, "b": 2}
	check(Points.invest(ranks, "a", 0, 2) == Points.Result.EMPTY and ranks.a == 1, "No overspend")
	check(Points.invest(ranks, "a", 1, 2) == Points.Result.OK and ranks.a == 2, "Spend point")
	check(Points.invest(ranks, "a", 1, 2) == Points.Result.MAXED, "Rank cap")
	check(Points.refund(ranks) == 4 and ranks.is_empty() and Points.refund(ranks) == 0, "Refund only once")


const Effects = preload("res://framework/combat/effect_set.gd")
const Executor = preload("res://framework/combat/skill_executor.gd")
const Journal = preload("res://framework/quests/quest_journal.gd")


func _test_slots() -> void:
	var times := Effects.Deadlines.new()
	check(times.refresh(&"ward", 1000, 2.0) and not times.refresh(&"ward", 2000, 2.0), "Refresh without new trigger")
	check(times.remaining(&"ward", 3500) == 0.5 and times.snapshot(4000).is_empty(), "Wall clock independent of steps")
	var restarted := Timed.new(0.5, false)
	var late := []
	restarted.tick.connect(func(value): late.append(value))
	restarted.apply(1, 1, 2.0, 4.0)
	restarted.advance(0.75)
	restarted.advance(0.25)
	check(late == [2.0], "Restart interval after late tick")
	var effects := Effects.new()
	var order := [&"hex", &"dot", &"ice"]
	var hits := []
	effects.replace(&"hex", 4.0, &"a", 0.9)
	effects.replace(&"hex", 1.0, &"b", 0.2)
	check(effects.identity(&"hex") == &"b" and effects.power(&"hex") == 0.2, "Replace identity and power")
	effects.stack(&"dot", 2, 3, 1.0, 4.0, 0.5, func(amount): hits.append(amount))
	effects.advance(0.25, order)
	effects.stack(&"dot", 2, 3, 0.2, 2.0)
	effects.advance(0.25, order)
	check(hits == [6.0] and effects.layers(&"dot") == 3, "Capped stack and retained phase")
	check(effects.consume(&"dot") == [3, 6.0] and effects.layers(&"dot") == 0, "Consume once")
	effects.stack(&"dot", 1, 1, 0.5, 1.0, 0.5, func(_amount):
		check(effects.identity(&"hex") == &"", "Earlier slot already expired")
		effects.clear()
		effects.replace(&"dot", 3.0))
	effects.advance(0.5, order)
	check(effects.remaining(&"dot") == 3.0, "Final tick may replace its own slot")
	effects.advance(3.0, order)
	check(effects.is_empty(), "All effects expired")


class TestAbility extends "res://framework/combat/timed_skill.gd":
	var paid := 0.0
	var ended := 0
	var target: Variant
	var interrupt := Callable()

	func spend(cost: float) -> void:
		paid += cost

	func _begin(value: Variant) -> void:
		target = value

	func _update(_delta: float) -> void:
		if interrupt.is_valid():
			interrupt.call()
		else:
			finish()

	func _end() -> void:
		ended += 1


func _test_executor() -> void:
	var runner := Executor.new()
	var tap := TestAbility.new()
	tap.id = "tap"
	tap.resource_cost = 2
	var spell := TestAbility.new()
	spell.id = "spell"
	spell.cooldown = 2
	var skills := {"tap": tap, "spell": spell}
	check(runner.held_skill(skills, ["spell", "tap"], tap.aim, true) == tap, "Repeat only zero cooldown")
	tap.reuse_left = 1.0
	runner.request("tap", 1, 0.25)
	runner.request("tap", 2, 0.25)
	runner.dispatch(skills, 0.5, runner.start)
	check(runner.current == null, "Wait for reuse")
	runner.tick_cooldowns(skills, 1.0)
	runner.dispatch(skills, 0.1, runner.start)
	check(runner.current == tap and tap.paid == 2 and tap.target == 2, "Newest aim, charge once")
	runner.request("spell", null, 0.25)
	runner.dispatch(skills, 0.3, runner.start)
	tap.recovering = true
	runner.dispatch(skills, 0.1, runner.start)
	check(runner.current == tap, "Busy buffer expires")
	runner.request("spell", null, 0.25)
	runner.dispatch(skills, 0.1, runner.start)
	check(runner.current == spell and tap.ended == 1 and spell.cd_left == 2, "Interrupt recovery")
	spell.interrupt = runner.cancel
	runner.update(0.01)
	runner.cancel()
	check(runner.current == null and spell.ended == 1, "Cancel from update once")
	check(not runner.start(spell, null), "Respect cooldown")
	runner.start(tap, null)
	runner.update(0.1)
	check(runner.current == null and tap.ended == 2, "Normal finish")
	runner.request("tap", null, 0.25)
	runner.clear_requests()
	runner.dispatch(skills, 0.1, runner.start)
	check(runner.current == null, "Clear queued input")


func _test_journal() -> void:
	var progress := {}
	var journal := Journal.new(progress)
	var events := []
	journal.changed.connect(func(kind, key, value): events.append([kind, key, value]))
	journal.add_item("key")
	journal.set_flag("met")
	journal.set_flag("met")
	check(progress.quests.items.key == 1 and events.size() == 2, "First write to empty save")
	check(journal.collect("pages", 1) and not journal.collect("pages", 1), "Collect once")
	check(journal.record_boss(&"first") and not journal.record_boss(&"first"), "First boss kill")
	check(events.back() == [&"boss", "first", true] and events.size() == 4, "No duplicate events")
	journal.set_state(&"q", "active")
	check(not journal.complete(&"q", func(_id): return false) and journal.state(&"q") == "active", "Rejected grant may retry")
	var grant := func(id):
		check(not journal.complete(id, func(_id): return true), "Reject reentrant grant")
		return true
	check(journal.complete(&"q", grant) and not journal.complete(&"q", grant), "Only one grant")
	var restored := Journal.new(progress.duplicate(true))
	check(restored.boss_killed(&"first") and restored.state(&"q") == "done", "Reload journal")


const Triggers = preload("res://framework/combat/effect_triggers.gd")


func _test_impact() -> void:
	var a := Body.new()
	var b := Body.new()
	var trace := []
	var outer := Body.Hit.new("skill", b, "fire", "fire", true)
	a.damaged.connect(func(_damage):
		trace.append(a.incoming_hit.source)
		if a.incoming_hit == outer:
			check(b.incoming_hit == null, "Context confined to victim")
			a.receive_hit(Body.Hit.new("secondary", b), 2.0, false, Vector2.ZERO)
			check(a.incoming_hit == outer and a.incoming_hit.piercing, "Restore parent hit")
		else:
			check(not a.incoming_hit.piercing and a.incoming_hit.element == "", "No piercing or element bleed"))
	a.receive_hit(outer, 3.0, false, Vector2.ZERO)
	check(trace == ["skill", "secondary"] and a.life == 95.0 and a.incoming_hit == null, "Nested damage")
	a.invulnerable = true
	a.receive_hit(outer, 4.0, false, Vector2.ZERO)
	check(a.incoming_hit == null and a.life == 95.0, "Early exit clears hit")
	a.free()
	b.free()


func _test_triggers() -> void:
	var triggers := Triggers.new()
	var trace := []
	var ranks := {"item": 1, "passive": 2}
	var rank := func(id): return ranks.get(id, 0)
	var apply := func(target, amount, level): trace.append([target, amount, level])
	triggers.register(&"hit", "item", rank, apply, func(t): return t > 0, 1, 2)
	triggers.register(&"hit", "passive", rank, apply)
	triggers.dispatch(&"hit", -1, 2.0)
	triggers.dispatch(&"hit", 1, 3.0)
	triggers.dispatch(&"hit", 2, 4.0)
	check(trace.size() == 3 and trace[0][2] == 2, "Condition and same-frame cap before cadence")
	triggers.dispatch(&"hit", 3, 5.0, Vector2i.ONE)
	check(trace[3] == [3, 5.0, 1] and trace[4][2] == 2, "Ordered equipment and passive handlers")
	ranks.erase("passive")
	triggers.dispatch(&"hit", 4, 6.0, Vector2i.ONE)
	check(trace.size() == 5, "Unequip updates eligibility immediately")
	var attempts := []
	var retry := func(_target, _amount, _level):
		attempts.append(true)
		triggers.dispatch(&"cast")
		return attempts.size() > 1
	triggers.register(&"cast", "item", rank, retry, Callable(), 0, 2)
	for i in 4:
		triggers.dispatch(&"cast")
	check(attempts.size() == 2, "Retry failed proc without recursive self-trigger")
	var cadence := func(level): return 2 if level >= 2 else 3
	triggers.register(&"chain", "item", rank, Callable(), Callable(), 0, 1, cadence)
	check(triggers.dispatch(&"chain") == 0, "Gate waits for cadence")
	ranks.item = 2
	check(triggers.dispatch(&"chain") == 1, "Gate reads rank on dispatch")
	check(triggers.dispatch(&"unregistered") == 0, "Absent event has no successful applications")
