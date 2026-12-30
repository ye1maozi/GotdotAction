class_name TrainingDummy
extends Monster


const IDLE := 5.0
const LIFE := 1000000000000.0


const CORPSES := [Vector2(-26, 14), Vector2(0, 24), Vector2(26, 14)]
const CORPSE_REFILL := 2.0
const CORPSE_EVERY := 0.25
const ALLY_NAMES := {"warrior": "骷髅战士", "archer": "骷髅弓手", "golem": "骨魔像", "merc": "雇佣兵"}
const DOT_NAMES := {"fire": "燃烧", "poison": "中毒", "spirit": "尸爆", "light": "感电", "cold": "冰冷"}


var rows := {}
var total := 0.0
var hits := 0
var piles: Array = [null, null, null]
var _refill: Array = [0.0, 0.0, 0.0]
var _pile_t := 0.0
var _t0 := 0.0
var _t_last := -1000000.0


func _setup() -> void:
	head_bar = false
	knockback_resist = 1.0
	revivable = false
	level = maxi(combat.player.level if combat.player != null else 1, 1)
	max_life = LIFE
	life = LIFE


func _enter_tree() -> void:
	super._enter_tree()
	combat.dummy = self


func _exit_tree() -> void:
	super._exit_tree()
	if combat.dummy == self:
		combat.dummy = null


func _physics_process(delta: float) -> void:
	if dead:
		return
	if _effects != null and not _effects.is_empty():
		_tick_elements(delta)
	if stun_left > 0.0:
		stun_left = maxf(stun_left - delta, 0.0)
	life = LIFE
	_tick_corpses(delta)


func _tick_corpses(delta: float) -> void:
	_pile_t -= delta
	if _pile_t > 0.0:
		return
	_pile_t = CORPSE_EVERY
	for i in CORPSES.size():
		var p: Variant = piles[i]
		if is_instance_valid(p) and (p as BonePile).has_corpse():
			_refill[i] = CORPSE_REFILL
			if not combat.remains.has(p):
				combat.add_remains(p)
			continue
		_refill[i] = float(_refill[i]) - CORPSE_EVERY
		if float(_refill[i]) <= 0.0 and get_parent() != null:
			var pile := BonePile.new()
			pile.lasting = true
			pile.corpse_life = Progression.monster_life(maxi(combat.player.level if combat.player != null else level, 1))
			pile.position = position + CORPSES[i]
			get_parent().add_child(pile)
			piles[i] = pile
			_refill[i] = CORPSE_REFILL


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if dead:
		return 0.0
	var key := incoming_hit.source if incoming_hit != null else ""
	life = LIFE
	var dealt := super.take_damage(amount, crit, from)
	life = LIFE
	dead = false
	if dealt > 0.0:
		record(key, dealt)
	return dealt


func knockback(_dir: Vector2, _distance: float) -> void:
	pass


func launch(_vz: float) -> void:
	pass


func yank(_dir: Vector2, _distance: float) -> void:
	pass


func _on_damaged(_dmg: float, _crit: bool, _from: Vector2) -> void:
	pass


func record(key: String, dmg: float) -> void:
	var now := game_time()
	if now - _t_last > IDLE:
		reset()
		_t0 = now
	_t_last = now
	rows[key] = float(rows.get(key, 0.0)) + dmg
	total += dmg
	hits += 1


func reset() -> void:
	rows.clear()
	total = 0.0
	hits = 0
	_t0 = game_time()


static func game_time() -> float:
	return float(Engine.get_physics_frames()) / float(Engine.physics_ticks_per_second)


func seconds() -> float:
	return maxf(_t_last - _t0, 1.0)


func dps() -> float:
	return total / seconds()


func engaged() -> bool:
	return total > 0.0 and game_time() - _t_last <= IDLE


func breakdown() -> Array:
	var merged := {}
	for k: String in rows:
		var n := source_name(k)
		merged[n] = float(merged.get(n, 0.0)) + float(rows[k])
	var out: Array = []
	for n: String in merged:
		out.append({"name": n, "dmg": merged[n], "pct": float(merged[n]) / maxf(total, 0.001)})
	out.sort_custom( func(a, b): return a.dmg > b.dmg)
	return out


static func source_name(key: String) -> String:
	if key == "":
		return "其他"
	if key.begins_with("sk:"):
		var n := String(SkillDefs.info(key.substr(3)).get("name", ""))
		return n if n != "" else "其他"
	if key.begins_with("fx:"):
		var n := Items.effect_owner(key.substr(3))
		return n if n != "" else "装备特效"
	if key.begins_with("ally:"):
		return String(ALLY_NAMES.get(key.substr(5), "召唤物"))
	if key.begins_with("dot:"):
		return String(DOT_NAMES.get(key.substr(4), "持续伤害"))
	return key
