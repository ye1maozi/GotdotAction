class_name BoneTeeth
extends Spell


const RANGE := 4.5
const SPEED := 9.0
const HALF := 0.42
const TEETH_EXTRA := 2
const TEETH_NARROW := 0.65

var _felt := false


func cast_time() -> float:
	return 0.1 / player.cast_speed()


func recover_time() -> float:
	return 0.3 / player.cast_speed()


func aim_shape(aim_vec: Variant) -> Dictionary:
	return shape_cone(_teeth_dir(aim_vec), RANGE * TILE, HALF * (TEETH_NARROW if player.has_effect("teeth_extra") else 1.0))


func _teeth_dir(aim_vec: Variant = null) -> Vector2:
	if aim_vec is Vector2 and (aim_vec as Vector2).length() > 0.1:
		return (aim_vec as Vector2).normalized()
	var t := player.current_target(RANGE * TILE + 32.0)
	var dir := (t.global_position - player.global_position).normalized() if t != null else player.aim_dir()
	return dir if dir != Vector2.ZERO else Vector2(player.facing, 0)


func _release(aim_vec: Variant) -> void:
	var dir := _teeth_dir(aim_vec)
	var n := int(val("count")) + int(player.mstat("extra_proj"))
	var half := HALF
	if player.has_effect("teeth_extra"):
		n += TEETH_EXTRA
		half *= TEETH_NARROW
	player.combat.feedback.play(&"bone_teeth", -6.0, 0.12)
	_felt = false
	for i in n:
		var k := (float(i) / float(n - 1) - 0.5) * 2.0 if n > 1 else 0.0
		var d := dir.rotated(k * half + randf_range(-0.05, 0.05))
		shoot(Projectile.Kind.TOOTH, d, SPEED * randf_range(0.9, 1.1), RANGE, _hit)


func _hit(e: Actor, _at: Vector2) -> void:
	hit(e, dmg(), 3.0)
	if not _felt:
		_felt = true
		FxSpell.feel(player.combat.feedback, 0, (e.global_position - player.global_position).normalized())
