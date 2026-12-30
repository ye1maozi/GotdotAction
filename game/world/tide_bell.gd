class_name TideBell
extends Breakable


signal rung(bell: TideBell, by_player: bool)

const SMALL_DELAY := 5.0

var big := false
var side := -1
var ready_to_ring := true
var tide: Tide


static func make(is_big: bool) -> TideBell:
	var name := "great_tide_bell" if is_big else "tide_bell"
	var b := TideBell.new(&"tide_bell", {"path": "res://assets/quest/%s.png" % name, "base": [2 if is_big else 1, 1]},
		{"path": "res://assets/quest/%s_used.png" % name})
	b.big = is_big
	return b


func hit(dir: Vector2) -> bool:
	_shake = SHAKE_TIME
	set_process(true)
	FxLib.dust(SceneFeedback.of(self), global_position + Vector2(0, -4), 2, 6.0, dir * 20.0)
	if not ready_to_ring:
		SceneFeedback.of(self).play(&"hit_light", -10.0, 0.15)
		return false
	_ring(true)
	return false


func ring_by_boss() -> void:
	_shake = SHAKE_TIME
	set_process(true)
	_ring(false)


func _ring(by_player: bool) -> void:
	ready_to_ring = false
	_sprite.texture = _tex_open
	_sprite.offset = _origin(_tex_open)
	SceneFeedback.of(self).play(&"bell_toll", -2.0 if big else -6.0, 0.05)
	var ring := FxRing.new()
	ring.r0 = 6.0
	ring.r1 = MapGrid.TILE * (3.0 if big else 1.6)
	ring.width0 = 2.0
	ring.frames = 6
	ring.fps = 16.0
	ring.echo = true
	var c := Color(0.85, 0.9, 1.0)
	ring.colors = [c.lightened(0.5), c, c.darkened(0.3), c.darkened(0.6)]
	Combat.of(self).add_ground(ring, global_position)
	FxLib.glow(SceneFeedback.of(self), global_position + Vector2(0, -16.0 if big else -18.0), 14.0 if big else 9.0, Color(1.0, 0.88, 0.55))
	if not big and by_player and tide != null:
		tide.delay(SMALL_DELAY)
	rung.emit(self, by_player)


func rearm() -> void:
	ready_to_ring = true
	_sprite.texture = _tex
	_sprite.offset = _origin(_tex)
