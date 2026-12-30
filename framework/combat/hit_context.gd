extends RefCounted

# One value per impact. Queued attacks capture their source when launched.
var source: String
var element: String
var appearance: String
var piercing: bool
var attacker: Node


func _init(key: String, origin: Node = null, damage_type := "", style := "", bypass := false) -> void:
	source = key
	attacker = origin
	element = damage_type
	appearance = style
	piercing = bypass
