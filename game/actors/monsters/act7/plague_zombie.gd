extends "res://game/actors/monsters/ai/melee.gd"


var mage
var quiet := false


func wither() -> void:
	if dead:
		return
	life = 0.0
	die()


func dispel() -> void:
	if dead:
		return
	quiet = true
	life = 0.0
	die()


func _death_fx() -> void:
	if quiet:
		SceneFeedback.of(self).play(&"skeleton_collapse", -8.0, 0.2)
		FxLib.kill(SceneFeedback.of(self), self, last_hit_dir, anim.tint, [FxLib.GORE, FxLib.GORE_DARK], 0.4)
		return
	var b := CorpseBlast.new()
	b.fuse = float(prm("blast_fuse", 1.0))
	b.radius = tiles("blast_radius", 1.3)
	b.life_frac = float(prm("blast_life", 0.1))
	b.facing = facing
	combat.add_ground(b, global_position)
	if mage != null and is_instance_valid(mage) and not mage.dead:
		mage.note_blast(b)
