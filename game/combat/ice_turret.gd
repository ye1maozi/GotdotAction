class_name IceTurret
extends Node2D


const LEASH := 320.0
const SEARCH_EVERY := 0.25
const MELT := 0.35

var skill: IceTurretSkill
var duration := 8.0
var interval := 0.7
var reach := 160.0

var _t := 0.0
var _shot := 0.3
var _search := 0.0
var _target: Actor = null
var _melting := -1.0
var _sheet: FxHoldSheet
var _light: FxLight


func _ready() -> void:
	_sheet = FxHoldSheet.new()
	_sheet.texture = FxArt.tex("cold", "turret", 20, 32, 10)
	_sheet.frames = 10
	_sheet.fps = 12.0
	_sheet.loop_from = 4
	_sheet.loop_to = 5
	_sheet.loop_fps = 3.0
	_sheet.additive = false
	_sheet.position = Vector2(0, -15)
	add_child(_sheet)
	_light = FxArt.follow(SceneFeedback.of(self), self, "cold", 56.0, 0.7, 0.06, Vector2(0, -6))
	FxArt.scorch(SceneFeedback.of(self), global_position, "frost", 4.0 / maxf(duration, 1.0))


func melt() -> void:
	if _melting < 0.0:
		_melting = 0.0
		_sheet.release()
		_sheet.visible = true
		if is_instance_valid(_light):
			_light.stop()
		FxArt.shatter(SceneFeedback.of(self), global_position + Vector2(0, -10), global_position, 6)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	if _melting >= 0.0:
		_melting += delta
		if _melting >= MELT:
			queue_free()
		return
	_t += delta
	_sheet.visible = duration - _t >= 2.0 or int(_t * 8.0) % 2 == 0
	var p := Combat.of(self).player
	if _t >= duration or p == null or p.dead or not is_instance_valid(skill)\
	or p.global_position.distance_to(global_position) > LEASH:
		melt()
		return
	_search -= delta
	if _search <= 0.0 or not is_instance_valid(_target) or _target.dead or not _target.targetable():
		_search = SEARCH_EVERY
		_target = null
		var best := reach
		for e in Combat.of(self).in_circle(global_position, reach):
			var d := global_position.distance_to(e.global_position)
			if d <= best and Combat.of(self).awake(e):
				best = d
				_target = e
	_shot -= delta
	if _shot <= 0.0 and _target != null and is_instance_valid(_target) and not _target.dead:
		_shot = interval
		FxArt.sheet(SceneFeedback.of(self), FxArt.tex("cold", "cast", 24, 24, 4), 4, global_position + Vector2(0, -24), false, 20.0)
		skill.fire_shard(global_position + Vector2(0, -2), _target)
