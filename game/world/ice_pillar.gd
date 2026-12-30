class_name IcePillar
extends Node2D


const TEX := preload("res://assets/tiles/shared/act6_ice_pillar.png")

var cell := Vector2i.ZERO


func _ready() -> void:
	LightSource.attach(self, Color(0.55, 0.75, 1.0), 40.0, 0.25, 0.0, Vector2(0, -20))


func _draw() -> void:
	draw_texture(TEX, Vector2( - TEX.get_width() * 0.5, - TEX.get_height() + 4.0).round())
