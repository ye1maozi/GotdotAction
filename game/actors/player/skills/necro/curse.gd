class_name NecroCurse
extends Spell


const RANGE := 6.0
const RISEN_MAX := 2
const RISE_DELAY := 0.7
const BELLOWS_PULL := 0.85
const FACELESS_MORE := 2
const FACELESS_TIME := 1.5
const TWO_CURSE_WEAK := 0.5

var _rising := 0


func radius_px(key := "radius") -> float:
	var reach := player.pval("curse_reach", "area") if player.passive("curse_reach") > 0 else 0.0
	return super (key) * (1.0 + (player.mstat("curse_area") + reach) / 100.0)


func curse_time() -> float:
	var reach := player.pval("curse_reach", "time") if player.passive("curse_reach") > 0 else 0.0
	return val("time") * (1.0 + (player.mstat("curse_time") + reach) / 100.0)


func power() -> float:
	match id:
		"amplify": return val("amp") / 100.0
		"decrepify": return val("slow") / 100.0
		"thirst": return val("leech") / 100.0
	return 0.0


func aim_shape(aim_vec: Variant) -> Dictionary:
	return point_shape(aim_vec, RANGE * TILE, radius_px())

func _release(aim_vec: Variant) -> void:
	var at := aim_point(aim_vec, RANGE * TILE)
	var r := radius_px()
	var col: Color = Monster.CURSE_COLORS.get(StringName(id), Color.WHITE)
	var rp: String = FxArt.CURSE_RAMP.get(id, "magic")
	FxArt.sigil(player.combat.feedback, at, rp, r, 0.7)
	FxArt.ring(player.combat.feedback, at, rp, r * 1.15, r * 0.3, 0.0, 14.0, true)
	FxArt.flash(player.combat.feedback, at, rp, r * 1.3, 0.8, 0.45)
	FxAtmos.swirl(player.combat.feedback, at, r, 18, rp, 2.0, 1.0, 0.3, -6.0)
	FxAtmos.mist(player.combat.feedback, at, r, 6, FxAtmos.HAZE.get(rp, FxAtmos.HAZE["magic"]), 0.3, 2.0)
	player.combat.feedback.shake(0.15)
	player.combat.feedback.play(&"curse", -4.0, 0.08)
	var t := curse_time()
	var pw := power()
	for e in player.combat.in_circle(at, r):
		if e is Monster:
			(e as Monster).curse_with(StringName(id), t, pw, player.global_position, player.has_effect("two_curses"),
				1.0 if player.effect_level("two_curses") >= StatBlock.FULL else TWO_CURSE_WEAK)
			if FxLib._bright_budget(player.combat.feedback):
				FxArt.sheet(player.combat.feedback, FxArt.tex(rp, "flare", 24, 24, 4), 4, e.center() + Vector2(0, - e.body_height * 0.5 - 4.0), false, 16.0)
			e.anim.flash(0.1, col)
	trigger(StringName("curse:" + id), at, r)


func _pull(at: Vector2, r: float, rp: String) -> void:
	FxArt.ring(player.combat.feedback, at, rp, r, 6.0, 0.05, 16.0, true)
	for e in player.combat.in_circle(at, r):
		if e.dead or e.heavy():
			continue
		var to := at - e.global_position
		if to.length() < 8.0:
			continue
		FxArt.dust(player.combat.feedback, e.global_position, 2, 4.0, to.normalized())
		e.yank(to.normalized(), to.length() * BELLOWS_PULL)


func rise(m: Monster) -> void:
	if not is_instance_valid(m) or not m.has_corpse():
		return
	var risen: Array = player.combat.allies.filter( func(a): return a is Minion and not a.dead and a.kind == "risen")
	var most := RISEN_MAX + (FACELESS_MORE if player.has_effect("reanimate_more") else 0)
	if risen.size() + _rising >= most:
		return
	_rising += 1
	var at := m.global_position
	m.consume_corpse()
	FxArt.ring(player.combat.feedback, at, "spirit", 14.0, 4.0, 0.0, 16.0)
	player.get_tree().create_timer(RISE_DELAY, false).timeout.connect( func():
		_rising = maxi(_rising - 1, 0)
		if not is_instance_valid(player) or player.dead or player.get_parent() == null:
			return
		var mastery := player.passive("minion_mastery")
		var life_pct := player.mstat("minion_life") + (player.pval("minion_mastery", "life") if mastery > 0 else 0.0)
		var dmg_pct := player.mstat("minion_dmg") + (player.pval("minion_mastery", "dmg") if mastery > 0 else 0.0)
		var life := Progression.ref_life(player.level) * val("life") / 100.0 * (1.0 + life_pct / 100.0)
		var d := player.spell_avg() * val("dmg") / 100.0 * (1.0 + dmg_pct / 100.0)
		var s := Minion.new().setup("risen", self, life, d, val("last") * (FACELESS_TIME if player.has_effect("reanimate_more") else 1.0))
		s.position = at
		player.get_parent().add_child(s)
		FxSpell.sigil(player.combat.feedback, at, 14.0, "spirit", 0.5)
		FxArt.raise(player.combat.feedback, at)
		player.combat.feedback.play(&"reanimate", -4.0, 0.1))


func _pull_effect(at: Vector2, r: float) -> void:
	_pull(at, r, FxArt.CURSE_RAMP.get(id, "magic"))


func register_effects(rules: Triggers) -> void:
	rules.register(StringName("curse:" + id), "curse_pull", player.effect_level, _pull_effect.unbind(1))
