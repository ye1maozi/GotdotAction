class_name Plague
extends RefCounted


const GREEN := Color(0.45, 0.9, 0.22)
const GREEN_HI := Color(0.82, 1.0, 0.55)
const GREEN_DARK := Color(0.07, 0.2, 0.05)
const NUMBER := Color(0.55, 1.0, 0.3)


static func fixed_hit(f: Actor, frac: float, cause: String, from: Vector2) -> void:
	if f == null or f.dead or f.invulnerable:
		return
	var amount := f.max_life * frac
	if f is Player and amount >= f.life:
		(f as Player).death_cause = cause
	f.take_damage(amount / maxf(f.damage_taken_mult(), 0.01), false, from)


static func drain(p: Actor, frac: float, cause: String) -> void:
	if p == null or p.dead or p.invulnerable:
		return
	var amount := p.max_life * frac
	if amount >= p.life:
		if p is Player:
			(p as Player).death_cause = cause
		p.set(&"_hurt_elem", &"poison")
		p.take_damage(amount / maxf(p.damage_taken_mult(), 0.01), false, p.global_position)
		p.set(&"_hurt_elem", &"")
		return
	if not p._ignores_damage():
		p.life -= amount
	p.combat.damage_number(p.global_position + Vector2(0, - p.body_height - 2), amount, false, NUMBER)
