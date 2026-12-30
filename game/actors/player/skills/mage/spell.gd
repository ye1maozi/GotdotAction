class_name Spell
extends Skill


const TILE := 32.0
const CAST := 0.14
const RECOVER := 0.2
const LANE_W := 8.0
const SPREAD := 0.2

var elem := ""
var tags: Array = []

var hit_fx := true
var hit_heavy := false
var cast_big := false
var _aim: Variant = null
var _released := false


func move_mult() -> float:
	return player.combat.feedback.attack_move_ranged


func _init(p_player: Player, p_id := "") -> void:
	super (p_player, p_id)
	var d := SkillDefs.info(id)
	elem = String(d.get("elem", ""))
	tags = d.get("tags", [])


func fx_elem() -> String:
	return String(SkillDefs.info(id).get("fx", elem if elem != "" else "magic"))


func has_val(key: String) -> bool:
	return SkillDefs.info(id).get("vals", {}).has(key)


func current_cooldown() -> float:
	return val("cd") if has_val("cd") else 0.0


func full_time() -> float:
	return cast_time() + recover_time()


func mana_cost() -> float:
	var c := player.mana_points(val("cost")) if has_val("cost") else 0.0
	if id == "chain_lightning" and player.has_effect("chain_rapid"):
		c *= Player.CHAIN_RAPID_COST if player.effect_level("chain_rapid") >= StatBlock.FULL else Player.CHAIN_RAPID_COST_WEAK
	return c


func affordable() -> bool:
	if level() <= 0:
		return false
	resource_cost = mana_cost()
	return player.combat.options.b(&"infinite_rage") or player.resource >= resource_cost * player.cost_mult()


func dmg(key := "dmg") -> float:
	return player.spell_base() * val(key) / 100.0


func dur(key := "time") -> float:
	return val(key) * player.duration_mult(tags)


func hit(e: Actor, amount: float, knock := 0.0, piercing := false) -> float:
	return player.spell_hit(e, amount, elem, tags, self, knock, false, piercing)


func cast_time() -> float:
	return CAST / speed()


func recover_time() -> float:
	return RECOVER / speed()


func speed() -> float:
	return player.spam_speed() if elem == "light" and not has_val("cd") else player.cast_speed()


func _begin(aim_vec: Variant) -> void:
	_aim = aim_vec
	_released = false
	player.note_cast(self)
	_windup(aim_vec)
	if cast_big:
		FxSpell.sigil(player.combat.feedback, player.global_position, 20.0, fx_elem(), cast_time() + 0.35)


func _windup(aim_vec: Variant) -> void:
	var dir := aim_direction(aim_vec)
	if absf(dir.x) > 0.1:
		player.set_facing(dir.x)
	var ct := cast_time()
	player.rig.play([[ct, -125.0, Vector2(-1, -2)], [ct + 0.06, -25.0, Vector2(3, 0)]])
	player.anim.pose_stretch = 1.0
	player.set_pose(&"raise")


func _update(_delta: float) -> void:
	if not _released and time >= cast_time():
		_released = true
		recovering = true
		player.anim.pose_stretch = 0.0
		player.anim.kick(1.5, 0.0)
		player.set_pose(&"cast", 0.2)
		FxArt.cast(player.combat.feedback, player, fx_elem(), cast_big)
		if cast_big:
			FxSpell.sigil(player.combat.feedback, player.global_position, 22.0, fx_elem(), 0.45)
		_release(_aim)
	if _released and time >= cast_time() + recover_time():
		finish()


func _release(_aim_vec: Variant) -> void:
	pass


func aim_point(aim_vec: Variant, max_px: float) -> Vector2:
	var from := player.global_position
	var to: Vector2
	if aim_vec is Vector2:
		to = from + (aim_vec as Vector2) * max_px
	else:
		var t := player.current_target(max_px)
		to = t.global_position if t != null else from + player.facing_dir() * max_px * 0.6
	return player.combat.clamp_walkable(from, to)


func point_shape(aim_vec: Variant, max_px: float, r: float) -> Dictionary:
	return shape_ring(aim_point(aim_vec, max_px), r)


func dir_shape(aim_vec: Variant, length: float) -> Dictionary:
	return shape_lane(volley(aim_direction(aim_vec)), length, LANE_W)


func volley(dir: Vector2) -> Array:
	var n := 1 + (int(player.mstat("extra_proj")) if "投射" in tags else 0)
	var out: Array = []
	for i in n:
		out.append(dir.rotated((i - (n - 1) * 0.5) * SPREAD))
	return out


func shoot(kind: Projectile.Kind, dir: Vector2, speed_tiles: float, range_tiles: float, on_hit: Callable,
		home: Actor = null, from := Vector2.INF, art := "") -> Projectile:
	var pr := Projectile.new()
	pr.friendly = true
	pr.src = "sk:" + id
	pr.source = player
	pr.kind = kind
	pr.art = art
	pr.dir = dir
	pr.speed = speed_tiles * TILE
	pr.range_px = range_tiles * TILE
	pr.height = 12.0
	pr.level = player.level
	pr.deal = on_hit
	pr.home = home
	pr.pierce_left = int(player.mstat("proj_pierce")) if "投射" in tags else 0
	pr.trail_elem = fx_elem()
	pr.big = true
	player.combat.add_air(pr, (player.global_position + dir * 8.0) if from == Vector2.INF else from)
	return pr
