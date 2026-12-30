extends RefCounted


# Fixed-step tests can exit before the audio thread releases the last voices.
# Only run after the measured scene is gone, including for the reference build.
static func drain_audio(tree: SceneTree) -> void:
	for player: AudioStreamPlayer in Sfx.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	var until := Time.get_ticks_msec() + 300
	while Time.get_ticks_msec() < until:
		OS.delay_msec(5)
		await tree.process_frame
