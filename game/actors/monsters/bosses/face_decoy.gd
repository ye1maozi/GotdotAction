extends "res://game/actors/monsters/ai/phantom_decoy.gd"


var _life_t := 0.0
var _gone := false
var lord: Boss = null
var _bolt_t := 1.5
var _expired := false
const ECHO_BOLT_CD := 3.0


func _setup() -> void:
	super._setup()
	_life_t = float(prm("life_time", 9.0))


func _think(delta: float, p: Actor) -> Vector2:
	_life_t -= delta
	if _life_t <= 0.0 and not dead:
		_expired = true
		die()
		return Vector2.ZERO
	if _echo() and p != null:
		_bolt_t -= delta
		if _bolt_t <= 0.0 and on_screen():
			_bolt_t = ECHO_BOLT_CD
			var d := (p.global_position - global_position).normalized()
			anim.kick(4.0)
			SceneFeedback.of(self).play(&"spark_crack", -6.0, 0.1)
			shoot(Projectile.Kind.SPARK, d, 6.0, 9.0, 0.06, 12.0, &"bolt")
	return super._think(delta, p)


func _echo() -> bool:
	return lord != null and is_instance_valid(lord) and lord.echo and not lord.dead


func vanish() -> void:
	_gone = true
	FxLib.void_puff(SceneFeedback.of(self), center(), 10)
	queue_free()


func _on_died() -> void:
	if not _gone and not _expired and _echo():
		lord.heal(lord.max_life * Boss.ECHO_DECOY_HEAL)
		FxBeam.link(SceneFeedback.of(self), self, Vector2(0, -16), lord, 0.35, Color(0.7, 0.55, 1.0), Color(0.95, 0.92, 1.0))
		FxLib.glow(SceneFeedback.of(self), lord.center(), 18.0, Color(0.7, 0.55, 1.0))
		combat.damage_text(lord.center() + Vector2(0, -24), "打错了", Color(0.8, 0.7, 1.0))
		super._on_died()
		return
	if not _gone:
		var b := DelayedBlast.new()
		b.level = level
		b.radius = tiles("blast_radius", 1.8)
		b.delay = float(prm("blast_delay", 0.5))
		b.damage_ratio = float(prm("blast_damage", 0.14)) * damage_mult
		elem_into(b, &"blast")
		combat.add_ground(b, global_position)
	super._on_died()
