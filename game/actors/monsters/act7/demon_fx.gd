class_name DemonFx


const LIGHT := Color(1.0, 0.5, 0.2)
const GLOW := Color(1.0, 0.45, 0.16)
const ORB := Color(1.0, 0.78, 0.42)
const MOUTH := Vector2(2, -70)


static func tex(name: String, w: int, h: int, n: int, r := "hell") -> Texture2D:
	return FxArt.tex(r, name, w, h, n)


static func light(scene_fx: SceneFeedback, pos: Vector2, radius: float, energy: float, life: float, mode := FxLight.Mode.FLASH, col := LIGHT) -> FxLight:
	var l := FxLight.new()
	l.color = col
	l.radius = radius
	l.energy = energy
	l.life = life
	l.curve = mode
	FxLib.place(scene_fx, l, pos, true)
	return l


static func follow_light(scene_fx: SceneFeedback, node: Node2D, radius: float, energy: float, flick := 0.2, col := LIGHT) -> FxLight:
	var l := light(scene_fx, node.global_position, radius, energy, 0.0, FxLight.Mode.FOLLOW, col)
	l.flicker = flick
	l.follow = node
	return l


static func glow(node: Node2D, radius: float, strength: float, flick := 0.15, at := Vector2.ZERO, col := GLOW) -> SoftGlow:
	var g := SoftGlow.new()
	g.color = col
	g.radius = radius
	g.strength = strength
	g.flicker = flick
	g.position = at
	node.add_child(g)
	return g


static func spit(scene_fx: SceneFeedback, mouth: Vector2, feet: Vector2, dir: Vector2, sound := true) -> void:
	var s := FxArt.sheet(scene_fx, tex("cast", 24, 24, 4), 4, mouth, false, 18.0)
	s.flip_x = dir.x < 0.0
	FxArt.bits(scene_fx, mouth, "hell", "spark", 6, Vector2(60.0, 140.0), Vector2(0.15, 0.3), 0.0, 1.4, dir.angle())
	light(scene_fx, feet, 56.0, 0.9, 0.35)
	if sound:
		scene_fx.play(&"demon_fireball_cast", -3.0, 0.1)


static func impact(scene_fx: SceneFeedback, pos: Vector2, radius: float, shake := 0.35) -> void:
	FxArt.linger(FxArt.sheet(scene_fx, tex("burst", 48, 48, 7), 7, pos + Vector2(0, -14), false, 15.0), 1, 0.1)
	for i in 2:
		var a := randf() * TAU
		var s := FxArt.sheet(scene_fx, tex("burst_s", 32, 32, 5), 5, pos + Vector2(cos(a), sin(a) * 0.5) * radius * 0.55 + Vector2(0, -10),
			false, 16.0, true, 0.06 + i * 0.06)
		s.flip_x = randf() < 0.5
	FxArt.ring(scene_fx, pos, "hell", radius * 1.1, 6.0, 0.0, 18.0)
	FxArt.bits(scene_fx, pos + Vector2(0, -10), "hell", "spark", 14, Vector2(radius * 2.0, radius * 4.0), Vector2(0.18, 0.35))
	FxArt.bits(scene_fx, pos + Vector2(0, -8), "hell", "ember", 10, Vector2(10.0, 40.0), Vector2(0.6, 1.1), 60.0)
	FxArt.scorch(scene_fx, pos)
	FxAtmos.aftermath(scene_fx, pos, radius, "fire", 1)
	light(scene_fx, pos, radius * 2.0, 1.3, 0.6 * FxArt.LIGHT_LINGER)
	scene_fx.shake(shake)
	scene_fx.play(&"demon_fireball_hit", -2.0, 0.08)


static func blast(scene_fx: SceneFeedback, pos: Vector2, radius: float) -> void:
	var hot := FxAtmos.make(scene_fx, pos, true)
	for i in FxAtmos.n(scene_fx, 16):
		var a := randf() * TAU
		var d := Vector2(cos(a), sin(a) * 0.55)
		hot.add(FxAtmos.K.FLARE, d * randf_range(0.0, radius * 0.25), d * randf_range(radius * 0.8, radius * 2.0),
			randf_range(0.35, 0.6), randf_range(5.0, 8.0), randf_range(9.0, 13.0), FxAtmos.FIRE_FLARE if i < 4 else FxAtmos.FIRE_FLARE_SOFT, randf() * 0.08,
			randf_range(4.0, 22.0), randf_range(10.0, 50.0), 0.0, 3.0)
	for i in FxAtmos.n(scene_fx, 22):
		var a := randf() * TAU
		var d := Vector2(cos(a), sin(a) * 0.55)
		hot.add(FxAtmos.K.FLARE, d * radius * 0.3, d * randf_range(radius * 1.8, radius * 3.2),
			randf_range(0.3, 0.5), randf_range(4.0, 6.0), randf_range(7.0, 10.0), FxAtmos.FIRE_FLARE_SOFT, 0.05 + randf() * 0.1,
			randf_range(2.0, 12.0), randf_range(0.0, 30.0), 0.0, 3.5)
	for i in FxAtmos.n(scene_fx, 10):
		hot.add(FxAtmos.K.FLARE, Vector2(randf_range( - radius, radius) * 0.25, 0.0), Vector2(randf_range(-20.0, 20.0), 0.0),
			randf_range(0.4, 0.7), randf_range(5.0, 8.0), randf_range(9.0, 13.0), FxAtmos.FIRE_FLARE_SOFT, 0.05 + randf() * 0.15,
			randf_range(10.0, 30.0), randf_range(120.0, 220.0), -60.0, 2.0)
	FxAtmos.bloom(scene_fx, pos, radius * 1.1, "fire", 1)
	FxAtmos.smoke(scene_fx, pos, radius * 1.3, 40, 1.8, FxAtmos.FIRE_SMOKE, 18.0, 0.35)
	FxAtmos.motes(scene_fx, pos, radius * 1.4, 40, "fire", 2.0, 55.0)
	FxAtmos.streaks(scene_fx, pos, 30, "fire", Vector2(radius * 3.0, radius * 6.0))
	FxAtmos.dust(scene_fx, pos, radius * 1.4, 22)
	FxArt.bits(scene_fx, pos + Vector2(0, -12), "hell", "spark", 30, Vector2(radius * 3.0, radius * 6.0), Vector2(0.25, 0.5))
	FxArt.bits(scene_fx, pos + Vector2(0, -10), "hell", "ember", 28, Vector2(10.0, 70.0), Vector2(0.9, 1.6), 80.0)
	FxArt.ring(scene_fx, pos, "hell", radius * 1.6, 10.0, 0.0, 16.0)
	FxArt.ring(scene_fx, pos, "hell", radius * 2.3, radius * 0.5, 0.1, 13.0)
	FxArt.scorch(scene_fx, pos, "crater", 2.0)
	FxArt.cracks(scene_fx, pos, "fire", radius * 1.2)
	FxRipple.spawn(scene_fx, pos, radius * 2.6, 8.0, 0.8, "fire")
	light(scene_fx, pos, radius * 3.0, 1.5, 1.0 * FxArt.LIGHT_LINGER)
	scene_fx.shake(1.4)
	scene_fx.flash(Color(1.0, 0.6, 0.3), 0.2)
	scene_fx.hit_stop(4)
	scene_fx.play(&"meteor_impact", 2.0, 0.0)
	scene_fx.play(&"demon_fireball_hit", 0.0, 0.0)
	scene_fx.play(&"slam_quake", -2.0, 0.0)
