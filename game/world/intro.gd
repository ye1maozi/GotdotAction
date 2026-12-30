class_name Intro
extends Node


const IMPS := 6
const IMP_LEVEL := 1
const START_OFFSET := Vector2(0, 48)
const IMP_CENTER := Vector2(0, 150)
const IMP_SPREAD := 56.0
const FADE := 0.8
const WAKE_DELAY := 1.5
const LIA_DELAY := 1.0
const LIA_TRIES := 6
const HINT_MOVE := "按 WASD、方向键或拖动左下摇杆移动"
const HINT_ATTACK := "按住 J 连续攻击，或拖动右下的攻击键瞄准"

var world: World
var fighting := false
var _imps: Array[Monster] = []
var _left := 0
var _hint := 0
var _tries := 0
var _level: World.Level


func start() -> void:
	_stand_at_gate()
	var n := IntroNarration.new()
	n.lines = ClassDefs.def(world._session.class_id()).intro
	n.finished.connect(_after_narration)
	world._open_popup(n)
	world.hud.visible = false


func _stand_at_gate() -> void:
	var g := world.level.grid
	var offset := -START_OFFSET if g.has_roads() else START_OFFSET
	var p := world.level.nearest_world(world.level.position + g.exit_pos + offset)
	world.player.global_position = p
	world.player.set_facing(1.0)
	world.camera.global_position = p


func _after_narration() -> void:
	world._close_popup()
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world.ui.add_child(black)
	var tw := black.create_tween()
	tw.tween_property(black, "color:a", 0.0, FADE)
	tw.tween_callback(black.queue_free)
	world.hud.show_toast("灰石村 · 村口", 2.0)
	_spawn_imps()
	get_tree().create_timer(FADE + 1.4).timeout.connect( func(): _show_hint())
	get_tree().create_timer(FADE + WAKE_DELAY).timeout.connect(_wake_imps)


func _wake_imps() -> void:
	for m in _imps:
		if is_instance_valid(m) and not m.dead:
			m.notice(false)


func _restart_fight() -> void:
	_stand_at_gate()
	_spawn_imps()
	world.hud.show_toast("小鬼又围上来了", 1.6)
	if _hint < 2:
		get_tree().create_timer(1.6).timeout.connect(_show_hint)
	get_tree().create_timer(WAKE_DELAY).timeout.connect(_wake_imps)


func _spawn_imps() -> void:
	_imps.clear()
	_level = world.level
	var g := world.level.grid
	var center := world.player.global_position - world.level.position + IMP_CENTER
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("intro_imps")
	for i in IMPS:
		var m := MonsterDefs.create(&"imp")
		if m == null:
			continue
		var off := Vector2.from_angle(TAU * i / IMPS + rng.randf_range(-0.3, 0.3)) * IMP_SPREAD * rng.randf_range(0.5, 1.0)
		m.position = g.nearest_walkable(center + off * Vector2(1.0, 0.6))
		world.level.actors.add_child(m)
		m.set_level(IMP_LEVEL)
		m.died.connect(world._on_monster_died)
		m.died.connect(_on_imp_died)
		_imps.append(m)
	_left = _imps.size()
	fighting = _left > 0


func _show_hint() -> void:
	match _hint:
		0: world.hud.show_toast(HINT_MOVE, 60.0)
		1: world.hud.show_toast(HINT_ATTACK, 60.0)
		_: world.hud.show_toast("", 0.0)


func _process(_delta: float) -> void:
	if not fighting:
		return
	if world.level != _level:
		_restart_fight()
		return
	world.hud.bars.quest_text = "当前目标：击退村口的小鬼（还剩 %d 只）" % _left
	var pl := world.player
	if _hint == 0 and (pl.input_move.length() > 0.2 or pl.input_attack):
		_hint = 1 if not pl.input_attack else 2
		_show_hint()
	elif _hint == 1 and pl.input_attack:
		_hint = 2
		_show_hint()


func _on_imp_died(_a: Actor) -> void:
	_left -= 1
	if _left > 0 or not fighting:
		return
	fighting = false
	if not Combat.session_of(self).hero.is_empty():
		Combat.session_of(self).hero.intro_done = true
		Combat.session_of(self).save()
	world.hud.bars.quest_text = world._quest_text(world.level.region)
	world.hud.show_toast("小鬼被打退了", 1.6)
	get_tree().create_timer(LIA_DELAY).timeout.connect(_lia_come)


func _lia_come() -> void:
	var lia: TownNpc = world.level.npcs.get(&"lia", null) if world.level != null else null
	if lia == null or world.level.region != &"town" or _tries >= LIA_TRIES:
		_finish()
		return
	_tries += 1
	var pp := world.player.global_position
	var side := signf(lia.global_position.x - pp.x)
	if side == 0.0:
		side = -1.0
	lia.go_to(world.level.grid.nearest_walkable(pp - world.level.position + Vector2(side * 30.0, -2.0)), _lia_arrived)


func _lia_arrived() -> void:
	var lia: TownNpc = world.level.npcs.get(&"lia", null) if world.level != null else null
	if lia == null:
		_finish()
		return
	if lia.global_position.distance_to(world.player.global_position) > World.TALK_RANGE * 1.5:
		_lia_come()
		return
	if world._popup != null:
		get_tree().create_timer(0.5).timeout.connect(_lia_arrived)
		return
	world.hud.stop_auto_walk()
	world._talk_to(lia)
	_finish()


func _finish() -> void:
	if world._intro == self:
		world._intro = null
	queue_free()
