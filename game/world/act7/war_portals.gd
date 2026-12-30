class_name WarPortals
extends Node2D


signal hopped(from: StringName, to: StringName)

const KEYS: Array[StringName] = [&"portal_n", &"portal_s", &"portal_w", &"portal_e"]
const INWARD := {&"portal_n": Vector2.DOWN, &"portal_s": Vector2.UP, &"portal_w": Vector2.RIGHT, &"portal_e": Vector2.LEFT}
const ENTER := Vector2(20.0, 10.0)
const EXIT_OUT := 2.4
const COLOR := Color(0.45, 0.9, 1.0)
const COLOR_HI := Color(0.85, 1.0, 1.0)


var stage: BossStage
var spots := {}
var hops := 0
var _t := 0.0
var _mote_t := 0.0
var _lock := 0.0


var closed: StringName = &""
var _glows := {}
var _lights := {}
var _rings := {}


static func attach(p_stage: BossStage) -> WarPortals:
	var w := WarPortals.new()
	w.name = "WarPortals"
	w.stage = p_stage
	for k in KEYS:
		if p_stage.spots.has(String(k)):
			w.spots[k] = p_stage.spots[String(k)]
	p_stage.add_child(w)
	w._build()
	return w


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		ctx.war_portals = self


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.war_portals == self:
		ctx.war_portals = null


func _build() -> void:
	for k: StringName in spots:
		var g := SoftGlow.new()
		g.color = COLOR
		g.radius = 34.0
		g.squash = 0.5
		g.strength = 0.35
		g.flicker = 0.08
		g.position = spots[k]
		add_child(g)
		_glows[k] = g
		_lights[k] = LightSource.attach(self, COLOR, 72.0, 0.9, 0.06, spots[k])
	var decos := stage.get_node_or_null(^"Decos")
	if decos != null:
		for k: StringName in spots:
			var best: Sprite2D = null
			var bd := INF
			for n in decos.get_children():
				var s := n as Sprite2D
				if s == null or s.texture == null or not s.texture.resource_path.ends_with("deco_portal.png"):
					continue
				var d: float = (s.position + s.texture.get_size() * 0.5 - (spots[k] as Vector2)).length()
				if d < bd:
					bd = d
					best = s
			if best != null and bd < 48.0:
				_rings[k] = best


func set_closed(k: StringName) -> void:
	if closed == k:
		return
	if closed != &"" and spots.has(closed):
		_glows[closed].visible = true
		_lights[closed].visible = true
		_fade_ring(closed, true)
		FxLib.glow(SceneFeedback.of(self), spots[closed], 36.0, COLOR, true)
	closed = k
	if k != &"" and spots.has(k):
		_glows[k].visible = false
		_lights[k].visible = false
		_fade_ring(k, false)
		FxArt.ring(SceneFeedback.of(self), spots[k], "cold", 26.0, 4.0, 0.0, 14.0)
	queue_redraw()


func _fade_ring(k: StringName, on: bool) -> void:
	var s: Sprite2D = _rings.get(k)
	if s == null or not is_instance_valid(s):
		return
	s.visible = true
	var tw := s.create_tween()
	tw.tween_property(s, "modulate:a", 1.0 if on else 0.0, 0.3)
	if not on:
		tw.tween_callback( func(): s.visible = false)


func pick_exit(from: StringName) -> StringName:
	var others: Array = spots.keys().filter( func(k): return k != from)
	return others[randi() % others.size()] if not others.is_empty() else from


func exit_of(to: StringName) -> Vector2:
	var at: Vector2 = spots[to] + INWARD[to] * EXIT_OUT * MapGrid.TILE
	return stage.grid.nearest_walkable(at) if stage.grid != null else at


func near(at: Vector2, r: float) -> bool:
	for k: StringName in spots:
		if (at - spots[k]).length() < r:
			return true
	return false


func portal_at(feet: Vector2) -> StringName:
	for k: StringName in spots:
		var d: Vector2 = feet - spots[k]
		if (d.x / ENTER.x) * (d.x / ENTER.x) + (d.y / ENTER.y) * (d.y / ENTER.y) <= 1.0:
			return k
	return &""


func _physics_process(delta: float) -> void:
	_t += delta
	_lock = maxf(_lock - delta, 0.0)
	queue_redraw()
	_motes(delta)
	var p := Combat.of(self).player
	if p == null or p.dead or _lock > 0.0 or p.is_airborne():
		return
	var k := portal_at(p.global_position)
	if k == &"" or k == closed or spots.size() < 2:
		return
	_hop(p, k)


func _hop(p: Actor, from: StringName) -> void:
	var dest := pick_exit(from)
	var to: Vector2 = exit_of(dest)
	FxArt.blink(SceneFeedback.of(self), p.global_position)
	p.global_position = to
	p.velocity = Vector2.ZERO
	if p.has_method(&"stop_knock"):
		p.call(&"stop_knock")
	FxArt.blink(SceneFeedback.of(self), to, true)
	FxArt.ring(SceneFeedback.of(self), to, "cold", 22.0, 4.0, 0.05, 18.0)
	FxLib.glow(SceneFeedback.of(self), spots[dest], 40.0, COLOR, true)
	SceneFeedback.of(self).play(&"teleport", -3.0, 0.08)
	SceneFeedback.of(self).kick(Vector2.DOWN, 2.0)
	hops += 1
	_lock = 0.15
	set_closed(dest)
	hopped.emit(from, dest)


func _motes(delta: float) -> void:
	_mote_t -= delta
	if _mote_t > 0.0:
		return
	_mote_t = 0.12
	var p := Combat.of(self).player
	for k: StringName in spots:
		var at: Vector2 = spots[k]
		if k == closed or (p != null and (at - p.global_position).length() > 520.0):
			continue
		var fx := FxParticles.new()
		fx.additive = true
		fx.drag = 0.4
		var off := Vector2(randf_range(-18.0, 18.0), randf_range(-6.0, 6.0))
		fx.emit(off, Vector2(randf_range(-4.0, 4.0), - randf_range(18.0, 40.0)), randf_range(0.8, 1.4),
			COLOR_HI if randf() < 0.3 else COLOR, Color(0.1, 0.35, 0.45), 1.0, 0.0)
		Combat.of(self).add_air(fx, at)


func _draw() -> void:
	var breathe := 0.75 + 0.25 * sin(_t * 2.4)
	for k: StringName in spots:
		if k == closed:
			continue
		var c: Vector2 = spots[k]
		for i in 3:
			var r := 17.0 - i * 5.0
			var a0 := _t * (1.2 + i * 0.8) * (1.0 if i % 2 == 0 else -1.0) + i * 1.3
			var col := (COLOR_HI if i == 2 else COLOR)
			col.a = (0.55 - i * 0.1) * breathe
			PrimDraw.arc(self, c, r, a0, a0 + PI * 1.1, 14, col, 1.0, Vector2(1.0, 0.48))
			PrimDraw.arc(self, c, r, a0 + PI, a0 + PI * 1.6, 8, col * Color(1, 1, 1, 0.6), 1.0, Vector2(1.0, 0.48))
