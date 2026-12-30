extends "res://game/actors/monsters/ai/melee.gd"


const DOUSE_HOLD := 0.4

var _ring: AuraRing


func _setup() -> void:
	super._setup()
	_ring = AuraRing.new()
	_ring.r = tiles("aura", 4.0)
	add_child(_ring)
	move_child(_ring, 0)


func _after_move(delta: float) -> void:
	super._after_move(delta)
	var p := _player()
	var fr := combat.frost
	if fr != null and not statue:
		var r := tiles("aura", 4.0)
		for f in fr.fires:
			if is_instance_valid(f) and f.global_position.distance_to(global_position) < r:
				f.douse(DOUSE_HOLD)
		if p != null and aware and p.global_position.distance_to(global_position) < r:
			fr.chill(float(prm("aura_chill", 0.05)) * delta)


func _heavy_resolve() -> void:
	var h := _heavy_def()
	var r := float(h.get("radius", 2.0)) * TILE
	for i in 14:
		var a := _heavy_dir.angle() + randf_range(-0.5, 0.5) * deg_to_rad(float(h.get("angle", 90.0)))
		FxLib.dust(SceneFeedback.of(self), global_position + Vector2.from_angle(a) * randf_range(10.0, r), 1, 4.0, Vector2.from_angle(a))
	FxLib.glow(SceneFeedback.of(self), global_position + _heavy_dir * r * 0.5, r * 0.5, Color(0.8, 0.92, 1.0))
	SceneFeedback.of(self).play(&"water_splash", -4.0, 0.1)
	super._heavy_resolve()


func _on_died() -> void:
	super._on_died()
	if is_instance_valid(_ring):
		_ring.queue_free()


class AuraRing extends Node2D:
	var r := 128.0
	var _t := 0.0
	var _flakes: Array = []

	func _ready() -> void:
		for i in 18:
			_flakes.append(Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf()))

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var m := get_parent() as Monster
		if m == null or m.dead or m.statue:
			return
		var col := Color(0.75, 0.92, 1.0, 1.0)
		var n := 48
		var sq := Vector2(1.0, 0.45)
		PrimDraw.disc(self, Vector2.ZERO, r, Color(0.55, 0.8, 1.0, 0.14), sq, 48)
		for i in n:
			if i % 2 == 1:
				continue
			var a := TAU * i / n + _t * 0.25
			PrimDraw.arc(self, Vector2.ZERO, r, a, a + TAU / n, 4, col, 2.0, sq)
			PrimDraw.arc(self, Vector2.ZERO, r - 4.0, a, a + TAU / n, 4, Color(col, 0.35), 2.0, sq)
		for f: Vector3 in _flakes:
			var u := fposmod(f.z + _t * 0.35, 1.0)
			var x := f.x * r * 0.8 + sin(_t * 1.5 + f.y * 6.0) * 3.0
			var ground := f.y * r * 0.36
			var y := ground - (1.0 - u) * 48.0
			draw_rect(Rect2(Vector2(x, y).round(), Vector2.ONE), Color(0.92, 0.97, 1.0, 0.75 * sin(u * PI)))
