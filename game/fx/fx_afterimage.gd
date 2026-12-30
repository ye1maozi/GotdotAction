class_name FxAfterimage
extends Fx


var color := Color(1.0, 0.7, 0.35)
var _body_tex: Texture2D
var _body_offset := Vector2.ZERO
var _weapon_tex: Texture2D
var _weapon_offset := Vector2.ZERO
var _weapon_xform := Transform2D.IDENTITY
var _flip := 1.0
var _lift := 0.0

const ALPHAS := [0.55, 0.35, 0.18]
var alphas: Array = ALPHAS


func _init() -> void:
	frames = 3
	fps = 14.0


static func snapshot(scene_fx: SceneFeedback, actor: Actor, tint: Color) -> FxAfterimage:
	var fx := FxAfterimage.new()
	fx.color = tint
	fx._body_tex = actor.body.texture
	fx._body_offset = actor.body.offset + actor.bob.position
	fx._flip = actor.visual.scale.x
	fx._lift = actor.visual.position.y
	var player := actor as Player
	if player != null and player.rig.visible:
		fx._weapon_tex = player.rig.sprite.texture
		fx._weapon_offset = player.rig.sprite.offset
		fx._weapon_xform = Transform2D(player.rig.rotation, player.rig.position + actor.bob.position)
	FxLib.place(scene_fx, fx, actor.global_position)
	return fx


func _draw() -> void:
	var c := Color(color, alphas[mini(frame, alphas.size() - 1)])
	draw_set_transform(Vector2(0, _lift), 0.0, Vector2(_flip, 1.0))
	draw_texture(_body_tex, _body_offset, c)
	if _weapon_tex != null:
		var flip := Transform2D(0.0, Vector2(_flip, 1.0), 0.0, Vector2(0, _lift))
		draw_set_transform_matrix(flip * _weapon_xform)
		draw_texture(_weapon_tex, _weapon_offset, c)
	draw_set_transform(Vector2.ZERO)
