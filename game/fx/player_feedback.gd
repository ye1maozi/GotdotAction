extends RefCounted

const TIDE_COLOR := Color(0.45, 0.75, 1.0)

# World wires these synchronous listeners once per player. They never settle damage.
static func attach(hero: Player) -> void:
	hero.cast_enhanced.connect(_enhanced.bind(hero))
	hero.star_started.connect(_star.bind(hero))
	hero.heavy_hit.connect(hero.session.options.vibrate.bind(40))
	hero.blocked_hit.connect(_block.bind(hero))
	hero.survived_lethal.connect(_unbroken.bind(hero))
	hero.critical_hit.connect(_critical)
	hero.killing_hit.connect(_kill.bind(hero))
	hero.injury.connect(_hurt.bind(hero))
	hero.armor_break_changed.connect(_armor_break.bind(hero))
	hero.elite_power_started.connect(_elite_power.bind(hero))
	hero.spirit_started.connect(_spirit.bind(hero))
	hero.tide_started.connect(_tide.bind(hero))
	hero.retaliated.connect(_retaliation.bind(hero))
	hero.soul_harvested.connect(_harvest.bind(hero))
	hero.ward_started.connect(_ward.bind(hero))


static func _enhanced(element: String, hero: Player) -> void:
	FxArt.proc(hero.combat.feedback, hero, element)


static func _star(hero: Player) -> void:
	FxArt.proc(hero.combat.feedback, hero, "light", true)
	FxSpell.burst(hero.combat.feedback, hero.global_position, 20.0, "light", 1)
	hero.combat.damage_text(hero.center() + Vector2(0, -22), "门后之星", Color(1.0, 0.92, 0.7))


static func _block(hero: Player) -> void:
	hero.combat.damage_text(hero.global_position + Vector2(0, -hero.body_height - 4), "BLOCK", Color(0.75, 0.85, 1.0))


static func _unbroken(hero: Player) -> void:
	hero.combat.damage_text(hero.global_position + Vector2(0, -hero.body_height - 10), "不倒", Color(1.0, 0.85, 0.4))
	FxArt.unyield(hero.combat.feedback, hero)
	hero.combat.feedback.flash(Color(1.0, 0.9, 0.6), 0.15)
	hero.combat.feedback.play(&"unbroken_stand", 0.0, 0.0)


static func _critical(target: Actor, direction: Vector2) -> void:
	FxArt.crit(target.combat.feedback, target, direction)
	target.combat.options.vibrate(15)
	target.combat.feedback.kick(direction, 2.0)


static func _kill(direction: Vector2, spell: bool, hero: Player) -> void:
	hero.combat.feedback.hit_stop(hero.combat.options.i(&"hit_stop_frames") + 2)
	hero.combat.feedback.kick(direction, 3.0)
	hero.combat.feedback.shake(0.22 if spell else 0.25)


static func _hurt(ratio: float, origin: Vector2, element: StringName, heavy: bool, stagger: bool, hero: Player) -> void:
	hero.anim.flash(0.08, Combat.ELEM_COLORS.get(element, Color(1.0, 0.45, 0.4)))
	hero.combat.feedback.play(&"player_hurt_heavy" if heavy else &"player_hurt")
	if hero.action == null:
		hero.set_pose(&"hurt", 0.12)
	hero.combat.feedback.vignette(Color(0.85, 0.05, 0.02), clampf(0.25 + ratio * 2.0, 0.25, 0.7))
	hero.combat.feedback.kick(hero.global_position - origin, 2.0 + ratio * 10.0)
	if stagger:
		hero.combat.feedback.shake(0.45)
		hero.combat.feedback.hit_stop(4)
		hero.anim.kick(-3.0, -2.0)
		hero.set_pose(&"hurt", Player.STAGGER_TIME)


static func _ward(element: String, hero: Player) -> void:
	FxArt.proc(hero.combat.feedback, hero, element)


static func _harvest(origin: Vector2, hero: Player) -> void:
	FxArt.wisp(hero.combat.feedback, origin, hero)


static func _armor_break(remaining: float, hero: Player) -> void:
	hero.anim.tint = Color(1.0, 0.55, 0.5) if remaining > 0.0 and int(remaining * 6.0) % 2 == 0 else Color.WHITE


static func _elite_power(hero: Player) -> void:
	FxArt.proc(hero.combat.feedback, hero, "magic", true)
	hero.combat.damage_text(hero.center() + Vector2(0, -20), "深渊", Color(0.75, 0.55, 1.0))


static func _spirit(hero: Player) -> void:
	hero.anim.flash(0.15, Player.SPIRIT_COLOR)
	FxArt.ring(hero.combat.feedback, hero.global_position, "cold", 2.0 * MapGrid.TILE, 6.0, 0.0, 18.0)
	FxArt.flash(hero.combat.feedback, hero.global_position + Vector2(0, -16), "cold", 40.0, 0.8, 0.3)
	hero.combat.damage_text(hero.global_position + Vector2(0, -hero.body_height - 10), "英魂", Player.SPIRIT_COLOR)
	hero.combat.feedback.play(&"warcry", -8.0, 0.05)


static func _retaliation(hero: Player) -> void:
	FxArt.ring(hero.combat.feedback, hero.global_position, "phys", Player.RETALIATE_RANGE, 6.0, 0.0, 18.0)
	FxArt.flash(hero.combat.feedback, hero.global_position, "phys", Player.RETALIATE_RANGE * 1.2, 0.8, 0.3)


static func _tide(hero: Player) -> void:
	hero.combat.damage_text(hero.global_position + Vector2(0, -hero.body_height - 10), "化水", TIDE_COLOR)
	hero.combat.feedback.play(&"water_burst", -2.0, 0.05)
	hero.combat.feedback.shake(0.4)
	hero.combat.feedback.flash(TIDE_COLOR, 0.15)
	WaterFx.splash(hero.combat.feedback, hero.global_position, 40, 22.0, 1.4)
	FxArt.ring(hero.combat.feedback, hero.global_position, "cold", Player.TIDE_PUSH * MapGrid.TILE, 6.0, 0.0, 18.0)
	hero.visual.modulate = Color(0.55, 0.8, 1.0, 0.65)
	hero.get_tree().create_timer(Player.TIDE_TIME, false).timeout.connect(func():
		if is_instance_valid(hero):
			hero.visual.modulate = Color.WHITE
			WaterFx.splash(hero.combat.feedback, hero.global_position, 16, 12.0))
