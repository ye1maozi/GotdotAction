class_name FollowCamera
extends Camera2D


var target: Node2D


func _ready() -> void:
	position_smoothing_enabled = false


func _process(_delta: float) -> void:
	if is_instance_valid(target):
		global_position = target.global_position.round()
	offset = SceneFeedback.of(self).shake_offset
