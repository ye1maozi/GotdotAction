class_name FxSpell


const PAL := {
	"fire": [Color(1, 0.96, 0.7), Color(1, 0.6, 0.15), Color(0.85, 0.25, 0.05), Color(0.4, 0.1, 0.03)],
	"cold": [Color(0.95, 1, 1), Color(0.6, 0.88, 1), Color(0.3, 0.55, 0.85), Color(0.15, 0.28, 0.5)],
	"light": [Color(0.98, 0.96, 1), Color(0.72, 0.58, 1), Color(0.42, 0.28, 0.86), Color(0.18, 0.1, 0.4)],
	"magic": [Color(1, 0.92, 1), Color(0.86, 0.55, 1), Color(0.5, 0.25, 0.8), Color(0.25, 0.1, 0.4)],
	"bone": [Color(1, 1, 0.94), Color(0.86, 0.9, 0.78), Color(0.55, 0.62, 0.5), Color(0.3, 0.33, 0.28)],
	"spirit": [Color(0.95, 1, 0.95), Color(0.55, 0.95, 0.7), Color(0.2, 0.55, 0.38), Color(0.08, 0.25, 0.16)],
	"blood": [Color(1, 0.8, 0.7), Color(0.9, 0.2, 0.15), Color(0.55, 0.06, 0.06), Color(0.25, 0.02, 0.03)],
	"toxic": [Color(0.92, 1, 0.85), Color(0.45, 1.0, 0.3), Color(0.2, 0.6, 0.15), Color(0.06, 0.25, 0.06)],
}

const NUMBER := {"fire": Color(1.0, 0.6, 0.25), "cold": Color(0.6, 0.9, 1.0), "light": Color(0.82, 0.68, 1.0),
	"magic": Color(0.92, 0.66, 1.0), "bone": Color(0.92, 0.94, 0.84), "spirit": Color(0.6, 1.0, 0.75), "blood": Color(1.0, 0.45, 0.4),
	"toxic": Color(0.62, 1.0, 0.45)}


static func pal(elem: String) -> Array:
	return PAL.get(elem, PAL["magic"])


static func main(elem: String) -> Color:
	return pal(elem)[1]


static func feel(scene_fx: SceneFeedback, tier: int, dir := Vector2.ZERO, elem := "") -> void:
	var base := scene_fx.options.i(&"hit_stop_frames")
	match tier:
		0:
			scene_fx.hit_stop(maxi(base - 1, 1))
			scene_fx.kick(dir, 1.5)
		1:
			scene_fx.hit_stop(base + 2)
			scene_fx.kick(dir if dir != Vector2.ZERO else Vector2.DOWN, 4.0)
			scene_fx.shake(0.4)
			scene_fx.flash(main(elem) if elem != "" else Color.WHITE, 0.07)
		_:
			scene_fx.hit_stop(base + 3)
			scene_fx.kick(dir if dir != Vector2.ZERO else Vector2.DOWN, 6.0)
			scene_fx.shake(0.7)
			scene_fx.flash(pal(elem)[0] if elem != "" else Color.WHITE, 0.2)


static func cast(scene_fx: SceneFeedback, p: Player, elem: String, big := false) -> void:
	FxArt.cast(scene_fx, p, elem, big)


static func sigil(scene_fx: SceneFeedback, pos: Vector2, radius: float, elem: String, life := 0.6) -> FxSigil:
	return FxArt.sigil(scene_fx, pos, elem, radius, life)


static func hit(scene_fx: SceneFeedback, t: Actor, elem: String, dir: Vector2, heavy := false) -> void:
	FxArt.hit(scene_fx, t, elem, dir, heavy)


static func burst(scene_fx: SceneFeedback, pos: Vector2, radius: float, elem: String, tier := 1) -> void:
	FxArt.explode(scene_fx, pos, radius, elem, tier)


static func death(scene_fx: SceneFeedback, m: Actor, elem: String) -> void:
	FxArt.death(scene_fx, m, elem)


static func trail(p: FxParticles, at: Vector2, dir: Vector2, elem: String) -> void:
	var c := pal(elem)
	var back := - dir * randf_range(10.0, 40.0)
	match elem:
		"fire":
			p.emit(at + Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 2.0)), back + Vector2(0, randf_range(-30.0, -10.0)),
				randf_range(0.2, 0.4), c[0] if randf() < 0.3 else c[1], c[3], 2.0 if randf() < 0.3 else 1.0)
		"bone":
			p.emit(at, back * 0.5, randf_range(0.15, 0.3), c[1], c[2])
		_:
			p.emit(at + Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5)), back * 0.6, randf_range(0.18, 0.35),
				c[0] if randf() < 0.4 else c[1], c[2])
