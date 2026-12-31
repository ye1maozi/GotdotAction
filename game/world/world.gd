class_name World
extends Node

const Level = preload("res://game/world/level.gd")
const Layout = preload("res://game/world/map_layout.gd")
const TownSequence = preload("res://game/quests/town_sequence.gd")
const Endgame = preload("res://game/core/endgame_rewards.gd")
const Drops = preload("res://game/items/world_drops.gd")
const Merchant = preload("res://game/items/merchant.gd")


signal to_char_select
signal quit_game


signal avatar_fight(boss: StringName)

const PORTAL_CAST := 3.0
const WAYPOINT_TAP := 28.0
const DOOR_TAP := 30.0
const CLEAR_PORTAL_GAP := 64.0
const DEATH_DELAY := 1.0
const GOLD_LOSS := 0.1
const LOOT_SPREAD := 22.0
const ELITE_LEVEL_BONUS := Level.Encounter.ELITE_LEVEL_BONUS
const ARENA_RADIUS := 7.5 * 32.0
const SANCTUM_RADIUS := 8.5 * 32.0
const BOSS_LEVEL_BONUS := 1
const HINT_CHECK := 0.5
const PLAYER_LIGHT := Color(1.0, 0.85, 0.65)
const PLAYER_LIGHT_RADIUS := 170.0

const PLAYER_LIGHT_ENERGY := 0.55


const FACILITIES := {
	&"merchant": {"prop": "shop", "stand": Vector2(2.5, 1.5), "npc": &"mara", "tag": "商人", "who": "玛拉", "role": "灰石村的商人", "action": "交易", "color": Color(0.55, 0.35, 0.2)},
	&"alchemy": {"prop": "alchemy", "stand": Vector2(2.5, 1.5), "npc": &"eileen", "tag": "炼金师", "who": "艾琳", "role": "炼金师", "action": "炼金", "color": Color(0.3, 0.4, 0.6)},
	&"gamble": {"prop": "tent", "stand": Vector2(1.5, 1.5), "npc": &"kuber", "tag": "赌徒", "who": "独眼库伯", "role": "赌徒", "action": "赌博", "color": Color(0.5, 0.45, 0.2)},
	&"stash": {"prop": "stash", "stand": Vector2(0.5, 1.5)},
}

const TOWN_KEEPERS := {
	&"duanqiao": {
		&"merchant": {"npc": &"sal", "who": "萨尔", "role": "打捞商", "tag": "打捞商", "color": Color(0.35, 0.45, 0.5)},
		&"alchemy": {"npc": &"nora", "who": "诺拉", "role": "药师", "tag": "药师", "color": Color(0.3, 0.5, 0.42)},
		&"gamble": {"npc": &"shell", "who": "贝壳婆婆", "role": "赌徒", "tag": "赌徒", "color": Color(0.42, 0.34, 0.55)},
	},
	&"roofs": {
		&"merchant": {"npc": &"koban", "who": "科班", "role": "捞货的", "tag": "捞货的", "color": Color(0.5, 0.44, 0.2)},
		&"alchemy": {"npc": &"sag", "who": "老萨格", "role": "熬盐的", "tag": "熬盐的", "color": Color(0.45, 0.42, 0.36)},
		&"gamble": {"npc": &"kailo", "who": "凯洛", "role": "捞瓶子的", "tag": "捞瓶子的", "color": Color(0.24, 0.4, 0.42)},
	},
	&"hearth": {
		&"merchant": {"npc": &"fyodor", "who": "费多尔", "role": "货郎", "tag": "货郎", "color": Color(0.4, 0.34, 0.22)},
		&"alchemy": {"npc": &"savely", "who": "老萨韦利", "role": "烧炭的", "tag": "烧炭的", "color": Color(0.3, 0.28, 0.26)},
		&"gamble": {"npc": &"dasha", "who": "达莎", "role": "凿冰的", "tag": "凿冰的", "color": Color(0.38, 0.46, 0.56)},
	},
	&"xuantie": {
		&"merchant": {"npc": &"brun", "who": "老布伦", "role": "矿工头", "tag": "矿工头", "color": Color(0.5, 0.36, 0.22)},
		&"alchemy": {"npc": &"vera", "who": "薇拉", "role": "铸工", "tag": "铸工", "color": Color(0.55, 0.32, 0.2)},
		&"gamble": {"npc": &"knocker", "who": "敲石人", "role": "赌徒", "tag": "敲石人", "color": Color(0.4, 0.36, 0.42)},
	},
	&"wangmen": {
		&"merchant": {"npc": &"sal", "who": "萨尔", "role": "打捞商", "tag": "打捞商", "color": Color(0.35, 0.45, 0.5)},
		&"alchemy": {"npc": &"eileen", "who": "艾琳", "role": "炼金师", "tag": "炼金师", "color": Color(0.3, 0.4, 0.55)},
		&"gamble": {"npc": &"knocker", "who": "敲石人", "role": "赌徒", "tag": "敲石人", "color": Color(0.4, 0.36, 0.42)},
	},
}

const TALKERS := {
	&"lia": {"who": "莉娅", "role": "见习修女", "color": Color(0.75, 0.72, 0.68)},
	&"gregor": {"who": "格雷戈", "role": "守夜人", "color": Color(0.45, 0.45, 0.5)},
}

const SHRINE_EXP := 1.5
const SHRINE_MF := 100.0
const SHRINE_DAMAGE := 1.3
const SHRINE_SPEED := 30.0

const REVIVE_SAFE := 2.0
const REVIVE_PER_TRIP := 2
const REVIVE_PUSH_R := 110.0
const REVIVE_PUSH := 56.0
const BOSS_BONUS_OFFER := 30.0
const BOSS_BONUS_GOLD := 4.0
const BOSS_BONUS_MATS := {"ess_magic": 2, "ess_rare": 1}
const POWER_AD_OFFER := 30.0
const POWER_AD_BONUS := 0.5

const SEALED_CHANCE := 0.25
const SEALED_ROLLS := 2
const SEALED_GOLD := 3.0
const POTION_OFFER_AT := 1
const POTION_OFFER := 20.0
const ALTAR_TIME := 900.0
const ALTAR_EXP := 2.0
const ALTAR_MF := 50.0
const POWER_TIME := 900.0
const POWER_MULT := 1.1
const ALTAR_SPOTS := [Vector2(-4.5, 1.5), Vector2(4.5, 1.5), Vector2(-3.5, 3.0), Vector2(3.5, 3.0), Vector2(-5.5, -1.5),
	Vector2(5.5, -1.5), Vector2(0.0, 4.0), Vector2(-6.5, 3.0), Vector2(6.5, 3.0)]

const DUMMY_SPOTS := [Vector2(-6.5, 3.5), Vector2(6.5, 3.5), Vector2(-7.5, 0.5), Vector2(7.5, 0.5), Vector2(-5.5, 5.5),
	Vector2(5.5, 5.5), Vector2(0.0, 6.5), Vector2(-8.5, -2.5), Vector2(8.5, -2.5), Vector2(-4.5, 7.0), Vector2(4.5, 7.0)]

const STASH_SPOTS := [Vector2i(-3, 1), Vector2i(-4, 0), Vector2i(-3, 2), Vector2i(-5, 1), Vector2i(-2, 3), Vector2i(4, 2),
	Vector2i(5, 1), Vector2i(2, 3), Vector2i(-4, 3), Vector2i(5, 3), Vector2i(0, 4), Vector2i(-1, 4), Vector2i(1, 4), Vector2i(3, 4)]
const ALTAR_EXIT_CLEAR := 5.0 * 32.0
const UNIQUE_EXIT_GAP := 320.0
const SIGIL_GUARDS := [[&"leech", &"cold"], [&"swift", &"fire"], [&"tough", &"lightning"]]
const SIGIL_GUARD_GAP := 14.0

const SLUICE_GUARDS := {&"canal_ward": [&"drowned_sergeant", &"bone_crossbow", 3], &"royal_drains": [&"sunken_colossus", &"bloat_toad", 2],
	&"foundry_hall": [&"lava_giant", &"slag_golem", 2]}
const PICKUP_RANGE := 56.0
const AUTO_ITEM_DELAY := 0.6
const AUTO_ITEM_DELAY_SPECIAL := 1.8
const BOSS_RED := Color(1.35, 0.7, 0.65)
const TALK_RANGE := 44.0
const STASH_NEAR := 30.0
const MERC_NPC := &"reg"
const RECORDER := &"wend"
const RECORDER_TOWNS := [&"wangmen", &"roofs"]
const RECORDER_BOARD_LINES := ["别的地方来的名字……还没送到我这儿。", "排行榜还没准备好。等等吧，到时候我刻一块大的。"]
const RECORDER_SPOTS := [Vector2(-3.0, -1.5), Vector2(3.0, -1.5), Vector2(-4.0, 0.5), Vector2(4.0, 0.5), Vector2(-2.5, 2.5),
	Vector2(2.5, 2.5), Vector2(-5.5, 1.5), Vector2(5.5, 1.5), Vector2(0.0, 3.5)]
const MERC_OFFSET := Vector2(-22, 8)
const MERC_REVIVE_LINES := ["我让人去抬。抬人的钱是抬人的，不是我的。", "……抬回来了。还喘气，还能打。", "册子上这个名字，今天不用划。"]

var combat := Combat.new()
var view: SubViewport
var player: Player
var merc: Merc
var camera: FollowCamera
var lighting: Lighting
var hud: Hud
var ui: CanvasLayer
var level: Level
var session_time := 0.0

var _stash: Level
var _parent_stash: Level
var _echo_level: Level
var _echo_gate: EchoGate
var _view_box: SubViewportContainer
var _echo_mat: ShaderMaterial
var _town_portal: TownPortal
var _cast := -1.0
var _bag_full_warned := false
var _goal_pending := false
var _fresh_unlock: StringName = &""
var _region_ambient: Variant = null
var _boss_red := false
var _popup: Control
var _loot_rng := RandomNumberGenerator.new()
var _hint_t := 0.0
var _intro: Intro
var _revive_boss: Actor = null
var _abyss_note := ""
const ABYSS_RESTART_TEXT := "这个版本的深渊之力从第 1 层重新算，你的深渊已经调到第 1 层。\n\n"\
+ """打倒第四幕起的 Boss（暗黑之神、潮主奥德温、向导瓦西里、第七幕的 Boss），就给它的力、开下一层，下次自动往下一层。层数所有 Boss 一起算，一层一层往上打。

""" + "打不过的那一层，自动退回一层，在比它浅 1～5 层的地方打倒 Boss 还能拿力（5 次）。\n\n"\
+ "以前拿到的力都还在，记录员那里的最深记录也不变。"
var _revives_left := REVIVE_PER_TRIP
var shrine_buff := {"kind": &"", "left": 0.0}
var tips := Tips.new(self)
var _finale := preload("res://game/quests/campaign_ending.gd").new(self)
var _tides := preload("res://game/world/tide_events.gd").new(self)
var _objects := preload("res://game/quests/quest_objects.gd").new(self)
var _snow := preload("res://game/world/frost_events.gd").new(self)
var _regions := preload("res://game/world/region_builder.gd").new(self)
var _stream := preload("res://game/world/world_stream.gd").new(self)


var _session: CharacterSession
const QuestCompletion = preload("res://game/quests/quest_completion.gd")
var _quest_completion: QuestCompletion


var _presentation := SceneFeedback.new()


func _init(active: CharacterSession, audio: GameAudio = null) -> void:
	_presentation.bind(self, audio, active.options)
	add_child(_presentation)
	_session = active
	_quest_completion = QuestCompletion.new(active)
	combat.session = active


func _enter_tree() -> void:
	combat.bind(self, _presentation)


func _ready() -> void:
	_session.journal.changed.connect(_on_quest_changed)
	_session.saving.connect(_remember_map_fog)
	InputActions.ensure_defaults()
	_build_view()
	_build_ui()


func _exit_tree() -> void:
	_stream.reset(level)
	if _session != null and _session.journal.changed.is_connected(_on_quest_changed):
		_session.journal.changed.disconnect(_on_quest_changed)
	if _session != null and _session.saving.is_connected(_remember_map_fog):
		_session.saving.disconnect(_remember_map_fog)
	if is_instance_valid(level):
		level.encounter.deactivate()
	combat.release()
	if _popup != null:
		get_tree().paused = false
	if _stash != null:
		_stash.free()
		_stash = null
	if _parent_stash != null:
		_parent_stash.free()
		_parent_stash = null


func after_delay(seconds: float, callback: Callable, region: Level = null) -> void:
	var room := region.get_instance_id() if region != null else 0
	get_tree().create_timer(seconds).timeout.connect(_run_delayed.bind(_session, room, callback))


func _run_delayed(session: CharacterSession, room: int, callback: Callable) -> void:
	if not is_inside_tree() or is_queued_for_deletion() or session.closed or session != _session:
		return
	if room != 0 and (not is_instance_valid(level) or level.get_instance_id() != room):
		return
	if callback.is_valid():
		callback.call()


func _build_view() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	var container := SubViewportContainer.new()
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.add_child(container)
	_view_box = container
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view = SubViewport.new()
	view.snap_2d_transforms_to_pixel = true
	view.snap_2d_vertices_to_pixel = true
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	container.add_child(view)


	var ground := Node2D.new()
	ground.name = "FxGround"
	view.add_child(ground)
	var air := Node2D.new()
	air.name = "FxAir"
	air.z_index = 3
	view.add_child(air)
	combat.fx_ground = ground
	combat.fx_air = air
	FxAtmos.setup(combat.feedback)

	player = Player.new()
	player.session = _session
	preload("res://game/fx/player_feedback.gd").attach(player)
	view.add_child(player)
	combat.player = player
	combat.on_summon = _on_summoned
	combat.on_search = _search_corpse
	combat.on_big_warning = func(text: String): hud.show_tip(text, 3.0)
	player.died.connect(_on_player_died)
	CrashTrail.where = _trail_state
	player.damaged.connect(_on_player_damaged)
	player.ride_refused.connect(_on_ride_refused)
	camera = FollowCamera.new()
	camera.target = player
	view.add_child(camera)
	camera.make_current()
	lighting = Lighting.new()
	add_child(lighting)
	lighting.setup(view)
	LightSource.attach(player, PLAYER_LIGHT, PLAYER_LIGHT_RADIUS, PLAYER_LIGHT_ENERGY, 0.0, Vector2(0, -8))
	var preview := AimPreview.new()
	preview.player = player
	ground.add_child(preview)
	var marker := TargetMarker.new()
	marker.player = player
	air.add_child(marker)
	if not _session.hero.is_empty():
		player.potions = int(_session.hero.get("potions", Player.POTION_MAX))
	refresh_stats()
	player.life = player.max_life


func _build_ui() -> void:
	hud = Hud.new()
	add_child(hud)
	hud.bind(player, view)
	hud.menu_pressed.connect(open_pause)
	hud.skills_pressed.connect(open_skills)
	hud.portal_pressed.connect(_on_portal_pressed)
	hud.bag_pressed.connect(open_inventory)
	hud.place_picked.connect(_on_place_picked)
	hud.big_map.places_source = _town_places
	hud.minimap.regions_source = _stream.map_regions
	hud.minimap.exploration_changed.connect(_on_map_explored)
	hud.world_tapped.connect(_on_world_tapped)
	hud.loot_tapped.connect(_on_loot_tapped)
	hud.quest_tapped.connect(_on_quest_tapped)
	hud.pickup_pressed.connect(_on_pickup_pressed)
	hud.talk_pressed.connect(_on_talk_pressed)
	ui = CanvasLayer.new()
	ui.layer = 10
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)


func _make_level(id: StringName, roads := true) -> Level:
	return _regions._make_level(id, roads)


func _make_stage(id: StringName) -> Level:
	return _regions._make_stage(id)


func _place_cave(lv: Level, g: MapGrid, n: int, lr: Array) -> void:
	_snow._place_cave(lv, g, n, lr)


func _signpost_pillar(lv: Level) -> void:
	_snow._signpost_pillar(lv)


func _place_shelter(lv: Level, g: MapGrid, rect: Rect2i) -> void:
	_snow._place_shelter(lv, g, rect)


func _place_statues(lv: Level, lr: Array, diff: int, rng: RandomNumberGenerator) -> void:
	_snow._place_statues(lv, lr, diff, rng)


func _place_coffins(lv: Level, lr: Array, diff: int, rng: RandomNumberGenerator) -> void:
	_snow._place_coffins(lv, lr, diff, rng)


func _free_ice_person(i: int) -> void:
	_snow._free_ice_person(i)


func _on_fire_owned(f: Campfire) -> void:
	_snow._on_fire_owned(f)


func _on_fire_lit(f: Campfire) -> void:
	_snow._on_fire_lit(f)


func _spawn_taker(f: Campfire, lv: Level, lr: Array, diff: int) -> void:
	_snow._spawn_taker(f, lv, lr, diff)


func _setup_mob(lv: Level, m: Monster, lr: Array, diff: int, rng: RandomNumberGenerator) -> void:
	lv.encounter.register(m, lr, diff, rng, _on_monster_died)


func _tick_shrines(delta: float, pos: Vector2) -> void:
	for sh in level.shrines:
		if not sh.used and pos.distance_to(sh.global_position) < Shrine.RADIUS:
			sh.use()
			var kind := Shrine.roll(_loot_rng)
			var k: Dictionary = Shrine.KINDS[kind]
			shrine_buff = {"kind": kind, "left": Shrine.DURATION}
			refresh_stats()
			hud.show_toast("%s：%s，持续 2 分钟" % [k.name, k.desc], 2.6)
			combat.feedback.play(&"shrine")
	var buffs: Array = []
	if float(shrine_buff.left) > 0.0:
		shrine_buff.left = float(shrine_buff.left) - delta
		var k: Dictionary = Shrine.KINDS[shrine_buff.kind]
		buffs.append({"short": k.short, "left": shrine_buff.left, "color": k.color})
		if float(shrine_buff.left) <= 0.0:
			refresh_stats()
	if altar_left() > 0.0:
		_session.hero.altar_left = altar_left() - delta
		buffs.append({"short": "经", "left": altar_left(), "color": Color(0.55, 0.08, 0.1)})
		if altar_left() <= 0.0:
			refresh_stats()
	if power_left() > 0.0:
		_session.hero.power_left = power_left() - delta
		buffs.append({"short": "全", "left": power_left(), "color": Color(0.75, 0.55, 0.15)})
		if power_left() <= 0.0:
			refresh_stats()
	hud.bars.buffs = buffs


func _auto_refill_potions() -> void:
	var c := _session.hero
	if c.is_empty() or _session.options.value("auto_potions") != 0:
		return
	var n := Merchant.buy_potions(_session, Player.POTION_MAX, player.potions)
	if n <= 0:
		return
	player.potions += n
	hud.show_toast("自动补满药水 ×%d（%s 金币）" % [n, UiKit.gold_text(n * Merchant.potion_price(_session))], 2.0)


func in_intro_fight() -> bool:
	return _intro != null and _intro.fighting


func loot_on_screen() -> bool:
	if level == null:
		return false
	for n in level.loot.get_children():
		var g := n as GroundLoot
		if g != null and not g.auto_pickup() and g.landed() and LootLabels.shown(g) and g.global_position.distance_to(player.global_position) < 260.0:
			return true
	return false


static func zone_level(lr: Array, zone: int) -> int:
	return Level.Encounter.zone_level(lr, zone)


func _spawn_quest_things(lv: Level, lr: Array, rng: RandomNumberGenerator) -> void:
	_objects._spawn_quest_things(lv, lr, rng)


func _spawn_quest_objects(lv: Level) -> void:
	_objects._spawn_quest_objects(lv)


func _dry_spot(lv: Level, at: Vector2) -> Vector2:
	return _objects._dry_spot(lv, at)


func _place_sluice(lv: Level, n: int, at: Vector2) -> void:
	_objects._place_sluice(lv, n, at)


func _spawn_sluice_guard(lv: Level, lr: Array, rng: RandomNumberGenerator, sg: Array, at: Vector2) -> void:
	_objects._spawn_sluice_guard(lv, lr, rng, sg, at)


func _place_object(lv: Level, kind: String, at: Vector2) -> QuestObject:
	return _objects._place_object(lv, kind, at)


func _place_page(lv: Level, page: int, at: Vector2, fly := false) -> void:
	_objects._place_page(lv, page, at, fly)


func _spot_near_great(g: MapGrid, off: Vector2) -> Vector2:
	return Layout._spot_near_great(g, off)


func _spot_nth(g: MapGrid, n: int) -> Vector2:
	return Layout._spot_nth(g, n)


func _spots_apart(g: MapGrid, n: int) -> Array[Vector2]:
	return Layout._spots_apart(g, n)


func _spot_far(g: MapGrid, off: Vector2) -> Vector2:
	return Layout._spot_far(g, off)


func _check_quest_objects() -> void:
	_objects._check_quest_objects()


func _object_locked(o: QuestObject) -> String:
	return _objects._object_locked(o)


func _open_damper(n: int) -> void:
	_objects._open_damper(n)


func _open_sluice(n: int) -> void:
	_objects._open_sluice(n)


func _drop_quest_item(kind: String, at: Vector2, owner: Level = null) -> void:
	_objects._drop_quest_item(kind, at, owner if owner != null else level)


func _area_level() -> int:
	var lr := RegionDefs.level_range(level.region, _session.tier())
	return int(lr[1]) if not lr.is_empty() else 1


func _tick_clear() -> void:
	var on := level != null and level.region == &"bat_pit_2" and _session.quests.state(&"bats") == "active" and not _session.quests.flag("bats")
	if not on:
		if _session.quests._clear_left >= 0:
			_session.quests.set_clear_left(-1)
		return
	var left := level.encounter.living_monsters()
	if left.is_empty() and level.encounter.fire_all_waves():
		return
	if left.size() != _session.quests._clear_left:
		_session.quests.set_clear_left(left.size())
		if left.is_empty():
			_session.quests.set_flag("bats")
			_session.quests.set_clear_left(-1)
			combat.feedback.play(&"quest_done", -4.0, 0.0)
			hud.show_toast("蝙蝠窝清干净了 · 回去告诉布兰", 2.6)
			_quest_update()
			return
		hud.bars.quest_text = _quest_text(level.region)
	if left.size() <= 5:
		for m: Monster in left:
			m.add_to_group(&"quest_targets")


func _spawn_unique(lv: Level, lr: Array, rng: RandomNumberGenerator) -> void:
	var u: Dictionary = RegionDefs.get_def(lv.region).get("unique", {})
	if u.is_empty() or not MonsterDefs.DEFS.has(u.kind):
		return
	var g := lv.grid
	var at := Vector2.INF
	for mk in g.markers:
		if String(mk.type) == "GreatChest":
			at = g.nearest_walkable(MapGrid.center(mk.cell) + Vector2(0, MapGrid.TILE * 2.5))
	if at == Vector2.INF:
		var cands: Array = []
		for mk in g.markers:
			var p := MapGrid.center(mk.cell)
			if String(mk.type) != "Spawn" or g.zone_at(p) != 2:
				continue
			if g.exit_pos != Vector2.INF and p.distance_to(g.exit_pos) < UNIQUE_EXIT_GAP:
				continue
			if g.boss_pos != Vector2.INF and p.distance_to(g.boss_pos) < UNIQUE_EXIT_GAP:
				continue
			cands.append(p)
		if cands.is_empty():
			return
		at = cands[rng.randi_range(0, cands.size() - 1)]
	var d: Dictionary = MonsterDefs.DEFS[u.kind].duplicate()
	var sc := float(u.get("scale", 1.0))
	d["name"] = u.name
	d["elite"] = true
	d["life"] = float(d.get("life", 1.0)) * float(u.get("life", 1.0))
	d["radius"] = float(d.get("radius", 6.0)) * sc
	d["knock_resist"] = maxf(float(d.get("knock_resist", 0.0)), 0.6)
	if u.has("tint"):
		d["tint"] = u.tint
	d.merge(u.get("def", {}), true)
	var m := MonsterDefs.create(u.kind)
	m.def = d
	m.position = at
	lv.actors.add_child(m)
	m.bob.scale *= sc
	if not lr.is_empty():
		m.set_level(int(lr[1]) + ELITE_LEVEL_BONUS)
	m.affixes.assign(u.get("affixes", []))
	MonsterAffixes.apply(m)
	m.ensure_ring()
	m.set_meta(&"unique", String(u.name))
	if u.get("flee_light", false):
		m.set_meta(&"flee_light", true)
	m.died.connect(_on_monster_died)
	for e in u.get("minions", []):
		for k in rng.randi_range(int(e[1]), int(e[2])):
			var f := MonsterDefs.create(e[0])
			f.position = g.nearest_walkable(at + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(20.0, 40.0))
			lv.actors.add_child(f)
			if not lr.is_empty():
				f.set_level(int(lr[1]))
			f.died.connect(_on_monster_died)


func _spawn_boss(lv: Level, lr: Array) -> void:
	var g := lv.grid
	var id: StringName = RegionDefs.get_def(lv.region).get("boss", &"")
	if id == &"" or g.boss_pos == Vector2.INF or not MonsterDefs.DEFS.has(id):
		return
	var b := MonsterDefs.create(id) as Boss
	b.echo = RegionDefs.is_echo(lv.region)
	b.position = g.boss_pos
	if RegionDefs.get_def(lv.region).get("kind") == "fixed":
		b.arena_center = g.boss_pos
		b.arena_radius = SANCTUM_RADIUS
	else:
		var block := MapGrid.cell_of(g.boss_pos) / MapGenerator.BLOCK
		b.arena_center = MapGrid.center(block * MapGenerator.BLOCK + Vector2i(MapGenerator.BLOCK / 2, MapGenerator.BLOCK / 2)) - Vector2(MapGrid.TILE, MapGrid.TILE) * 0.5
		b.arena_radius = ARENA_RADIUS
	b.arena_center += lv.position
	lv.actors.add_child(b)
	if not lr.is_empty():
		b.set_level(int(lr[1]) + BOSS_LEVEL_BONUS)
	var bm := Tiers.boss_mult(Tiers.eff(_session.tier(), lv.region) if not _session.hero.is_empty() else 0, b.echo)
	b.max_life *= float(bm.life)
	b.life = b.max_life
	b.damage_mult *= float(bm.dmg)
	b.died.connect(_on_monster_died)
	b.died.connect(_on_boss_died)
	b.damaged.connect(_on_boss_hurt.bind(lv), CONNECT_ONE_SHOT)
	lv.boss = b


func _on_summoned(m: Monster) -> void:
	m.died.connect(_on_monster_died)


const ECHO_GATE_SPOTS := [Vector2(-4.5, -0.5), Vector2(-4.5, 1.5), Vector2(4.5, 1.5), Vector2(0.0, 3.5), Vector2(-3.5, 3.0), Vector2(3.5, 3.0)]
const ECHO_GATE_CLEAR := 3.0 * 32.0
const ECHO_SHADER := "\nshader_type canvas_item;\nuniform float wash = 0.5;\nuniform vec3 cold = vec3(0.86, 0.93, 1.1);\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tfloat g = dot(c.rgb, vec3(0.299, 0.587, 0.114));\n\tCOLOR = vec4(clamp(mix(c.rgb, vec3(g), wash) * cold, 0.0, 1.0), c.a);\n}\n"


func _echo_shader() -> ShaderMaterial:
	if _echo_mat == null:
		_echo_mat = ShaderMaterial.new()
		var sh := Shader.new()
		sh.code = ECHO_SHADER
		_echo_mat.shader = sh
	return _echo_mat


func _place_echo_gate(lv: Level) -> void:
	_echo_gate = EchoGate.new()
	_echo_gate.position = _town_spot(lv, ECHO_GATE_SPOTS, [])
	lv.actors.add_child(_echo_gate)


func _relocate_stash(g: MapGrid) -> void:
	var stash: Dictionary = {}
	var wp := Vector2i(-999, -999)
	for m: Dictionary in g.markers:
		if String(m.type) == "Prop" and String(m.arg) == "stash":
			stash = m
		elif String(m.type) == "Waypoint":
			wp = m.cell
	if stash.is_empty() or wp.x < -900:
		return
	var cat := MapProps.catalog(g.tiles)
	var taken := {}
	for m: Dictionary in g.markers:
		if is_same(m, stash) or String(m.type) in ["Deco", "Spawn"]:
			continue
		var bw := 1
		var bh := 1
		if String(m.type) == "Prop":
			var b: Array = cat.get(String(m.arg), {}).get("base", [1, 1])
			bw = maxi(int(b[0]), 1)
			bh = maxi(int(b[1]), 1)
		var c: Vector2i = m.cell
		if String(m.type) == "Npc":
			taken[c] = true
			continue
		for y in range(c.y - bh, c.y + 2):
			for x in range(c.x - 1, c.x + bw + 1):
				taken[Vector2i(x, y)] = true
	var portal := MapGrid.cell_of(g.waypoint_pos + Vector2(80, 8)) if g.waypoint_pos != Vector2.INF else wp
	for off: Vector2i in STASH_SPOTS:
		var c := wp + off
		var ok := Vector2(c - portal).length() >= 2.0
		for dy in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var n := c + Vector2i(dx, dy)
				if not g.walkable(n) or taken.has(n):
					ok = false
		if ok:
			stash.cell = c
			g.markers = g.markers.filter( func(m: Dictionary): return not (String(m.type) == "Deco" and absi(m.cell.x - c.x) <= 1 and absi(m.cell.y - c.y) <= 1))
			return


func _place_altar(lv: Level) -> void:
	var g := lv.grid
	var avoid: Array = [[g.start, 2.0 * MapGrid.TILE]]
	var sm := _facility_marker_in(g, &"stash")
	if not sm.is_empty():
		avoid.append([MapGrid.center(sm.cell), 3.0 * MapGrid.TILE])
	if g.exit_pos != Vector2.INF:
		avoid.append([g.exit_pos, ALTAR_EXIT_CLEAR])
	if g.waypoint_pos != Vector2.INF:
		avoid.append([g.waypoint_pos + Vector2(80, 8), ECHO_GATE_CLEAR])
	if is_instance_valid(_echo_gate) and _echo_gate.get_parent() == lv.actors:
		avoid.append([_echo_gate.position, ECHO_GATE_CLEAR])
	lv.altar = AdAltar.new()
	lv.altar.position = _town_spot(lv, ALTAR_SPOTS, avoid)
	lv.actors.add_child(lv.altar)


func _place_dummy(lv: Level) -> void:
	var g := lv.grid
	var avoid: Array = [[g.start, 3.0 * MapGrid.TILE]]
	var sm := _facility_marker_in(g, &"stash")
	if not sm.is_empty():
		avoid.append([MapGrid.center(sm.cell), 3.5 * MapGrid.TILE])
	if g.exit_pos != Vector2.INF:
		avoid.append([g.exit_pos, ALTAR_EXIT_CLEAR])
	if g.waypoint_pos != Vector2.INF:
		avoid.append([g.waypoint_pos, 3.0 * MapGrid.TILE])
		avoid.append([g.waypoint_pos + Vector2(80, 8), ECHO_GATE_CLEAR])
	if is_instance_valid(_echo_gate) and _echo_gate.get_parent() == lv.actors:
		avoid.append([_echo_gate.position, ECHO_GATE_CLEAR])
	if lv.altar != null:
		avoid.append([lv.altar.position, 3.0 * MapGrid.TILE])
	var spots: Array = DUMMY_SPOTS.duplicate()
	for r in [4.5, 5.5, 6.5, 7.5, 8.5, 9.5, 10.5]:
		for k in 16:
			spots.append((Vector2.from_angle(TAU * k / 16.0) * r).snappedf(0.5))
	var d := MonsterDefs.create(&"training_dummy")
	d.position = _town_spot(lv, spots, avoid)
	lv.actors.add_child(d)


func _town_spot(lv: Level, spots: Array, avoid: Array) -> Vector2:
	var g := lv.grid
	var base := g.waypoint_pos if g.waypoint_pos != Vector2.INF else g.start
	var best := Vector2.INF
	var best_room := - INF
	for off: Vector2 in spots:
		var at := base + off * MapGrid.TILE
		var walk := true
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				if not g.walkable_at(at + Vector2(dx, dy) * MapGrid.TILE):
					walk = false
		if not walk:
			continue
		var room := INF
		for npc: TownNpc in lv.npcs.values():
			room = minf(room, npc.position.distance_to(at) - ECHO_GATE_CLEAR)
		for e: Array in avoid:
			room = minf(room, (e[0] as Vector2).distance_to(at) - float(e[1]))
		if room >= 0.0:
			return at
		if room > best_room:
			best = at
			best_room = room
	return best if best != Vector2.INF else g.nearest_walkable(base + spots[0] * MapGrid.TILE)


func _gate_here() -> bool:
	return level != null and level.region == &"wangmen" and is_instance_valid(_echo_gate)


func _gate_dist() -> float:
	if not _gate_here() or _popup != null:
		return INF
	return player.global_position.distance_to(_echo_gate.stand())


func open_echo_gate() -> void:
	var s := EchoGateScreen.new()
	s.open_door = _open_echo_door()
	s.enter.connect( func(d: String):
		_close_popup()
		enter_echo(d))
	_open_screen(s)


func _open_echo_door() -> String:
	for lv in [_echo_level, _stash]:
		if lv != null and RegionDefs.is_echo(lv.region):
			return String(RegionDefs.get_def(lv.region).get("door", ""))
	return ""


func enter_echo(door_id: String) -> void:
	if _open_echo_door() == door_id:
		if _stash != null and RegionDefs.is_echo(_stash.region):
			_return_through_portal()
			return
		var back := _echo_level
		_echo_level = null
		_switch(back, back.grid.start)
		combat.feedback.music(region_music())
		hud.show_toast("%s · 门开着，接着打" % region_title(), 2.2)
		_session.save()
		return
	var d := EchoGate.door(door_id)
	if d.is_empty() or _session.material_count(String(d.key)) <= 0:
		hud.show_toast("没有%s" % Items.KEY_MATS.get(String(d.get("key", "")), "钥匙"), 1.8)
		return
	_session.add_material(String(d.key), -1)
	_close_echo()
	_discard_stash()
	go_to(d.first)


func _close_echo() -> void:
	if _echo_level != null:
		if _echo_level != level:
			_echo_level.queue_free()
		_echo_level = null


func _switch(lv: Level, pos: Vector2, stash_old := false) -> void:
	hud.close_replay()
	hud.minimap.quest_npc = null
	var minions := _live_minions()
	_remember_map_fog()
	_stream.reset(level, lv)
	if level != null and level != lv and not stash_old and level != _parent_stash and level != _echo_level:
		_abyss_retreat(level)
	if level != null and level != lv:
		level.encounter.deactivate()
		level.seen = hud.minimap.seen_state()
		level.exit_found = hud.minimap.exit_found
		if stash_old:
			_stash = level
			view.remove_child(level)
		elif level == _parent_stash or level == _echo_level:
			view.remove_child(level)
		elif level != _stash:
			if level.grid.has_roads() and level.get_parent() == view:
				view.remove_child(level)
			level.queue_free()
	if lv.get_parent() == null:
		view.add_child(lv)
		view.move_child(lv, 0)
	pos += lv.position
	if player.get_parent() != null:
		player.get_parent().remove_child(player)
	if player.riding != null:
		player.unboard(pos)
	lv.actors.add_child(player)
	player.global_position = pos
	player.velocity = Vector2.ZERO
	level = lv
	_stream.start(lv)
	combat.map = lv.grid
	combat.bounds = lv.stage.playable.grow(-10.0) if lv.stage != null else Rect2()
	_move_merc(pos)
	combat.town = RegionDefs.is_town(lv.region)
	_move_minions(pos, minions)
	combat.corpses.clear()
	combat.remains.clear()
	for fx in combat.fx_ground.get_children() + combat.fx_air.get_children():
		if fx is AimPreview:
			(fx as AimPreview).clear()
		elif fx is FxAtmos:
			(fx as FxAtmos).clear()
		elif not (fx is TargetMarker):
			fx.queue_free()
	camera.global_position = pos
	_apply_region(lv)


func _enter_walk_region(lv: Level) -> void:
	level.seen = hud.minimap.seen_state()
	level.exit_found = hud.minimap.exit_found
	hud.close_replay()
	hud.minimap.quest_npc = null
	player.reparent(lv.actors)
	if is_instance_valid(merc) and not merc.dead:
		merc.reparent(lv.actors)
		merc.peaceful = RegionDefs.is_town(lv.region)
	for m: Minion in _live_minions():
		m.reparent(lv.actors)
	level = lv
	combat.map = lv.grid
	combat.town = RegionDefs.is_town(lv.region)
	_apply_region(lv, true)
	combat.feedback.music(region_music())
	if not _session.hero.is_empty() and RegionDefs.in_list(lv.region):
		_session.activate_waypoint(lv.region)
	if combat.town:
		_sync_unlocks()
	else:
		lv.encounter.check_clear()
	hud.show_toast(region_title(), 2.0)
	_session.mark_dirty()


func _set_camera_limits() -> void:
	var rect := _stream.camera_rect(level) if combat.streamed_map != null else level.world_rect()
	camera.limit_left = floori(rect.position.x)
	camera.limit_top = floori(rect.position.y)
	camera.limit_right = ceili(rect.end.x)
	camera.limit_bottom = ceili(rect.end.y)


func _apply_region(lv: Level, walking := false) -> void:
	_set_camera_limits()
	if lv.seen.is_empty():
		lv.seen = _session.map_fog(lv.grid)
	hud.set_map(lv.grid, lv.seen, lv.exit_found, lv.position, walking)
	var amb: Variant = RegionDefs.get_def(lv.region).get("ambient", null)
	var night := &"town" if combat.town else &"wild"
	if RegionDefs.get_def(lv.region).get("dark_night", false):
		night = &"wild"
	if lv.region == &"wangmen" and _session.quests.done(&"walk_in"):
		amb = Color(0.86, 0.82, 0.84)
		night = &"day"
	if RegionDefs.get_def(lv.region).get("day", false):
		night = &"day"
	if lv.frost != null:
		amb = Frost.dark_ambient(amb)
		night = &"wild"
		var ov := FrostOverlay.new()
		hud.add_child(ov)
		hud.move_child(ov, 0)
		lv.frost.overlay = ov
	lighting.set_ambient(amb, night, 0.4 if walking else 0.0)
	_region_ambient = amb
	_boss_red = false
	hud.show_boss("")
	if lv.region == &"roofs" and not _session.hero.is_empty() and not _session.quests.flag("landed"):
		_session.quests.set_flag("landed")
	if lv.region == &"hearth" and not _session.hero.is_empty() and not _session.quests.flag("uphill"):
		_session.quests.set_flag("uphill")
	_session.quests.auto_accept()
	_session.quests.auto_open_acts()
	_session.hero["act"] = RegionDefs.act_of(lv.region) + 1 if not _session.hero.is_empty() else 1
	_session.region = lv.region
	Tiers.set_mob_mults(combat, lv.tier, lv.region)
	if is_instance_valid(player) and player.stats != null and player.stats.res_penalty != Tiers.res_penalty(Tiers.now(_session)):
		refresh_stats()
	_session.loot.tier = Tiers.loot_step(Tiers.now(_session))
	_session.loot.keys = Tiers.now(_session) >= Tiers.KEY_MIN_TIER
	_session.loot.act = RegionDefs.act_of(lv.region)
	var echo := RegionDefs.is_echo(lv.region)
	_session.loot.key_affixes = echo
	_view_box.material = _echo_shader() if echo else null
	if combat.town and _session.tier() > 0 and _stash == null:
		_roll_bonus()
	hud.bars.quest_text = _quest_text(lv.region)
	hud.npc_labels.invalidate_marks()
	if RegionDefs.is_town(lv.region):
		_cancel_cast()
		Merchant.refresh_stock(_session)
		_auto_refill_potions()
		_revives_left = REVIVE_PER_TRIP
		if lv.region == &"wangmen" and _session.quests.state(&"fourth_seal") == "active" and not _session.quests.flag("truth") and _sequence.spots.is_empty():
			_truth_show.call_deferred()
	var places: Array = []
	if RegionDefs.is_town(lv.region):
		places.append_array(_stream.town_gate_labels(lv))
		var sm := _facility_marker(&"stash")
		if not sm.is_empty():
			places.append({"pos": lv.position + MapGrid.center(sm.cell) + Vector2(0, 8), "title": "共享仓库", "role": "所有角色共用"})
		if lv.altar != null:
			places.append({"pos": lv.altar.global_position, "title": "广告加成", "gap": AdAltar.H + 4.0})
		var dm := combat.dummy
		if is_instance_valid(dm) and dm.get_parent() == lv.actors:
			places.append({"pos": dm.global_position, "title": "木桩", "role": "打它看伤害占比", "gap": 34.0})
	for side: StringName in lv.grid.side_entries:
		var levels := RegionDefs.level_range(side, lv.tier)
		places.append({"pos": lv.position + lv.grid.side_entries[side],
			"title": RegionDefs.get_def(side).title, "role": "挑战副本 · Lv %d–%d" % levels})
	hud.npc_labels.places = places
	if not walking:
		_cancel_cast()
	_bind_encounter(lv)
	_update_next_spot()
	_update_mob_dots()
	_update_side_spot()


func _bind_encounter(lv: Level) -> void:
	lv.encounter.activate(_session, player, _loot_rng, _on_monster_died,
		RegionDefs.is_side(lv.region) and _next_floor(lv.region) == &"")
	var progressed := _on_encounter_progress.bind(lv)
	if not lv.encounter.progressed.is_connected(progressed):
		lv.encounter.progressed.connect(progressed)
		lv.encounter.completed.connect(_open_clear_portal.bind(lv))


func _update_side_spot() -> void:
	var sid := _side_of(level.region) if level != null else &""
	hud.minimap.side_spot = level.grid.side_pos if sid != &"" else Vector2.INF
	hud.minimap.side_arrow = sid != &"" and not side_done(level.region, _session)


func _side_of(region: StringName) -> StringName:
	var sid: StringName = RegionDefs.get_def(region).get("side", &"")
	return sid if RegionDefs.REGIONS.has(sid) and level != null and level.grid.side_pos != Vector2.INF else &""


static func side_done(main_region: StringName, _session: CharacterSession) -> bool:
	return not _session.hero.is_empty() and String(main_region) in _session.progress().get("sides_done", [])


func _move_merc(pos: Vector2) -> void:
	if merc != null:
		if merc.get_parent() != null:
			merc.get_parent().remove_child(merc)
		if merc.dead:
			merc.queue_free()
			merc = null
		else:
			level.actors.add_child(merc)
			merc.global_position = level.nearest_world(pos + MERC_OFFSET)
			merc.velocity = Vector2.ZERO
			merc.target = null
			merc.peaceful = RegionDefs.is_town(level.region)
	_sync_merc()


func _live_minions() -> Array:
	var out: Array = []
	for a in combat.allies:
		if is_instance_valid(a) and a is Minion and not (a as Minion).dead:
			out.append(a)
	return out


func _move_minions(pos: Vector2, minions: Array) -> void:
	for c in level.actors.get_children():
		if c is Minion and not c in minions:
			level.actors.remove_child(c)
			c.queue_free()
	for a in minions:
		var m := a as Minion
		if m == null or not is_instance_valid(m) or m.dead:
			continue
		if m.get_parent() != null:
			m.get_parent().remove_child(m)
		level.actors.add_child(m)
		m.global_position = level.nearest_world(pos + Vector2(m.follow_offset.x * player.facing, m.follow_offset.y))
		m.velocity = Vector2.ZERO
		m.target = null


func _sync_merc() -> void:
	if level == null:
		return
	var data := MercDefs.current(_session)
	if data.is_empty() or data.get("down", false):
		if merc != null and not merc.dead:
			_free_merc()
	else:
		var lv := int(_session.hero.get("level", 1))
		if merc == null or merc.kind != String(data.kind):
			_free_merc()
			merc = Merc.new().setup(String(data.kind), lv, _session.inventory().merc)
			merc.died.connect(_on_merc_died)
			level.actors.add_child(merc)
			merc.global_position = level.nearest_world(player.global_position + MERC_OFFSET)
			merc.peaceful = RegionDefs.is_town(level.region)
		elif merc.dead:
			merc.revive()
		merc.level = lv
		merc.apply_equipment()
	hud.bars.merc = merc


func _free_merc() -> void:
	if merc == null:
		return
	if merc.get_parent() != null:
		merc.get_parent().remove_child(merc)
	merc.queue_free()
	merc = null


func _on_merc_died(_a: Actor) -> void:
	var data := MercDefs.current(_session)
	if data.is_empty():
		return
	data.down = true
	_session.mark_dirty()
	if hud.replay_visible():
		hud.set_replay_merc(_replay_merc_text(), _replay_merc)
		hud.show_toast("%s倒下了 · 可以就地花钱复活" % MercDefs.KINDS[data.kind].name, 2.4)
		return
	hud.show_toast("%s倒下了 · 回城找老雷格" % MercDefs.KINDS[data.kind].name, 2.4)


var _locked_toast_ms := 0
var _works: BellowsWorks
var _cradle: Sprite2D
var _cradle_level: Level
var _hearth_town: HearthTown
const CRADLE_FROM_LU := Vector2i(4, -1)


func _boat_cradle() -> void:
	var lv := _cradle_level
	if lv == null or not is_instance_valid(lv) or lv.region != &"roofs":
		return
	var n := _session.quests.parts_given(&"boat")
	if n <= 0:
		return
	if _cradle == null or not is_instance_valid(_cradle):
		var at := Vector2i(-1, -1)
		for m in lv.grid.markers:
			if String(m.type) == "Npc" and String(m.arg) == "lu":
				at = m.cell + CRADLE_FROM_LU
		if at.x < 0:
			return
		_cradle = Sprite2D.new()
		_cradle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_cradle.centered = false
		_cradle.position = MapGrid.center(at) + Vector2(0, MapGrid.TILE * 0.4)
		lv.actors.add_child(_cradle)
	_cradle.texture = load("res://assets/quest/boat_cradle_%d.png" % mini(n, 4))
	_cradle.offset = Vector2( - _cradle.texture.get_width() * 0.5, - _cradle.texture.get_height())
var _bell_works: BellWorks


func _gate_open(q: StringName, region: StringName) -> bool:
	var d: Dictionary = RegionDefs.get_def(region)
	return _session.quests.done(q) or (d.get("gate_met", false) and _session.quests.objective_met(q)) or (d.get("gate_taken", false) and _session.quests.state(q) != "")


const MUSIC_OF_TILES := {"bone_hills": &"wilds", "fog_marsh": &"graveyard", "cloister": &"graveyard",
	"mud_flats": &"sunken_city", "canal": &"sunken_city", "abyss_cliff": &"abyss", "void_hall": &"abyss",
	"roofs": &"duanqiao", "reef": &"waterway", "harbor": &"waterway", "fishmarket": &"sunken_city",
	"saltpans": &"waterway", "lowcanal": &"sunken_city", "belltower": &"sunken_city",
	"wreckshore": &"waterway", "causeway": &"waterway", "seabed": &"sunken_city", "manor": &"palace",
	"hearth": &"town", "snowline": &"wilds", "kilnslope": &"wilds", "frozenriver": &"wilds", "frozenlake": &"wilds", "wolfroad": &"wilds", "windgap": &"wilds", "icefall": &"wilds", "snowhollow": &"wilds", "icecave": &"wilds", "nighttavern": &"duanqiao"}


func region_music() -> StringName:
	if level == null:
		return &""
	var def := RegionDefs.get_def(level.region)
	if def.has("music"):
		return def.music
	var tiles := String(def.get("tiles", ""))
	return MUSIC_OF_TILES.get(tiles, StringName(tiles))


func go_to(id: StringName, roads := true) -> void:
	var cc := _session.hero
	CrashTrail.note("进图 %s%s" % [id, "（%s %d 级）" % [ClassDefs.display_name(String(cc.get("class", ""))), int(cc.get("level", 1))] if not cc.is_empty() else ""])
	if not RegionDefs.is_town(id) and not RegionDefs.is_echo(id):
		_close_echo()
	_abyss_leaving(id)
	var lv := _make_level(id, roads)
	if lv == null:
		hud.show_toast("地图生成失败：%s" % id)
		return
	if RegionDefs.is_town(id) and _stash != null and RegionDefs.act_of(_stash.region) != RegionDefs.act_of(id):
		_discard_stash()
	if not RegionDefs.is_town(id):
		_discard_stash()
		if RegionDefs.is_side(id):
			if level != null and not RegionDefs.is_town(level.region) and not RegionDefs.is_side(level.region):
				_drop_parent_stash()
				_parent_stash = level
		elif lv != level and _parent_stash != null:
			_drop_parent_stash()
	if level != null:
		combat.feedback.play(&"travel", -4.0, 0.0)
	_switch(lv, lv.grid.start)
	if lv.stage_boss != null and lv.stage_boss.has_method(&"appear"):
		lv.stage_boss.call(&"appear")
	if RegionDefs.is_town(id) and _stash != null:
		_place_town_portal()
	var def := RegionDefs.get_def(id)
	var title: String = def.get("title", String(id))
	combat.feedback.music(region_music())
	var fresh := RegionDefs.in_list(id) and _session.activate_waypoint(id)
	if RegionDefs.get_def(id).has("floor") and _session.tier() == 0:
		var p := _session.progress()
		p["manor_floor"] = maxi(int(p.get("manor_floor", 1)), int(RegionDefs.get_def(id).floor))
	if fresh and RegionDefs.is_town(id):
		hud.show_toast("%s · 传送点已激活" % title, 2.2)
	elif _session.is_bonus(id):
		hud.show_toast("%s · ★ 加成区域：经验、寻宝、金币 +50%%" % title, 2.6)
	elif RegionDefs.is_side(id):
		hud.show_toast("支线 · %s" % title, 2.0)
	elif lv.tier >= Tiers.ABYSS and Tiers.eff(lv.tier, id) >= Tiers.ABYSS and not RegionDefs.is_town(id):
		hud.show_toast("%s · 深渊第 %d 层" % [title, Tiers.layer(lv.tier)], 2.2)
	else:
		hud.show_toast(title, 2.0)
	if _abyss_note != "":
		hud.show_toast(_abyss_note, 4.0)
		_abyss_note = ""
	if _session.hero.get("abyss_restart_note", false):
		_session.hero.erase("abyss_restart_note")
		_session.save()
		UiKit.notice(ui, "深渊之力从第 1 层重新开始", ABYSS_RESTART_TEXT)
	if RegionDefs.is_town(id):
		_sync_unlocks()
		hud.bars.quest_text = _quest_text(id)
	else:
		lv.encounter.check_clear()
	_session.save()


func _roll_bonus() -> void:
	if _session.hero.is_empty():
		return
	_session.hero.bonus_maps = Tiers.roll_bonus(_session, _loot_rng)
	_session.mark_dirty()


func _mf(region := &"") -> float:
	var mf := player.stats.magic_find if player != null and player.stats != null else 0.0
	if region == &"" and level != null:
		region = level.region
	if region != &"" and _session.is_bonus(region):
		mf += Tiers.BONUS_MF
	return mf


func start_intro() -> void:
	if _intro != null:
		return
	if level == null or not RegionDefs.is_town(level.region):
		go_to(&"town")
	_intro = Intro.new()
	_intro.world = self
	add_child(_intro)
	_intro.start()


func region_title() -> String:
	return RegionDefs.get_def(level.region).get("title", "") if level != null else ""


func _drop_parent_stash() -> void:
	if _parent_stash != null and _parent_stash != level:
		_parent_stash.queue_free()
	_parent_stash = null


func _discard_stash() -> void:
	if _stash != null:
		_abyss_retreat(_stash)
		_stash.queue_free()
		_stash = null
	_town_portal = null


func _count_mobs(lv: Level) -> void:
	if RegionDefs.is_town(lv.region):
		return
	lv.grid.exit_pos = Vector2.INF
	if lv.boss != null:
		lv.encounter.track_boss(lv.boss)


func _on_encounter_progress(kind: StringName, owner: Level) -> void:
	if owner != level:
		return
	if kind == &"route":
		_update_next_spot()
	if kind == &"wave":
		combat.feedback.play(&"zombie_rise", -4.0)
	_update_mob_dots()
	if kind != &"death":
		_refresh_goal()
	elif not _goal_pending:
		_goal_pending = true
		_refresh_goal.call_deferred()


func _update_next_spot() -> void:
	var route := level.grid.route if level != null else ([] as Array[Vector2i])
	var i := level.route_i + 1 if level != null else 0
	hud.minimap.next_spot = level.grid.doors.get(route[i], Vector2.INF) if i < route.size() and not level.cleared else Vector2.INF


func _refresh_goal() -> void:
	_goal_pending = false
	if level != null:
		hud.bars.quest_text = _quest_text(level.region)


func _update_mob_dots() -> void:
	var list: Array = []
	if level != null and not level.cleared:
		if is_instance_valid(level.boss) and not level.boss.dead:
			list = [level.boss]
		elif level.grid.route.is_empty() or level.route_i >= level.grid.route.size() - 1:
			list = level.mobs.keys()
	hud.minimap.mob_dots = list


func _open_clear_portal(from: Actor, owner: Level = null) -> void:
	if owner == null:
		owner = level
	if RegionDefs.is_side(owner.region) and _next_floor(owner.region) == &"" \
			and not RegionDefs.get_def(owner.region).get("side_return_portal", false):
		_side_cleared()
		return
	var pos := player.global_position - owner.position
	if owner != level and not owner.grid.route.is_empty():
		pos = MapGrid.center(owner.grid.route.back() * MapGenerator.BLOCK + Vector2i.ONE * (MapGenerator.BLOCK / 2))
	pos = owner.grid.nearest_walkable(pos)
	var away := pos - (from.global_position - owner.position) if from != null else Vector2.RIGHT
	var dir := away.normalized() if away.length() > 1.0 else Vector2.RIGHT
	var at := pos
	for turn: float in [0.0, PI * 0.5, - PI * 0.5, PI]:
		var to := owner.grid.clamp_walk(pos, pos + dir.rotated(turn) * CLEAR_PORTAL_GAP)
		if to.distance_to(pos) > at.distance_to(pos):
			at = to
		if at.distance_to(pos) >= CLEAR_PORTAL_GAP - 8.0:
			break
	if combat.war_portals != null and combat.war_portals.near(at, 72.0):
		at = from.global_position if from != null and not combat.war_portals.near(from.global_position, 72.0) else level.grid.nearest_walkable(level.stage.spots.get("center", at))
	var portal := TownPortal.new()
	portal.clear = true
	portal.position = at
	owner.clear_portal = portal
	owner.actors.add_child(portal)
	owner.grid.exit_pos = at
	owner.exit_found = true
	_sync_unlocks()
	if owner != level:
		return
	hud.minimap.exit_found = true
	hud.minimap.next_spot = Vector2.INF
	combat.feedback.play(&"shrine")
	FxLib.dust_ring(combat.feedback, at + owner.position, 10, 22.0, 40.0)
	_offer_replay(from)
	if from is Boss or (from != null and from.has_meta(&"stage_boss")):
		return
	if _next_floor(level.region) != &"":
		hud.show_toast("这层打完了 · 传送门通往下一层", 2.6)
	elif RegionDefs.in_list(level.region) and not _gate_passed(level.region):
		hud.show_toast("传送门已打开 · %s" % _gate_text(level.region), 3.0)
	else:
		hud.show_toast("这张图打完了 · 传送门已打开，点它就能回城", 2.6)


func _offer_replay(from: Actor) -> void:
	var id := level.region
	if RegionDefs.is_echo(id) or RegionDefs.is_side(id) or _next_floor(id) != &"" or RegionDefs.get_def(id).has("floor"):
		return
	if RegionDefs.is_stage(id):
		return
	if from is Boss and (from as Boss).prm("act_boss", false) and _session.tier() == 0 and not _session.journal.boss_killed((from as Boss).kind):
		return
	hud.offer_replay(_replay_level, _replay_merc_text(), _replay_merc)


func _replay_merc_text() -> String:
	var data := MercDefs.current(_session)
	if data.is_empty() or not data.get("down", false):
		return ""
	return "复活雇佣兵 · %s 金币" % UiKit.gold_text(MercDefs.revive_cost(int(_session.hero.get("level", 1))))


func _replay_merc() -> void:
	var err := MercDefs.revive(_session)
	if err != "":
		combat.feedback.play(&"ui_error", -6.0, 0.0)
		hud.show_toast("金币不够 · 要 %s 金币" % UiKit.gold_text(MercDefs.revive_cost(int(_session.hero.get("level", 1)))), 2.2)
		return
	_sync_merc()
	if merc != null:
		merc.global_position = level.nearest_world(player.global_position + MERC_OFFSET)
	combat.feedback.play(&"revive", -4.0, 0.0)
	hud.set_replay_merc("")
	hud.show_toast("雇佣兵站起来了", 1.8)


func _replay_level() -> void:
	if level == null or player == null or player.dead:
		return
	var left := 0
	for g in level.loot.get_children():
		if g is GroundLoot and String(g.drop.get("type", "")) in ["item", "material"]:
			left += 1
	if left > 0:
		UiKit.confirm(hud, """地上还有 %d 样东西没捡，
再刷一次就没了。""" %left, _do_replay, "再刷一次", "去捡")
		return
	_do_replay()


func _do_replay() -> void:
	if level == null or player == null or player.dead:
		return
	hud.close_replay()
	var id := level.region
	go_to(id)
	player.life = player.max_life
	player.resource = maxf(player.resource, player.resource_cap() * float(player.cdef.resource.start))
	if merc != null and not merc.dead:
		merc.life = merc.max_life
	hud.show_toast("%s · 再来一次（状态已回满）" % region_title(), 2.4)
	_session.save()


func _take_clear_portal() -> void:
	var floor_id := _next_floor(level.region)
	if floor_id != &"" and RegionDefs.get_def(level.region).has("floor"):
		UiKit.confirm(hud, "上去以后这一层就淹了，\n没捡的东西就没了。", func():
			if _session.tier() == 0:
				_session.progress()["manor_floor"] = int(RegionDefs.get_def(floor_id).floor)
			go_to(floor_id), "上楼", "再看看")
		return
	if floor_id != &"":
		go_to(floor_id)
		return
	if RegionDefs.is_side(level.region):
		_leave_side()
		return
	go_to(RegionDefs.town_of(level.region))


func _side_cleared() -> void:
	level.grid.exit_pos = level.grid.back_pos
	hud.minimap.exit_found = level.grid.back_pos != Vector2.INF
	hud.minimap.next_spot = Vector2.INF
	combat.feedback.play(&"shrine")
	_sync_unlocks()
	hud.show_toast("支线打完了 · 回到入口，从出口回「%s」" % _side_home_title(level.region), 3.0)


func _side_home_title(region: StringName) -> String:
	return String(RegionDefs.get_def(RegionDefs.side_home(region)).get("title", ""))


func _leave_side() -> void:
	var home := RegionDefs.side_home(level.region)
	var side := level.region
	var back := _parent_stash
	_parent_stash = null
	if back == null or not is_instance_valid(back):
		back = _make_level(home)
		if back == null:
			hud.show_toast("地图生成失败：%s" % home)
			return
	var pos := back.grid.start
	var entrance: Vector2 = back.grid.side_entries.get(side, back.grid.side_pos)
	if entrance != Vector2.INF:
		pos = back.grid.nearest_walkable(entrance + Vector2(0, MapGrid.TILE * 1.5))
	combat.feedback.play(&"travel", -4.0, 0.0)
	_switch(back, pos)
	combat.feedback.music(region_music())
	hud.show_toast(region_title(), 2.0)
	_session.save()


func _next_floor(region: StringName) -> StringName:
	if RegionDefs.get_def(region).has("floor"):
		var nf: StringName = RegionDefs.get_def(region).get("next", &"")
		return nf if RegionDefs.get_def(nf).has("floor") else &""
	if not RegionDefs.is_side(region) and not RegionDefs.is_echo(region):
		return &""
	var id: StringName = RegionDefs.get_def(region).get("next", &"")
	return id if RegionDefs.REGIONS.has(id) else &""


func _gate_passed(region: StringName) -> bool:
	var q: StringName = RegionDefs.get_def(region).get("gate_quest", &"")
	return q == &"" or _gate_open(q, region)


func _gate_text(region: StringName) -> String:
	var d := RegionDefs.get_def(region)
	var text := String(d.get("gate_text", ""))
	if text == "":
		text = "大门被圣徽封住了 · 还差 %d 块圣徽碎片" % maxi(Quests.SIGIL_NEED - _session.quests.item_count("sigil"), 1)
	if d.get("gate_met", false):
		return text
	var cur := _session.quests.current()
	if cur == &"":
		return text
	var gq: StringName = d.get("gate_quest", &"")
	if QuestDefs.ORDER.find(cur) >= 0 and QuestDefs.ORDER.find(cur) < QuestDefs.ORDER.find(gq) - 1:
		return "%s · %s" % [text.split(" · ")[0], _main_step_text(gq)]
	var talk: bool = _session.quests.state(cur) == "" or (_session.quests.objective_met(cur) and _session.quests.def(cur).turn_in != &"")
	if not talk:
		return text
	var step := _session.quests.step_line(cur, level.region if level != null else &"")
	if step == "":
		return text
	return "%s · %s" % [text.split(" · ")[0], step]


func _main_step_text(want: StringName) -> String:
	var cur := _session.quests.current()
	var here: StringName = level.region if level != null else &""
	if cur == &"" or cur == want:
		var s := _session.quests.step_line(want, here)
		return s if s != "" else "先回城"
	var step := _session.quests.step_line(cur, here)
	return "先做主线「%s」%s" % [String(_session.quests.def(cur).title), "：" + step if step != "" else ""]


func _next_map(region: StringName) -> StringName:
	if _session.hero.is_empty():
		return RegionDefs.get_def(region).get("next", &"")
	for id: StringName in RegionDefs.ACTS[RegionDefs.act_of(region)].order:
		if not RegionDefs.is_town(id) and not _session.map_cleared(id):
			return id
	return &""


func _leave_town() -> void:
	if _stream.enabled(level):
		_sync_unlocks()
		_stream.request_town_exit()
		return
	if _session.hero.is_empty():
		var id := _next_map(level.region)
		if RegionDefs.REGIONS.has(id):
			go_to(id)
		return
	_sync_unlocks()
	var target := _next_map(level.region)
	if _session.tier() > 0 or target == &"":
		open_waypoints()
	elif _session.waypoint_active(target):
		go_to(target)
	else:
		var order: Array = RegionDefs.ACTS[RegionDefs.act_of(level.region)].order
		hud.show_toast(_gate_text(order[order.find(target) - 1]), 2.4)


func _sync_unlocks() -> void:
	if _session.hero.is_empty() or not _session.hero.get("intro_done", true):
		return
	for act: Dictionary in RegionDefs.ACTS:
		for id: StringName in act.order:
			var open := _session.waypoint_active(id) if RegionDefs.is_town(id) else _session.map_cleared(id) and _gate_passed(id)
			var next: StringName = RegionDefs.get_def(id).get("next", &"")
			if RegionDefs.get_def(next).has("floor") and RegionDefs.get_def(id).has("floor"):
				continue
			if open and RegionDefs.REGIONS.has(next) and _session.activate_waypoint(next):
				_fresh_unlock = next
	if _fresh_unlock != &"" and level != null and RegionDefs.is_town(level.region):
		var direct := not level.grid.has_roads() or level.grid.roads.has(_fresh_unlock)
		var guidance := "走城门或使用传送点" if direct else "可从传送点前往"
		hud.show_toast("「%s」解锁了 · %s" % [RegionDefs.get_def(_fresh_unlock).title, guidance], 3.0)
		tips.event(&"waypoint")
		_fresh_unlock = &""
	var opened := _level_unlocks()
	if opened != "":
		hud.show_toast("Lv %d%s" % [int(_session.hero.get("level", 1)), opened], 3.0)


func _level_unlocks() -> String:
	if not _session.level_open_abyss():
		return ""
	return " · 到了 %d 级：开放「深渊」和%s（在传送点选）" % [Tiers.ABYSS_OPEN_LEVEL, RegionDefs.late_acts_label()]


func _map_goal(region: StringName) -> String:
	if level == null or level.region != region or RegionDefs.is_town(region):
		return ""
	if level.cleared and RegionDefs.is_side(region) and _next_floor(region) == &"":
		if level.clear_portal != null:
			return "首领已击败 · 捡取战利品后，从传送门返回「%s」" % _side_home_title(region)
		return "支线打完了 · 回到入口，从出口出去"
	if level.cleared:
		var next: StringName = RegionDefs.get_def(region).get("next", &"")
		if (level.grid.roads.has(next) or level.grid.chapter_entrance != Vector2.INF) and _gate_passed(region):
			return "前往「%s」的道路已开放 · 也可使用传送门回城" % RegionDefs.get_def(next).title
		return "传送门已打开 · 点它%s" % ("去下一层" if _next_floor(region) != &"" else "回城")
	if is_instance_valid(level.boss):
		return "目标：打败%s" % level.boss.title()
	if is_instance_valid(level.stage_boss):
		return "目标：打败%s" % String(level.stage_boss.def.name)
	var route := level.grid.route
	if route.is_empty() or level.route_i >= route.size() - 1:
		return "清掉这里的怪：还剩 %d 只" % level.mobs.size()
	return "目标：打到最后一个区域（%d/%d）" % [level.route_i + 1, route.size()]


func _process(_delta: float) -> void:
	_stream.process()


func _physics_process(delta: float) -> void:
	if level == null or player.dead:
		return
	session_time += delta
	_stream.check_crossing()
	var pos := player.global_position
	if combat.streamed_map != null:
		_stream.tick_encounters(delta, pos)
	else:
		level.encounter.tick_sleep(delta, pos, combat)
		level.encounter.tick_waves(delta, pos)
	_tick_tide(pos)
	_tick_front(pos)
	if level.frost != null:
		_tick_frost(delta, pos)
		if player.dead:
			return
	for s in level.stakes:
		s.tick(delta, player)
	var g := level.grid

	var boss: Monster = null
	if is_instance_valid(level.boss) and not level.boss.dead:
		boss = level.boss
	elif is_instance_valid(level.stage_boss) and not level.stage_boss.dead:
		boss = level.stage_boss
	var in_arena := boss != null and (boss == level.stage_boss or (boss as Boss).player_in_arena())
	if in_arena != hud.boss_bar.visible:
		hud.show_boss(((boss as Boss).title() if boss is Boss else String(boss.def.name)) if in_arena else "", boss)
		var fight_music := &"final_boss" if level.region in [&"gate_inside", &"echo_beyond"] else &"boss"
		combat.feedback.music(fight_music if in_arena and level.stage == null else region_music())

	var red: bool = in_arena and boss.kind == &"blood_queen" and int(boss.get("phase")) == 2
	if red != _boss_red and _region_ambient is Color:
		_boss_red = red
		lighting.fade_to(_region_ambient * BOSS_RED if red else _region_ambient, 1.5 if red else 2.5)

	_hint_t -= delta
	if _hint_t <= 0.0:
		_hint_t = HINT_CHECK
		_check_new_monsters()
		_tick_clear()
		_tick_town_npcs()
	tips.tick(delta)
	_tick_barks(delta)
	_tick_shrines(delta, pos)
	hud.skills_btn().notify = int(_session.hero.get("skill_points", 0))
	if not _session.hero.is_empty():
		_session.hero.potions = player.potions
	_check_potion_offer()
	_auto_pickup()
	_auto_pickup_items()
	_pickup_quest_items()
	_check_quest_objects()
	hud.pickup_btn.visible = not _nearby_items().is_empty()
	var talk := _talk_target()
	hud.talk_btn.visible = talk != &"" and not hud.pickup_btn.visible
	hud.talk_btn.label = "进入" if talk == &"door" else ("打开" if talk in [&"stash", &"sealed"] else "交谈")

	if _cast >= 0.0:
		_cast += delta
		hud.cast_progress = _cast / PORTAL_CAST
		if _cast >= PORTAL_CAST:
			_finish_cast()


func _notification(what: int) -> void:

	if what == NOTIFICATION_APPLICATION_RESUMED and level != null and not player.dead:
		open_pause()


func _on_portal_pressed() -> void:
	if level == null or player.dead:
		return
	if RegionDefs.is_town(level.region):
		hud.show_toast("已经在城里了")
		return
	if _cast >= 0.0:
		return
	_cast = 0.0
	hud.cast_progress = 0.0


func _on_player_damaged(_amount: float) -> void:
	if level != null:
		for s in level.stakes:
			s.interrupt()
	if _cast >= 0.0:
		_cancel_cast()
		hud.show_toast("回城被打断")


func _cancel_cast() -> void:
	_cast = -1.0
	hud.cast_progress = -1.0


func _finish_cast() -> void:
	_cancel_cast()
	var from := level
	if from.portal != null:
		from.portal.queue_free()
	from.portal = TownPortal.new()
	from.portal.position = player.global_position - from.position
	from.actors.add_child(from.portal)
	_discard_stash()
	var town := _make_level(RegionDefs.town_of(level.region))
	if town == null:
		return
	_switch(town, town.grid.start, true)
	_place_town_portal()
	hud.show_toast(region_title())
	_session.save()


func _place_town_portal() -> void:
	_town_portal = TownPortal.new()
	_town_portal.position = level.grid.nearest_walkable(level.grid.waypoint_pos + Vector2(80, 8))
	level.actors.add_child(_town_portal)


func _return_through_portal() -> void:
	if _stash == null:
		return
	var back := _stash
	_stash = null
	_town_portal = null
	var pos := back.grid.start
	if back.portal != null:
		pos = back.grid.nearest_walkable(back.portal.position + Vector2(0, 20))
		back.portal.queue_free()
		back.portal = null
	elif back.grid.side_pos != Vector2.INF:
		pos = back.grid.nearest_walkable(back.grid.side_pos + Vector2(0, MapGrid.TILE * 1.5))
	_switch(back, pos)
	hud.show_toast(region_title())
	_session.save()


func open_waypoints(focus := &"", focus_note := "") -> void:
	_sync_unlocks()
	var w := WaypointList.new()
	w.current_region = level.region
	w.focus = focus
	w.focus_note = focus_note
	w.travel.connect(_on_travel)
	w.closed.connect(_close_popup)
	_open_popup(w)


func _on_travel(id: StringName, tier: int) -> void:
	_remember_map_fog()
	_close_popup()
	var before := _session.tier()
	_abyss_leaving(id, true)
	if tier == before:
		tier = _session.tier()
	if tier != _session.tier():
		_session.hero.tier = tier
	if tier > 0 and (_session.hero.get("bonus_maps", []) as Array).is_empty():
		_roll_bonus()
	_discard_stash()
	var ad: Dictionary = RegionDefs.ACTS[RegionDefs.act_of(id)]
	var key := "intro_" + String(ad.town)

	if ad.get("anthology", false) and not (ad.get("intro", []) as Array).is_empty()\
	and not _session.hero.is_empty() and not _session.quests.flag(key):
		_session.quests.set_flag(key)
		_session.save()
		var n := IntroNarration.new()
		n.lines = ad.get("intro", [])
		n.finished.connect( func():
			_close_popup()
			go_to(id))
		_open_popup(n)
		return
	go_to(id)


func open_inventory() -> void:
	var s := InventoryScreen.new()
	s.in_town = level != null and RegionDefs.is_town(level.region)
	s.codex_requested.connect(open_codex)
	_open_screen(s)


func open_codex() -> void:
	var s := CodexScreen.new()
	s.back_requested.connect(open_inventory)
	_open_screen(s)


func open_skills() -> void:
	var ss := SkillScreen.new()
	ss.closed.connect(refresh_stats)
	_open_screen(ss)


func open_settings() -> void:
	_open_screen(SettingsScreen.new())


func _open_screen(s: UiScreen) -> void:
	s.closed.connect(_close_popup)
	_open_popup(s)


func open_facility(id: StringName) -> void:
	match id:
		&"merchant": _open_screen(MerchantScreen.new())
		&"alchemy":
			var a := AlchemyScreen.new()
			a.guide = bool(_session.hero.get("socket_guide", false))
			_open_screen(a)
		&"gamble": _open_screen(GambleScreen.new())
		&"stash": _open_screen(StashScreen.new())
		&"waypoint": open_waypoints()


func _on_town_button(id: StringName) -> void:
	if level == null or not RegionDefs.is_town(level.region) or _popup != null:
		return
	var target := level.grid.waypoint_pos if id == &"waypoint" else _facility_pos(id)
	if target == Vector2.INF:
		open_facility(id)
		return
	if id == &"waypoint":
		target += level.position
	if id == &"stash":
		if _stash_dist() < TALK_RANGE:
			hud.stop_auto_walk()
			open_facility(id)
		else:
			hud.walk_to(target, func(): open_facility(id), STASH_NEAR)
		return
	hud.walk_to(target, func(): _reach_facility(id))


func _town_places() -> Array:
	var out: Array = []
	if level == null or not RegionDefs.is_town(level.region):
		return out
	for npc: TownNpc in level.npcs.values():
		out.append({"key": npc.id, "pos": npc.global_position, "name": npc.title, "role": npc.role})
	var m := _facility_marker(&"stash")
	if not m.is_empty():
		out.append({"key": &"stash", "pos": MapGrid.center(m.cell) + level.position, "name": "共享仓库"})
	if level.grid.waypoint_pos != Vector2.INF:
		out.append({"key": &"waypoint", "pos": level.grid.waypoint_pos + level.position, "name": "传送点"})
	if _gate_here():
		out.append({"key": &"echo_gate", "pos": _echo_gate.global_position, "name": "断锁之门"})
	if level.altar != null:
		out.append({"key": &"altar", "pos": level.altar.global_position, "name": "广告加成"})
	return out


func _on_place_picked(key: StringName) -> void:
	if level == null:
		return
	if key == &"echo_gate" and _gate_here():
		hud.walk_to(_echo_gate.stand(), open_echo_gate)
		return
	if key == &"altar" and level.altar != null:
		hud.walk_to(level.altar.stand(), open_altar)
		return
	if level.npcs.has(key):
		_interact_npc(level.npcs[key])
	else:
		_on_town_button(key)


func _on_world_tapped(world_pos: Vector2) -> void:
	if level == null or _popup != null:
		return

	for npc: TownNpc in level.npcs.values():
		if npc.visible and npc.rect().grow(4.0).has_point(world_pos - level.position):
			_interact_npc(npc)
			return
	if _gate_here() and _echo_gate.rect().grow(4.0).has_point(world_pos):
		hud.walk_to(_echo_gate.stand(), open_echo_gate)
		return
	if level.altar != null and level.altar.rect().grow(4.0).has_point(world_pos):
		hud.walk_to(level.altar.stand(), open_altar)
		return
	if is_instance_valid(level.sealed) and level.sealed.rect().grow(4.0).has_point(world_pos):
		hud.walk_to(level.sealed.stand(), open_sealed, STASH_NEAR)
		return
	if player.locked_target == null:
		for d: Dictionary in _doors():
			if world_pos.distance_to(d.pos) < DOOR_TAP or world_pos.distance_to(d.pos + Vector2(0, -16)) < DOOR_TAP:
				if player.global_position.distance_to(d.pos) < TALK_RANGE:
					hud.stop_auto_walk()
					_use_door(d.id)
				else:
					hud.walk_to(d.pos, _use_door.bind(d.id))
				return
	var wp := level.grid.waypoint_pos + level.position
	if wp != Vector2.INF and player.locked_target == null and world_pos.distance_to(wp) < WAYPOINT_TAP:
		hud.walk_to(wp, func(): _reach_facility(&"waypoint"))
		return
	if not RegionDefs.is_town(level.region):
		return
	for id in FACILITIES:
		if _facility_rect(id).has_point(world_pos):
			_on_town_button(id)
			return


func _interact_npc(npc: TownNpc) -> void:
	var fid := _facility_of(npc.id)
	if fid != &"":
		_on_town_button(fid)
	else:
		hud.walk_to(_npc_stand(npc), func(): _talk_to(npc))


func _nearby_npc() -> TownNpc:
	if level == null or level.npcs.is_empty() or _popup != null:
		return null
	var best: TownNpc = null
	var best_d := TALK_RANGE
	for npc: TownNpc in level.npcs.values():
		if not npc.visible:
			continue
		var d := npc.global_position.distance_to(player.global_position)
		if d < best_d:
			best = npc
			best_d = d
	return best


func _waypoint_dist() -> float:
	if level == null or _popup != null or level.grid.waypoint_pos == Vector2.INF:
		return INF
	return player.global_position.distance_to(level.grid.waypoint_pos + level.position)


func _on_talk_pressed() -> void:
	var what := _talk_target()
	if what == &"":
		return
	hud.stop_auto_walk()
	match what:
		&"gate":
			open_echo_gate()
		&"stash":
			open_facility(&"stash")
		&"sealed":
			open_sealed()
		&"altar":
			open_altar()
		&"npc":
			_interact_npc(_nearby_npc())
		&"door":
			_use_door(_nearest_door().id)
		_:
			open_waypoints()


func _talk_target() -> StringName:
	var npc := _nearby_npc()
	var dist := {
		&"npc": npc.global_position.distance_to(player.global_position) if npc != null else INF,
		&"waypoint": _waypoint_dist(), &"gate": _gate_dist(), &"altar": _altar_dist(), &"door": _door_dist(),
		&"stash": _stash_dist(), &"sealed": _sealed_dist(),
	}
	var best: StringName = &""
	var best_d := TALK_RANGE
	for k: StringName in dist:
		if float(dist[k]) < best_d:
			best = k
			best_d = dist[k]
	return best


func _doors() -> Array:
	var out: Array = []
	if level == null:
		return out
	var g := level.grid
	if g.has_roads():
		for neighbor: StringName in g.roads:
			var road := g.roads[neighbor]
			out.append({"id": StringName("road_" + String(neighbor)),
				"pos": level.road_world(neighbor) - Vector2(road.normal) * 28.0})
		if g.chapter_entrance != Vector2.INF:
			out.append({"id": &"chapter_entrance", "pos": g.chapter_entrance + level.position})
	elif RegionDefs.is_town(level.region) and g.exit_pos != Vector2.INF:
		out.append({"id": &"town_exit", "pos": g.exit_pos + level.position})
	if level.clear_portal != null:
		out.append({"id": &"clear", "pos": level.clear_portal.global_position})
	if g.side_pos != Vector2.INF and RegionDefs.REGIONS.has(RegionDefs.get_def(level.region).get("side", &"")):
		out.append({"id": &"side", "pos": g.side_pos + level.position})
	for side: StringName in g.side_entries:
		out.append({"id": StringName("side_" + String(side)), "pos": g.side_entries[side] + level.position})
	if g.back_pos != Vector2.INF:
		out.append({"id": &"back", "pos": g.back_pos + level.position})
	if _town_portal != null:
		out.append({"id": &"town_portal", "pos": _town_portal.global_position})
	return out


func _nearest_door() -> Dictionary:
	var best := {}
	var best_d := INF
	for d: Dictionary in _doors():
		var dd := player.global_position.distance_to(d.pos)
		if dd < best_d:
			best = d
			best_d = dd
	return best


func _door_dist() -> float:
	if _popup != null:
		return INF
	var d := _nearest_door()
	return player.global_position.distance_to(d.pos) if not d.is_empty() else INF


func _use_door(id: StringName) -> void:
	if level == null or player.dead or _popup != null:
		return
	if String(id).begins_with("road_"):
		_stream.request_road.call_deferred(StringName(String(id).trim_prefix("road_")))
		return
	if String(id).begins_with("side_"):
		var side := StringName(String(id).trim_prefix("side_"))
		if level.grid.side_entries.has(side):
			go_to.call_deferred(side)
		return
	match id:
		&"chapter_entrance":
			if _session.map_cleared(level.region) and _gate_passed(level.region):
				go_to.call_deferred(RegionDefs.get_def(level.region).get("next", &""))
			else:
				hud.show_toast("先完成本区的关底战斗", 2.0)
		&"town_exit":
			if _intro != null and _intro.fighting:
				hud.show_toast("先把村口的小鬼打退", 1.6)
				return
			_leave_town.call_deferred()
		&"clear":
			if level.clear_portal != null:
				_take_clear_portal.call_deferred()
		&"side":
			var side: StringName = RegionDefs.get_def(level.region).get("side", &"")
			if RegionDefs.REGIONS.has(side):
				go_to.call_deferred(side)
		&"back":
			if level.grid.back_pos != Vector2.INF:
				_leave_side.call_deferred()
		&"town_portal":
			if _town_portal != null:
				_return_through_portal.call_deferred()


func _sealed_dist() -> float:
	if level == null or not is_instance_valid(level.sealed) or _popup != null:
		return INF
	return player.global_position.distance_to(level.sealed.stand())


func _stash_dist() -> float:
	if level == null or _popup != null or not RegionDefs.is_town(level.region):
		return INF
	var m := _facility_marker(&"stash")
	return player.global_position.distance_to(MapGrid.center(m.cell) + level.position) if not m.is_empty() else INF


func _altar_dist() -> float:
	if level == null or level.altar == null or _popup != null:
		return INF
	return player.global_position.distance_to(level.altar.stand())


func _facility_of(npc_id: StringName, town := &"") -> StringName:
	var t: StringName = town if town != &"" else (level.region if level != null else &"town")
	for id in FACILITIES:
		if facility(id, t).get("npc", &"") == npc_id:
			return id
	return &""


static func facility(id: StringName, town: StringName) -> Dictionary:
	var f: Dictionary = FACILITIES[id]
	var k: Dictionary = TOWN_KEEPERS.get(town, {}).get(id, {})
	return f if k.is_empty() else f.merged(k, true)


static func keeper_name(id: StringName, _session: CharacterSession) -> String:
	var act := int(_session.hero.get("act", 1)) - 1
	return String(facility(id, RegionDefs.act_town(act)).get("who", ""))


func _npc_stand(npc: TownNpc) -> Vector2:
	return level.nearest_world(npc.global_position + Vector2(0, 20))


func _talk_to(npc: TownNpc) -> void:
	npc.greet(player.global_position - level.position)
	open_npc(npc.id)


func _reach_facility(id: StringName) -> void:
	if id == &"waypoint":
		open_waypoints()
		return
	var f: Dictionary = facility(id, level.region)
	if not f.has("who"):
		open_facility(id)
		return
	var npc: TownNpc = level.npcs.get(f.get("npc", &""), null)
	if npc != null:
		npc.greet(player.global_position - level.position)
	open_npc(f.npc, id)


const TALK_CHAIN := 4


func open_npc(npc_id: StringName, fid := &"") -> void:
	if DemonAvatars.has(npc_id):
		_open_avatar(npc_id)
		return
	if npc_id == TavernSage.ID:
		_open_sage()
		return
	var info: Dictionary = facility(fid, level.region) if fid != &"" else _npc_info(npc_id)
	if not info.has("who"):
		return
	var action := String(info.get("action", "")) if fid != &"" else ""
	var d := DialogBox.new()
	d.speaker = info.who
	d.role = info.role
	d.portrait_color = info.color
	d.menu = func(): return _npc_menu(npc_id, action)
	d.history = func(): return _session.quests.heard_stories(npc_id).map( func(e): return e.lines)
	var st := {"say": {}, "chain": 0}
	if _session.quests.has_quest_talk(npc_id, false):
		st.say = _session.quests.talk(npc_id)
		d.lines = st.say.lines
	else:
		d.greeting = _npc_greeting(npc_id)
	d.chosen.connect( func(choice: String):
		if choice == "交谈":
			st.say = _session.quests.talk(npc_id)
			st.chain = 0
			d.say(st.say.lines)
		elif choice == action:
			_close_popup()
			open_facility(fid)
		elif choice == "记录":
			d.say(_abyss_record_lines())
		elif choice == "本机排名":
			_open_screen(LeaderboardScreen.new())
		elif choice == "排行榜":
			d.say(RECORDER_BOARD_LINES)
		elif choice == "雇佣":
			_close_popup()
			_open_screen(MercScreen.new())
		elif choice == "复活":
			var err := MercDefs.revive(_session)
			if err != "":
				combat.feedback.play(&"ui_error", -6.0, 0.0)
				d.notice("%s · 要 %s 金币" % [err, UiKit.gold_text(MercDefs.revive_cost(int(_session.hero.get("level", 1))))])
			else:
				_sync_merc()
				combat.feedback.play(&"revive", -4.0, 0.0)
				d.say(MERC_REVIVE_LINES))
	d.said.connect( func():
		var say: Dictionary = st.say
		st.say = {}
		if say.is_empty():
			return
		_after_talk(say)
		var guide: bool = fid == &"alchemy" and _session.hero.get("socket_guide", false)
		if String(say.step) == "sail" or not _sequence.spots.is_empty() or guide:
			_close_popup()
			if guide:
				open_facility(fid)
			return
		if _session.quests.has_quest_talk(npc_id, false) and st.chain < TALK_CHAIN:
			st.chain += 1
			st.say = _session.quests.talk(npc_id)
			d.say(st.say.lines))
	d.finished.connect( func(_c): _close_popup())
	var fwd := _toast_on_dialog.bind(d)
	hud.toast_shown.connect(fwd)
	d.tree_exited.connect( func(): hud.toast_shown.disconnect(fwd))
	_open_popup(d)
	hud.visible = false


var _avatar_talks := {}
var _sage_talks := 0


func _open_avatar(npc_id: StringName) -> void:
	var info := DemonAvatars.info(npc_id)
	var d := DialogBox.new()
	d.speaker = String(info.who)
	d.role = String(info.role)
	d.portrait_color = info.color
	d.greeting = String(info.get("greeting", "……"))
	d.menu = func(): return ["开战", "交谈", "离开"]
	d.chosen.connect( func(choice: String):
		if choice == "交谈":
			var n := int(_avatar_talks.get(npc_id, 0))
			_avatar_talks[npc_id] = n + 1
			d.say(DemonAvatars.talk(npc_id, n))
		elif choice == "开战":
			_close_popup()
			var region: StringName = info.get("region", &"")
			if RegionDefs.REGIONS.has(region):
				go_to.call_deferred(region)
			elif avatar_fight.get_connections().is_empty():
				hud.show_toast("这一战还没做好", 2.6, Color(1.0, 0.7, 0.45))
			else:
				avatar_fight.emit(StringName(info.boss)))
	d.finished.connect( func(_c): _close_popup())
	_open_popup(d)
	hud.visible = false


func _open_sage() -> void:
	var picking := [false]
	var d := DialogBox.new()
	d.speaker = String(TavernSage.INFO.who)
	d.role = String(TavernSage.INFO.role)
	d.portrait_color = TavernSage.INFO.color
	d.greeting = TavernSage.GREETING
	d.menu = func():
		if picking[0]:
			return TavernSage.ORDER + [TavernSage.BACK]
		return ["交谈", TavernSage.ASK, "离开"]
	d.chosen.connect( func(choice: String):
		if choice == "交谈":
			d.say(TavernSage.talk(_sage_talks))
			_sage_talks += 1
		elif choice == TavernSage.ASK:
			picking[0] = true
			d.say(["你想知道哪一个？"], true)
		elif choice == TavernSage.BACK:
			picking[0] = false
			d.say(["还想问什么？"], true)
		elif TavernSage.WEAKNESS.has(choice):
			d.say(TavernSage.WEAKNESS[choice], true))
	d.finished.connect( func(_c): _close_popup())
	_open_popup(d)
	hud.visible = false


func _toast_on_dialog(text: String, d: DialogBox) -> void:
	if is_instance_valid(d) and text != "":
		d.notice(text)


func _npc_menu(npc_id: StringName, action: String) -> Array:
	var talk := "交谈"
	if _session.quests.has_quest_talk(npc_id, false):
		talk += " !"
	elif not _session.quests.news_for(npc_id).is_empty():
		talk += " " + Quests.NEWS_MARK
	var out: Array = [talk]
	if action != "":
		out.append(action)
	if npc_id == RECORDER:
		out.append("记录")
		out.append("本机排名")
		out.append("排行榜")
	if npc_id == MERC_NPC:
		out.append("雇佣")
		if MercDefs.is_down(_session):
			out.append("复活")
	if not _session.quests.heard_stories(npc_id).is_empty():
		out.append("往事")
	out.append("离开")
	return out


func _npc_greeting(npc_id: StringName) -> String:
	if npc_id == MERC_NPC and MercDefs.is_down(_session):
		return "你的人倒在外头了。要抬回来，说一声。"
	if npc_id == RECORDER and _session.tier_open() < Tiers.ABYSS:
		return "深渊还没开。……排行榜上的名字，我先替你看着。"
	if npc_id == RECORDER:
		var best := _session.abyss_best()
		return "深渊第 %d 层。……石板上记着。" % best if best >= 0 else "下去了几层，回来告诉我。我刻上去。"
	var b := _session.quests.barks(npc_id)
	if not b.is_empty():
		return String(b.pick_random())
	var idle := _session.quests.idle(npc_id)
	return String(idle[0]) if not idle.is_empty() else "……"


func _after_talk(say: Dictionary) -> void:
	var id: StringName = say.get("quest", &"")
	match String(say.step):
		"offer":
			_session.quests.set_state(id, "active")
			combat.feedback.play(&"quest_new", -3.0, 0.0)
			hud.show_toast(("接受任务：" if not _session.quests.is_side(id) else "接受支线任务：") + String(_session.quests.def(id).title), 2.2)
			_quest_update()
			if id == &"lot_day":
				_town_show(QuestDefs.LOT_SPOTS, QuestDefs.LOT_DAY, LOT_FROM)
			if id == &"fourth_seal":
				_truth_show()
		"ready":
			_complete_quest(id)
		"sail":
			go_to.call_deferred(_session.quests.sail_target())
		"letter":
			_session.quests.deliver_letter(int(say.letter))
			combat.feedback.play(&"quest_done", -4.0, 0.0)
			hud.show_toast("信送到了（%d/%d）" % [_session.quests.letters_sent(), QuestDefs.LETTERS.size()], 2.2)
			_quest_update()
		"news":
			_session.quests.mark_heard(say.npc, say.news)
		"part":
			var list: Array = QuestDefs.PART_CHAINS[say.chain].list
			_session.quests.deliver_part(say.chain, int(say.part))
			combat.feedback.play(&"quest_done", -4.0, 0.0)
			hud.show_toast("%s交上了（%d/%d）" % [list[int(say.part)].name, _session.quests.parts_given(say.chain), list.size()], 2.2)
			_quest_update()
			if is_instance_valid(_works):
				_works.refresh()
			if is_instance_valid(_bell_works):
				_bell_works.refresh()
			_boat_cradle()
			if is_instance_valid(_hearth_town):
				_hearth_town.refresh()


const SHOW_GATHER_TIME := 3.0
const SHOW_WALK := 120.0
const LOT_FROM: Array[Vector2i] = [Vector2i(14, 13), Vector2i(31, 13)]
const GATE_FROM: Array[Vector2i] = [Vector2i(13, 10), Vector2i(24, 10)]
var _sequence := TownSequence.new()


func _truth_show() -> void:
	_town_show(QuestDefs.TRUTH_SPOTS, QuestDefs.TRUTH_DAY, GATE_FROM, func():
		_session.quests.set_flag("truth")
		_quest_update())


func _town_show(spots: Dictionary, lines: Array, from: Array[Vector2i], on_end := Callable()) -> void:
	var area := Rect2(camera.get_screen_center_position() - Vector2(320, 180), Vector2(640, 360))
	_sequence.gather(level.region, level.npcs, area, spots, lines, from, SHOW_WALK, on_end)
	hud.show_toast("大家都围了过来", 2.4)
	get_tree().create_timer(SHOW_GATHER_TIME).timeout.connect(_show_line.bind(0, _sequence.generation))


func _show_line(i: int, generation := -1) -> void:
	if generation < 0:
		generation = _sequence.generation
	if generation != _sequence.generation or _session.closed:
		return
	if level == null or level.region != _sequence.town or i >= _sequence.lines.size():
		_show_finish()
		return
	if _popup != null:
		get_tree().create_timer(0.5).timeout.connect(_show_line.bind(i, generation))
		return
	var e: Dictionary = _sequence.lines[i]
	if e.has("sfx"):
		combat.feedback.play(e.sfx, -2.0, 0.0)
	var t := _npc_info(e.npc)
	open_dialog(t.who, t.role, e.lines, "", t.color, func(_c): _show_line(i + 1, generation))


func _show_finish() -> void:
	var cb := _sequence.finish(level.region if level != null else &"", level.npcs if level != null else {})
	_quest_update()
	if cb.is_valid():
		cb.call()


func _ending() -> void:
	_finale._ending()


func _act5_ending() -> void:
	_finale._act5_ending()


func _act6_ending() -> void:
	_finale._act6_ending()


func _shelter_thaw() -> void:
	_finale._shelter_thaw()


func _ending_town() -> void:
	_finale._ending_town()


func _credits() -> void:
	_finale._credits()


func _on_quest_changed(_kind: StringName, _key: String, _value: Variant) -> void:
	if _quest_completion.request_refresh():
		_flush_quests.call_deferred()


func _flush_quests() -> void:
	if _quest_completion.pending and is_inside_tree() and not is_queued_for_deletion():
		_quest_update()


func _quest_update() -> void:
	if level == null:
		_quest_completion.cancel_refresh()
		return
	_quest_completion.refresh(_show_quest_completion, _sync_quest_view)


func _sync_quest_view() -> void:
	_sync_unlocks()
	hud.bars.quest_text = _quest_text(level.region)
	hud.npc_labels.invalidate_marks()


func _start_socket_guide(got: Array[String], item_name := "") -> void:
	got.append("炼金台全部配方解锁")
	got.append("魔法精华 ×1")
	if item_name != "":
		got.append(item_name)


func _complete_quest(id: StringName, update := true) -> void:
	var receipt := _quest_completion.complete(id)
	if receipt.is_empty():
		return
	_show_quest_completion(receipt)
	if update:
		_quest_update()


func _show_quest_completion(receipt: Dictionary) -> void:
	var id: StringName = receipt.quest
	var reward: Dictionary = receipt.reward
	var got: Array[String] = []
	match id:
		&"tusk":
			if _drop_quest_reward(receipt.get("tusk_weapon", {})):
				got.append("一把魔法武器")
		&"gravedigger":
			got.append("符文「烬」「霆」")
		&"notes":
			_start_socket_guide(got, receipt.guide_item)
		&"sigil":
			got.append("全抗性 +%d%%（永久）" % int(Quests.RES_PER_SIGIL))
	if receipt.gold > 0:
		got.append("%s 金币" % UiKit.gold_text(receipt.gold))
	if receipt.refresh_stats:
		refresh_stats()
	if receipt.xp > 0:
		player.exp_ratio = Progression.exp_ratio(_session.hero)
		got.append("%d 经验" % receipt.xp + _level_unlocks())
	if receipt.points > 0:
		got.append("技能点 +%d" % receipt.points)
	if reward.has("life"):
		got.append("生命 +%d（永久）" % int(reward.life))
	if reward.has("res"):
		got.append("全抗性 +%d%%（永久）" % int(reward.res))
	if reward.has("discount"):
		got.append("%s的商店便宜 %d%%" % [String(reward.get("shop", "玛拉")), int(reward.discount)])
	if _drop_quest_reward(receipt.get("weapon", {})):
		got.append("一把魔法武器")
	if reward.has("item"):
		got.append("「%s」" % String(QuestDefs.ITEMS[String(reward.item)].name))
	if _drop_quest_reward(receipt.get("unique", {})):
		got.append("「%s」" % receipt.unique_name)
	var head: String = receipt.done_toast
	if head == "":
		head = ("支线完成：" if receipt.side else "任务完成：") + String(receipt.title)
	combat.feedback.play(&"quest_done", -2.0, 0.0)
	hud.show_toast("%s · %s" % [head, "、".join(got)], 3.2)


func _drop_quest_reward(item: Dictionary) -> bool:
	if item.is_empty():
		return false
	drop_loot([{"type": "item", "item": item}], player.global_position + Vector2(0, 10))
	return true


func _give_unique(id: String) -> String:
	var u := Items.unique(id)
	if u.is_empty():
		return ""
	var c := _session.hero
	var it := Items.make(String(u.base), 3, maxi(int(u.req_level), int(c.get("level", 1))), _loot_rng, {"unique_id": u.id}, _session)
	drop_loot([{"type": "item", "item": it}], player.global_position + Vector2(0, 10))
	return String(u.name)


func _pickup_quest_items() -> void:
	if level == null:
		return
	for n in level.loot.get_children():
		if _popup != null:
			break
		var q := n as QuestItem
		if q == null or q.is_queued_for_deletion() or q.global_position.distance_to(player.global_position) > QuestItem.PICK:
			continue
		var items := _session.quests.items()
		var info: Dictionary = QuestDefs.ITEMS.get(q.kind, {})
		match q.kind:
			"sigil":
				_session.quests.add_item("sigil")
				var got: Dictionary = items.get_or_add("sigil_got", {})
				var from := String(q.get_meta(&"region", ""))
				got[from] = int(got.get(from, 0)) + 1
				hud.show_toast("圣徽碎片 %d/%d" % [int(items.sigil), Quests.SIGIL_NEED], 2.2)
			"diary":
				var page := int(q.get_meta(&"page", 0))
				_session.quests.add_page(page)
				if _session.quests.state(&"diary") == "":
					_session.quests.set_state(&"diary", "active")
					combat.feedback.play(&"quest_new", -3.0, 0.0)
				var pg: Dictionary = QuestDefs.PAGES[page]
				hud.show_toast("塞拉菲娜的日记 %d/%d" % [_session.quests.item_count("diary"), QuestDefs.PAGES.size()], 2.4)
				if not _session.quests.auto_mode():
					open_dialog("塞拉菲娜的日记", "第 %d 页" % (page + 1), pg.lines, "", Color(0.7, 0.15, 0.2))
			"letter":
				var li := int(q.get_meta(&"letter", 0))
				_session.quests.add_letter(li)
				if _session.quests.state(&"letters") == "":
					_session.quests.set_state(&"letters", "active")
					combat.feedback.play(&"quest_new", -3.0, 0.0)
				var lt: Dictionary = QuestDefs.LETTERS[li]
				hud.show_toast("未寄出的信 · 收信人：%s" % _session.quests.npc_name(lt.to), 2.4)
				if _session.quests.auto_mode():
					_session.quests.deliver_letter(li)
				else:
					open_dialog("未寄出的信", String(lt.title), lt.read, "", Color(0.5, 0.45, 0.35))
			"bottle":
				_session.quests.add_item("bottle")
				_session.quests.set_flag("bottle_" + String(q.get_meta(&"region", "")))
				hud.show_toast("瓶子里的信 %d/3" % _session.quests.item_count("bottle"), 2.2)
				open_dialog("瓶子里的信", "", QuestDefs.BOTTLES.get(StringName(q.get_meta(&"region", "")), []), "", Color(0.3, 0.45, 0.4))
			"keeper_log":
				_session.quests.add_item("keeper_log")
				open_dialog("守塔人的日志", "", QuestDefs.KEEPER_LOG, "", Color(0.35, 0.32, 0.26))
			"bellows_part", "bell_copper", "boat_part", "signpost":
				var ch: StringName = q.get_meta(&"chain", &"bellows")
				var pc: Dictionary = QuestDefs.PART_CHAINS[ch]
				var pi := int(q.get_meta(&"part", 0))
				_session.quests.add_part(ch, pi)
				if _session.quests.state(ch) == "":
					_session.quests.set_state(ch, "active")
					combat.feedback.play(&"quest_new", -3.0, 0.0)
				var part: Dictionary = pc.list[pi]
				hud.show_toast("找到了%s · 交给%s" % [part.name, _session.quests.npc_name(pc.get("to", QuestDefs.BELLOWS_TO))], 2.4)
				if _session.quests.auto_mode():
					_session.quests.deliver_part(ch, pi)
				else:
					open_dialog(String(pc.who), String(part.name), part.read, "", pc.color)
			"relic":
				var idx := int(q.get_meta(&"relic", 0))
				var rel := _session.quests.relics()
				_session.journal.collect("relics", idx, _session.hero)
				if _session.quests.state(&"relic") == "":
					_session.quests.set_state(&"relic", "active")
				refresh_stats()
				var chain := _session.quests.class_chain()
				var rd: Dictionary = chain.pieces[idx]
				hud.show_toast("找到了%s「%s」 %d/%d · 永久加成" % [chain.item, rd.name, rel.size(), QuestDefs.CHAIN_PIECES], 3.0)
				open_dialog(chain.who, chain.role, rd.lines, "", chain.color)
				if rel.size() >= QuestDefs.CHAIN_PIECES and chain.has("final") and not _session.hero.get("relic_final", false):
					_session.hero["relic_final"] = true
					_give_unique(String(chain.final))
			_:
				_session.quests.add_item(q.kind)
				if String(info.get("name", "")) != "":
					hud.show_toast("得到了「%s」" % info.name, 2.2)
				if info.has("read"):
					open_dialog(String(info.name), "", info.read, "", Color(0.36, 0.34, 0.3))
		combat.feedback.play(&"pickup", -4.0)
		q.queue_free()


func _npc_info(id: StringName) -> Dictionary:
	if TALKERS.has(id):
		return TALKERS[id]
	if DemonAvatars.has(id):
		return DemonAvatars.info(id)
	if id == TavernSage.ID:
		return TavernSage.INFO
	var info: Dictionary = QuestDefs.TOWNSFOLK.get(id, {})
	if info.has("who_done") and _session.quests.done(StringName(info.who_done[0])):
		info = info.duplicate()
		info.who = String(info.who_done[1])
	return info


func _npc_shown(npc_id: StringName, town: StringName) -> bool:
	if npc_id == QuestDefs.SAIL_NPC and town == &"town" and _session.quests.sail_target() == &"" and _session.quests.done(&"queen") and _session.quests.done(&"bell"):
		return false

	if npc_id == QuestDefs.SAIL_NPC and town == &"duanqiao" and _session.quests.sail_target() == &"" and _session.quests.done(&"bone_king") and _session.quests.done(&"burnt_annals"):
		return false

	if npc_id == QuestDefs.SAIL_NPC and town == &"xuantie" and _session.quests.sail_target() == &"" and _session.quests.done(&"furnace_lord") and _session.quests.done(&"obsidian_song"):
		return false
	if QuestDefs.GATE_FOLK.has(npc_id):
		var arrive: bool = _session.quests.stage() >= int(QuestDefs.GATE_FOLK[npc_id]) and (npc_id != &"jim" or _session.quests.flag("bellows_done"))
		if town == &"wangmen" and not arrive:
			return false

		if town != &"wangmen" and npc_id != QuestDefs.SAIL_NPC and arrive and _session.waypoint_active(&"wangmen") and not _session.quests.has_quest_talk(npc_id, false):
			return false
	return _session.quests.cond(_npc_info(npc_id).get("show_if", {}))


func _npc_home(npc_id: StringName, town: StringName, g: MapGrid) -> Array:
	if _sequence.spots.has(npc_id) and _sequence.town == town:
		return [_sequence.spots[npc_id], true]
	var out: Array = []
	for e: Array in QuestDefs.NPC_HOMES.get(npc_id, []):
		if _session.quests.cond(e[0]) and (e.size() < 4 or e[3] == town):
			out = [e[1], e[2]]
	if not out.is_empty() and g != null and not g.walkable_at(MapGrid.center(out[0])):
		return []
	return out


func _tick_town_npcs() -> void:
	if level == null or not RegionDefs.is_town(level.region):
		return
	for npc: TownNpc in level.npcs.values():
		var show := _npc_shown(npc.id, level.region)
		if npc.visible != show:
			npc.visible = show
		var hm := _npc_home(npc.id, level.region, level.grid)
		if not hm.is_empty() and npc.home != MapGrid.center(hm[0]):
			npc.move_home(MapGrid.center(hm[0]), hm[1])


const BARK_NEAR := 128.0
const BARK_NEAR_CD := 25.0
const BARK_EVERY := Vector2(8.0, 15.0)
const BARK_MAX := 2
const CHAT_CHANCE := 0.25
var _bark_t := 4.0
var _bark_near_cd := {}


func _tick_barks(delta: float) -> void:
	if level == null or not RegionDefs.is_town(level.region) or _popup != null or (_intro != null and _intro.fighting):
		return
	for k in _bark_near_cd.keys():
		_bark_near_cd[k] = float(_bark_near_cd[k]) - delta
	var talking := 0
	var npcs: Array = []
	var view_rect := Rect2(camera.get_screen_center_position() - Vector2(320, 180), Vector2(640, 360))
	for npc: TownNpc in level.npcs.values():
		if not npc.visible:
			continue
		if npc.bubble_left > 0.0:
			talking += 1
		elif view_rect.has_point(npc.global_position):
			npcs.append(npc)
	if talking >= BARK_MAX or npcs.is_empty():
		return

	for npc: TownNpc in npcs:
		if npc.global_position.distance_to(player.global_position) < BARK_NEAR and float(_bark_near_cd.get(npc.id, 0.0)) <= 0.0:
			_bark_near_cd[npc.id] = BARK_NEAR_CD
			if _bark(npc):
				return

	_bark_t -= delta
	if _bark_t > 0.0:
		return
	_bark_t = randf_range(BARK_EVERY.x, BARK_EVERY.y)
	if randf() < CHAT_CHANCE and _chat():
		return
	_bark(npcs.pick_random())


func _bark(npc: TownNpc) -> bool:
	var lines := _session.quests.barks(npc.id)
	if lines.is_empty():
		return false
	var pick := String(lines.pick_random())
	if pick == npc.last_bark and lines.size() > 1:
		pick = String(lines[(lines.find(pick) + 1) % lines.size()])
	npc.say(pick)
	return true


func _chat() -> bool:
	var cands: Array = []
	for c in QuestDefs.CHATS:
		var a: TownNpc = level.npcs.get(c[1], null)
		var b: TownNpc = level.npcs.get(c[3], null)
		if a == null or b == null or not a.visible or not b.visible or a.bubble_left > 0.0 or b.bubble_left > 0.0:
			continue
		if _session.quests.cond(c[0]):
			cands.append([a, c[2], b, c[4]])
	if cands.is_empty():
		return false
	var pick: Array = cands.pick_random()
	pick[0].say(pick[1])
	get_tree().create_timer(1.0).timeout.connect( func():
		if is_instance_valid(pick[2]):
			pick[2].say(pick[3]))
	return true


func open_dialog(who: String, role: String, lines: Array, action := "", color := Color.GRAY, on_done := Callable()) -> void:
	var d := DialogBox.new()
	d.speaker = who
	d.role = role
	d.lines = lines
	d.action = action
	d.portrait_color = color
	d.finished.connect( func(choice):
		_close_popup()
		if on_done.is_valid():
			on_done.call(choice))
	_open_popup(d)
	hud.visible = false


func _facility_marker(id: StringName) -> Dictionary:
	return _facility_marker_in(level.grid, id)


func _facility_marker_in(g: MapGrid, id: StringName) -> Dictionary:
	var prop: String = FACILITIES[id].prop
	for m in g.markers:
		if String(m.type) == "Prop" and String(m.arg) == prop:
			return m
	return {}


func _facility_pos(id: StringName) -> Vector2:
	var npc: TownNpc = level.npcs.get(facility(id, level.region).get("npc", &""), null)
	if npc != null:
		return _npc_stand(npc)
	var m := _facility_marker(id)
	if m.is_empty():
		return Vector2.INF
	var st: Vector2 = FACILITIES[id].stand
	return level.grid.nearest_walkable((Vector2(m.cell) + st) * MapGrid.TILE) + level.position


func _facility_rect(id: StringName) -> Rect2:
	var m := _facility_marker(id)
	if m.is_empty():
		return Rect2()
	var e: Dictionary = MapProps.catalog(level.grid.tiles).get(FACILITIES[id].prop, {})
	var base: Array = e.get("base", [1, 1])
	var t := float(MapGrid.TILE)
	var top := float(m.cell.y - int(base[1]) + 1 - 2) * t
	return Rect2(Vector2(m.cell.x * t, top) + level.position, Vector2(int(base[0]) * t, (m.cell.y + 1) * t - top))


func _quest_text(region: StringName) -> String:
	var lines: Array[String] = []
	var targets: Array = []
	var goal := _map_goal(region)
	if goal != "":
		lines.append(goal)
		targets.append({})
	if RegionDefs.is_side(region):
		var d := RegionDefs.get_def(region)
		if d.get("side_return_portal", false):
			lines.append("挑战副本 · 躲开预警后反击 · 首领至少掉落一件稀有装备")
		elif d.has("back"):
			lines.append("支线：尽头有大宝箱 · 入口的出口回「%s」" % RegionDefs.get_def(d.back).title)
		else:
			lines.append("支线：这层打完，传送门通往下一层 · 入口的出口回「%s」" % _side_home_title(region))
		targets.append({})
	var t := _session.quests.tracker_entries(region)
	if RegionDefs.is_side(region) and not t.is_empty() and String(t[0][0]).begins_with("当前目标"):
		t.remove_at(0)
	for e: Array in t:
		lines.append(String(e[0]))
		targets.append(e[1])
	var sid := _side_of(region) if level != null and level.region == region else &""
	if sid != &"" and not side_done(region, _session):
		lines.insert(mini(1, lines.size()), "支线「%s」：洞口是小地图上的青点，尽头有大宝箱" % RegionDefs.get_def(sid).get("title", ""))
		targets.insert(mini(1, targets.size()), {"region": sid})
	if RegionDefs.is_town(region) and _session.tier() == 0:
		var next := _next_map(region)
		var avatar := DemonAvatars.of_region(next)
		if avatar != &"":
			lines.insert(mini(1, lines.size()), "篝火边的%s：开战，去「%s」" % [String(DemonAvatars.info(avatar).who), RegionDefs.get_def(next).title])
			targets.insert(mini(1, targets.size()), {"npc": avatar, "town": region})
		elif RegionDefs.REGIONS.has(next):
			var title: String = RegionDefs.get_def(next).title
			var guidance := "走城门，前往「%s」" % title
			if level != null and level.region == region and level.grid.has_roads() and next != &"wilds":
				guidance = "可沿道路或从传送点前往「%s」" % title if next in RegionDefs.WALK_ROUTE else "从传送点前往「%s」" % title
			lines.insert(mini(1, lines.size()), guidance)
			targets.insert(mini(1, targets.size()), {"region": next})
	var text := "\n".join(lines.slice(0, 3))
	if level != null and level.region == region:
		_quest_tap_text = text
		_quest_tap_targets = targets.slice(0, 3)
	return text


var _quest_tap_text := ""
var _quest_tap_targets: Array = []


func _on_quest_tapped(i: int) -> void:
	if level == null or _popup != null or hud.bars.quest_text != _quest_tap_text or i < 0 or i >= _quest_tap_targets.size():
		return
	var tg: Dictionary = _quest_tap_targets[i]
	combat.feedback.play(&"ui_click", -10.0, 0.04)
	if tg.has("npc"):
		var npc_id := StringName(tg.npc)
		var who := _session.quests.npc_name(npc_id)
		if level.region == StringName(tg.town) or level.npcs.has(npc_id):
			var npc: TownNpc = level.npcs.get(npc_id, null)
			if npc == null or not npc.visible:
				hud.show_toast("%s不在这里" % who, 2.2)
				return
			hud.minimap.quest_npc = npc
			hud.show_toast("跟着屏幕边的金色箭头找%s" % who, 2.4)
			return
		_quest_waypoints(StringName(tg.town), "回「%s」找%s" % [RegionDefs.get_def(tg.town).title, who])
		return
	if not tg.has("region"):
		hud.show_toast(_here_hint(), 2.4)
		return
	var r := StringName(tg.region)
	var title := String(RegionDefs.get_def(r).get("title", ""))
	if r == level.region:
		hud.show_toast(_here_hint(), 2.4)
		return
	if RegionDefs.is_side(r):
		if RegionDefs.is_side(level.region) and RegionDefs.side_home(level.region) == RegionDefs.side_home(r):
			hud.show_toast("「%s」就在这条支线里：打完这层，走传送门往下" % title, 2.6)
			return
		var home := RegionDefs.side_home(r)
		if home == level.region and hud.minimap.side_spot != Vector2.INF:
			hud.minimap.side_arrow = true
			hud.show_toast("「%s」的洞口在这张图里：跟着青色箭头走" % title, 2.6)
			return
		_quest_waypoints(home, "「%s」的洞口在「%s」里" % [title, RegionDefs.get_def(home).title])
		return
	_quest_waypoints(r, "任务要去「%s」" % title)


func _here_hint() -> String:
	if not Combat.scoped_nodes(self, &"quest_targets").is_empty():
		return "就在这张图里：跟着屏幕边的金色箭头走"
	if RegionDefs.is_town(level.region):
		return "就在这座城里"
	return "就在这张图里：跟着屏幕边的绿色箭头往前走"


func _quest_waypoints(dest: StringName, why: String) -> void:
	var pick := WaypointList.quest_pick(_session, dest)
	if StringName(pick[0]) == &"":
		hud.show_toast("%s · %s" % [why, pick[1]], 2.8)
		return
	open_waypoints(StringName(pick[0]), "%s · %s" % [why, pick[1]] if String(pick[1]) != "" else why)


func open_pause() -> void:
	if _popup != null:
		return
	var p := PauseMenu.new()
	p.region_title = region_title()
	p.session_time = session_time
	p.resumed.connect(_close_popup)
	p.settings_requested.connect(open_settings)
	p.to_char_select.connect( func():
		_close_popup()
		to_char_select.emit())
	p.quit_game.connect( func():
		_session.save()
		quit_game.emit())
	_open_popup(p)


func _open_popup(c: Control) -> void:
	_close_popup()
	var sc: Script = c.get_script()
	CrashTrail.note("打开 %s" % (sc.get_global_name() if sc != null else c.get_class()))
	_popup = c
	ui.add_child(c)
	get_tree().paused = true
	hud.set_blocked(true)


func _close_popup() -> void:
	if _popup != null:
		var psc: Script = _popup.get_script()
		CrashTrail.note("关掉 %s" % (psc.get_global_name() if psc != null else _popup.get_class()))
		_popup.queue_free()
		_popup = null
	_apply_ad_settings()
	get_tree().paused = false
	hud.visible = true
	hud.set_blocked(false)
	if not _session.hero.is_empty():
		player.potions = int(_session.hero.get("potions", player.potions))
	refresh_stats()


func _trail_state() -> String:
	if level == null:
		return "没在图里"
	var s := String(level.region)
	if level.frost != null:
		var f := level.frost
		s += " 风 %s %.1f 光圈 %d%%" % [f.state, f.timer, roundi(f.warmth * 100.0)]
	if is_instance_valid(level.stage_boss):
		var b := level.stage_boss
		var c: Variant = b.get("casting")
		s += " Boss %s%s" % [String(b.state), ("/" + String(c)) if c != null and String(c) != "" else ""]
	if player != null and player.last_skill != "":
		s += " 技能 %s" % player.last_skill
	if player != null and player.dead:
		s += " 死着"
	if _popup != null and is_instance_valid(_popup):
		var sc: Script = _popup.get_script()
		s += " 界面 %s" % (sc.get_global_name() if sc != null else _popup.get_class())
	return s + " 怪 %d" % combat.members().size()


func _tick_frost(delta: float, pos: Vector2) -> void:
	_snow._tick_frost(delta, pos)


func _tick_frost_label(f: Frost) -> void:
	_snow._tick_frost_label(f)


func _tick_tide(pos: Vector2) -> void:
	_tides._tick_tide(pos)


func _place_salt_stacks(g: MapGrid) -> Array[Vector2i]:
	return Layout._place_salt_stacks(g)


func _try_stack(g: MapGrid, t: Vector2i, out: Array[Vector2i], taken: Dictionary, avoid: Dictionary) -> bool:
	return Layout._try_stack(g, t, out, taken, avoid)


func _cover(g: MapGrid, t: Vector2i, covered: Dictionary) -> void:
	Layout._cover(g, t, covered)


func _cut_canals(g: MapGrid, frac: float) -> Array:
	return Layout._cut_canals(g, frac)


func _canal(g: MapGrid, link: Array) -> Dictionary:
	return Layout._canal(g, link)


func _place_small_bells(lv: Level) -> void:
	_tides._place_small_bells(lv)


func _place_great_bells(lv: Level) -> Array[TideBell]:
	return _tides._place_great_bells(lv)


func _place_jellies(lv: Level, n: int, lr: Array) -> void:
	_tides._place_jellies(lv, n, lr)


func _tick_front(pos: Vector2) -> void:
	_tides._tick_front(pos)


func _on_front_warned() -> void:
	_tides._on_front_warned()


func _on_front_swept() -> void:
	_tides._on_front_swept()


func _on_ride_refused(skill_name: String) -> void:
	_tides._on_ride_refused(skill_name)


func _tide_wave(link: Dictionary) -> void:
	_tides._tide_wave(link)


func _part_spot(lv: Level, spot: String) -> Vector2:
	var g := lv.grid
	match spot:
		"cabin":
			for cab in lv.cabins:
				if cab.kind == "chest":
					return MapGrid.center(cab.cells_in[0])
		"fork":
			if not g.forks.is_empty():
				return _dry_spot(lv, _block_spot(g, g.forks[0]) + Vector2(-34, 6))
		"great":
			return _dry_spot(lv, _spot_near_great(g, Vector2(48, 0)))
		"arena":
			if is_instance_valid(lv.boss):
				return g.nearest_walkable(lv.boss.arena_center + Vector2(-40, 36))
		"pillar":
			return _spot_nth(g, 1)
	return _dry_spot(lv, _spot_nth(g, 2))


func _block_spot(g: MapGrid, b: Vector2i) -> Vector2:
	var bl := MapGenerator.BLOCK
	return g.nearest_walkable(MapGrid.center(b * bl + Vector2i(bl / 2, bl / 2)))


func _place_stakes(lv: Level) -> void:
	_tides._place_stakes(lv)


func _stake_line(lv: Level) -> void:
	_tides._stake_line(lv)


func _on_stake_freed(_s: BoundStake) -> void:
	_tides._on_stake_freed(_s)


func _on_stake_drowned(_s: BoundStake) -> void:
	_tides._on_stake_drowned(_s)


func _plan_cabins(g: MapGrid, depth: int) -> Array:
	return Layout._plan_cabins(g, depth)


func _on_cabin_opened(cab: Cabin) -> void:
	_tides._on_cabin_opened(cab)


func _place_stranded(lv: Level, lr: Array) -> void:
	_tides._place_stranded(lv, lr)


func _place_stranded_chest(lv: Level) -> void:
	_tides._place_stranded_chest(lv)


func _on_tide_warned() -> void:
	_tides._on_tide_warned()


func _on_tide_flooded() -> void:
	_tides._on_tide_flooded()


func _on_tide_ebbed() -> void:
	_tides._on_tide_ebbed()


func _on_player_died(_actor: Actor) -> void:
	CrashTrail.note("死了：%s" % player.death_cause)
	_cancel_cast()
	var c := _session.hero
	var lost := int(float(c.get("gold", 0)) * GOLD_LOSS)
	if not c.is_empty():
		_remember_map_fog()
		c.gold = int(c.gold) - lost
		c.stats.deaths = int(c.stats.deaths) + 1
		_session.save()
	await get_tree().create_timer(DEATH_DELAY).timeout
	if not is_instance_valid(player) or not player.dead or _popup is DeathScreen:
		return
	var d := DeathScreen.new()
	d.gold_lost = lost
	d.cause = player.death_cause
	if level != null and level.tide != null:
		var tide := level.tide
		var at := MapGrid.cell_of(player.global_position)
		d.revive_wait = func() -> float: return tide.revive_wait(at) if is_instance_valid(tide) else 0.0
	elif level != null and level.frost != null:
		var frost := level.frost
		d.revive_wait = func() -> float: return frost.revive_wait() if is_instance_valid(frost) else 0.0
		d.wait_text = "等风停"
	elif level != null and level.front != null:
		var front := level.front
		var fat := MapGrid.cell_of(player.global_position)
		d.revive_wait = func() -> float: return front.revive_wait(fat) if is_instance_valid(front) else 0.0
	d.can_revive_here = _can_revive_here()
	d.revives_left = _revives_left
	if not d.can_revive_here and _session.offers.can_show(&"revive"):
		d.revive_note = "这趟出城的原地复活用完了 · 回城重置" if _revives_left <= 0 else "这场 Boss 战已经原地复活过了"
	d.revive_here_pressed.connect(_ad_revive.bind(lost))
	var fire_at := level.frost.respawn if level != null and level.frost != null else Vector2.INF
	if fire_at != Vector2.INF:
		d.revive_text = "在守住的火堆边站起来"
	d.revive_pressed.connect( func():
		CrashTrail.note("复活（%s）" % ("火堆" if fire_at != Vector2.INF else "回城"))
		_close_popup()
		player.revive()
		if fire_at != Vector2.INF and level != null and level.frost != null:
			player.global_position = fire_at
			camera.global_position = fire_at
			level.frost.revived(true)
			return
		var home := RegionDefs.town_of(level.region)
		if RegionDefs.is_echo(level.region):
			_echo_level = level
		_discard_stash()
		go_to(home))
	_open_popup(d)


func _on_map_explored() -> void:
	if level != null and _session.tier() == 0 and RegionDefs.act_of(level.region) == 0:
		_session.mark_dirty()


func _remember_map_fog() -> void:
	if hud == null or _session.hero.is_empty() or _session.tier() != 0:
		return
	for area: Minimap.Region in hud.minimap.regions():
		if area.fog_dirty:
			_session.remember_map_fog(area.grid, area.seen)
			area.fog_dirty = false


func _can_revive_here() -> bool:
	if not _session.offers.can_show(&"revive") or _revives_left <= 0:
		return false
	var b: Actor = hud.boss_bar.boss if hud.boss_bar.visible else null
	return b == null or b != _revive_boss


func _ad_revive(lost: int) -> void:
	if not _session.offers.can_show(&"revive"):
		return
	_session.offers.ad_finished.connect(_on_revive_ad.bind(lost), CONNECT_ONE_SHOT)
	_session.offers.show_ad(&"revive")


func _on_revive_ad(place: StringName, rewarded: bool, lost: int) -> void:
	if place != &"revive" or not _popup is DeathScreen or player == null:
		return
	if not rewarded:
		UiKit.flash(_popup, "广告没看完，没能复活")
		return
	CrashTrail.note("看广告原地复活")
	_close_popup()
	var c := _session.hero
	if not c.is_empty() and lost > 0:
		c.gold = int(c.gold) + lost
		_session.save()
	if hud.boss_bar.visible:
		_revive_boss = hud.boss_bar.boss
	_revives_left -= 1
	player.revive()
	if level != null and level.frost != null:
		level.frost.revived(false)
	player.invulnerable = true
	get_tree().create_timer(REVIVE_SAFE).timeout.connect( func():
		if is_instance_valid(player):
			player.invulnerable = false)
	var pos := player.global_position
	for n in level.actors.get_children():
		var m := n as Monster
		if m != null and not m.dead and m.global_position.distance_to(pos) < REVIVE_PUSH_R:
			m.knockback((m.global_position - pos).normalized(), REVIVE_PUSH)
	FxLib.glow(combat.feedback, pos + Vector2(0, -16), 46.0, Color(1.0, 0.85, 0.5))
	FxLib.dust_ring(combat.feedback, pos, 14, 24.0, 70.0)
	combat.feedback.play(&"shrine")
	hud.show_toast("站起来了", 1.6)


func _offer_boss_bonus(b: Monster) -> void:
	if _session.options.value("ad_boss_offer") != 0:
		return
	var opts := _boss_ad_options()
	if opts.is_empty():
		return
	var bname := String(b.def.name)
	var text := "看广告 · %s的战利品多领一份" % bname if opts.size() == 1 and opts[0] == &"boss_bonus" else\
	("看广告 · Boss 保底进度 +1" if opts.size() == 1 else "看广告 · %s的额外奖励（二选一）" % bname)
	hud.offer_ad(text, BOSS_BONUS_OFFER, func(): _choose_boss_ad(bname))
	_boss_offer_text = text


func _boss_ad_options() -> Array:
	return [&"boss_bonus", &"boss_pity"].filter( func(p): return _session.offers.can_show(p))


func _choose_boss_ad(bname: String) -> void:
	var opts := _boss_ad_options()
	if opts.is_empty():
		return
	if opts.size() == 1:
		_play_boss_ad(opts[0])
		return
	var p: Dictionary = _session.hero.get("boss_pity", {})
	var need: Dictionary = Items.table("loot").get("rules", {}).get("boss_pity", {})
	var d := DialogBox.new()
	d.speaker = bname
	d.role = "倒下了"
	d.portrait_color = Color(0.55, 0.08, 0.1)
	d.greeting = "看一段广告，二选一（不看就点离开）：\n多领一份：金币和精华。\n保底 +1：紫装保底 %d/%d、橙装保底 %d/%d，各往前走一步，到了当场给。" % [
		int(p.get("set", 0)), int(need.get("set", 5)), int(p.get("unique", 0)), int(need.get("unique", 8))]
	d.menu = func(): return ["多领一份", "保底+1", "离开"]
	d.chosen.connect( func(choice: String):
		_close_popup()
		_play_boss_ad(&"boss_bonus" if choice == "多领一份" else &"boss_pity"))
	d.finished.connect( func(_c): _close_popup())
	_open_popup(d)
	hud.visible = false


func _play_boss_ad(place: StringName) -> void:
	if not _session.offers.can_show(place):
		return
	_session.offers.ad_finished.connect(_on_boss_bonus_ad if place == &"boss_bonus" else _on_boss_pity_ad, CONNECT_ONE_SHOT)
	_session.offers.show_ad(place)


func _on_boss_pity_ad(place: StringName, rewarded: bool) -> void:
	if place != &"boss_pity":
		return
	if not rewarded:
		hud.show_toast("广告没看完，保底没有变", 2.0)
		return
	var c := _session.hero
	if c.is_empty() or player == null:
		return
	var drops := _session.loot.pity_bump(int(c.get("level", 1)) + 2, _loot_rng, c)
	_session.save()
	var p: Dictionary = c.get("boss_pity", {})
	var need: Dictionary = Items.table("loot").get("rules", {}).get("boss_pity", {})
	if drops.is_empty():
		hud.show_toast("保底 +1：紫装 %d/%d、橙装 %d/%d" % [int(p.get("set", 0)), int(need.get("set", 5)), int(p.get("unique", 0)), int(need.get("unique", 8))], 3.0)
	else:
		drop_loot(drops, player.global_position)
		hud.show_toast("保底到了！", 2.4)


var _boss_offer_text := ""


func _apply_ad_settings() -> void:
	if hud == null:
		return
	if _session.options.value("ad_boss_offer") != 0 and _boss_offer_text != "" and hud.offer_text(Hud.OFFER_MAIN).begins_with("◆ " + _boss_offer_text):
		hud.close_offer(Hud.OFFER_MAIN)
	if _session.options.value("ad_power_offer") != 0 and hud.offer_visible(Hud.OFFER_POWER):
		hud.close_offer(Hud.OFFER_POWER)
	if _session.options.value("ad_sealed_chest") != 0 and level != null and is_instance_valid(level.sealed):
		level.sealed.queue_free()
		level.sealed = null


func _maybe_seal_chest(m: Monster, room: Level) -> void:
	if room == null or RegionDefs.is_town(room.region) or is_instance_valid(room.sealed):
		return
	if _session.options.value("ad_sealed_chest") != 0:
		return
	if _session.offers.left_today(&"sealed_chest") == 0 or _loot_rng.randf() >= SEALED_CHANCE:
		return
	var ch := SealedChest.new()
	ch.ilvl = m.level
	ch.position = room.grid.nearest_walkable(m.global_position - room.position + Vector2(0, 6))
	room.actors.add_child(ch)
	room.sealed = ch
	FxLib.glow(combat.feedback, ch.global_position + Vector2(0, -12), 30.0, Color(1.0, 0.4, 0.3))
	hud.show_toast("精英倒下的地方留下了一个封印宝箱", 2.4)


func open_sealed() -> void:
	if not is_instance_valid(level.sealed):
		return
	var left := _session.offers.left_today(&"sealed_chest")
	var lines: Array = ["箱子上缠着发红的锁链，里面有东西在响。看一段广告就能解开：按精英的掉落再掉两份，保底一件稀有，还有金币。不看也没关系，放着就行。"]
	if left == 0:
		lines = ["锁链勒得太紧了。今天解开的次数用完了，明天再来。"]
	var action := "◆ 看广告 · 解开封印（今天还剩 %d 次）" % left if left != 0 else ""
	open_dialog("封印宝箱", "", lines, action, Color(0.55, 0.08, 0.1), func(choice: String):
		if action != "" and choice == action and _session.offers.can_show(&"sealed_chest"):
			_session.offers.ad_finished.connect(_on_sealed_ad, CONNECT_ONE_SHOT)
			_session.offers.show_ad(&"sealed_chest"))


func _on_sealed_ad(place: StringName, rewarded: bool) -> void:
	if place != &"sealed_chest":
		return
	if not rewarded:
		hud.show_toast("广告没看完，封印还在", 2.0)
		return
	if level == null or not is_instance_valid(level.sealed):
		return
	var ch := level.sealed
	var mf := _mf()
	var drops: Array = []
	for i in SEALED_ROLLS:
		drops.append_array(_session.loot.roll("elite", ch.ilvl, mf, _loot_rng))
	drops.append({"type": "item", "item": _session.loot.make_item(Loot.drop_ilvl(ch.ilvl, _loot_rng), "elite", mf, _loot_rng, 2)})
	var g: Dictionary = Items.table("loot").gold
	for i in int(SEALED_GOLD):
		drops.append({"type": "gold", "amount": roundi(_loot_rng.randi_range(int(g.min), int(g.max)) * pow(float(g.per_level), mini(ch.ilvl, Progression.MAX_LEVEL) - 1))})
	var at := ch.global_position
	level.sealed = null
	ch.open()
	combat.feedback.play(&"shrine", -2.0, 0.0)
	drop_loot(drops, at)


var _potions_seen := -1

func _check_potion_offer() -> void:
	var n := player.potions
	var dropped := _potions_seen >= 0 and n < _potions_seen
	_potions_seen = n
	if not dropped or n > POTION_OFFER_AT or level == null or RegionDefs.is_town(level.region):
		return
	if not _session.offers.can_show(&"potion_refill") or hud.offer_visible():
		return
	hud.offer_ad("看广告 · 药水补满", POTION_OFFER, func():
		if not _session.offers.can_show(&"potion_refill"):
			return
		_session.offers.ad_finished.connect(_on_potion_ad, CONNECT_ONE_SHOT)
		_session.offers.show_ad(&"potion_refill"))


func _on_potion_ad(place: StringName, rewarded: bool) -> void:
	if place != &"potion_refill":
		return
	if not rewarded:
		hud.show_toast("广告没看完，没有补药水", 2.0)
		return
	if player == null or _session.hero.is_empty():
		return
	player.potions = Player.POTION_MAX
	_potions_seen = player.potions
	_session.hero.potions = player.potions
	_session.save()
	combat.feedback.play(&"potion", -4.0, 0.0)
	hud.show_toast("药水补满了（%d 瓶）" % Player.POTION_MAX, 2.0)


func _on_boss_bonus_ad(place: StringName, rewarded: bool) -> void:
	if place != &"boss_bonus":
		return
	if not rewarded:
		hud.show_toast("广告没看完，没有多领", 2.0)
		return
	var c := _session.hero
	if c.is_empty():
		return
	var gold := Progression.price(BOSS_BONUS_GOLD, int(c.get("level", 1)))
	c.gold = int(c.get("gold", 0)) + gold
	var parts: Array = ["%s 金币" % UiKit.gold_text(gold)]
	for id: String in BOSS_BONUS_MATS:
		_session.add_material(id, int(BOSS_BONUS_MATS[id]))
		parts.append("%s ×%d" % [Items.material_def(id).get("name", id), BOSS_BONUS_MATS[id]])
	_session.save()
	combat.feedback.play(&"coins", -4.0)
	hud.show_toast("多领了一份：" + "、".join(parts), 3.0)


func altar_left() -> float:
	return minf(float(_session.hero.get("altar_left", 0.0)), ALTAR_TIME)


func open_altar() -> void:
	var exp_text := "经验加成：经验 +%d%%、寻宝 +%d，%d 分钟" % [roundi((ALTAR_EXP - 1.0) * 100.0), roundi(ALTAR_MF), roundi(ALTAR_TIME / 60.0)]
	var power_text := "全属性加成：伤害、生命、护甲、抗性 +%d%%，%d 分钟" % [roundi((POWER_MULT - 1.0) * 100.0), roundi(POWER_TIME / 60.0)]
	if altar_left() > 0.0:
		exp_text += "（还剩 %d 分钟，再看从头算）" % ceili(altar_left() / 60.0)
	if power_left() > 0.0:
		power_text += "（还剩 %d 分钟，再看从头算）" % ceili(power_left() / 60.0)
	var lines: Array = [exp_text + "\n" + power_text]
	var buttons := {}
	for p: Array in [[&"altar", "◆ 看广告 · 经验加成"], [&"power", "◆ 看广告 · 全属性 +10%"]]:
		var left := _session.offers.left_today(p[0])
		if left != 0:
			buttons[String(p[1]) + ("（今天还剩 %d 次）" % left if left > 0 else "")] = p[0]
	if buttons.is_empty():
		lines = ["今天的加成都看过了，明天再来。"]
	var d := DialogBox.new()
	d.speaker = "广告加成"
	d.lines = lines
	d.actions = buttons.keys()
	d.portrait_color = Color(0.55, 0.08, 0.1)
	d.finished.connect( func(choice: String):
		_close_popup()
		var place: StringName = buttons.get(choice, &"")
		if place != &"" and _session.offers.can_show(place):
			_session.offers.ad_finished.connect(_on_altar_ad, CONNECT_ONE_SHOT)
			_session.offers.show_ad(place))
	_open_popup(d)
	hud.visible = false


func power_left() -> float:
	return minf(float(_session.hero.get("power_left", 0.0)), POWER_TIME)


func _on_altar_ad(place: StringName, rewarded: bool) -> void:
	if place != &"altar" and place != &"power":
		return
	if not rewarded:
		hud.show_toast("广告没看完，没有加成", 2.0)
		return
	if _session.hero.is_empty():
		return
	if place == &"power":
		_session.hero.power_left = POWER_TIME
	else:
		_session.hero.altar_left = ALTAR_TIME
	_session.save()
	refresh_stats()
	if level != null and level.altar != null:
		level.altar.bless()
	combat.feedback.play(&"shrine")
	if place == &"power":
		hud.show_toast("全属性 +%d%%：伤害、生命、护甲、抗性，%d 分钟" % [roundi((POWER_MULT - 1.0) * 100.0), roundi(POWER_TIME / 60.0)], 2.6)
	else:
		hud.show_toast("经验加成：经验 +%d%%、寻宝 +%d，%d 分钟" % [roundi((ALTAR_EXP - 1.0) * 100.0), roundi(ALTAR_MF),
			roundi(ALTAR_TIME / 60.0)], 2.6)


func _on_monster_died(a: Actor) -> void:
	var owner := _actor_region(a)
	if owner != null:
		owner.encounter.on_mob_died(a)
	var c := _session.hero
	var m := a as Monster
	if m != null and player != null:
		player.on_monster_died(m)
	if m != null and owner != null and owner.frost != null:
		owner.frost.on_kill(m)
	if c.is_empty() or m == null or m.prm("no_reward", false):
		return
	c.stats.kills = int(c.stats.kills) + 1
	var tier := _tier_of(m)

	var id := owner.region if owner != null else &""
	var xp := Drops.experience(m.level, int(c.level), tier, owner.mob_count if owner != null else -1,
		SHRINE_EXP if shrine_buff.kind == &"exp" and float(shrine_buff.left) > 0.0 else 1.0,
		ALTAR_EXP if altar_left() > 0.0 else 1.0, id != &"" and _session.is_bonus(id))
	var ups := Progression.add_exp(c, xp)
	if ups > 0:
		refresh_stats()
		player.life = player.max_life
		combat.feedback.play(&"level_up", -2.0, 0.0)
		var opened := _level_unlocks()
		hud.show_toast("升级！Lv %d · 技能点 +%d%s" % [int(c.level), ups, opened], 3.0 if opened != "" else 2.4)
		_session.save()
	player.exp_ratio = Progression.exp_ratio(c)
	_session.mark_dirty()

	var mf := _mf(id)
	var drops := Drops.monster(_session, m, tier, mf, _loot_rng, player.stats)
	if m.prm("crate", false) and not m.has_meta(&"summoned"):
		combat.feedback.play(&"cage_break", -4.0, 0.1)
		FxLib.dust_ring(combat.feedback, m.global_position + Vector2(0, -12), 8, 6.0, 50.0)
	drop_loot(drops, m.global_position)
	if tier == "elite":
		_maybe_seal_chest(m, _room_at(m.global_position))
	if _session.tier() > 0 and not RegionDefs.is_anthology(id):
		return
	var key := Drops.quest_key(_session, m.kind)
	if owner != null and key != "":
		_drop_quest_item(key, m.global_position + Vector2(0, 14 if m.kind == &"kamen" else 12), owner)
	if id == &"frozen_mill" and m.has_meta(&"unique") and _session.quests.item_count("kiln_fire") == 0 and not _session.quests.done(&"embers"):
		_drop_quest_item("kiln_fire", m.global_position + Vector2(0, 12), owner)
	if id == &"inner_city" and m.has_meta(&"unique") and not _session.quests.flag("last_guard"):
		_session.quests.set_flag("last_guard")
		hud.show_toast("「最后的卫兵」倒下了：他到最后都没有松开那杆枪", 2.6)
		_quest_update()
	var piece := _session.quests.chain_piece_for(id) if owner != null and m.has_meta(&"unique") else -1
	if piece >= 0:
		var rel := QuestItem.new("relic", _session.quests.class_chain())
		rel.set_meta(&"relic", piece)
		rel.position = owner.grid.nearest_walkable(m.global_position - owner.position + Vector2(-12, 8))
		rel.fly_to = player
		owner.loot.add_child(rel)
	if m.has_meta(&"sigil") and owner != null:
		var frag := QuestItem.new("sigil")
		frag.set_meta(&"region", m.get_meta(&"sigil"))
		frag.position = owner.grid.nearest_walkable(m.global_position - owner.position)
		frag.fly_to = player
		owner.loot.add_child(frag)


func _actor_region(actor: Node2D) -> Level:
	var node := actor.get_parent()
	while node != null and node != view:
		if node is Level:
			return node
		node = node.get_parent()
	return level


func _room_at(at: Vector2) -> Level:
	var room := combat.streamed_map.level_at(at) if combat.streamed_map != null else null
	return room if room != null else level


func _on_breakable_opened(b: Breakable, _dir: Vector2) -> void:
	var room := _actor_region(b)
	if room == null:
		return
	var out := BreakableDefs.roll(b.kind, _loot_rng)
	var lr := RegionDefs.level_range(room.region, _session.tier())
	var ilvl := int(lr[1]) if not lr.is_empty() else 1
	var mf := _mf(room.region)
	var drops := Drops.breakable(_session, out, ilvl, mf, _loot_rng)
	drop_loot(drops, b.global_position + Vector2(0, -6))
	if out.has("spawn"):
		var sp: Array = out.spawn
		for i in _loot_rng.randi_range(int(sp[1]), int(sp[2])):
			_ambush(StringName(sp[0]), b.global_position, out.get("rise", false), lr, room)
	if out.has("toast"):
		hud.show_toast(String(out.toast), 2.0)


func _ambush(kind: StringName, at: Vector2, rise: bool, lr: Array, room: Level = null) -> void:
	var m := MonsterDefs.create(kind)
	if m == null:
		return
	if room == null:
		room = level
	m.position = room.grid.nearest_walkable(at - room.position + Vector2.from_angle(_loot_rng.randf() * TAU) * _loot_rng.randf_range(10.0, 22.0))
	room.actors.add_child(m)
	if not lr.is_empty():
		m.set_level(_loot_rng.randi_range(int(lr[0]), int(lr[1])))
	m.died.connect(_on_monster_died)
	m.notice(false)
	if rise:
		FxShards.assemble(combat.feedback, m, 0.5)
	else:
		m.anim.kick(4.0, -1.0)
		FxLib.dust(combat.feedback, m.global_position, 8, 8.0)


func _search_corpse(c: Dictionary) -> void:
	var mf := _mf()
	var table: String = Drops.TABLES.get(String(c.tier), "boss_" + String(c.kind))
	drop_loot(_session.loot.roll(table, int(c.level), mf, _loot_rng), c.pos)


static func _tier_of(m: Monster) -> String:
	return Drops.tier_of(m)


func boss_killed(id: StringName) -> bool:
	if _session.hero.is_empty():
		return true
	return _session.journal.boss_killed(id)


func _on_stage_boss_died(a: Actor) -> void:
	_finale._on_stage_boss_died(a)


func _on_boss_died(a: Actor) -> void:
	_finale._on_boss_died(a)


func _echo_boss_died(b: Boss) -> void:
	_finale._echo_boss_died(b)


func _god_cleared() -> String:
	var result := Endgame.clear_tier(_session)
	if result.refresh:
		refresh_stats()
	_session.save()
	return result.message


func _abyss_cleared(t: int, kind: StringName) -> String:
	var result := Endgame.clear_abyss(_session, t, kind)
	if result.gain > 0.0:
		_show_power_gain(result.gain, result.mult, result.seen)
		_offer_power_ad(result.gain)
	elif result.why != "":
		hud.show_gain("这次没有拿到力", result.why, UiKit.DIM)
	refresh_stats()
	if result.advance:
		hud.show_tip(UP_TEXT % (Tiers.layer(t) + 1), UP_TIME)
	_session.save()
	return result.message


func _show_power_gain(x: float, mult := 1.0, seen := 0, head := "") -> void:
	var sub := "没分配的 %d 点 · 属性栏「深渊之力」里自己分" % _session.power_free()
	if mult < 0.999:
		sub = "最近 %d 次里打过它 %d 次，只给 %d%% · 换别的 Boss 拿得多" % [AbyssConfig.variety_n(), seen, roundi(mult * 100.0)]
	hud.show_gain("%s深渊之力 +%s" % [head, AbyssConfig.pts(x)], sub)
	combat.feedback.play(&"level_up", -4.0)


func _offer_power_ad(gain: float) -> void:
	if gain <= 0.0 or not _session.offers.can_show(&"boss_power") or _session.options.value("ad_power_offer") != 0:
		return
	var extra := snappedf(gain * POWER_AD_BONUS, 0.1)
	if extra <= 0.0:
		return
	hud.offer_ad("看广告 · 深渊之力额外 +50%%：再 +%s 点" % AbyssConfig.pts(extra), POWER_AD_OFFER, func(): _play_power_ad(extra), Hud.OFFER_POWER)


func _play_power_ad(extra: float) -> void:
	if not _session.offers.can_show(&"boss_power"):
		hud.show_toast("正在放别的广告，这次没有多拿", 2.0)
		return
	_session.offers.ad_finished.connect(_on_power_ad.bind(extra), CONNECT_ONE_SHOT)
	_session.offers.show_ad(&"boss_power")


func _on_power_ad(place: StringName, rewarded: bool, extra: float) -> void:
	if place != &"boss_power":
		return
	if not rewarded:
		hud.show_toast("广告没看完，没有多拿深渊之力", 2.0)
		return
	if _session.hero.is_empty():
		return
	_session.add_power(extra)
	_session.save()
	_show_power_gain(extra, 1.0, 0, "看广告多拿：")


const UP_TEXT := "深渊难度 +1 · 下一张图第 %d 层（传送点上能调回来）"
const UP_TIME := 5.0


static func _layers_text(lo: int, hi: int) -> String:
	return Endgame._layers_text(lo, hi)


func _abyss_boss(lv: Level) -> Monster:
	if is_instance_valid(lv.stage_boss):
		return lv.stage_boss
	if is_instance_valid(lv.boss) and lv.boss.prm("act_boss", false):
		return lv.boss
	return null


func _on_boss_hurt(_amount: float, lv: Level) -> void:
	if is_instance_valid(lv):
		lv.set_meta(&"boss_hit", true)


func _abyss_leaving(id: StringName, all_stash := false) -> void:
	if level != null and not (RegionDefs.is_side(id) and not RegionDefs.is_town(level.region) and not RegionDefs.is_side(level.region)):
		_abyss_retreat(level)
	if _stash != null and (all_stash or not RegionDefs.is_town(id) or RegionDefs.act_of(_stash.region) != RegionDefs.act_of(id)):
		_abyss_retreat(_stash)


func _abyss_retreat(lv: Level) -> void:
	if lv == null or not is_instance_valid(lv) or lv.has_meta(&"abyss_out") or _session.hero.is_empty():
		return
	if lv.tier < Tiers.ABYSS or RegionDefs.is_echo(lv.region) or RegionDefs.act_of(lv.region) < 3:
		return
	var b := _abyss_boss(lv)
	if b == null or b.dead or not lv.get_meta(&"boss_hit", false):
		return
	lv.set_meta(&"abyss_out", true)
	var c := _session.hero
	var lay := Tiers.layer(lv.tier)
	var msg := "深渊第 %d 层挑战失败" % lay
	if _session.abyss_challenge(lay):
		c.abyss_fail = lay
		c.abyss_chances = AbyssConfig.chances()
		if lay > 0 and AbyssConfig.chances() > 0:
			msg += " · %s打倒 Boss 能拿它的力（%d 次）" % [_layers_text(lay - AbyssConfig.farm_gaps(), lay - 1), AbyssConfig.chances()]
	if lv.tier > Tiers.ABYSS:
		c.tier = lv.tier - 1
		msg += " · 自动调到第 %d 层" % (lay - 1)
	_abyss_note = msg
	CrashTrail.note(msg)
	_session.save()


func _place_recorder(lv: Level) -> void:
	var g := lv.grid
	var avoid: Array = [[g.start, 2.0 * MapGrid.TILE]]
	var sm := _facility_marker_in(g, &"stash")
	if not sm.is_empty():
		avoid.append([MapGrid.center(sm.cell), 3.0 * MapGrid.TILE])
	if g.exit_pos != Vector2.INF:
		avoid.append([g.exit_pos, ALTAR_EXIT_CLEAR])
	if g.waypoint_pos != Vector2.INF:
		avoid.append([g.waypoint_pos + Vector2(80, 8), ECHO_GATE_CLEAR])
	if is_instance_valid(_echo_gate) and _echo_gate.get_parent() == lv.actors:
		avoid.append([_echo_gate.position, ECHO_GATE_CLEAR])
	var npc := TownNpc.new(RECORDER, _town_spot(lv, RECORDER_SPOTS, avoid), g)
	npc.still = true
	var info := _npc_info(RECORDER)
	npc.title = String(info.get("who", ""))
	npc.role = String(info.get("role", ""))
	lv.npcs[RECORDER] = npc
	lv.actors.add_child(npc)


func _abyss_record_lines() -> Array:
	var best := _session.abyss_best()
	var open_l := Tiers.layer(_session.tier_open())
	var out: Array = []
	var who := String(_session.hero.get("name", ""))
	if _session.tier_open() < Tiers.ABYSS:
		out.append("深渊还没开。在噩梦 Ⅲ 打倒暗黑之神，或者等你到了 %d 级，深渊就开了。" % Tiers.ABYSS_OPEN_LEVEL)
		out.append("「%s」，现在走到：%s。" % [who, Leaderboard.record_text(Leaderboard.score_of(_session.hero))])
	elif best < 0:
		out.append("石板上还没有你。……在深渊里打倒第四幕、第五幕的幕 Boss，就算过了一层。")
	else:
		out.append("「%s」，深渊第 %d 层。我刻上了。" % [who, best])
	if _session.tier_open() >= Tiers.ABYSS:
		out.append("你开到第 %d 层。深渊没有底，石板往下一直有地方刻。" % maxi(open_l, 0))
		var have: Array = []
		for k: StringName in AbyssConfig.power_kinds():
			if _session.boss_power(k) > 0:
				have.append("%s %d 点" % [String(AbyssConfig.power_of(k).name), _session.boss_power(k)])
		if not have.is_empty():
			out.append("你的深渊之力：%s。" % "、".join(have))
		if _session.power_free() > 0:
			out.append("还有 %d 点没分。" % _session.power_free())
	var recs := _session.abyss_records()
	var parts: Array = []
	for cls: String in ClassDefs.ids():
		var r: Dictionary = recs.get(cls, {})
		if r.is_empty():
			parts.append("%s：还没有" % ClassDefs.display_name(cls))
		else:
			parts.append("%s：第 %d 层（%s）" % [ClassDefs.display_name(cls), int(r.layer), String(r.name)])
	out.append("每一门最深的：" + " · ".join(parts))
	return out


func _check_new_monsters() -> void:
	if level == null or _session.profile.is_empty() or (_intro != null and _intro.fighting):
		return
	var seen: Array = _session.profile.get_or_add("seen_monsters", [])
	for e in combat.enemies():
		var m := e as Monster
		if m == null or not m.aware or not m.on_screen() or String(m.kind) in seen or m.has_meta(&"unique"):
			continue
		seen.append(String(m.kind))
		var hint := String(m.def.get("hint", ""))
		if hint != "":
			hint += Monster.elem_hint(m.def)
			hud.show_toast("%s：%s" % [m.def.name, hint], 2.0)
			return


func drop_loot(drops: Array, at: Vector2) -> void:
	var room := _room_at(at)
	if room == null:
		return
	at -= room.position
	for d in drops:
		if d.get("type") == "item" and int(d.item.get("quality", 0)) >= 3:
			_session.options.vibrate(80)
			break
	for i in drops.size():
		var to := at + Vector2.from_angle(TAU * i / maxf(drops.size(), 1.0) + randf() * 0.6) * randf_range(8.0, LOOT_SPREAD)
		var g := GroundLoot.new(drops[i], at, room.grid.nearest_walkable(to))
		g.legend_landed.connect(_legend_drop)
		room.loot.add_child(g)


func _legend_drop(g: GroundLoot) -> void:
	var at := g.global_position
	var col: Color = UiKit.QUALITY[3]
	combat.feedback.play(&"item_drop_legend", 2.0, 0.0)
	get_tree().create_timer(0.12).timeout.connect( func(): combat.feedback.play(&"shrine", -4.0, 0.0))
	combat.feedback.flash(col, 0.18)
	combat.feedback.shake(0.25)
	FxArt.flash(combat.feedback, at + Vector2(0, -20), "gold", 90.0, 1.4, 1.0)
	FxLib.sparks(combat.feedback, at + Vector2(0, -6), Vector2.UP, 26, 1.3, Vector2(80.0, 200.0))
	FxLib.dust_ring(combat.feedback, at, 14, 26.0, 70.0)
	hud.show_toast("★ 暗金 · %s ★" % String(g.item().get("name", "")), 3.0, col)


func _auto_pickup() -> void:
	if level == null or player.dead:
		return
	for n in level.loot.get_children():
		var g := n as GroundLoot
		if g == null or not g.auto_pickup() or not g.landed() or g.global_position.distance_to(player.global_position) > GroundLoot.PICK:
			continue
		if g.is_queued_for_deletion() or not Drops.collect(_session, g.drop, player, _session.is_bonus(level.region)):
			continue
		if g.drop.type == "material":
			hud.show_toast(String(Items.material_def(String(g.drop.id)).get("name", "")), 1.0)
		combat.feedback.play(&"gold_pickup" if String(g.drop.type) == "gold" else &"pickup", -6.0)
		g.queue_free()


func _auto_pickup_items() -> void:
	if not _session.options.auto_pickup_on():
		return
	var lv := int(_session.hero.get("level", 1))
	var ready := func(g: GroundLoot) -> bool: return g.age() >= (AUTO_ITEM_DELAY_SPECIAL if g.quality() >= 3 else AUTO_ITEM_DELAY)
	var near := _nearby_items().filter( func(g: GroundLoot): return ready.call(g) and _session.options.pickup_wants(g.item(), lv))
	if near.is_empty():
		_bag_full_warned = false
		return
	var got := 0
	for g: GroundLoot in near:
		if _session.inventory().backpack.size() >= Items.BACKPACK_SIZE:
			if not _bag_full_warned:
				_bag_full_warned = true
				hud.show_toast("背包满了" + ("，捡了 %d 件" % got if got > 0 else ""))
				tips.event(&"bag_full")
			return
		_pick_item(g)
		got += 1
	_bag_full_warned = false
	if got > 1:
		hud.show_toast("拾取了 %d 件装备" % got, 1.6)


func _nearby_items() -> Array[GroundLoot]:
	var out: Array[GroundLoot] = []
	if level == null or player.dead or _popup != null:
		return out
	for n in level.loot.get_children():
		var g := n as GroundLoot
		if g == null or g.auto_pickup() or not g.landed() or g.is_queued_for_deletion() or not LootLabels.shown(g):
			continue
		if g.global_position.distance_to(player.global_position) <= PICKUP_RANGE:
			out.append(g)
	var pp := player.global_position
	out.sort_custom( func(a, b): return a.global_position.distance_squared_to(pp) < b.global_position.distance_squared_to(pp))
	return out


func _on_pickup_pressed() -> void:
	var got := 0
	for g in _nearby_items():
		if _session.inventory().backpack.size() >= Items.BACKPACK_SIZE:
			hud.show_toast("背包满了" + ("，捡了 %d 件" % got if got > 0 else ""))
			tips.event(&"bag_full")
			return
		_pick_item(g)
		got += 1
	if got > 1:
		hud.show_toast("拾取了 %d 件装备" % got, 1.6)


func _on_loot_tapped(n: Node2D) -> void:
	if _popup != null or player.dead:
		return
	if n is QuestItem:
		hud.walk_to(n.global_position, Callable())
		return
	var g := n as GroundLoot
	if g == null:
		return
	if g.global_position.distance_to(player.global_position) < 28.0:
		_pick_item(g)
		return
	hud.walk_to(g.global_position, func(): if is_instance_valid(g): _pick_item(g))


func _pick_item(g: GroundLoot) -> void:
	if not is_instance_valid(g) or g.is_queued_for_deletion() or level == null or g.get_parent() != level.loot:
		return
	var it := g.item()
	if not Drops.take_item(_session, it, _session.options.pickup_lock_on()):
		if _session.inventory().backpack.size() >= Items.BACKPACK_SIZE:
			hud.show_toast("背包满了")
			tips.event(&"bag_full")
		return
	g.queue_free()
	combat.feedback.play(&"pickup", -4.0)
	if int(it.get("quality", 0)) == 3:
		hud.show_toast("★ 拾取暗金 · %s ★" % String(it.name), 2.4, UiKit.QUALITY[3])
	else:
		hud.show_toast("拾取：" + String(it.name), 1.4)
	tips.event(&"picked")


func _record_codex(it: Dictionary) -> void:
	Drops.record(_session, it)


func refresh_stats() -> void:
	var c := _session.hero
	var sb := StatBlock.compute_for(_session, _session.inventory().equipped if not c.is_empty() else {}, int(c.get("level", 1)))
	if altar_left() > 0.0:
		sb.magic_find += ALTAR_MF
	if power_left() > 0.0:
		sb.dmg_min *= POWER_MULT
		sb.dmg_max *= POWER_MULT
		sb.spell_min *= POWER_MULT
		sb.spell_max *= POWER_MULT
		sb.elem *= POWER_MULT
		sb.life *= POWER_MULT
		sb.armor *= POWER_MULT
		for k: String in sb.res:
			if float(sb.res[k]) > 0.0:
				sb.res[k] = minf(float(sb.res[k]) * POWER_MULT, StatBlock.RES_CAP)
	if float(shrine_buff.left) > 0.0:
		match shrine_buff.kind:
			&"mf": sb.magic_find += SHRINE_MF
			&"speed": sb.move_speed += SHRINE_SPEED
			&"damage":
				sb.dmg_min *= SHRINE_DAMAGE
				sb.dmg_max *= SHRINE_DAMAGE
				sb.elem *= SHRINE_DAMAGE
	player.apply_stats(sb)
	player.exp_ratio = Progression.exp_ratio(c)
	_sync_merc()
