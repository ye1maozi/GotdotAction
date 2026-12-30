class_name Poison
extends Node


const TICK := 0.5
const COLOR := Color(0.55, 0.95, 0.3)
const FIRE := Color(1.0, 0.5, 0.15)

const TimedStacks = preload("res://framework/combat/timed_stacks.gd")

# Friendly targets share one poison/fire slot. The original timer restarts
# after a late tick and has floors of 1% per tick and three seconds on creation.
var _damage := TimedStacks.new(TICK, false)
var ratio: float:
	get: return _damage.rate * TICK
var left: float:
	get: return _damage.remaining
var level := 1
var color := COLOR


func _init() -> void:
	_damage.apply(1, 1, 3.0, 0.01 / TICK)
	_damage.tick.connect(_hurt)


func status() -> Dictionary:
	return {"key": "burn" if color == FIRE else "poison", "left": left}


static func apply(p: Actor, per_tick: float, duration: float, attacker_level: int, col := COLOR) -> void:
	if p == null or p.dead:
		return
	var cur := p.get_node_or_null(^"Poison") as Poison
	if cur == null:
		cur = Poison.new()
		cur.name = "Poison"
		p.add_child(cur)
	cur._damage.apply(1, 1, duration, per_tick / TICK)
	cur.level = attacker_level
	cur.color = col


func _process(delta: float) -> void:
	var p := get_parent() as Actor
	if p == null or p.dead:
		queue_free()
		return
	_damage.advance(delta)
	if left <= 0.0:
		queue_free()


func _hurt(amount: float) -> void:
	var p := get_parent() as Actor
	p.combat.hurt_friend(p, amount, level, p.global_position, false, &"fire" if color == FIRE else &"poison")
	FxLib.glow(SceneFeedback.of(self), p.global_position + Vector2(0, -12), 7.0, color)
