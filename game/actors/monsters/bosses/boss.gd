class_name Boss
extends Monster


const RESET_DELAY := 5.0
const HIT_CAP := 0.25

const SLOW_MO := 0.5
const SLOW_SCALE := 0.3
const STUN_DR_WINDOW := 10.0
const HIGHLIGHT := 1.2

const BIG_HINTS := {
	"tusk:leap": "獠牙要跳过来砸地：离开红圈",
	"gravedigger:burrow": "掘墓人要从脚下钻出来：快离开红圈",
	"watch_warden:sweep": "守夜人要横扫：退到扇形外面",
	"watch_warden:shock": "脚下的墓砖要碎了：离开红圈，等守夜人收招再打",
	"watch_warden:raise": "守夜人要唤醒两具骷髅：先清掉它们，再打首领",
	"rot_mother:spew": "溃腐之母要喷毒：绕到扇形外面",
	"blood_queen:rain": "血雨要落下来：躲开每一个红圈",
	"blood_queen:charge": "血之女王要冲锋：往两边躲开那条线",
	"drown_hook:hook": "溺钩要甩钩子：往两边躲开那条线",
	"drown_hook:dive": "溺钩要从水里冲出来：快离开红圈",
	"iron_jaw:smash": "铁颚要砸地：离开红圈，砸完它会喘一会儿",
	"iron_jaw:jet": "闸门要放水了：离开红线，水流会把你冲走",
	"bone_king:cage": "君王要用骨牢关住你：离开红圈；被关住就打碎它",
	"bone_king:spikes": "骨刺一路顶过来：往两边躲",
	"bone_king:flood": "水涌上来了：往中间走，别站在水里",
	"burn_throat:spit": "灼喉要喷火：往两边躲开那条线",
	"burn_throat:dive": "灼喉要从脚下钻出来：快离开红圈",
	"anvil_boss:mold": "地上要一条条烧红：看着亮的条，站到另一条上",
	"furnace_lord:mark": "脚下烧红了：快走开",
	"furnace_lord:suck": "炉门开了，它在往里吸：往外走，打断四角的风箱铁链",
	"thousand_face:split": "它分成了好几个：发虚的是假的，打错了会炸",
	"salt_hag:pickle": "脚下画了圈：快走出去，被腌住就动不了",
	"tide_caller:bell": "他要去敲钟，那一边的走道会淹：抢先敲响那口钟",
	"tide_lord:name": "地上亮起一个名字：那块平台要淹了，快离开",
	"tide_lord:lot": "他要甩签：躲开那条线；被抽中了就去碰一下随潮者，签会转给它",
	"tide_lord:undertow": "暗流往外拖：往中间走，或者站到木桩旁边",
	"tide_lord:great_tide": "大潮来了：平台一块接一块淹，往中间退",
	"tide_lord:last_page": "全场的水往中间冲：站到正中那块干地上",
	"dark_god:rain": "血雨要落下来：躲开每一个红圈",
	"dark_god:charge": "它要冲过来：往两边躲开那条线",
	"dark_god:cage": "脚下要立起骨牢：离开红圈；被关住就打碎它",
	"dark_god:spikes": "骨刺一路顶过来：往两边躲",
	"dark_god:flood": "水涌上来了：往中间走",
	"dark_god:suck": "它在往里吸：往外走",
	"dark_god:mold": "地上要一条条烧红：看着亮的条，站到另一条上",
	"dark_god:whisper": "低语压过来了：别站着不动",
	"kamen:smash": "卡缅要砸冰：躲开那条线，砸开的冰缝冒寒气，别站上去",
	"kamen:coins": "金币撒下来了：躲开红圈，金币那一圈冰面更滑",
	"whitethroat:dark": "白喉躲在暗处，打不疼：先点着四角的火堆，让它没处躲",
	"whitethroat:pounce": "白喉要扑过来：往两边躲开那条线，扑空了回身打",
	"whitethroat:drag": "被咬住了，它在把你往暗处拖：挣开以后快回火边",
	"vasily:p1": "屋里唯一的光是他的灯：站在他的光里才不冷，离他近又会挨打，找好位置",
	"vasily:p2": "他抱起孩子往门口走：打到他松手，孩子掉下来变成冰",
	"vasily:drop": "孩子冻成了冰：在旁边点着火，冰化开孩子就得救，他会跪下",
	"vasily:p3": "他走出了门，白毛风来了：躲冰柱背风的一面，他每一阵都撞碎一根，抓紧打",
	"vasily:tug": "救下的孩子拽住了他的衣角：他踉跄了，快打",
}

var boss_id: StringName

var echo := false
const ECHO_TINT := Color(0.72, 0.8, 1.0)

const ECHO_RAIN := 1.5
const ECHO_CD := 0.8
const ECHO_TRAIL_STEP := 1.2 * 32.0
const ECHO_WHISPER := 0.6
const ECHO_FIRE_EVERY := 1.2
const ECHO_DECOY_HEAL := 0.12
var arena_center := Vector2.ZERO
var arena_radius := 7.5 * TILE
var minions: Array[Monster] = []

var _away := 0.0


func title() -> String:
	return String(def.name) + ("的回响" if echo else "")

var _stun_n := 0
var _stun_t := -100.0


func _ready() -> void:
	super._ready()
	hit_cap = HIT_CAP
	_echo_look()
	head_bar = false
	revivable = false
	knockback_resist = 1.0
	boss_id = kind
	if arena_center == Vector2.ZERO:
		arena_center = global_position


func _fight(_delta: float, _p: Actor) -> Vector2:
	return Vector2.ZERO


func player_in_arena() -> bool:
	var p := _player()
	return p != null and p.global_position.distance_to(arena_center) <= arena_radius


func _update_awareness(p: Actor) -> void:
	if p != null and player_in_arena() and not aware:
		notice(false)


func _think(delta: float, p: Actor) -> Vector2:
	if not aware:
		return Vector2.ZERO
	if p != null and player_in_arena():
		_away = 0.0
		return _fight(delta, p)

	_away += delta
	if _away >= RESET_DELAY:
		reset_fight()
		return Vector2.ZERO
	var to := home - global_position
	return to.normalized() * move_speed if to.length() > 8.0 else Vector2.ZERO


func reset_fight() -> void:
	clear_telegraphs()
	_reset_ai()
	global_position = home
	life = max_life
	_vuln_left = 0.0
	aware = false
	_away = 0.0
	for m in minions:
		if is_instance_valid(m) and not m.dead:
			m.queue_free()
	minions.clear()
	go(&"idle")
	_setup()
	_echo_look()


func _echo_look() -> void:
	if echo:
		anim.tint = echo_tint()
		_tint0 = anim.tint


func echo_tint() -> Color:
	return ECHO_TINT


func echo_trail(at: Vector2) -> void:
	var pool := BloodPool.new()
	pool.level = level
	pool.radius = 16.0
	pool.duration = 4.0
	pool.damage_ratio = 0.02 * damage_mult
	combat.add_ground(pool, at)


func echo_fire(at: Vector2) -> void:
	var pool := BloodPool.new()
	pool.fire = true
	pool.level = level
	pool.radius = 20.0
	pool.duration = 3.5
	pool.damage_ratio = 0.02 * damage_mult
	FxLib.fire_burst(combat.feedback, at, 16.0)
	combat.add_ground(pool, at)


func call_minion(k: StringName, pos: Vector2, cap := -1) -> Monster:
	minions.assign(minions.filter( func(m: Variant) -> bool: return is_instance_valid(m) and not m.dead))
	if cap >= 0 and minions.size() >= cap:
		return null
	var m := summon(k, pos)
	minions.append(m)
	return m


func arena_point(angle: float, ratio := 0.8) -> Vector2:
	var p := arena_center + Vector2.from_angle(angle) * arena_radius * ratio
	return combat.map.nearest_walkable(p) if combat.map != null else p


func stun(seconds: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _stun_t > STUN_DR_WINDOW:
		_stun_n = 0
	_stun_t = now
	var s := seconds * pow(0.5, _stun_n)
	_stun_n += 1
	if s >= 0.2:
		super.stun(s)


func big_warning(move: String) -> void:
	var c := combat.session.hero
	if c.is_empty() or combat.session.tier() != 0:
		return
	var key := String(boss_id) + ":" + move
	var seen: Dictionary = c.get_or_add("seen_bigs", {})
	if seen.has(key):
		return
	seen[key] = true
	combat.session.mark_dirty()
	Engine.time_scale = SLOW_SCALE
	get_tree().create_timer(SLOW_MO, true, false, true).timeout.connect( func(): Engine.time_scale = 1.0)
	combat.feedback.highlight_until = Time.get_ticks_msec() + int(HIGHLIGHT * 1000.0)
	if combat.on_big_warning.is_valid() and BIG_HINTS.has(key):
		combat.on_big_warning.call(BIG_HINTS[key])


func _on_died() -> void:
	_begin_death()
	for m in minions:
		if is_instance_valid(m) and not m.dead:
			m.die()
	minions.clear()
	combat.feedback.play(StringName(prm("sfx_death", "")))
	combat.feedback.shake(1.0)
	combat.feedback.flash(Color(1.0, 0.9, 0.7), 0.3)
	FxLib.dust_ring(combat.feedback, global_position, 18, radius * 2.0, 90.0)
	_finish_death(true)


func _exit_tree() -> void:
	super._exit_tree()
	Engine.time_scale = 1.0
