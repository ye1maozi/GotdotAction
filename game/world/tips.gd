class_name Tips
extends RefCounted


const CHECK := 0.5
const TIP_TIME := 4.0
const CROWD_RANGE := 96.0
const CROWD_COUNT := 3
const LOW_LIFE := 0.4

const TEXT := {
	&"bash": "被围住了：后退拉开、喝药，或者点右上角「技能」学能解围的技能",
	&"loot": "走到装备旁边会自动捡起，右上角「自动拾取」可以关",
	&"picked": "打开「背包」点新装备，能和身上穿的比一比",
	&"potion": "血少了按「药」喝药水，回城会自动补满",
	&"skill_point": "有技能点了：点右上角发光的「技能」加点，所有技能一开始就能学",
	&"elite": "金名的是精英：脚下光环的颜色是它的能力（红火焰、蓝闪电、白冰冷、紫吸血）",
	&"champion": "蓝名的是冠军怪：血厚、伤害高，掉得也更好",
	&"unique": "有名字的金怪每次进这张图都在，掉得最好",
	&"lock": "点一下敌人可以手动锁定它，点空地解除",
	&"bag_full": "背包满了：点「回城」把不要的装备卖掉或分解",
	&"waypoint": "新地图解锁后，可以在传送点查看路线并前往",
	&"side": "附近有个入口通往支线：路不长，尽头有大宝箱",
	&"attack_slot": "右下的「%s」键也能放技能：在「技能」里把图标拖上去，拖走就变回普通攻击",
	&"high_level": "红名的怪比你高 10 级以上，打你会疼很多：会躲、血厚才打得过，打不过就先去练练",
}

var world: World
var _queue: Array[String] = []
var _show_left := 0.0
var _check := CHECK


func _init(w: World) -> void:
	world = w


func enabled() -> bool:
	return world._session.options.value("tips") == 0


func seen() -> Array:
	return world._session.profile.get_or_add("seen_tips", [])


static func reset(session: CharacterSession) -> void:
	session.profile["seen_tips"] = []
	session.profile["seen_monsters"] = []


func event(id: StringName) -> void:
	_try(id, String(TEXT.get(id, "")))


func tick(delta: float) -> void:
	_show_left -= delta
	if _show_left <= 0.0 and not _queue.is_empty():
		world.hud.show_tip(_queue.pop_front(), TIP_TIME)
		_show_left = TIP_TIME + 0.4
	_check -= delta
	if _check > 0.0:
		return
	_check = CHECK
	if not enabled() or world.level == null or world._session.hero.is_empty() or world.in_intro_fight():
		return
	var p := world.player
	if p == null or p.dead:
		return
	var c := world._session.hero

	var near := 0
	for e in world.combat.enemies():
		var m := e as Monster
		if m == null or m.dead or not m.aware or not m.on_screen():
			continue
		if m.global_position.distance_to(p.global_position) < CROWD_RANGE:
			near += 1
		if Progression.level_gap(m.level, p.level) > Progression.GAP_FREE:
			_try(&"high_level", TEXT.high_level)
		if m is Boss:
			if m.kind == &"gravedigger":
				_try(&"lock", TEXT.lock)
		elif m.has_meta(&"unique"):
			_try(&"unique", TEXT.unique)
		elif m.elite:
			_try(&"elite", TEXT.elite)
		elif m.champion:
			_try(&"champion", TEXT.champion)
	if near >= CROWD_COUNT:
		_try(&"bash", TEXT.bash)
	if p.life < p.max_life * LOW_LIFE and p.potions > 0:
		_try(&"potion", TEXT.potion)
	if int(c.get("skill_points", 0)) > 0:
		_try(&"skill_point", TEXT.skill_point)
	if not "attack_slot" in seen() and SkillSlots.at(world._session, 0) == SkillDefs.basic_id(world._session.class_id()):
		for i in range(1, SkillSlots.COUNT):
			if SkillSlots.at(world._session, i) != "":
				_try(&"attack_slot", TEXT.attack_slot % SkillDefs.display_name(SkillDefs.basic_id(world._session.class_id())))
				break
	if world.loot_on_screen():
		_try(&"loot", TEXT.loot)
	var g := world.level.grid
	if g.side_pos != Vector2.INF and g.side_pos.distance_to(p.global_position) < 200.0:
		_try(&"side", TEXT.side)


func _try(id: StringName, text: String) -> void:
	if text == "" or not enabled() or String(id) in seen():
		return
	seen().append(String(id))
	_queue.append(text)
