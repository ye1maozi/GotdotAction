class_name FxLib


const PHYS: Array = [Color(1, 1, 0.94), Color(0.96, 0.88, 0.6), Color(0.78, 0.6, 0.35), Color(0.45, 0.32, 0.18)]
const RAGE: Array = [Color(1, 0.85, 0.6), Color(1, 0.55, 0.2), Color(0.9, 0.25, 0.1), Color(0.5, 0.12, 0.06)]
const DANGER: Array = [Color(1, 0.8, 0.7), Color(1, 0.35, 0.2), Color(0.75, 0.15, 0.08), Color(0.4, 0.08, 0.04)]
const HEAL: Array = [Color(1, 0.85, 0.85), Color(1, 0.4, 0.45), Color(0.75, 0.15, 0.2), Color(0.4, 0.06, 0.1)]
const SPARK := Color(1, 1, 0.9)
const SPARK_MAIN := Color(1, 0.85, 0.45)
const SPARK_DARK := Color(0.7, 0.4, 0.15)
const GLOW_PHYS := Color(1.0, 0.85, 0.5)
const GLOW_RAGE := Color(1.0, 0.4, 0.15)
const GLOW_DANGER := Color(1.0, 0.25, 0.12)
const DUST := Color(0.55, 0.47, 0.38)
const DUST_DARK := Color(0.36, 0.3, 0.24)
const ROCK := Color(0.46, 0.4, 0.35)
const ROCK_DARK := Color(0.28, 0.24, 0.21)
const WOOD := Color(0.66, 0.46, 0.24)
const WOOD_DARK := Color(0.4, 0.26, 0.13)

const GORE := Color(0.62, 0.16, 0.14)
const GORE_DARK := Color(0.32, 0.07, 0.06)
const BLOOD := Color(0.78, 0.1, 0.14)
const BLOOD_DARK := Color(0.38, 0.03, 0.06)
const BONE := Color(0.86, 0.83, 0.75)
const BONE_DARK := Color(0.55, 0.52, 0.45)
const EMBER := Color(1.0, 0.6, 0.2)
const EMBER_DARK := Color(0.55, 0.18, 0.05)
const WATER := Color(0.62, 0.84, 0.9)
const WATER_DARK := Color(0.2, 0.38, 0.46)
const FOAM := Color(0.92, 0.98, 1.0)
const WATER_RING: Array = [Color(0.85, 0.96, 1.0), Color(0.55, 0.8, 0.88), Color(0.3, 0.52, 0.6), Color(0.16, 0.3, 0.36)]
const VOID := Color(0.68, 0.56, 1.0)
const VOID_DARK := Color(0.16, 0.1, 0.34)
const FLY := Color(0.4, 0.46, 0.28)
const FLY_DARK := Color(0.14, 0.16, 0.1)
const AFTERIMAGE := Color(1.0, 0.72, 0.4)
const AFTERIMAGE_RAGE := Color(1.0, 0.35, 0.15)


const BRIGHT_PER_FRAME := 3

static var _add_mat: CanvasItemMaterial


static func add_mat() -> CanvasItemMaterial:
	if _add_mat == null:
		_add_mat = CanvasItemMaterial.new()
		_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add_mat


static func n(scene_fx: SceneFeedback, count: int) -> int:
	return maxi(roundi(count * scene_fx.options.f(&"fx_intensity")), 1)


static func _bright_budget(scene_fx: SceneFeedback) -> bool:
	var f := Engine.get_process_frames()
	if f != scene_fx.bright_frame:
		scene_fx.bright_frame = f
		scene_fx.bright_count = 0
	scene_fx.bright_count += 1
	return scene_fx.bright_count <= BRIGHT_PER_FRAME


static func slash(scene_fx: SceneFeedback, center: Vector2, aim: Vector2, radius: float, thickness: float, big := false, rage := false) -> void:
	var fx := FxSlash.new()
	fx.radius = radius
	fx.thickness = thickness
	fx.dir_angle = aim.angle()
	fx.clockwise = aim.x >= 0.0
	if big:
		fx.frames = 6
		fx.fps = 18.0
		fx.spread = deg_to_rad(200.0)
		fx.speed_lines = 4
	if rage:
		fx.colors = [RAGE[0], RAGE[1], RAGE[2], RAGE[3]]
		fx.glow = GLOW_RAGE
	FxLib.place(scene_fx, fx, center)


static func sparks(scene_fx: SceneFeedback, pos: Vector2, dir: Vector2, count: int, spread := 0.9, speed := Vector2(90.0, 220.0)) -> void:
	var p := FxParticles.new()
	p.additive = true
	p.drag = 8.0
	p.streak = 0.035
	for i in n(scene_fx, count):
		var a := dir.angle() + randf_range( - spread, spread)
		var c := SPARK if i % 2 == 0 else SPARK_MAIN
		p.emit(Vector2.ZERO, Vector2.from_angle(a) * randf_range(speed.x, speed.y), randf_range(0.12, 0.24), c, SPARK_DARK)
	FxLib.place(scene_fx, p, pos)


static func glow(scene_fx: SceneFeedback, pos: Vector2, radius: float, color: Color, ground := false) -> FxGlow:
	var g := FxGlow.new()
	g.radius = radius
	g.color = color
	if ground:
		g.squash = 0.5
		FxLib.place(scene_fx, g, pos, true)
	else:
		FxLib.place(scene_fx, g, pos)
	return g


static func hit_spark(scene_fx: SceneFeedback, pos: Vector2, dir: Vector2, count := 6) -> void:
	scene_fx.play(&"hit_light")
	if not _bright_budget(scene_fx):
		sparks(scene_fx, pos, dir, count / 2)
		return
	var f := FxFlare.new()
	f.size = 6.0
	f.angle = dir.angle()
	FxLib.place(scene_fx, f, pos)
	glow(scene_fx, pos, 7.0, GLOW_PHYS)
	sparks(scene_fx, pos, dir, count)


static func impact(scene_fx: SceneFeedback, pos: Vector2, dir: Vector2, feet := Vector2.INF) -> void:
	scene_fx.play(&"hit_heavy")
	var f := FxFlare.new()
	f.size = 11.0
	f.thickness = 3.0
	f.angle = dir.angle()
	f.diagonal = true
	f.frames = 4
	FxLib.place(scene_fx, f, pos)
	glow(scene_fx, pos, 16.0, GLOW_PHYS).grow = 1.6
	var ring := FxRing.new()
	ring.r0 = 3.0
	ring.r1 = 22.0
	ring.width0 = 4.0
	ring.frames = 5
	ring.fps = 20.0
	ring.colors = PHYS
	ring.flash_fill = 0.35
	ring.echo = true
	FxLib.place(scene_fx, ring, pos)
	sparks(scene_fx, pos, dir, 14, 0.7, Vector2(120.0, 280.0))
	sparks(scene_fx, pos, - dir, 4, 0.8, Vector2(40.0, 90.0))
	if feet != Vector2.INF:
		dust(scene_fx, feet, 10, 4.0, dir)


static func crit(scene_fx: SceneFeedback, pos: Vector2, dir: Vector2) -> void:
	scene_fx.play(&"crit")
	scene_fx.flash(Color(1, 0.95, 0.8), 0.07)
	if not _bright_budget(scene_fx):
		return
	var f := FxFlare.new()
	f.size = 14.0
	f.thickness = 2.0
	f.stretch = 2.0
	f.angle = dir.angle() + PI / 4.0
	f.diagonal = true
	f.color = Color(1, 1, 0.85)
	FxLib.place(scene_fx, f, pos)
	glow(scene_fx, pos, 12.0, Color(1, 1, 0.8))


static func kill(scene_fx: SceneFeedback, actor: Actor, dir: Vector2, tint := Color.WHITE, debris: Array = [WOOD, WOOD_DARK], power := -1.0) -> void:
	var big := actor.body_height > 40.0
	scene_fx.play(&"kill_shatter", 2.0 if big else 0.0, 0.15)
	FxShards.burst(scene_fx, actor, dir, power if power > 0.0 else (1.5 if big else 1.0), tint)
	death_puff(scene_fx, actor.global_position, dir, debris)
	if not _bright_budget(scene_fx):
		return
	glow(scene_fx, actor.center(), actor.body_height * 0.45, GLOW_PHYS).grow = 1.5
	var ring := FxRing.new()
	ring.r0 = 4.0
	ring.r1 = actor.body_height * 0.9
	ring.width0 = 3.0
	ring.frames = 4
	ring.fps = 18.0
	ring.colors = PHYS
	FxLib.place(scene_fx, ring, actor.global_position, true)
	sparks(scene_fx, actor.center(), dir, 6, 1.4, Vector2(60.0, 160.0))


static func dust(scene_fx: SceneFeedback, pos: Vector2, count: int, spread := 6.0, push := Vector2.ZERO) -> void:
	var p := FxParticles.new()
	p.drag = 5.0
	for i in n(scene_fx, count):
		var a := randf() * TAU
		var start := Vector2(cos(a), sin(a) * 0.5) * randf_range(0.0, spread)
		var vel := Vector2(cos(a), sin(a) * 0.5) * randf_range(15.0, 50.0) + Vector2(0, -10) + push * 40.0
		p.emit(start, vel, randf_range(0.3, 0.6), DUST, DUST_DARK, 1.0 if randf() < 0.5 else 2.0)
	FxLib.place(scene_fx, p, pos, true)


static func dust_ring(scene_fx: SceneFeedback, pos: Vector2, count: int, radius: float, speed := 60.0) -> void:
	var p := FxParticles.new()
	p.drag = 6.0
	for i in n(scene_fx, count):
		var a := TAU * i / float(n(scene_fx, count)) + randf_range(-0.2, 0.2)
		var d := Vector2(cos(a), sin(a) * 0.5)
		p.emit(d * radius, d * speed * randf_range(0.7, 1.3) + Vector2(0, -8), randf_range(0.35, 0.6), DUST, DUST_DARK, 2.0)
	FxLib.place(scene_fx, p, pos, true)


static func rocks(scene_fx: SceneFeedback, pos: Vector2, points: Array, delays: Array = [], power := 1.0) -> void:
	var p := FxParticles.new()
	p.gravity = 460.0
	p.drag = 2.0
	for i in points.size():
		var start: Vector2 = points[i]
		var delay: float = delays[i] if i < delays.size() else 0.0
		var dir := start.normalized() if start.length() > 0.5 else Vector2.from_angle(randf() * TAU)
		var size := 3.0 if randf() < 0.25 else 2.0
		p.emit(start, dir * randf_range(20.0, 60.0) * power, randf_range(0.7, 1.0), ROCK, ROCK_DARK, size, randf_range(90.0, 170.0) * power, delay)
	FxLib.place(scene_fx, p, pos, true)


static func leap_takeoff(scene_fx: SceneFeedback, pos: Vector2) -> void:
	scene_fx.play(&"leap_jump")
	dust_ring(scene_fx, pos, 12, 4.0, 70.0)
	var ring := FxRing.new()
	ring.r0 = 3.0
	ring.r1 = 18.0
	ring.width0 = 2.0
	ring.frames = 4
	ring.colors = PHYS
	FxLib.place(scene_fx, ring, pos, true)


static func leap_land(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	scene_fx.play(&"leap_land", 0.0, 0.04)
	scene_fx.play(&"rock_spikes", -4.0)
	scene_fx.flash(Color(1, 0.95, 0.85), 0.22)
	glow(scene_fx, pos, radius * 0.9, GLOW_PHYS, true).grow = 1.3
	for k in 2:
		var ring := FxRing.new()
		ring.r0 = 4.0
		ring.r1 = radius * (1.15 if k == 0 else 0.8)
		ring.width0 = 6.0 if k == 0 else 3.0
		ring.frames = 6
		ring.fps = 18.0
		ring.colors = PHYS
		ring.flash_fill = 0.22 if k == 0 else 0.0
		ring.echo = k == 0
		ring.delay = 0.07 * k
		FxLib.place(scene_fx, ring, pos, true)
	var cracks := FxCracks.new()
	cracks.radius = radius * 1.0
	cracks.count = 10
	cracks.width = 2.0
	cracks.hold = 1.0
	cracks.glow_time = 0.5
	FxLib.place(scene_fx, cracks, pos, true)
	var spikes := FxSpikes.new()
	var count := n(scene_fx, 9)
	for i in count:
		var a := TAU * i / count + randf_range(-0.2, 0.2)
		var d := randf_range(0.55, 0.85) * radius
		spikes.add(Vector2(cos(a), sin(a) * 0.6) * d, randf_range(9.0, 15.0), randf_range(3.0, 4.0), 0.03 + randf() * 0.05)
	FxLib.place(scene_fx, spikes, pos)
	dust_ring(scene_fx, pos, 22, radius * 0.3, 110.0)
	dust(scene_fx, pos, 12, radius * 0.4)
	var pts: Array = []
	for i in n(scene_fx, 14):
		pts.append(Vector2.from_angle(randf() * TAU) * randf_range(4.0, radius * 0.5))
	rocks(scene_fx, pos, pts, [], 1.2)


static func warcry(scene_fx: SceneFeedback, actor: Actor, duration: float, radius: float) -> void:
	scene_fx.play(&"warcry", 0.0, 0.03)
	scene_fx.vignette(Color(1.0, 0.2, 0.05), 0.45)
	glow(scene_fx, actor.center(), 26.0, GLOW_RAGE).grow = 2.0
	for k in 3:
		var ring := FxRing.new()
		ring.r0 = 10.0
		ring.r1 = radius * (1.0 - k * 0.22)
		ring.width0 = 7.0 - k * 2.0
		ring.frames = 7
		ring.fps = 16.0
		ring.colors = RAGE
		ring.flash_fill = 0.25 if k == 0 else 0.0
		ring.echo = k == 0
		ring.delay = k * 0.07
		FxLib.place(scene_fx, ring, actor.global_position, true)
	var shock := FxRing.new()
	shock.r0 = 6.0
	shock.r1 = 40.0
	shock.width0 = 4.0
	shock.frames = 5
	shock.fps = 18.0
	shock.colors = RAGE
	shock.echo = true
	FxLib.place(scene_fx, shock, actor.center())
	var aura := FxAura.new()
	aura.duration = duration
	aura.follow = actor
	FxLib.place(scene_fx, aura, actor.global_position, true)

	var lines := FxParticles.new()
	lines.additive = true
	lines.drag = 4.0
	lines.streak = 0.06
	for i in n(scene_fx, 22):
		var a := TAU * i / float(n(scene_fx, 22)) + randf_range(-0.1, 0.1)
		lines.emit(Vector2.from_angle(a) * 8.0, Vector2.from_angle(a) * randf_range(180.0, 260.0), randf_range(0.18, 0.28), RAGE[0], RAGE[2])
	FxLib.place(scene_fx, lines, actor.center())
	var embers := FxParticles.new()
	embers.additive = true
	embers.drag = 3.0
	for i in n(scene_fx, 26):
		var a := randf() * TAU
		embers.emit(Vector2(cos(a) * 10.0, sin(a) * 4.0), Vector2(cos(a) * 50.0, - randf_range(40.0, 100.0)), randf_range(0.4, 0.8), RAGE[1], RAGE[2])
	FxLib.place(scene_fx, embers, actor.global_position)
	dust_ring(scene_fx, actor.global_position, 16, 6.0, 90.0)


static func slam(scene_fx: SceneFeedback, origin: Vector2, dir: Vector2, range_px: float, half_angle: float) -> void:
	scene_fx.play(&"slam_quake", 0.0, 0.05)
	scene_fx.play(&"rock_spikes")
	var angle := dir.angle()
	const TRAVEL := 0.22
	scene_fx.flash(Color(1, 0.95, 0.85), 0.1)
	glow(scene_fx, origin, 22.0, GLOW_PHYS, true)
	var cracks := FxCracks.new()
	cracks.radius = range_px
	cracks.count = 9
	cracks.cone_dir = angle
	cracks.cone_half = half_angle * 0.9
	cracks.grow_frames = 4
	cracks.width = 2.0
	cracks.hold = 0.8
	cracks.glow_time = 0.45
	FxLib.place(scene_fx, cracks, origin, true)
	var wave := FxRing.new()
	wave.r0 = 8.0
	wave.r1 = range_px * 1.05
	wave.width0 = 6.0
	wave.arc_from = angle - half_angle
	wave.arc_to = angle + half_angle
	wave.frames = 6
	wave.fps = 18.0
	wave.colors = PHYS
	wave.flash_fill = 0.2
	wave.echo = true
	FxLib.place(scene_fx, wave, origin, true)
	var spikes := FxSpikes.new()
	var rows := 6
	for r in rows:
		var d := lerpf(14.0, range_px * 0.95, float(r) / (rows - 1))
		var per_row := 2 + r / 2
		for j in per_row:
			var a := angle + lerpf( - half_angle, half_angle, (j + 0.5) / per_row) * 0.8 + randf_range(-0.08, 0.08)
			var pos := Vector2.from_angle(a) * (d + randf_range(-4.0, 4.0))
			spikes.add(pos, randf_range(10.0, 16.0) + r, randf_range(3.0, 4.5), d / range_px * TRAVEL)
	FxLib.place(scene_fx, spikes, origin)
	var pts: Array = []
	var delays: Array = []
	for i in n(scene_fx, 18):
		var d := randf_range(10.0, range_px)
		pts.append(Vector2.from_angle(angle + randf_range( - half_angle, half_angle) * 0.8) * d)
		delays.append(d / range_px * TRAVEL)
	rocks(scene_fx, origin, pts, delays)
	var dp := FxParticles.new()
	dp.drag = 5.0
	for i in n(scene_fx, 24):
		var d := randf_range(8.0, range_px)
		var a := angle + randf_range( - half_angle, half_angle)
		dp.emit(Vector2.from_angle(a) * d, Vector2.from_angle(a) * 30.0 + Vector2(0, -14), randf_range(0.4, 0.65), DUST, DUST_DARK, 2.0, 0.0, d / range_px * TRAVEL)
	FxLib.place(scene_fx, dp, origin, true)


static func whirl(scene_fx: SceneFeedback, actor: Actor) -> FxWhirl:
	var fx := FxWhirl.new()
	fx.follow = actor
	FxLib.place(scene_fx, fx, actor.global_position)
	return fx


static func potion(scene_fx: SceneFeedback, actor: Actor) -> void:
	scene_fx.play(&"potion")
	var g := glow(scene_fx, actor.center(), 14.0, HEAL[1])
	g.follow = actor
	g.follow_offset = Vector2(0, -12)
	var ring := FxRing.new()
	ring.r0 = 4.0
	ring.r1 = 18.0
	ring.width0 = 2.0
	ring.frames = 5
	ring.colors = HEAL
	ring.echo = true
	ring.follow = actor
	ring.follow_offset = Vector2(0, -12)
	FxLib.place(scene_fx, ring, actor.center())
	var p := FxParticles.new()
	p.additive = true
	p.drag = 1.5
	for i in n(scene_fx, 14):
		p.emit(Vector2(randf_range(-8.0, 8.0), randf_range(-20.0, 0.0)), Vector2(0, - randf_range(20.0, 45.0)), randf_range(0.4, 0.7), HEAL[1], HEAL[2])
	FxLib.place(scene_fx, p, actor.global_position)


static func enemy_slam(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	scene_fx.play(&"enemy_slam")
	glow(scene_fx, pos, radius * 0.8, GLOW_DANGER, true)
	var ring := FxRing.new()
	ring.r0 = 6.0
	ring.r1 = radius
	ring.width0 = 5.0
	ring.frames = 5
	ring.colors = DANGER
	ring.flash_fill = 0.3
	ring.echo = true
	FxLib.place(scene_fx, ring, pos, true)
	var cracks := FxCracks.new()
	cracks.radius = radius * 0.85
	cracks.count = 7
	cracks.width = 2.0
	cracks.hold = 0.6
	FxLib.place(scene_fx, cracks, pos, true)
	dust_ring(scene_fx, pos, 14, 6.0, 80.0)
	var pts: Array = []
	for i in n(scene_fx, 6):
		pts.append(Vector2.from_angle(randf() * TAU) * randf_range(4.0, 12.0))
	rocks(scene_fx, pos, pts)
	scene_fx.shake(0.3)


static func enemy_cleave(scene_fx: SceneFeedback, pos: Vector2, dir: Vector2, radius: float, half_angle: float) -> void:
	scene_fx.play(&"enemy_cleave")
	var wave := FxRing.new()
	wave.r0 = 10.0
	wave.r1 = radius
	wave.width0 = 6.0
	wave.arc_from = dir.angle() - half_angle
	wave.arc_to = dir.angle() + half_angle
	wave.frames = 5
	wave.colors = DANGER
	wave.flash_fill = 0.3
	wave.echo = true
	FxLib.place(scene_fx, wave, pos, true)
	var s := FxSlash.new()
	s.radius = radius * 0.8
	s.thickness = 9.0
	s.dir_angle = dir.angle()
	s.clockwise = dir.x >= 0.0
	s.spread = half_angle * 2.4
	s.colors = [DANGER[0], DANGER[1], DANGER[2], DANGER[3]]
	s.glow = GLOW_DANGER
	FxLib.place(scene_fx, s, pos + Vector2(0, -20))
	dust(scene_fx, pos + dir * radius * 0.5, 10, radius * 0.3, dir)
	scene_fx.shake(0.25)


static func death_puff(scene_fx: SceneFeedback, pos: Vector2, dir := Vector2.ZERO, debris: Array = [WOOD, WOOD_DARK]) -> void:
	var p := FxParticles.new()
	p.gravity = 400.0
	p.drag = 2.0
	for i in n(scene_fx, 14):
		var a := randf() * TAU
		p.emit(Vector2(randf_range(-5.0, 5.0), 0), Vector2.from_angle(a) * randf_range(20.0, 60.0) + dir * 50.0, randf_range(0.6, 0.9), debris[0], debris[1], 2.0 if i % 3 == 0 else 1.0, randf_range(70.0, 140.0))
	FxLib.place(scene_fx, p, pos, true)
	dust(scene_fx, pos, 10, 6.0, dir)


static func blood_mist(scene_fx: SceneFeedback, pos: Vector2, count := 16) -> void:
	var p := FxParticles.new()
	p.drag = 3.0
	for i in n(scene_fx, count):
		var a := randf() * TAU
		p.emit(Vector2(cos(a), sin(a)) * randf_range(0.0, 8.0), Vector2(cos(a) * randf_range(10.0, 40.0), - randf_range(15.0, 45.0)),
			randf_range(0.4, 0.8), BLOOD, BLOOD_DARK, 2.0 if i % 3 == 0 else 1.0)
	FxLib.place(scene_fx, p, pos)


static func bubbles(scene_fx: SceneFeedback, pos: Vector2, count: int, spread := 8.0) -> void:
	var p := FxParticles.new()
	p.drag = 1.0
	for i in n(scene_fx, count):
		var a := randf() * TAU
		var start := Vector2(cos(a), sin(a) * 0.5) * randf_range(0.0, spread)
		p.emit(start, Vector2(randf_range(-4.0, 4.0), - randf_range(10.0, 26.0)), randf_range(0.3, 0.6), FOAM, WATER,
			2.0 if randf() < 0.3 else 1.0, 0.0, randf_range(0.0, 0.15))
	FxLib.place(scene_fx, p, pos, true)


static func ripple(scene_fx: SceneFeedback, pos: Vector2, radius := 14.0) -> void:
	var ring := FxRing.new()
	ring.r0 = 3.0
	ring.r1 = radius
	ring.width0 = 1.0
	ring.frames = 6
	ring.fps = 10.0
	ring.colors = WATER_RING
	ring.scale = Vector2(1.0, 0.5)
	FxLib.place(scene_fx, ring, pos, true)


static func splash(scene_fx: SceneFeedback, pos: Vector2, power := 1.0) -> void:
	scene_fx.play(&"water_splash", -3.0, 0.15)
	var p := FxParticles.new()
	p.gravity = 380.0
	p.drag = 1.5
	for i in n(scene_fx, int(16.0 * power)):
		var a := randf() * TAU
		p.emit(Vector2(0, -4), Vector2.from_angle(a) * randf_range(30.0, 100.0) * sqrt(power), randf_range(0.4, 0.7),
			FOAM if i % 3 == 0 else WATER, WATER_DARK, 2.0 if i % 2 == 0 else 1.0, randf_range(60.0, 170.0) * sqrt(power))
	FxLib.place(scene_fx, p, pos, true)
	ripple(scene_fx, pos, 20.0 * power)
	var puddle := FxPuddle.new()
	puddle.radius = 12.0 * power
	FxLib.place(scene_fx, puddle, pos, true)


static func drown_kill(scene_fx: SceneFeedback, actor: Actor, dir: Vector2, bones := false) -> void:
	splash(scene_fx, actor.global_position, 1.6 if actor.body_height > 40.0 else 1.0)
	if bones:
		kill(scene_fx, actor, dir, actor.anim.tint, [BONE, BONE_DARK], 0.45)
	else:
		kill(scene_fx, actor, dir, actor.anim.tint, [WATER, WATER_DARK])


static func bone_spikes(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	scene_fx.play(&"bone_spike", -5.0, 0.15)
	var spikes := FxSpikes.new()
	spikes.bone = true
	for i in n(scene_fx, 5):
		var a := randf() * TAU
		spikes.add(Vector2(cos(a), sin(a) * 0.6) * randf_range(0.0, 0.7) * radius, randf_range(14.0, 26.0), randf_range(3.0, 4.0), randf() * 0.05)
	FxLib.place(scene_fx, spikes, pos)
	dust(scene_fx, pos, 6, radius * 0.4)


static func cinder_kill(scene_fx: SceneFeedback, actor: Actor, dir: Vector2, power := -1.0) -> void:
	scene_fx.play(&"ember_death", -3.0, 0.15)
	sparks(scene_fx, actor.center(), Vector2.UP, 10, 1.4, Vector2(60.0, 170.0))
	kill(scene_fx, actor, dir, actor.anim.tint, [EMBER, EMBER_DARK], power)


static func ember_puff(scene_fx: SceneFeedback, pos: Vector2, count := 14) -> void:
	var p := FxParticles.new()
	p.drag = 3.0
	for i in n(scene_fx, count):
		var a := randf() * TAU
		p.emit(Vector2(cos(a), sin(a) * 0.6) * randf_range(0.0, 8.0), Vector2(cos(a) * randf_range(10.0, 40.0), - randf_range(15.0, 50.0)),
			randf_range(0.3, 0.6), EMBER, EMBER_DARK, 2.0 if i % 3 == 0 else 1.0)
	FxLib.place(scene_fx, p, pos)


static func fire_burst(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	scene_fx.play(&"fire_burst", 0.0, 0.1)
	scene_fx.shake(0.35)
	glow(scene_fx, pos + Vector2(0, -8), radius * 0.8, Color(1.0, 0.55, 0.2))
	var ring := FxRing.new()
	ring.r0 = 6.0
	ring.r1 = radius
	ring.width0 = 5.0
	ring.frames = 5
	ring.fps = 18.0
	ring.colors = [Color(1, 0.95, 0.7), Color(1, 0.6, 0.15), Color(0.8, 0.25, 0.05), Color(0.4, 0.1, 0.03)]
	ring.flash_fill = 0.3
	ring.echo = true
	FxLib.place(scene_fx, ring, pos, true)
	sparks(scene_fx, pos + Vector2(0, -6), Vector2.UP, 16, PI, Vector2(70.0, 200.0))
	dust_ring(scene_fx, pos, 12, 6.0, 80.0)


static func void_kill(scene_fx: SceneFeedback, actor: Actor, dir: Vector2, power := -1.0) -> void:
	scene_fx.play(&"void_death", -3.0, 0.12)
	kill(scene_fx, actor, dir, Color(0.72, 0.62, 1.0), [VOID, VOID_DARK], power if power > 0.0 else 0.6)
	var ring := FxRing.new()
	ring.r0 = 22.0
	ring.r1 = 2.0
	ring.width0 = 2.0
	ring.frames = 5
	ring.fps = 20.0
	ring.colors = [Color(0.95, 0.92, 1), VOID, VOID_DARK]
	FxLib.place(scene_fx, ring, actor.global_position + Vector2(0, -8), true)


static func void_puff(scene_fx: SceneFeedback, pos: Vector2, count := 14) -> void:
	var p := FxParticles.new()
	p.drag = 3.0
	for i in n(scene_fx, count):
		var a := randf() * TAU
		p.emit(Vector2(cos(a), sin(a) * 0.6) * randf_range(0.0, 8.0), Vector2(cos(a) * randf_range(10.0, 40.0), randf_range(-50.0, -10.0)),
			randf_range(0.3, 0.6), VOID, VOID_DARK, 2.0 if i % 3 == 0 else 1.0)
	FxLib.place(scene_fx, p, pos)


static func shock_burst(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	scene_fx.play(&"spark_crack", 0.0, 0.1)
	scene_fx.shake(0.35)
	glow(scene_fx, pos + Vector2(0, -8), radius * 0.8, VOID)
	var ring := FxRing.new()
	ring.r0 = 6.0
	ring.r1 = radius
	ring.width0 = 5.0
	ring.frames = 5
	ring.fps = 18.0
	ring.colors = [Color(0.98, 0.96, 1), VOID, Color(0.36, 0.24, 0.8), VOID_DARK]
	ring.flash_fill = 0.3
	ring.echo = true
	FxLib.place(scene_fx, ring, pos, true)
	void_puff(scene_fx, pos + Vector2(0, -6), 16)


static func toad_burst(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	scene_fx.play(&"corpse_explode", 0.0, 0.1)
	scene_fx.shake(0.3)
	glow(scene_fx, pos + Vector2(0, -8), radius * 0.7, Color(0.4, 1.0, 0.5))
	var ring := FxRing.new()
	ring.r0 = 6.0
	ring.r1 = radius
	ring.width0 = 5.0
	ring.frames = 5
	ring.fps = 18.0
	ring.colors = [Color(0.85, 1, 0.7), Color(0.45, 0.85, 0.35), Color(0.2, 0.5, 0.3), Color(0.1, 0.28, 0.2)]
	ring.flash_fill = 0.3
	ring.echo = true
	FxLib.place(scene_fx, ring, pos, true)
	splash(scene_fx, pos, 1.4)


static func corpse_explode(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	scene_fx.play(&"corpse_explode", 0.0, 0.1)
	scene_fx.shake(0.35)
	glow(scene_fx, pos + Vector2(0, -8), radius * 0.7, Color(1.0, 0.25, 0.2))
	var ring := FxRing.new()
	ring.r0 = 6.0
	ring.r1 = radius
	ring.width0 = 5.0
	ring.frames = 5
	ring.fps = 18.0
	ring.colors = [Color(1, 0.6, 0.55), BLOOD, Color(0.55, 0.06, 0.08), BLOOD_DARK]
	ring.flash_fill = 0.3
	ring.echo = true
	FxLib.place(scene_fx, ring, pos, true)
	var p := FxParticles.new()
	p.gravity = 380.0
	p.drag = 1.5
	for i in n(scene_fx, 26):
		var a := randf() * TAU
		p.emit(Vector2(0, -8), Vector2.from_angle(a) * randf_range(40.0, 130.0), randf_range(0.5, 0.8), BLOOD, BLOOD_DARK,
			2.0 if i % 2 == 0 else 1.0, randf_range(60.0, 160.0))
	FxLib.place(scene_fx, p, pos, true)
	var splat := FxCracks.new()
	splat.radius = radius * 0.7
	splat.count = 8
	splat.width = 2.0
	splat.hold = 1.2
	splat.color = BLOOD_DARK
	FxLib.place(scene_fx, splat, pos, true)


static func chains_break(scene_fx: SceneFeedback, pos: Vector2) -> void:
	scene_fx.play(&"brute_chain")
	scene_fx.shake(0.5)
	var p := FxParticles.new()
	p.gravity = 420.0
	p.drag = 1.5
	for i in n(scene_fx, 16):
		var a := randf() * TAU
		p.emit(Vector2(0, -20), Vector2.from_angle(a) * randf_range(60.0, 150.0), randf_range(0.7, 1.0),
			Color(0.62, 0.62, 0.66), Color(0.35, 0.35, 0.4), 2.0, randf_range(80.0, 180.0))
	FxLib.place(scene_fx, p, pos, true)
	dust_ring(scene_fx, pos, 16, 10.0, 90.0)


static func rally(scene_fx: SceneFeedback, actor: Actor, radius: float, color: Color) -> void:
	var ring := FxRing.new()
	ring.r0 = 8.0
	ring.r1 = radius
	ring.width0 = 3.0
	ring.frames = 6
	ring.fps = 16.0
	ring.colors = [color.lightened(0.5), color, color.darkened(0.3), color.darkened(0.6)]
	ring.echo = true
	FxLib.place(scene_fx, ring, actor.global_position, true)
	glow(scene_fx, actor.center(), 16.0, color).grow = 1.8


static func stun_hit(scene_fx: SceneFeedback, pos: Vector2, dir: Vector2) -> void:
	scene_fx.play(&"body_thud", 0.0, 0.1)
	scene_fx.shake(0.3)
	sparks(scene_fx, pos, - dir, 10, 1.0, Vector2(60.0, 160.0))
	dust(scene_fx, pos, 10, 6.0, - dir)


const FEAR: Array = [Color(0.92, 0.8, 1.0), Color(0.7, 0.45, 1.0), Color(0.45, 0.2, 0.75), Color(0.22, 0.08, 0.38)]
const GOLD: Array = [Color(1.0, 0.95, 0.7), Color(1.0, 0.82, 0.35), Color(0.8, 0.55, 0.15), Color(0.45, 0.3, 0.08)]


static func slam_pull(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	scene_fx.play(&"slam_pull", 0.0, 0.05)
	scene_fx.play(&"rock_spikes", -3.0)
	scene_fx.flash(Color(1, 0.95, 0.85), 0.1)
	glow(scene_fx, pos, 24.0, GLOW_PHYS, true)
	var cracks := FxCracks.new()
	cracks.radius = radius * 0.9
	cracks.count = 12
	cracks.grow_frames = 3
	cracks.width = 2.0
	cracks.hold = 0.8
	cracks.glow_time = 0.45
	FxLib.place(scene_fx, cracks, pos, true)
	for k in 2:
		var ring := FxRing.new()
		ring.r0 = radius * (1.05 - k * 0.2)
		ring.r1 = 10.0
		ring.width0 = 5.0 - k * 2.0
		ring.frames = 6
		ring.fps = 18.0
		ring.colors = PHYS
		ring.delay = 0.06 * k
		FxLib.place(scene_fx, ring, pos, true)
	var dp := FxParticles.new()
	dp.drag = 1.5
	for i in n(scene_fx, 36):
		var a := randf() * TAU
		var d := randf_range(radius * 0.5, radius)
		var at := Vector2(cos(a), sin(a) * 0.6) * d
		dp.emit(at, - at.normalized() * d * 2.2, randf_range(0.3, 0.45), DUST, DUST_DARK, 2.0)
	FxLib.place(scene_fx, dp, pos, true)
	var spikes := FxSpikes.new()
	var count := n(scene_fx, 10)
	for i in count:
		var a := TAU * i / count + randf_range(-0.2, 0.2)
		spikes.add(Vector2(cos(a), sin(a) * 0.6) * randf_range(14.0, 26.0), randf_range(9.0, 14.0), randf_range(3.0, 4.0), 0.05 + randf() * 0.05)
	FxLib.place(scene_fx, spikes, pos)
	dust_ring(scene_fx, pos, 18, 8.0, 80.0)


static func execute_hit(scene_fx: SceneFeedback, pos: Vector2, dir: Vector2, reach: float) -> void:
	scene_fx.play(&"execute_chop", 0.0, 0.05)
	scene_fx.flash(Color(1.0, 0.85, 0.75), 0.12)
	slash(scene_fx, pos + Vector2(0, 6) - dir * 10.0, dir.rotated(-0.9), reach * 1.2, 13.0, true, true)
	crit(scene_fx, pos, dir)
	blood_mist(scene_fx, pos, 14)
	sparks(scene_fx, pos, dir, 12, 1.2, Vector2(90.0, 240.0))
	glow(scene_fx, pos, 18.0, GLOW_RAGE).grow = 1.8


static func fury_cleave(scene_fx: SceneFeedback, origin: Vector2, dir: Vector2, reach: float, half_angle: float, power: float) -> void:
	scene_fx.play(&"fury_cleave", -4.0 + power * 4.0, 0.03)
	scene_fx.flash(Color(1.0, 0.6, 0.4), 0.1 + power * 0.12)
	scene_fx.vignette(Color(1.0, 0.2, 0.05), 0.3 + power * 0.3)
	slash(scene_fx, origin + Vector2(0, -10), dir, reach * 1.15, 12.0 + power * 6.0, true, true)
	var wave := FxRing.new()
	wave.r0 = 10.0
	wave.r1 = reach * (1.1 + power * 0.4)
	wave.width0 = 5.0 + power * 3.0
	wave.arc_from = dir.angle() - half_angle
	wave.arc_to = dir.angle() + half_angle
	wave.frames = 6
	wave.fps = 18.0
	wave.colors = RAGE
	wave.flash_fill = 0.25
	wave.echo = true
	FxLib.place(scene_fx, wave, origin, true)
	var cracks := FxCracks.new()
	cracks.radius = reach * (1.0 + power * 0.5)
	cracks.count = 4 + roundi(power * 4.0)
	cracks.cone_dir = dir.angle()
	cracks.cone_half = half_angle * 0.7
	cracks.grow_frames = 3
	cracks.width = 2.0
	cracks.hold = 0.7
	cracks.glow_time = 0.4
	FxLib.place(scene_fx, cracks, origin, true)
	var embers := FxParticles.new()
	embers.additive = true
	embers.drag = 3.0
	for i in n(scene_fx, 10 + roundi(power * 20.0)):
		var a := dir.angle() + randf_range( - half_angle, half_angle)
		embers.emit(Vector2.from_angle(a) * randf_range(8.0, reach), Vector2.from_angle(a) * randf_range(40.0, 120.0) + Vector2(0, -40),
			randf_range(0.3, 0.6), RAGE[1], RAGE[2])
	FxLib.place(scene_fx, embers, origin + Vector2(0, -8))


static func howl(scene_fx: SceneFeedback, actor: Actor, radius: float) -> void:
	scene_fx.play(&"warcry", -1.0, 0.03)
	scene_fx.play(&"hellhound_howl", -8.0, 0.05)
	scene_fx.vignette(Color(0.5, 0.2, 0.9), 0.35)
	glow(scene_fx, actor.center(), 22.0, FEAR[1]).grow = 2.0
	for k in 3:
		var ring := FxRing.new()
		ring.r0 = 10.0
		ring.r1 = radius * (1.0 - k * 0.2)
		ring.width0 = 6.0 - k * 2.0
		ring.frames = 7
		ring.fps = 16.0
		ring.colors = FEAR
		ring.echo = k == 0
		ring.delay = k * 0.08
		FxLib.place(scene_fx, ring, actor.global_position, true)
	var lines := FxParticles.new()
	lines.additive = true
	lines.drag = 4.0
	lines.streak = 0.06
	for i in n(scene_fx, 20):
		var a := TAU * i / float(n(scene_fx, 20)) + randf_range(-0.1, 0.1)
		lines.emit(Vector2.from_angle(a) * 8.0, Vector2.from_angle(a) * randf_range(200.0, 280.0), randf_range(0.2, 0.3), FEAR[0], FEAR[2])
	FxLib.place(scene_fx, lines, actor.center())


static func war_shout(scene_fx: SceneFeedback, feet: Vector2, chest: Vector2, radius: float) -> void:
	scene_fx.play(&"warcry", -3.0, 0.03)
	scene_fx.play(&"war_shout_blast", 0.0, 0.04)
	scene_fx.flash(Color(1, 0.95, 0.85), 0.14)
	glow(scene_fx, chest, 24.0, GLOW_PHYS).grow = 2.0
	for k in 2:
		var ring := FxRing.new()
		ring.r0 = 8.0
		ring.r1 = radius * (1.1 - k * 0.25)
		ring.width0 = 7.0 - k * 3.0
		ring.frames = 6
		ring.fps = 18.0
		ring.colors = PHYS
		ring.flash_fill = 0.2 if k == 0 else 0.0
		ring.echo = k == 0
		ring.delay = k * 0.06
		FxLib.place(scene_fx, ring, feet, true)
	var shock := FxRing.new()
	shock.r0 = 6.0
	shock.r1 = 36.0
	shock.width0 = 4.0
	shock.frames = 5
	shock.fps = 18.0
	shock.colors = PHYS
	FxLib.place(scene_fx, shock, chest)
	var cracks := FxCracks.new()
	cracks.radius = radius * 0.7
	cracks.count = 8
	cracks.width = 1.0
	cracks.hold = 0.6
	FxLib.place(scene_fx, cracks, feet, true)
	dust_ring(scene_fx, feet, 22, 10.0, 120.0)
	var pts: Array = []
	for i in n(scene_fx, 10):
		pts.append(Vector2.from_angle(randf() * TAU) * randf_range(10.0, radius * 0.6))
	rocks(scene_fx, feet, pts, [], 0.8)


static func scavenge_call(scene_fx: SceneFeedback, actor: Actor, radius: float) -> void:
	glow(scene_fx, actor.center(), 12.0, GOLD[1]).grow = 1.6
	var ring := FxRing.new()
	ring.r0 = 8.0
	ring.r1 = radius
	ring.width0 = 2.0
	ring.frames = 6
	ring.fps = 16.0
	ring.colors = GOLD
	FxLib.place(scene_fx, ring, actor.global_position, true)


static func scavenge_corpse(scene_fx: SceneFeedback, pos: Vector2, found: bool) -> void:
	scene_fx.play(&"scavenge_rummage", -2.0, 0.12)
	dust(scene_fx, pos, 6, 6.0)
	if not found:
		return
	scene_fx.play(&"coins", -4.0, 0.1)
	glow(scene_fx, pos + Vector2(0, -6), 10.0, GOLD[1]).grow = 1.8
	var p := FxParticles.new()
	p.additive = true
	p.drag = 2.0
	for i in n(scene_fx, 12):
		p.emit(Vector2(randf_range(-6.0, 6.0), randf_range(-4.0, 2.0)), Vector2(randf_range(-20.0, 20.0), - randf_range(40.0, 90.0)),
			randf_range(0.4, 0.7), GOLD[0], GOLD[2])
	FxLib.place(scene_fx, p, pos)


const ICE := Color(0.6, 0.88, 1.0)
const ICE_DARK := Color(0.2, 0.38, 0.62)
const FIRE := Color(1.0, 0.55, 0.15)
const FIRE_DARK := Color(0.55, 0.14, 0.04)


static func fire_pop(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	glow(scene_fx, pos + Vector2(0, -8), radius * 0.6, FIRE)
	var p := FxParticles.new()
	p.additive = true
	p.drag = 5.0
	for i in n(scene_fx, 12):
		var a := randf() * TAU
		p.emit(Vector2(cos(a), sin(a) * 0.5) * randf_range(0.0, radius * 0.3), Vector2.from_angle(a) * randf_range(30.0, 90.0) + Vector2(0, -20),
			randf_range(0.2, 0.4), FIRE if i % 3 else Color(1, 0.9, 0.5), FIRE_DARK, 2.0 if i % 4 == 0 else 1.0)
	FxLib.place(scene_fx, p, pos + Vector2(0, -6))


static func flame_cone(scene_fx: SceneFeedback, origin: Vector2, dir: Vector2, reach: float, half: float) -> void:
	var p := FxParticles.new()
	p.additive = true
	p.drag = 2.5
	for i in n(scene_fx, 14):
		var a := dir.angle() + randf_range( - half, half) * 0.8
		var sp := reach / 0.3 * randf_range(0.6, 1.0)
		var c := Color(1, 0.92, 0.55) if i % 4 == 0 else (FIRE if i % 2 == 0 else Color(1.0, 0.35, 0.08))
		p.emit(Vector2.ZERO, Vector2.from_angle(a) * sp, randf_range(0.22, 0.32), c, FIRE_DARK, 2.0 if i % 3 == 0 else 1.0)
	FxLib.place(scene_fx, p, origin)
	glow(scene_fx, origin + dir * reach * 0.4, reach * 0.3, FIRE)


static func frost_burst(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	glow(scene_fx, pos + Vector2(0, -8), radius * 0.4, ICE)
	var p := FxParticles.new()
	p.additive = true
	p.drag = 4.0
	for i in n(scene_fx, 22):
		var a := TAU * i / 22.0 + randf_range(-0.1, 0.1)
		p.emit(Vector2(cos(a), sin(a) * 0.5) * 6.0, Vector2(cos(a), sin(a) * 0.5) * randf_range(radius * 2.0, radius * 3.2),
			randf_range(0.25, 0.4), Color(0.92, 1, 1) if i % 3 == 0 else ICE, ICE_DARK)
	FxLib.place(scene_fx, p, pos + Vector2(0, -4))


static func ice_shatter(scene_fx: SceneFeedback, pos: Vector2, with_sound := true, height := 12.0) -> void:
	if with_sound:
		scene_fx.play(&"ice_shatter", -4.0, 0.15)
	FxArt.shatter(scene_fx, pos, pos + Vector2(0, height))


static func ice_pillars(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	var spikes := FxSpikes.new()
	spikes.ice = true
	var count := maxi(int(radius / 6.0), 4)
	for i in count:
		var a := TAU * i / count + randf_range(-0.15, 0.15)
		spikes.add(Vector2(cos(a), sin(a) * 0.55) * radius, randf_range(14.0, 22.0), randf_range(2.0, 3.0), i * 0.012)
	FxLib.place(scene_fx, spikes, pos)
	glow(scene_fx, pos, radius * 0.5, ICE, true)


static func static_field(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	glow(scene_fx, pos + Vector2(0, -8), 18.0, VOID)
	var ring := FxRing.new()
	ring.r0 = 10.0
	ring.r1 = radius
	ring.width0 = 2.0
	ring.frames = 6
	ring.fps = 18.0
	ring.colors = [Color(0.98, 0.96, 1), VOID, Color(0.36, 0.24, 0.8), VOID_DARK]
	ring.echo = true
	FxLib.place(scene_fx, ring, pos, true)
	for i in n(scene_fx, 6):
		var a := randf() * TAU
		sparks(scene_fx, pos + Vector2(cos(a), sin(a) * 0.5) * radius * randf_range(0.5, 1.0), Vector2.UP, 3, PI, Vector2(40.0, 100.0))


static func blink(scene_fx: SceneFeedback, pos: Vector2) -> void:
	void_puff(scene_fx, pos, 12)
	glow(scene_fx, pos, 12.0, Color(0.8, 0.7, 1.0))


static func meteor_impact(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	glow(scene_fx, pos + Vector2(0, -10), radius, FIRE)
	var ring := FxRing.new()
	ring.r0 = 6.0
	ring.r1 = radius * 1.1
	ring.width0 = 6.0
	ring.frames = 6
	ring.fps = 16.0
	ring.colors = [Color(1, 0.95, 0.7), Color(1, 0.6, 0.15), Color(0.8, 0.25, 0.05), Color(0.4, 0.1, 0.03)]
	ring.flash_fill = 0.4
	ring.echo = true
	FxLib.place(scene_fx, ring, pos, true)
	sparks(scene_fx, pos + Vector2(0, -6), Vector2.UP, 20, PI, Vector2(80.0, 240.0))
	fire_pop(scene_fx, pos, radius)
	dust_ring(scene_fx, pos, 14, radius * 0.5, 90.0)


static func spirit_burst(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	glow(scene_fx, pos + Vector2(0, -8), radius * 0.6, Color(0.55, 0.95, 0.7))
	var ring := FxRing.new()
	ring.r0 = 4.0
	ring.r1 = radius
	ring.width0 = 3.0
	ring.frames = 5
	ring.fps = 18.0
	ring.colors = [Color(0.95, 1, 0.95), Color(0.6, 0.95, 0.75), Color(0.25, 0.55, 0.4), Color(0.12, 0.3, 0.2)]
	FxLib.place(scene_fx, ring, pos, true)
	sparks(scene_fx, pos + Vector2(0, -6), Vector2.UP, 10, PI, Vector2(50.0, 140.0))


static func bone_burst(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	glow(scene_fx, pos + Vector2(0, -8), radius * 0.5, Color(0.85, 0.95, 0.8))
	var ring := FxRing.new()
	ring.r0 = 4.0
	ring.r1 = radius
	ring.width0 = 4.0
	ring.frames = 5
	ring.fps = 18.0
	ring.colors = [Color(1, 1, 0.95), BONE, BONE_DARK, Color(0.3, 0.3, 0.25)]
	ring.echo = true
	FxLib.place(scene_fx, ring, pos, true)
	var p := FxParticles.new()
	p.drag = 3.0
	p.gravity = 320.0
	for i in n(scene_fx, 16):
		var a := randf() * TAU
		p.emit(Vector2.ZERO, Vector2.from_angle(a) * randf_range(50.0, 130.0), randf_range(0.35, 0.6), BONE, BONE_DARK,
			2.0 if i % 3 == 0 else 1.0, randf_range(50.0, 120.0))
	FxLib.place(scene_fx, p, pos + Vector2(0, -6))


static func curse_ring(scene_fx: SceneFeedback, pos: Vector2, radius: float, color: Color) -> void:
	var ring := FxRing.new()
	ring.r0 = radius
	ring.r1 = 4.0
	ring.width0 = 2.0
	ring.frames = 6
	ring.fps = 16.0
	ring.colors = [color.lightened(0.5), color, color.darkened(0.4), color.darkened(0.7)]
	FxLib.place(scene_fx, ring, pos, true)
	glow(scene_fx, pos, radius * 0.5, color, true)


static func layer(scene_fx: SceneFeedback, ground: bool) -> Node2D:
	if not is_instance_valid(scene_fx):
		return null
	return scene_fx.ground if ground else scene_fx.air


static func place(scene_fx: SceneFeedback, effect: Node2D, at: Vector2, ground := false) -> Node2D:
	var parent := layer(scene_fx, ground)
	if parent == null:
		effect.queue_free()
		return effect
	effect.position = at
	parent.add_child(effect)
	return effect
