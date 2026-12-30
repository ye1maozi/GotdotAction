class_name IcicleRain
extends Node2D


const TEX := preload("res://assets/tiles/shared/act6_icicle.png")
const EVERY := 2.4
const FIGHT_K := 0.35
const FIGHT_R := 320.0
const NEAR := 2.6 * 32.0
const ON_PLAYER := 0.35
const WARN := 1.0
const FALL := 0.18
const R := 22.0
const DAMAGE := 0.1
const MOB_DAMAGE := 0.3
const STEAM_R := 2.2 * 32.0
const FIRST := 4.0

var player: Actor
var springs: Array[Vector2] = []
var fx_parent: Node2D
var attacker_level := 1
var _t := FIRST
var _clock := 0.0


func _ready() -> void:
	z_index = 0


func in_steam(pos: Vector2) -> bool:
	for s in springs:
		var d := pos - s
		if Vector2(d.x, d.y / 0.6).length() < STEAM_R:
			return true
	return false


func _physics_process(delta: float) -> void:
	_clock += delta
	queue_redraw()
	if player == null or not is_instance_valid(player) or player.dead:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = EVERY / (1.0 + FIGHT_K * mini(_fighting(), 4)) * randf_range(0.8, 1.2)
	var at := player.global_position
	if randf() >= ON_PLAYER:
		at += Vector2.from_angle(randf() * TAU) * randf_range(24.0, NEAR)
	if Combat.of(self).map != null and not Combat.of(self).map.walkable(MapGrid.cell_of(at)):
		return
	if in_steam(at) or (in_steam(player.global_position) and at.distance_to(player.global_position) < R + 20.0):
		for i in 3:
			FxLib.dust(SceneFeedback.of(self), at + Vector2(randf_range(-10, 10), -20), 1, 2.0, Vector2.DOWN)
		return
	var ic := Icicle.new()
	ic.rain = self
	ic.position = at
	(fx_parent if fx_parent != null else get_parent()).add_child(ic)


func _fighting() -> int:
	var n := 0
	for e in Combat.of(self).members():
		var m := e as Monster
		if m != null and not m.dead and m.aware and m.global_position.distance_to(player.global_position) < FIGHT_R:
			n += 1
	return n


func _draw() -> void:
	for s in springs:
		var k := 0.5 + 0.5 * sin(_clock * 1.6 + s.x * 0.01)
		var sq := Vector2(1.0, 0.6)
		PrimDraw.disc(self, s, STEAM_R, Color(1.0, 0.82, 0.5, 0.05 + 0.03 * k), sq, 48)
		PrimDraw.arc(self, s, STEAM_R, 0.0, TAU, 48, Color(1.0, 0.85, 0.55, 0.18 + 0.1 * k), 1.0, sq)


func crash(at: Vector2) -> void:
	for f in Combat.of(self).friends():
		if f.global_position.distance_to(at) <= R + f.radius:
			if f == player:
				(player as Actor).set(&"death_cause", "被洞顶的冰凌砸死")
			Combat.of(self).hurt_friend(f, DAMAGE, attacker_level, at, false, &"cold")
	for e in Combat.of(self).members():
		var m := e as Monster
		if m != null and not m.dead and m.global_position.distance_to(at) <= R + m.radius:
			m.take_damage(m.max_life * MOB_DAMAGE, false, at)
	SceneFeedback.of(self).play(&"ice_shatter", -6.0, 0.1)
	FxLib.ice_shatter(SceneFeedback.of(self), at + Vector2(0, -4), false, 10.0)
	FxLib.dust(SceneFeedback.of(self), at, 5, 6.0)
	SceneFeedback.of(self).shake(0.12)


class Icicle extends Node2D:
	var rain: IcicleRain
	var t := 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 2
		var tele := FxTelegraph.new()
		tele.radius = R
		tele.duration = WARN + FALL
		Combat.of(self).add_ground(tele, global_position)

	func _physics_process(delta: float) -> void:
		t += delta
		queue_redraw()
		if t >= WARN + FALL:
			if is_instance_valid(rain):
				rain.crash(global_position)
			queue_free()

	func _draw() -> void:
		if t < WARN:
			return
		var k := clampf((t - WARN) / FALL, 0.0, 1.0)
		draw_texture(TEX, Vector2( - TEX.get_width() * 0.5, - TEX.get_height() - 220.0 * (1.0 - k)).round())
