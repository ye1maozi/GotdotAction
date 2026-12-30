class_name FxChainAxe
extends Node2D


const LINK_STEP := 6.0
const SPIN_FPS := 20.0

var player: Player
var dir := Vector2.RIGHT
var length := 0.0

var _links: Texture2D
var _axe: Texture2D
var _t := 0.0
var _frame := -1
var _a: Actor = null
var _b: Actor = null
var _life := 0.0


static func lash(scene_fx: SceneFeedback, a: Actor, b: Actor, seconds: float) -> void:
	var fx := FxChainAxe.new()
	fx._a = a
	fx._b = b
	fx._life = seconds
	FxLib.place(scene_fx, fx, a.center())


func _ready() -> void:
	_links = FxArt.tex("iron", "chain_link", 8, 4, 2)
	_axe = FxArt.tex("iron", "axe_spin", 16, 16, 4)


func _process(delta: float) -> void:
	if _life > 0.0:
		_life -= delta
		if _life <= 0.0 or not is_instance_valid(_a) or not is_instance_valid(_b):
			queue_free()
			return
		global_position = _a.center()
		var to := _b.center() - global_position
		dir = to.normalized() if to.length() > 0.5 else Vector2.RIGHT
		length = to.length()
		queue_redraw()
		return
	if player == null or not is_instance_valid(player) or player.dead:
		queue_free()
		return
	global_position = player.global_position + Vector2(player.facing * 6, -12)
	_t += delta
	_frame = int(_t * SPIN_FPS) % 4
	queue_redraw()


func _draw() -> void:
	var a := dir.angle()
	var n := int(length / LINK_STEP)
	for k in n:
		var p := (dir * (k * LINK_STEP + 4.0)).round()
		draw_set_transform(p, a, Vector2.ONE)
		draw_texture_rect_region(_links, Rect2(-4, -2, 8, 4), Rect2(8 * (k % 2), 0, 8, 4))
	if _life > 0.0:
		draw_set_transform(Vector2.ZERO)
		return
	draw_set_transform((dir * length).round(), 0.0, Vector2(-1.0 if dir.x < 0.0 else 1.0, 1.0))
	draw_texture_rect_region(_axe, Rect2(-8, -8, 16, 16), Rect2(16 * maxi(_frame, 0), 0, 16, 16))
	draw_set_transform(Vector2.ZERO)
