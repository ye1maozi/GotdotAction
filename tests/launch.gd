extends Node


func _ready() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	var main = scene.instantiate()
	add_child(main)
	for i in 120:
		await get_tree().process_frame
	var ok := main.get("_screen") is TitleScreen
	main.queue_free()
	for i in 12:
		await get_tree().process_frame
	if ok:
		print("STARTUP_PASS")
	get_tree().quit(0 if ok else 1)
