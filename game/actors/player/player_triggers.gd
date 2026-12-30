extends RefCounted

const Router = preload("res://framework/combat/effect_triggers.gd")

var hero: Player
var rules := Router.new()


func _init(owner: Player) -> void:
	hero = owner
	var gear := hero.effect_level
	rules.register(&"cast", "plague_skull", gear, _skull, _plague_skill, 0, Player.PLAGUE_EVERY)
	rules.register(&"element", "alternation", hero.passive, _alternate, _changed_element)
	rules.register(&"element", "demon_spire", gear, _spire, _cold, 0, Player.SPIRE_EVERY)
	rules.register(&"element", "late_bell", gear, _bell, Callable(), 0, Player.LATE_BELL_EVERY)
	rules.register(&"element", "star_burst", gear, _star, Callable(), 0, Player.STAR_EVERY)
	rules.register(&"element", "tri_element", gear, _tri, _changed_element)
	rules.register(&"impact", "echo_strike", gear, _echo)
	rules.register(&"melee", "guide_axe", gear, _axe, func(target): return is_instance_valid(target), 1, Player.AXE_EVERY)
	rules.register(&"melee", "lockbreaker", gear, _lock, _heavy)
	rules.register(&"melee", "bash_lightning_strike", gear, _bolt, _bashing)
	rules.register(&"melee", "whirlwind_hit_rage", gear, _whirl, _spinning, Player.WHIRL_RAGE_MAX)
	rules.register(&"spell_crit", "kamen_coins", gear, _coins)
	rules.register(&"nearby_death", "elite_kill_power", gear, _elite_power, _elite)
	rules.register(&"nearby_death", "soul_harvest", hero.passive, _harvest)
	rules.register(&"kill", "kill_heal", gear, _heal)
	rules.register(&"kill", "kill_auto_warcry", gear, _warcry)
	rules.register(&"kill", "spirit_frenzy", gear, _spirit)
	rules.register(&"block", "block_gain_rage", gear, _rage)
	rules.register(&"block", "block_retaliate", gear, _retaliate)
	rules.register(&"rapid", "chain_rapid", gear, Callable(), Callable(), 0, 1, _chain_interval)
	rules.register(&"whirl_tick", "whirlwind_chain_lightning", gear, hero._tick_chain.unbind(2))
	rules.register(&"dig_tick", "dig_corpse", gear, hero._tick_dig.unbind(2))
	rules.register(&"injury", "pain_rage", hero.passive, _pain)
	rules.register(&"physical_guard", "iron_bone", hero.passive, _thorns)
	rules.register(&"element_guard", "elem_ward", gear, _ward)
	rules.register(&"shatter", "frozen_shatter", gear, hero.shatter_corpse.unbind(2))
	rules.register(&"burn_death", "burn_spread", gear, _spread)
	rules.register(&"fire_kill", "ember_kill_mana", gear, _mana)
	rules.register(&"watch_kill", "watch_kill_mana", gear, _mana)


func _chain_interval(rank: int) -> int:
	return Player.CHAIN_RAPID_EVERY if rank >= StatBlock.FULL else Player.CHAIN_RAPID_EVERY_WEAK


func tick(delta: float) -> void:
	if not (hero.action is Whirlwind) or rules.dispatch(&"whirl_tick", delta) == 0:
		hero._chain_t = 0.0
	if hero.combat.town or hero._since_combat > Player.DIG_COMBAT or rules.dispatch(&"dig_tick", delta) == 0:
		hero._dig_t = Player.DIG_TIME


func _pain(_target: Variant, ratio: float, _rank: int) -> void:
	hero.gain_resource(ratio * 100.0 * hero.pval("pain_rage", "mult"))


func _thorns(attacker: Actor, reduction: float, _rank: int) -> void:
	hero._thorns(reduction, attacker)


func _ward(element: StringName, _amount: float, _rank: int) -> void:
	if hero._ward.refresh(element, Time.get_ticks_msec(), Player.WARD_TIME):
		hero.ward_started.emit(String(element))


func _spread(payload: Array, _amount: float, _rank: int) -> void:
	hero.spread_burn(payload[0], payload[1])


func _mana(_target: Variant, _amount: float, rank: int) -> void:
	hero._ember_mana(rank >= StatBlock.FULL)


func _plague_skill(skill: Skill) -> bool:
	return skill != null and skill.id in Player.PLAGUE_SKILLS


func _cold(skill: Spell) -> bool:
	return skill.elem == "cold"


func _changed_element(skill: Spell) -> bool:
	return hero._last_elem != "" and skill.elem != hero._last_elem


func _heavy(target: Actor) -> bool:
	return target is Monster and not target.dead and (target.heavy() or target.champion)


func _bashing(_target: Actor) -> bool:
	return hero.action is Bash


func _spinning(_target: Actor) -> bool:
	return hero.action is Whirlwind


func _elite(target: Monster) -> bool:
	return target.elite or target.champion or target is Boss


func _skull(_skill: Skill, _amount: float, _rank: int) -> bool:
	return hero._plague_skull()


func _alternate(skill: Spell, _amount: float, _rank: int) -> void:
	hero._alt_skill = skill
	hero._alt_left = Player.ALT_TIME
	hero.cast_enhanced.emit(skill.elem)


func _spire(_skill: Spell, _amount: float, _rank: int) -> bool:
	return hero._demon_spire()


func _bell(_skill: Spell, _amount: float, _rank: int) -> void:
	hero._late_bell()


func _star(skill: Spell, _amount: float, _rank: int) -> void:
	hero._star_skill = skill
	hero._star_left = Player.STAR_TIME
	hero.star_started.emit()


func _tri(skill: Spell, _amount: float, _rank: int) -> void:
	hero._tri_skill = skill
	hero._tri_left = Player.TRI_TIME
	hero.cast_enhanced.emit("phys")


func _echo(target: Actor, amount: float, _rank: int) -> void:
	hero._echo_strike(target, amount)


func _axe(target: Actor, _amount: float, _rank: int) -> void:
	hero._throw_axe(target)


func _lock(target: Monster, _amount: float, _rank: int) -> void:
	hero._lock(target)


func _bolt(target: Actor, amount: float, _rank: int) -> void:
	hero._lightning(target, amount * Player.STRIKE_MULT, "fx:bash_lightning_strike")


func _whirl(_target: Actor, _amount: float, _rank: int) -> void:
	hero.gain_resource(Player.WHIRL_RAGE)


func _coins(target: Actor, _amount: float, _rank: int) -> void:
	hero._kamen_coins(target)


func _elite_power(_target: Monster, _amount: float, _rank: int) -> void:
	hero._abyss_left = Player.ABYSS_TIME
	hero.elite_power_started.emit()


func _harvest(target: Monster, _amount: float, _rank: int) -> void:
	var mult := Player.HARVEST_MORE if hero.has_effect("harvest_wide") else 1.0
	hero.gain_resource(hero.mana_points(hero.pval("soul_harvest", "mana")) * mult)
	hero.soul_harvested.emit(target.center())


func _heal(_target: Actor, _amount: float, _rank: int) -> void:
	hero.life = minf(hero.life + hero.max_life * Player.KILL_HEAL, hero.max_life)


func _warcry(_target: Actor, _amount: float, _rank: int) -> void:
	if randf() < Player.AUTO_WARCRY and hero.skills.has("warcry"):
		(hero.skills["warcry"] as Warcry).shout(true)


func _spirit(_target: Actor, _amount: float, _rank: int) -> void:
	hero._spirit_frenzy()


func _rage(_origin: Vector2, _amount: float, _rank: int) -> void:
	hero.gain_resource(Player.BLOCK_RAGE)


func _retaliate(_origin: Vector2, _amount: float, _rank: int) -> void:
	var damage: Vector2 = hero.weapon["dmg"]
	hero.retaliated.emit()
	for enemy in hero.combat.in_circle(hero.global_position, Player.RETALIATE_RANGE):
		hero.effect_damage(enemy, (damage.x + damage.y) * 0.5 * Player.RETALIATE_MULT, "fx:block_retaliate")
		enemy.knockback(enemy.global_position - hero.global_position, 12.0)
