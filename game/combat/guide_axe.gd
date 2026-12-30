class_name GuideAxe
extends Node2D


const TEX := preload("res://assets/tiles/shared/act6_axe.png")
const HIT_R := 16.0

var dir := Vector2.RIGHT
var speed := 320.0
var length := 6.0 * 32.0
var damage := 10.0
var _went := 0.0
var _t := 0.0
var _hit: Array[Actor] = []


var src := ""


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 2


func _physics_process(delta: float) -> void:
	_t += delta
	var step := dir * speed * delta
	position += step
	_went += step.length()
	queue_redraw()
	for e in Combat.of(self).in_circle(global_position, HIT_R):
		if e in _hit or e.dead:
			continue
		_hit.append(e)
		Combat.of(self).hit_as(src, e, damage, false, global_position - dir * 8.0)
		if not e.dead:
			e.knockback(dir, 6.0)
		FxLib.sparks(SceneFeedback.of(self), e.center(), dir, 4)
		SceneFeedback.of(self).play(&"hit_heavy", -10.0, 0.15)
	var blocked := Combat.of(self).map != null and not Combat.of(self).map.walkable(MapGrid.cell_of(global_position))
	if _went >= length or blocked:
		FxLib.dust(SceneFeedback.of(self), global_position, 3, 5.0)
		queue_free()


func _draw() -> void:
	var turns := int(_t * 16.0) % 4
	draw_set_transform(Vector2(0, -12), turns * PI * 0.5, Vector2.ONE)
	draw_texture(TEX, - Vector2(TEX.get_size()) * 0.5)
