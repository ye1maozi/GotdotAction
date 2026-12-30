class_name IceLake
extends Node


var hud: Node
var overlay: FrostOverlay
var _gust_left := 0.0


static func attach(stage: Node, p_hud: Node) -> IceLake:
	var l := IceLake.new()
	l.name = "IceLake"
	l.hud = p_hud
	stage.add_child(l)
	return l


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		ctx.ice_lake = self
	if overlay == null and is_instance_valid(hud):
		overlay = FrostOverlay.new()
		overlay.wind = Vector2(1.0, 0.3).normalized()
		hud.add_child(overlay)
		hud.move_child(overlay, 0)


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.ice_lake == self:
		ctx.ice_lake = null
	if is_instance_valid(overlay):
		overlay.queue_free()
	overlay = null


func gust(dir: Vector2, seconds: float) -> void:
	if not is_instance_valid(overlay):
		return
	overlay.state = &"gust"
	overlay.wind = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	overlay.cold = 0.6
	_gust_left = seconds


func _process(delta: float) -> void:
	if _gust_left <= 0.0 or not is_instance_valid(overlay):
		return
	_gust_left -= delta
	overlay.cold = maxf(overlay.cold - delta * 0.4, 0.0)
	if _gust_left <= 0.0:
		overlay.state = &"calm"
		overlay.cold = 0.0
		overlay.wind = Vector2(1.0, 0.3).normalized()
