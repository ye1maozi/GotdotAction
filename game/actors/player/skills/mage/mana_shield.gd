class_name ManaShield
extends Spell


func _release(_aim_vec: Variant) -> void:
	player.mana_shield_left = dur()
	FxArt.ring(player.combat.feedback, player.global_position, "cold", 24.0, 4.0, 0.0, 18.0)
	FxArt.flash(player.combat.feedback, player.global_position, "cold", 56.0, 0.9, 0.4)
	FxAtmos.swirl(player.combat.feedback, player.global_position, 20.0, 14, "cold", 4.0, 0.3, 0.2, 24.0)
	player.combat.feedback.play(&"mana_shield", -3.0, 0.05)
	if not is_instance_valid(player.mana_shield_fx):
		var fx := ManaShieldFx.new()
		fx.player = player
		player.combat.add_air(fx, player.global_position)
		player.mana_shield_fx = fx
	ManaShieldFx.pop(player)


class ManaShieldFx extends Node2D:
	const AT := Vector2(0, -13)
	var player: Player
	var _shell: FxSheet
	var _was := 0.0


	static func pop(p: Player) -> void:
		var s := FxArt.sheet(p.combat.feedback, FxArt.tex("cold", "shield_hit", 32, 40, 3), 3, p.global_position + AT, false, 16.0)
		s.follow = p
		s.follow_offset = AT

	func _ready() -> void:
		_shell = FxSheet.new()
		_shell.texture = FxArt.tex("cold", "shield", 32, 40, 4)
		_shell.frames = 4
		_shell.loop = true
		_shell.fps = 8.0
		_shell.position = AT
		add_child(_shell)

	func _process(_delta: float) -> void:
		if not is_instance_valid(player) or player.dead or player.mana_shield_left <= 0.0:
			queue_free()
			return
		global_position = player.global_position
		if player.mana_shield_flash > _was:
			pop(player)
		_was = player.mana_shield_flash
		_shell.visible = player.mana_shield_left > 1.5 or int(player.mana_shield_left * 8.0) % 2 == 0
