class_name FxBoss


const SOUL: Array = [Color(0.88, 1.0, 0.88), Color(0.45, 1.0, 0.55), Color(0.15, 0.6, 0.3), Color(0.05, 0.3, 0.15)]
const ROT: Array = [Color(0.92, 0.95, 0.6), Color(0.72, 0.78, 0.25), Color(0.45, 0.5, 0.12), Color(0.22, 0.26, 0.06)]
const SPECTRAL: Array = [Color(0.9, 1.0, 1.0), Color(0.5, 0.9, 0.95), Color(0.2, 0.55, 0.65), Color(0.08, 0.25, 0.32)]
const MOLTEN: Array = [Color(1.0, 1.0, 0.85), Color(1.0, 0.75, 0.3), Color(0.9, 0.35, 0.08), Color(0.45, 0.12, 0.04)]
const IRON: Array = [Color(0.92, 0.95, 1.0), Color(0.62, 0.68, 0.75), Color(0.38, 0.42, 0.48), Color(0.18, 0.2, 0.24)]
const GORE_RING: Array = [Color(1.0, 0.8, 0.8), Color(0.9, 0.2, 0.2), Color(0.55, 0.05, 0.08), Color(0.28, 0.02, 0.04)]
const VOID_RING: Array = [Color(0.98, 0.96, 1.0), Color(0.68, 0.56, 1.0), Color(0.36, 0.24, 0.8), Color(0.16, 0.1, 0.34)]


static func _ring(scene_fx: SceneFeedback, pos: Vector2, r0: float, r1: float, width: float, colors: Array, ground := true, flash := 0.0,
		echo := false, delay := 0.0, squash := 1.0, frames := 5, fps := 18.0) -> FxRing:
	var ring := FxRing.new()
	ring.r0 = r0
	ring.r1 = r1
	ring.width0 = width
	ring.colors = colors
	ring.flash_fill = flash
	ring.echo = echo
	ring.delay = delay
	ring.frames = frames
	ring.fps = fps
	ring.scale = Vector2(1.0, squash)
	if ground:
		FxLib.place(scene_fx, ring, pos, true)
	else:
		FxLib.place(scene_fx, ring, pos)
	return ring


static func _cracks(scene_fx: SceneFeedback, pos: Vector2, radius: float, count: int, edge: Color, glow_time: float, hold := 1.0, width := 2.0) -> void:
	var c := FxCracks.new()
	c.radius = radius
	c.count = count
	c.grow_frames = 3
	c.width = width
	c.hold = hold
	c.edge = edge
	c.glow_time = glow_time
	FxLib.place(scene_fx, c, pos, true)


static func _column(scene_fx: SceneFeedback, pos: Vector2, count: int, c0: Color, c1: Color, spread: float, vz: Vector2, gravity: float, size2 := 0.4) -> void:
	var p := FxParticles.new()
	p.gravity = gravity
	p.drag = 1.2
	for i in FxLib.n(scene_fx, count):
		var a := randf() * TAU
		p.emit(Vector2(cos(a), sin(a) * 0.5) * randf_range(0.0, 4.0), Vector2(cos(a), sin(a) * 0.5) * randf_range(10.0, spread),
			randf_range(0.6, 1.0), c0 if i % 3 else c1.lightened(0.3), c1, 2.0 if randf() < size2 else 1.0, randf_range(vz.x, vz.y))
	FxLib.place(scene_fx, p, pos, true)


static func tusk_land(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	scene_fx.play(&"leap_land", 0.0, 0.04)
	scene_fx.play(&"rock_spikes", -4.0)
	scene_fx.flash(Color(1.0, 0.6, 0.35), 0.18)
	scene_fx.shake(0.4)
	FxLib.glow(scene_fx, pos, radius * 0.9, FxLib.GLOW_RAGE, true).grow = 1.4
	_ring(scene_fx, pos, 4.0, radius * 1.15, 6.0, FxLib.RAGE, true, 0.25, true, 0.0, 1.0, 6)
	_cracks(scene_fx, pos, radius * 0.95, 9, FxLib.EMBER, 0.7, 1.1)
	FxLib.sparks(scene_fx, pos + Vector2(0, -4), Vector2.UP, 18, PI * 0.9, Vector2(80.0, 210.0))
	FxLib.ember_puff(scene_fx, pos + Vector2(0, -6), 12)
	FxLib.dust_ring(scene_fx, pos, 16, 8.0, 90.0)


static func grave_burst(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	var pts: Array = []
	for i in FxLib.n(scene_fx, 10):
		pts.append(Vector2.from_angle(randf() * TAU) * randf_range(4.0, radius * 0.4))
	FxLib.rocks(scene_fx, pos, pts, [], 1.3)
	FxLib.glow(scene_fx, pos, radius * 0.7, SOUL[1], true)
	_ring(scene_fx, pos, 6.0, radius * 0.9, 3.0, SOUL, true, 0.0, false, 0.08)
	var w := FxParticles.new()
	w.additive = true
	w.drag = 0.6
	for i in FxLib.n(scene_fx, 16):
		var a := randf() * TAU
		w.emit(Vector2(cos(a), sin(a) * 0.5) * randf_range(0.0, radius * 0.6), Vector2(randf_range(-6.0, 6.0), - randf_range(18.0, 40.0)),
			randf_range(0.8, 1.4), SOUL[1], SOUL[3], 2.0 if i % 3 == 0 else 1.0, 0.0, randf_range(0.0, 0.3))
	FxLib.place(scene_fx, w, pos)


static func rot_spew(scene_fx: SceneFeedback, origin: Vector2, dir: Vector2, radius: float, half_angle: float) -> void:
	var wave := FxRing.new()
	wave.r0 = 8.0
	wave.r1 = radius
	wave.width0 = 7.0
	wave.arc_from = dir.angle() - half_angle
	wave.arc_to = dir.angle() + half_angle
	wave.frames = 6
	wave.fps = 16.0
	wave.colors = ROT
	wave.flash_fill = 0.25
	FxLib.place(scene_fx, wave, origin, true)
	var p := FxParticles.new()
	p.gravity = 260.0
	p.drag = 0.6
	p.bounce = 0.1
	for i in FxLib.n(scene_fx, 36):
		var a := dir.angle() + randf_range( - half_angle, half_angle)
		p.emit(Vector2(0, -10), Vector2.from_angle(a) * randf_range(radius * 1.6, radius * 3.2), randf_range(0.45, 0.7),
			ROT[1] if i % 3 else ROT[0], ROT[3], 2.0 if i % 3 else 3.0, randf_range(40.0, 100.0), randf() * 0.08)
	FxLib.place(scene_fx, p, origin, true)
	for k in 3:
		var at := origin + Vector2.from_angle(dir.angle() + randf_range( - half_angle, half_angle) * 0.7) * radius * randf_range(0.5, 0.9)
		var g := FxLib.glow(scene_fx, at, 10.0, ROT[2], true)
		g.grow = 1.0


static func blood_rain(scene_fx: SceneFeedback, at: Vector2, radius: float) -> void:
	var drop := FxParticles.new()
	drop.streak = 0.05
	drop.drag = 0.0
	drop.additive = true
	for i in 3:
		drop.emit(Vector2(randf_range(-2.0, 2.0), -90.0 - i * 6.0), Vector2(0, 700.0), 0.13, FxLib.BLOOD, FxLib.BLOOD_DARK, 2.0)
	FxLib.place(scene_fx, drop, at)
	var crown := FxParticles.new()
	crown.gravity = 420.0
	crown.drag = 1.0
	for i in FxLib.n(scene_fx, 20):
		var a := TAU * i / float(FxLib.n(scene_fx, 20))
		crown.emit(Vector2.ZERO, Vector2(cos(a), sin(a) * 0.5) * randf_range(60.0, 120.0), randf_range(0.45, 0.7),
			FxLib.BLOOD, FxLib.BLOOD_DARK, 2.0 if i % 3 else 3.0, randf_range(90.0, 170.0), 0.1)
	FxLib.place(scene_fx, crown, at, true)
	_ring(scene_fx, at, 4.0, radius * 1.1, 4.0, GORE_RING, true, 0.3, true, 0.1, 0.5)
	var stain := FxLib.glow(scene_fx, at, radius * 0.8, FxLib.BLOOD_DARK, true)
	stain.grow = 1.0


static func hook_burst(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	_column(scene_fx, pos, 26, FxLib.FOAM, FxLib.WATER, 30.0, Vector2(200.0, 330.0), 520.0)
	_ring(scene_fx, pos, 4.0, radius * 1.1, 2.0, FxLib.WATER_RING, true, 0.0, false, 0.0, 0.5, 6, 12.0)
	_ring(scene_fx, pos, 4.0, radius * 0.7, 1.0, FxLib.WATER_RING, true, 0.0, false, 0.15, 0.5, 6, 12.0)


static func iron_smash(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	_ring(scene_fx, pos, 6.0, radius * 1.05, 5.0, IRON, true, 0.2, true)
	FxLib.sparks(scene_fx, pos + Vector2(0, -6), Vector2.UP, 16, PI, Vector2(100.0, 240.0))
	var s := FxParticles.new()
	s.gravity = 400.0
	s.drag = 1.5
	for i in FxLib.n(scene_fx, 12):
		var a := randf() * TAU
		s.emit(Vector2(0, -2), Vector2.from_angle(a) * randf_range(30.0, 90.0), randf_range(0.4, 0.6), FxLib.FOAM, FxLib.WATER_DARK,
			2.0 if i % 2 == 0 else 1.0, randf_range(60.0, 150.0))
	FxLib.place(scene_fx, s, pos, true)


static func king_sweep(scene_fx: SceneFeedback, pos: Vector2, dir: Vector2, radius: float, half_angle: float) -> void:
	var s := FxSlash.new()
	s.radius = radius * 0.95
	s.thickness = 7.0
	s.dir_angle = dir.angle()
	s.clockwise = dir.x >= 0.0
	s.spread = half_angle * 2.6
	s.colors = SPECTRAL.duplicate()
	s.core = SPECTRAL[0]
	s.glow = SPECTRAL[1]
	s.delay = 0.05
	FxLib.place(scene_fx, s, pos + Vector2(0, -22))
	var p := FxParticles.new()
	p.additive = true
	p.drag = 1.5
	for i in FxLib.n(scene_fx, 14):
		var a := dir.angle() + randf_range( - half_angle, half_angle)
		p.emit(Vector2.from_angle(a) * radius * randf_range(0.5, 0.95) + Vector2(0, -12), Vector2(randf_range(-8.0, 8.0), - randf_range(15.0, 35.0)),
			randf_range(0.5, 0.9), SPECTRAL[1], SPECTRAL[3], 1.0, 0.0, randf() * 0.15)
	FxLib.place(scene_fx, p, pos)


static func throat_erupt(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	_column(scene_fx, pos, 30, MOLTEN[0], MOLTEN[2], radius * 1.4, Vector2(180.0, 320.0), 480.0, 0.5)
	_cracks(scene_fx, pos, radius * 0.9, 10, FxLib.EMBER_DARK, 1.0, 1.4)
	FxLib.glow(scene_fx, pos, radius, MOLTEN[2], true).grow = 1.2


static func anvil_strike(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	var p := FxParticles.new()
	p.gravity = 360.0
	p.drag = 0.8
	p.streak = 0.035
	p.additive = true
	for i in FxLib.n(scene_fx, 34):
		var a := randf() * TAU
		p.emit(Vector2(0, -8), Vector2(cos(a), sin(a) * 0.5) * randf_range(30.0, 150.0), randf_range(0.5, 0.9),
			MOLTEN[0] if i % 2 else MOLTEN[1], MOLTEN[3], 1.0, randf_range(160.0, 300.0))
	FxLib.place(scene_fx, p, pos, true)
	_ring(scene_fx, pos, 10.0, radius * 1.8, 2.0, IRON, true, 0.0, false, 0.04, 0.5, 6, 16.0)
	FxLib.glow(scene_fx, pos, radius * 0.6, Color(1.0, 0.9, 0.6), true)


static func molten_pour(scene_fx: SceneFeedback, at: Vector2, radius: float) -> void:
	var crown := FxParticles.new()
	crown.gravity = 440.0
	crown.drag = 1.0
	for i in FxLib.n(scene_fx, 20):
		var a := TAU * i / float(FxLib.n(scene_fx, 20)) + randf_range(-0.15, 0.15)
		crown.emit(Vector2(0, -2), Vector2(cos(a), sin(a) * 0.5) * randf_range(40.0, 90.0), randf_range(0.5, 0.8),
			MOLTEN[1], MOLTEN[3], 2.0 if i % 2 == 0 else 1.0, randf_range(90.0, 170.0))
	FxLib.place(scene_fx, crown, at, true)
	var pool := FxLib.glow(scene_fx, at, radius * 0.75, MOLTEN[1], true)
	pool.grow = 1.0
	_ring(scene_fx, at, 4.0, radius, 3.0, MOLTEN, true, 0.3)


static func face_split(scene_fx: SceneFeedback, at: Vector2) -> void:
	_ring(scene_fx, at, 4.0, 28.0, 2.0, VOID_RING, true, 0.0, false, 0.0, 0.5)
	var p := FxParticles.new()
	p.gravity = 300.0
	p.drag = 1.5
	for i in FxLib.n(scene_fx, 8):
		var a := randf() * TAU
		p.emit(Vector2(0, -20), Vector2.from_angle(a) * randf_range(40.0, 90.0), randf_range(0.6, 0.9), FxLib.BONE, FxLib.BONE_DARK,
			2.0, randf_range(40.0, 110.0))
	FxLib.place(scene_fx, p, at, true)


static func god_shift(scene_fx: SceneFeedback, actor: Actor, color: Color, radius: float) -> void:
	var c := actor.global_position
	_ring(scene_fx, c, radius, 6.0, 4.0, [color.lightened(0.6), color, color.darkened(0.4), color.darkened(0.7)], true, 0.0, true, 0.0, 1.0, 7, 14.0)
	var p := FxParticles.new()
	p.drag = 0.0
	for i in FxLib.n(scene_fx, 28):
		var a := randf() * TAU
		var from := Vector2(cos(a), sin(a) * 0.6) * radius * randf_range(0.7, 1.0)
		p.emit(from, - from / 0.5, 0.5, color.darkened(0.2), color.darkened(0.8), 2.0 if i % 3 == 0 else 1.0, 0.0, randf() * 0.1)
	FxLib.place(scene_fx, p, c, true)
	FxLib.glow(scene_fx, actor.center(), 30.0, color).grow = 2.2
