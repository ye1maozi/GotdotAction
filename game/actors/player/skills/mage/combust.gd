class_name Combust
extends Spell


const SPLASH_R := 1.5 * 32.0
const REIGNITE := 1


const CHAIN_MAX := 8
const CHAIN_DELAY := 0.12
const MANA_PER_LAYER := 0.01
const MANA_MAX := 0.2


func aim_shape(_aim_vec: Variant) -> Dictionary:
	return shape_self(radius_px())


func _release(_aim_vec: Variant) -> void:
	var at := player.global_position
	var r := radius_px()
	FxArt.ring(player.combat.feedback, at, "fire", r, 8.0, 0.0, 16.0)
	FxArt.flash(player.combat.feedback, at, "fire", r * 1.2, 0.8, 0.35)
	player.combat.feedback.play(&"combust", -2.0, 0.08)
	FxSpell.sigil(player.combat.feedback, at, r, "fire", 0.4)
	var burning: Array = []
	player.combat.smash_circle(at, r)
	for e in player.combat.in_circle(at, r):
		var m := e as Monster
		if m != null and m.burn_stacks > 0:
			burning.append(m)
	if burning.is_empty():
		player.combat.damage_text(player.center() + Vector2(0, -16), "没有燃烧的敌人", Color(1.0, 0.7, 0.4))
		return
	var splash := val("splash") / 100.0
	var touched := {}
	var splashed := {}
	var shown := 0
	var layers := 0
	for m: Monster in burning:
		if m.dead:
			continue
		var got: Array = m.consume_burn()
		layers += int(got[0])
		var amount: float = int(got[0]) * dmg()

		FxArt.explode(player.combat.feedback, m.global_position, SPLASH_R * 0.9, "fire", (1 if int(got[0]) >= 3 else 0) if shown < 4 else 0)
		shown += 1
		hit(m, amount, 10.0)
		if float(got[1]) > 0.0 and not m.dead:
			player.dot_hit(m, float(got[1]), "fire", "sk:" + id)
		touched[m] = true
		for o in player.combat.in_circle(m.global_position, SPLASH_R):
			if o != m:
				splashed[o] = maxf(float(splashed.get(o, 0.0)), amount * splash)
				touched[o] = true
	for o in splashed:
		if is_instance_valid(o) and not o.dead:
			hit(o, float(splashed[o]), 6.0)
	trigger(&"combusted", touched)
	if layers > 0:
		player.gain_resource(player.resource_cap() * minf(layers * MANA_PER_LAYER, MANA_MAX))
	var queue: Array = []
	for x in touched:
		if is_instance_valid(x) and x.dead:
			queue.append(x.global_position)
	_chain(queue, 0)
	FxSpell.feel(player.combat.feedback, 1 if burning.size() < 4 else 2, Vector2.ZERO, "fire")


func _chain(queue: Array, done: int) -> void:
	if queue.is_empty() or done >= CHAIN_MAX or not is_instance_valid(player):
		return
	var at: Vector2 = queue.pop_front()
	player.get_tree().create_timer(CHAIN_DELAY, false).timeout.connect( func():
		if not is_instance_valid(player) or player.dead:
			return
		FxArt.explode(player.combat.feedback, at, SPLASH_R, "fire", 0)
		player.combat.feedback.play(&"combust", -9.0, 0.15)
		player.combat.smash_circle(at, SPLASH_R)
		for e in player.combat.in_circle(at, SPLASH_R):
			var m := e as Monster
			if m == null or m.dead:
				continue
			player.ignite(m, 1)
			var got: Array = m.consume_burn()
			hit(m, int(got[0]) * dmg(), 8.0)
			if float(got[1]) > 0.0 and not m.dead:
				player.dot_hit(m, float(got[1]), "fire", "sk:" + id)
			if m.dead:
				queue.append(m.global_position)
		_chain(queue, done + 1))


func _reignite(touched: Dictionary) -> void:
	for x in touched:
		if is_instance_valid(x) and not x.dead:
			player.ignite(x, REIGNITE)


func register_effects(rules: Triggers) -> void:
	rules.register(&"combusted", "combust_reignite", player.effect_level, _reignite.unbind(2))
